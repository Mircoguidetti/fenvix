{
/* Two sheets of one weave. The weave is worked out once and painted twice, so the sheets match thread by thread.
   Both are uncovered at a steady pace, Fenvix in T / SPEED and Verilator in T; then they meet and only one is left. */
const SPEED = 5.5, T = 8.25, WAIT = .5, REST = .45, MEET = 1.9;
const $ = id => document.getElementById(id);
const loom = $('loom'), fCv = $('fSheet'), vCv = $('vSheet'), gCv = $('glow');
const reduce = matchMedia('(prefers-reduced-motion: reduce)').matches;
const dpr = Math.min(devicePixelRatio || 1, 2);
const clamp = (v, a, b) => Math.min(b, Math.max(a, v));
const mix = (a, b, t) => a + (b - a) * t;
const smooth = t => t * t * t * (t * (t * 6 - 15) + 10);

let W = 0, H = 0, S = 0, gap = 0, gutter = 0, edge, threads = [], blue = 0, fArt, vArt, front = [], clock = 0;

function weave() {
  let seed = 20261;
  const rnd = () => (seed = (seed * 16807) % 2147483647) / 2147483647;
  const N = W < 700 ? 30 : 52, step = clamp(W / 17, 58, 104), steps = Math.ceil(W / step) + 2;
  const lanes = [Array.from({ length: N }, (_, i) => i)];         // lanes[s][lane] = thread
  for (let s = 0; s < steps; s++) {
    const now = [...lanes[s]];
    for (let l = 0; l < N - 1;) {
      const reach = 1 + Math.floor(rnd() * 5);
      if (rnd() < .62 && l + reach < N) { [now[l], now[l + reach]] = [now[l + reach], now[l]]; l += reach + 1; } else l++;
    }
    lanes.push(now);
  }
  const at = lanes.map(row => { const p = []; row.forEach((t, l) => p[t] = l); return p; });
  // the cloth: it narrows, opens and leans along the page
  edge = low => { const e = [0, 40, 80, 130].map(d => y(gutter + d, low * (N - 1))); return low ? Math.max(...e) : Math.min(...e); };
  const y = (x, lane) => {
    const u = lane / (N - 1), q = x / Math.max(W, 700) * Math.PI * 2;
    const open = .66 + .3 * Math.sin(q * .8 + .5), mid = .5 + .1 * Math.sin(q * 1.05 + 2.2);
    return H * (mid + (Math.pow(u, 1.25) - .46) * open * .9 + .035 * Math.sin(q * 2.1 + u * 3.4));
  };
  const room = (x, lane) => (y(x, Math.min(lane + 1, N - 1)) - y(x, Math.max(lane - 1, 0))) / 2;
  threads = Array.from({ length: N }, (_, i) => {
    const parts = [];
    for (let s = 0; s < steps; s++) {
      const a = at[s][i], b = at[s + 1][i], pts = [], n = 14;
      for (let k = 0; k <= n; k++) { const x = (s - .5 + k / n) * step; pts.push([x, y(x, mix(a, b, smooth(k / n)))]); }
      const wide = room(s * step, (a + b) / 2);
      parts.push({ pts, move: Math.abs(a - b), over: rnd(), gap: clamp(1.6 * wide - 2, 0, 4) });
    }
    return { parts, tone: mix(.3, .72, i / N) };
  });
  // the blue one is the thread that travels most, away from the edges of the cloth
  const travel = i => at.reduce((m, p, s) => m + (s ? Math.abs(p[i] - at[s - 1][i]) : 0), 0);
  blue = threads.map((_, i) => i).filter(i => i > N * .3 && i < N * .7).sort((a, b) => travel(b) - travel(a))[0];
  front = Array.from({ length: Math.ceil(H / 4) }, (_, i) => .5 + .32 * Math.sin(i * .21 + 1) + .18 * Math.sin(i * .57));
}

const line = (g, pts) => { g.beginPath(); pts.forEach(([x, y], i) => i ? g.lineTo(x, y) : g.moveTo(x, y)); g.stroke(); };
function paint(withBlue) {
  const cv = document.createElement('canvas'); cv.width = W * dpr; cv.height = H * dpr;
  const g = cv.getContext('2d'); g.scale(dpr, dpr); g.lineJoin = 'round';
  for (let s = 0; s < threads[0].parts.length; s++) {
    const order = threads.map((_, i) => i).sort((a, b) => threads[a].parts[s].over - threads[b].parts[s].over);
    for (const i of order) {
      const p = threads[i].parts[s], main = i === blue;
      // where a thread passes over another, it leaves a thin gap on both sides
      if (p.move && p.gap > 0) { g.globalCompositeOperation = 'destination-out'; g.lineWidth = p.gap + (main ? 1.6 : 0); line(g, p.pts.slice(3, -3)); g.globalCompositeOperation = 'source-over'; }
      g.lineWidth = main ? 1.8 : 1;
      g.strokeStyle = main && withBlue ? '#2F64F0' : ink(threads[i].tone);
      line(g, p.pts);
    }
  }
  return cv;
}
const ink = a => `rgb(${[15, 26, 31].map(c => Math.round(255 - (255 - c) * a)).join()})`;

/* uncovers a sheet up to p (0 to 1); the edge is ragged, like threads that are still being laid */
function reveal(cv, art, p, from) {
  const g = cv.getContext('2d'), h = 4 * dpr, w = cv.width, lag = Math.min(w * .09, 90 * dpr);
  const x = (q, i) => Math.round(clamp(q * (w + lag) - front[i] * lag, 0, w));
  for (let i = 0; i < front.length; i++) {
    const a = x(from, i), b = x(p, i);
    if (b > a) g.drawImage(art, a, i * h, b - a, h, a, i * h, b - a, h);
  }
}
let fP = 0, vP = 0;
function draw() {
  const t = clock - WAIT;
  const f = clamp(t / (T / SPEED), 0, 1), v = clamp(t / T, 0, 1), m = smooth(clamp((t - T - REST) / MEET, 0, 1));
  if (f > fP) { reveal(fCv, fArt, f, fP); fP = f; }
  if (v > vP) { reveal(vCv, vArt, v, vP); vP = v; }
  const mid = Math.round(gap / 2 + S), fy = mix(S, mid, m), vy = mix(S + gap, mid, m);
  fCv.style.transform = `translateY(${fy}px)`; gCv.style.transform = `translateY(${mid}px)`;
  vCv.style.transform = `translateY(${vy}px)`; vCv.style.visibility = m < 1 ? '' : 'hidden';
  place(fy, vy, m);
  loom.dataset.state = m >= 1 ? 'one' : m > 0 ? 'meeting' : v >= 1 ? 'both' : f >= 1 ? 'fenvix' : 'drawing';
}
/* the names ride with the sheets: Fenvix above its own, Verilator below; at the end they stand side by side */
function place(fy, vy, m) {
  $('fTag').style.transform = `translateY(${fy + edge(0) - 32}px)`;
  $('vTag').style.transform = `translateY(${vy + edge(1) + 14}px)`; $('vTag').style.opacity = clamp(1 - m * 3, 0, 1);
  $('eq').style.opacity = clamp(m * 4 - 3, 0, 1);
}

/* one sheet left: a faint light runs along the blue thread */
let path = [];
function glow(t) {
  const g = gCv.getContext('2d'); g.setTransform(dpr, 0, 0, dpr, 0, 0); g.clearRect(0, 0, W, H);
  const head = ((t % 7) / 5) * (W + 260), len = 260;
  if (head > W + len) return;
  g.lineCap = 'round'; g.strokeStyle = '#2F64F0';
  for (let i = 1; i < path.length; i++) {
    const d = head - path[i][0]; if (d < 0 || d > len) continue;
    g.globalAlpha = .2 * Math.sin(Math.PI * (1 - d / len)); g.lineWidth = 7; line(g, [path[i - 1], path[i]]);
  }
  g.globalAlpha = 1;
}

function size() {
  const r = loom.getBoundingClientRect(); if (!r.width || (r.width === W && r.height === loom._h)) return;
  loom._h = r.height; W = Math.round(r.width);
  gutter = parseFloat(getComputedStyle($('fTag')).left);
  H = Math.round(clamp(r.height * .57, 150, 400));                   // one sheet; the two overlap a little in their empty edges
  for (const c of [fCv, vCv, gCv]) { c.width = W * dpr; c.height = H * dpr; c.style.height = H + 'px'; }
  weave();
  S = Math.round(Math.max(r.height * .04, 40 - edge(0)));            // room above for one name, below for the other
  gap = Math.round(r.height - S - edge(1) - 44);
  fArt = paint(true); vArt = paint(false);
  path = threads[blue].parts.flatMap(p => p.pts);
 
  fP = vP = 0; draw();
}
if (reduce) clock = 1e3;
size(); const ro = new ResizeObserver(size); ro.observe(loom);

if (!reduce) {
  const END = WAIT + T + REST + MEET;
  let last = 0, raf = 0, seen = false;
  const loop = now => {
    raf = 0; if (!seen) return;
    clock += Math.min((now - last) / 1000, .1); last = now;         // the clock stops when nobody is looking
    if (clock < END + .1) draw(); else glow(clock - END);
    raf = requestAnimationFrame(loop);
  };
  const io = new IntersectionObserver(es => { seen = es[0].isIntersecting; if (seen && !raf) { last = performance.now(); raf = requestAnimationFrame(loop); } });
  io.observe(loom);
}
window.fenvixWeave = { get clock() { return clock; }, set(c) { clock = c; draw(); } };
}
