{
const $ = id => document.getElementById(id);
const reduce = matchMedia('(prefers-reduced-motion: reduce)').matches;
const dpr = Math.min(devicePixelRatio || 1, 2);
const icon = n => `<svg class="i" aria-hidden="true"><use href="#i-${n}"/></svg>`;
const clamp = (v, a, b) => Math.min(b, Math.max(a, v));
const onView = (el, fn, opt) => { const io = new IntersectionObserver(es => es.forEach(e => fn(e.isIntersecting, io)), opt); io.observe(el); return io; };
const motion = !reduce && !!window.gsap;

/* ---------- navigation ---------- */
const nav = $('nav'), menu = $('menu'), dd = $('dd'), ddb = $('ddb');
const darks = [...document.querySelectorAll('.dark')];
const paintNav = () => {
  const open = nav.classList.contains('open');
  nav.classList.toggle('solid', scrollY > 20);
  nav.classList.toggle('inv', !open && darks.some(d => { const r = d.getBoundingClientRect(); return r.top <= 34 && r.bottom >= 34; }));
};
const setMenu = o => { if (o === nav.classList.contains('open')) return; nav.classList.toggle('open', o); menu.setAttribute('aria-expanded', o); menu.setAttribute('aria-label', o ? 'Close menu' : 'Open menu'); paintNav(); };
const setDD = o => { dd.classList.toggle('open', o); ddb.setAttribute('aria-expanded', o); };
menu.addEventListener('click', () => { setMenu(!nav.classList.contains('open')); if (nav.classList.contains('open')) $('ddp').querySelector('a').focus({ preventScroll: true }); });
matchMedia('(max-width: 900px)').addEventListener('change', () => setMenu(false));
// a mouse opens the panel by hovering, so its click must not close it again; touch and keyboard toggle
let byMouse = false, shut = 0;
ddb.addEventListener('pointerdown', e => { byMouse = e.pointerType === 'mouse'; });
ddb.addEventListener('click', e => { setDD(e.detail && byMouse ? true : !dd.classList.contains('open')); });
dd.addEventListener('pointerenter', e => { if (e.pointerType !== 'mouse') return; clearTimeout(shut); setDD(true); });
dd.addEventListener('pointerleave', e => { if (e.pointerType === 'mouse') shut = setTimeout(() => setDD(false), 160); });
$('links').addEventListener('click', e => { if (e.target.closest('a')) { setDD(false); setMenu(false); } });
document.addEventListener('click', e => { if (!dd.contains(e.target)) setDD(false); if (!nav.contains(e.target)) setMenu(false); });
nav.addEventListener('focusout', e => { if (e.relatedTarget && !nav.contains(e.relatedTarget)) setMenu(false); });
dd.addEventListener('focusout', e => { if (e.relatedTarget && !dd.contains(e.relatedTarget)) setDD(false); });
document.addEventListener('keydown', e => {
  if (e.key !== 'Escape') return;
  if (dd.contains(document.activeElement)) ddb.focus();
  setDD(false);
  if (nav.classList.contains('open')) { setMenu(false); menu.focus(); }
});
addEventListener('scroll', paintNav, { passive: true }); paintNav();

/* ---------- the working day: 09:00 to 19:00 ---------- */
const DAY0 = 540, DAY1 = 1140, FIX = 30, SPEED = 4;
const hours = $('hours'), day = $('day');
const hm = m => `${String(Math.floor(m / 60) % 24).padStart(2, '0')}:${String(Math.round(m % 60)).padStart(2, '0')}`;
const pct = m => (m - DAY0) / (DAY1 - DAY0) * 100;
const span = m => { const h = Math.floor(m / 60), r = Math.round(m % 60); return [h ? h + ' h' : '', r ? r + ' min' : ''].filter(Boolean).join(' '); };
$('axis').innerHTML = [9, 11, 13, 15, 17].map(h => `<i style="left:${(h - 9) * 10}%">${hm(h * 60)}</i>`).join('');
const plan = len => { const out = []; for (let t = DAY0; t < DAY1; t += len + FIX) out.push([t, t + len]); return out; };
const lane = (runs, cls) => runs.map(([a, b], i) => {
  const cut = b > DAY1, end = Math.min(b, DAY1), w = pct(end) - pct(a);
  const text = w >= 15 ? `<span>${cut ? 'Still running' : span(b - a)}</span>` : '<span></span>';
  const fix = !cut && b + FIX < DAY1 ? `<div class="fix" style="left:${pct(b)}%;width:${pct(b + FIX) - pct(b)}%"></div>` : '';
  return `<div class="blk ${cls}${cut ? ' cut' : ''}${cut && w < 40 ? ' slim' : ''}" style="left:${pct(a)}%;width:${w}%">${text}${cut || w < 8 ? '' : icon('check')}</div>${fix}`;
}).join('');
const first = m => m <= DAY1 ? `First result at ${hm(m)}` : `First result ${m >= 1440 + DAY0 ? 'at ' + hm(m) + ' the next day' : 'at ' + hm(m) + (m >= 1440 ? ' the next day' : '')}`;
const done = (runs, at) => runs.filter(r => r[1] <= at).length;
let vR = [], fR = [];
function drawDay() {
  const T = hours.value * 60;
  vR = plan(T); fR = plan(T / SPEED);
  $('hoursOut').textContent = hours.value + ' h';
  hours.style.setProperty('--v', (hours.value - hours.min) / (hours.max - hours.min) * 100 + '%');
  $('vBar').innerHTML = lane(vR, 'v'); $('fBar').innerHTML = lane(fR, 'f');
  $('vSum').textContent = first(DAY0 + T); $('fSum').textContent = first(DAY0 + T / SPEED);
  const v = done(vR, DAY1), f = done(fR, DAY1);
  $('vText').textContent = `full run${v === 1 ? '' : 's'} in a working day with Verilator`;
  $('fText').textContent = `full run${f === 1 ? '' : 's'} in the same day with Fenvix${f > 1 ? ', with a fix between them' : ''}`;
  hours.setAttribute('aria-valuetext', `${hours.value} hours. In a working day: Verilator ${v}, Fenvix ${f}`);
  setDay(DAY1);
}
function setDay(at) {
  const cut = `inset(0 ${100 - pct(at)}% 0 0)`;
  $('vBar').style.clipPath = $('fBar').style.clipPath = at >= DAY1 ? 'none' : cut;
  $('vRuns').textContent = done(vR, at); $('fRuns').textContent = done(fR, at);
  const now = $('now');
  now.style.setProperty('--at', pct(at) / 100);
  now.classList.toggle('flip', pct(at) < 25);
  now.firstElementChild.textContent = hm(Math.floor(at / 5) * 5);
}
let dayTween;
function playDay() {
  if (!motion) return;
  dayTween?.kill();
  const s = { m: DAY0 };
  day.classList.add('playing');
  dayTween = gsap.to(s, { m: DAY1, duration: 6, ease: 'none', onUpdate: () => setDay(s.m), onComplete: () => { day.classList.remove('playing'); setDay(DAY1); } });
}
// a vertical swipe that starts on the slider scrolls the page: put the value back
let held = null;
hours.addEventListener('pointerdown', () => { held = hours.value; });
hours.addEventListener('pointercancel', () => { if (held !== null && held !== hours.value) { hours.value = held; hours.dispatchEvent(new Event('input')); } held = null; });
hours.addEventListener('input', () => { dayTween?.kill(); day.classList.remove('playing'); drawDay(); });
drawDay();
if (motion) onView(day, (v, io) => { if (v) { io.disconnect(); playDay(); } }, { rootMargin: '0px 0px -8% 0px' });

// the browser can restore the slider after Back: draw the day again
addEventListener('pageshow', () => { if ($('hoursOut').textContent !== hours.value + ' h') drawDay(); });

/* ---------- CI run: one line changes, then the long tests pass ---------- */
const TESTS = [['linux_boot', 472], ['irq_storm', 312], ['dma_stress', 200]];
const dur = m => (m >= 60 ? Math.floor(m / 60) + 'h ' + String(Math.floor(m % 60)).padStart(2, '0') : Math.floor(m)) + 'm';
$('tests').insertAdjacentHTML('beforeend', TESTS.map(([n, m]) => `<div><span class="nm"><svg class="ring" viewBox="0 0 20 20" aria-hidden="true"><circle cx="10" cy="10" r="8"/><circle class="a" cx="10" cy="10" r="8" style="stroke-dashoffset:0"/><path d="M6.4 10.3l2.4 2.4 4.8-5" style="opacity:1"/></svg>${n}</span><span class="t">${dur(m)}</span><span class="t2">${dur(m / SPEED)}</span></div>`).join(''));
if (motion) {
  const run = $('run'), rings = run.querySelectorAll('.ring .a'), ticks = run.querySelectorAll('.ring path'), t2 = run.querySelectorAll('.t2');
  const add = $('add'), del = $('del'), foot = $('rft'), footI = run.querySelector('.rf .i');
  const tl = gsap.timeline({ paused: true, repeat: -1, repeatDelay: 4.5, onUpdate: () => {
    const n = TESTS.filter(([, m]) => tl.time() < 2.8 + m / SPEED / 118 * 5).length;
    foot.textContent = n ? `${n} check${n > 1 ? 's' : ''} running` : 'All checks have passed';
  } });
  tl.set(rings, { strokeDashoffset: 50.3 }).set(ticks, { opacity: 0 }).set(footI, { opacity: .25 })
    .call(() => t2.forEach(e => e.textContent = dur(0)))
    .fromTo(del, { clipPath: 'inset(0 100% 0 0)' }, { clipPath: 'inset(0 0% 0 0)', duration: .5, ease: 'power3.out' }, .3)
    .fromTo(add, { clipPath: 'inset(0 100% 0 0)' }, { clipPath: 'inset(0 0% 0 0)', duration: 1.3, ease: 'steps(33)' }, 1);
  TESTS.forEach(([, m], i) => {
    const len = m / SPEED / 118 * 5, s = { v: 0 };
    tl.fromTo(rings[i], { strokeDashoffset: 50.3 }, { strokeDashoffset: 0, duration: len, ease: 'none' }, 2.7)
      .fromTo(s, { v: 0 }, { v: m / SPEED, duration: len, ease: 'none', onUpdate: () => t2[i].textContent = dur(s.v) }, 2.7)
      .fromTo(ticks[i], { opacity: 0 }, { opacity: 1, duration: .25 }, 2.7 + len);
  });
  tl.to(footI, { opacity: 1, duration: .3 }, 7.8);
  tl.progress(1); let seen = false;
  onView(run, v => { if (!v) tl.pause(); else if (!seen) { seen = true; tl.restart(); } else tl.play(); }, { threshold: .35 });
}

/* ---------- a failing test: it runs, takes snapshots, fails, and only its last stretch is replayed ---------- */
{
  const svg = $('rsvg'), box = $('replay'), FAIL = 48213907, N = 36;
  // an example, not a recording: the first two interrupts get their acknowledge, the third never does
  const SIG = [
    ['clk'],
    ['irq', [5, 9, 16, 20, 27]],
    ['irq_ack', [7, 9, 18, 20]],
    ['state', [[0, 'RUN'], [7, 'HANDLER'], [13, 'RUN'], [18, 'HANDLER'], [24, 'RUN']]],
    ['pc', [[0, '8000_1a40'], [4, '8000_1a44'], [7, '8000_2f10'], [10, '8000_2f14'], [13, '8000_1a48'], [18, '8000_2f10'], [21, '8000_2f14'], [24, '8000_1a4c'], [29, '8000_1a50']]]
  ];
  const ROWS = w => w < 706 ? SIG.slice(0, 4) : SIG;   // the pc values need the width
  const LATE = 29;   // the cycle where the third acknowledge was due
  const s = motion ? { run: 0, back: 0, open: 0, rep: 0, tag: 0 } : { run: 1, back: 1, open: 1, rep: 1, tag: 1 };
  const mix = (a, b, t) => a + (b - a) * t;
  let g = {}, el = {};

  function build() {
    const W = svg.clientWidth; if (!W) return;
    const narrow = W < 640, sig = ROWS(W), L = W - 1, shots = narrow ? 4 : 7, gap = L / (shots + (narrow ? .8 : .72)), xs = shots * gap;
    const y = 74, bh = 12, top = y + bh + (narrow ? 76 : 92), rh = narrow ? 58 : 46, x0 = narrow ? 0 : 104, bot = top + sig.length * rh + 58, dx = (L - x0) / N;
    g = { L, xs, y, bh, top, bot, x0, dx, shots, gap };
    let wave = '', names = '', words = '', wait = '';
    sig.forEach(([name, v], i) => {
      const yr = top + 8 + i * rh, hi = yr + (narrow ? 26 : 11), lo = yr + (narrow ? 48 : 35), mid = (hi + lo) / 2, X = k => x0 + k * dx;
      names += `<text class="m q" x="${narrow ? 12 : 0}" y="${narrow ? yr + 16 : mid + 5}">${name}</text>`;
      wait += `M${x0} ${mid}H${L}`;
      if (name === 'clk') { let d = ''; for (let k = 0; k < N; k++) d += `M${X(k)} ${lo}V${hi}h${dx / 2}V${lo}h${dx / 2}`; wave += `<path d="${d}"/>`; return; }
      if (typeof v[0] === 'number') {
        let up = 0, d = `M${x0} ${lo}`;
        for (const k of v) { up ^= 1; d += `H${X(k)}V${up ? hi : lo}`; }
        const late = name === 'irq_ack';
        wave += `<path d="${d}H${late ? X(LATE) : L}"/>`;
        if (late) { wave += `<path class="bad" d="M${X(LATE)} ${lo}H${L}"/>`; words += `<text class="r" x="${(X(LATE) + L) / 2}" y="${lo - 9}" text-anchor="middle">${L - X(LATE) < 130 ? 'no ack' : 'no acknowledge'}</text>`; }
        return;
      }
      v.forEach(([k, label], j) => {
        const a = X(k), b = j + 1 < v.length ? X(v[j + 1][0]) : L, e = 4;
        wave += `<path d="M${a + e} ${hi}H${b - e}L${b} ${mid}L${b - e} ${lo}H${a + e}L${a} ${mid}Z"/>`;
        const short = name === 'pc' ? label.slice(-4) : 'ISR', fit = t => t.length * 8.5 + 13 < b - a;
        if (fit(label)) words += `<text class="m" x="${a + 11}" y="${mid + 5}">${label}</text>`;
        else if (fit(short)) words += `<text class="m" x="${a + 10}" y="${mid + 5}">${short}</text>`;
      });
    });
    const f = y + bh, h = top - f, r = 14;
    const cams = [...Array(shots).keys()].map(i => { const x = (i + 1) * gap; return `<g class="shot" data-x="${x}"><path d="M${x} 62V${y}" stroke="currentColor" stroke-width="1.75"/><use class="cam" href="#i-camera" x="${x - 12}" y="34" width="24" height="24"/></g>`; }).join('');
    svg.setAttribute('viewBox', `0 0 ${W} ${bot + 2}`); svg.style.height = bot + 2 + 'px';
    svg.innerHTML = `<defs><clipPath id="rclip"><rect id="rcr" x="${x0}" y="${top}" height="${bot - top}" width="0"/></clipPath></defs>
      <path id="rfun" fill="#EEF3FE" d="M${xs} ${f}C${xs} ${f + h * .62} ${x0} ${f + h * .38} ${x0} ${top}V${bot - r}Q${x0} ${bot} ${x0 + r} ${bot}H${L}V${f}Z"/>
      <rect x="0" y="${y}" width="${L}" height="${bh}" fill="#E1E6E6"/><rect id="rrun" x="0" y="${y}" height="${bh}" fill="#0F1A1F"/>
      <rect id="rlast" x="${xs}" y="${y}" width="${L - xs}" height="${bh}" fill="#B4C8FA"/><rect id="rrep" x="${xs}" y="${y}" height="${bh}" fill="#2F64F0"/>
      ${cams}
      <text id="rlab" class="q" x="0" y="16">${narrow ? 'Snapshots' : 'Snapshots while the test runs'}</text>
      <text id="rcyc" x="${L}" y="16" text-anchor="end"></text>
      <text id="ronly" class="b" x="${L - 16}" y="${top - 14}" text-anchor="end">Only this stretch is replayed</text>
      <path id="rwait" stroke="#E1E6E6" stroke-width="1.5" d="${wait}"/>
      <text id="rspan" class="q" x="${x0 + (narrow ? 12 : 16)}" y="${bot - 16}">${W < 300 ? '' : narrow ? 'Last ' : 'The last '}${N} cycles</text>
      ${names}<g clip-path="url(#rclip)"><g class="wave">${wave}</g>${words}</g>
      <path id="rcur" stroke="#2F64F0" stroke-width="2"/><path id="rhead" fill="#2F64F0"/>
      <path id="rfail" stroke="#C9262C" stroke-width="2.5"/>
      <g id="rtag"><path d="M${L - 176} ${bot}V${bot - 32}q0 -10 10 -10H${L}V${bot}Z" fill="#0F1A1F"/><use href="#i-file-down" x="${L - 160}" y="${bot - 30}" width="18" height="18" fill="none" stroke="#fff" stroke-width="1.75" stroke-linecap="round" stroke-linejoin="round"/><text class="m w" x="${L - 132}" y="${bot - 16}">irq_storm.fst</text></g>`;
    el = Object.fromEntries(['rcr', 'rwait', 'rfun', 'rrun', 'rlast', 'rrep', 'rcyc', 'ronly', 'rspan', 'rcur', 'rhead', 'rfail', 'rtag'].map(id => [id, $(id)]));
    el.shots = [...svg.querySelectorAll('.shot')];
    paint();
  }
  function paint() {
    if (!el.rrun) return;
    const { L, xs, y, bh, top, bot, x0 } = g, at = s.run * L, failed = s.run >= 1;
    el.rrun.setAttribute('width', at);
    for (const c of el.shots) c.style.opacity = at >= +c.dataset.x ? 1 : 0;
    el.shots.at(-1).style.color = s.back >= 1 ? '#1D4ED8' : '';
    el.rcyc.textContent = (failed ? 'Fails at cycle ' : 'Cycle ') + Math.floor(s.run * FAIL).toLocaleString('en-US');
    el.rcyc.setAttribute('class', failed ? 'r' : '');
    el.rlast.style.opacity = s.back >= 1 ? 1 : 0;
    el.rrep.setAttribute('width', s.rep * (L - xs));
    el.rfun.style.opacity = el.ronly.style.opacity = el.rspan.style.opacity = s.open;
    el.rwait.style.opacity = 1 - s.open;
    el.rcr.setAttribute('width', s.rep * (L - x0 + 1));
    // the blue marker goes back to the last snapshot, then moves along the bar and the waveform together
    const moving = s.back > 0 && s.rep < 1, hx = s.back < 1 ? mix(L, xs, s.back) : mix(xs, L, s.rep), wx = mix(x0, L, s.rep);
    el.rhead.style.opacity = moving ? 1 : 0; el.rhead.setAttribute('d', `M${hx} ${y - 3}l-7 -11h14z`);
    el.rcur.style.opacity = moving && s.rep > 0 ? 1 : 0; el.rcur.setAttribute('d', `M${wx} ${top}V${bot}`);
    el.rfail.style.opacity = failed ? 1 : 0; el.rfail.setAttribute('d', `M${L} 26V${mix(y + bh, bot, s.open)}`);
    el.rtag.style.opacity = s.tag;
  }
  const roR = new ResizeObserver(build); roR.observe(box); build();
  if (motion) {
    const tl = gsap.timeline({ paused: true, onUpdate: paint });
    tl.fromTo(s, { run: 0 }, { run: 1, duration: 2.8, ease: 'none' })
      .fromTo(s, { back: 0 }, { back: 1, duration: .8, ease: 'power2.inOut' }, 3.5)
      .fromTo(s, { open: 0 }, { open: 1, duration: .6, ease: 'power2.out' }, 4.2)
      .fromTo(s, { rep: 0 }, { rep: 1, duration: 3, ease: 'none' }, 4.8)
      .fromTo(s, { tag: 0 }, { tag: 1, duration: .3 }, 7.9);
    // it plays once and rests on the finished picture; it plays again only after leaving the screen
    let played = false;
    onView(box, v => { if (v && !played) { played = true; tl.restart(); } }, { threshold: .35 });
    onView(box, v => { if (!v) { played = false; tl.pause(0); paint(); } });
  }
}

/* ---------- traffic that never leaves the account ---------- */
{
  const FLOW = [['rtl/soc.sv', 'compiler', 184], ['compiler', 'FPGA 0', 61], ['compiler', 'FPGA 1', 58], ['compiler', 'FPGA 2', 63], ['compiler', 'FPGA 3', 60], ['compiler', 'FPGA 4', 59], ['compiler', 'FPGA 5', 62], ['compiler', 'FPGA 6', 57], ['compiler', 'FPGA 7', 61], ['disk image', 'FPGA 0', 412], ['FPGA 2', 'waves/', 96], ['FPGA 0', 'console.log', 3], ['runner', 'junit.xml', 1]];
  const rows = $('rows'), inside = $('inside');
  const row = ([a, b, m]) => `<div><span>${a}</span>${icon('arrow-right')}<span>${b}</span><span>${m} MB</span></div>`;
  const gb = m => (m / 1024).toFixed(2) + ' GB';
  const all = FLOW.reduce((s, f) => s + f[2], 0);
  rows.innerHTML = FLOW.slice(-5).map(row).join(''); inside.textContent = gb(all);
  if (motion) {
    let k = 0, sum = all, timer = 0;
    const step = () => {
      if (document.hidden) return;
      if (k === FLOW.length) k = 0;
      if (k === 0) { sum = 0; for (const r of rows.children) r.style.opacity = .4; }   // a new run starts, the old rows fade
      const f = FLOW[k++], shown = { v: sum }; sum += f[2];
      rows.insertAdjacentHTML('beforeend', row(f));
      gsap.fromTo(rows.children, { y: 0 }, { y: -48, duration: .5, ease: 'power3.inOut', onComplete() { rows.firstElementChild.remove(); gsap.set(rows.children, { y: 0 }); } });
      gsap.to(shown, { v: sum, duration: .5, onUpdate: () => inside.textContent = gb(shown.v) });
    };
    onView(rows, v => { clearInterval(timer); if (v) timer = setInterval(step, 1150); });
  }
}

/* ---------- pricing: the meter only moves while it can be seen ---------- */
if (motion) onView($('plans'), v => $('plans').classList.toggle('go', v));

/* ---------- thin wires behind the hero and the last section, as on fenvix.dev: they never cross the text ---------- */
function wires(cv, keep, top) {
  const g = cv.getContext('2d'), P = 26, LAYERS = 4, STEP = 2.8, DRAW = 3.2, GLOW = 1.4, HOLD = 4, FADE = 2.4, PAD = 28;
  const CYCLE = LAYERS * STEP + DRAW + HOLD + FADE;
  let W = 0, H = 0, nets = [], seed = 11, round = 0, t0 = performance.now(), on = false, raf = 0;
  const rnd = () => (seed = (seed * 16807) % 2147483647) / 2147483647;
  function route() {
    seed = 11 + round * 7919; nets = [];
    const cols = Math.max(4, Math.floor(W / P)), rows = Math.max(4, Math.floor(H / P)), c = cv.getBoundingClientRect();
    const no = keep.map(e => { const r = e.getBoundingClientRect(); return [r.left - c.left - PAD, r.top - c.top - PAD, r.right - c.left + PAD, r.bottom - c.top + PAD]; });
    no.push([-1e4, -1e4, 1e4, top()]);
    const hits = ([ax, ay], [bx, by]) => no.some(([l, t, r, b]) => Math.max(ax, bx) >= l && Math.min(ax, bx) <= r && Math.max(ay, by) >= t && Math.min(ay, by) <= b);
    for (let layer = 0; layer < LAYERS; layer++) {
      const want = Math.max(2, Math.round(cols * rows / ((34 + layer * 10) * 8)));
      for (let k = 0, tries = 0; k < want && tries < want * 30; tries++) {
        let x = Math.floor(rnd() * cols), y = Math.floor(rnd() * rows), flat = layer % 2 === 0, len = 0;
        const pts = [[x * P + .5, y * P + .5]], legs = 2 + Math.floor(rnd() * 3);
        for (let j = 0; j < legs; j++, flat = !flat) {
          const d = (2 + Math.floor(rnd() * 9)) * (rnd() < .5 ? -1 : 1), [px, py] = pts[pts.length - 1];
          if (flat) x = clamp(x + d, 0, cols); else y = clamp(y + d, 0, rows);
          pts.push([x * P + .5, y * P + .5]); len += Math.abs(x * P + .5 - px) + Math.abs(y * P + .5 - py);
        }
        const wait = layer * STEP + rnd() * (STEP - .3);
        if (len && !pts.some((q, j) => j && hits(pts[j - 1], q))) { nets.push({ pts, len, wait }); k++; }
      }
    }
  }
  function trace({ pts, len }, share) {
    let left = len * share;
    g.beginPath(); g.moveTo(...pts[0]);
    for (let i = 1; i < pts.length && left > 0; i++) {
      const [ax, ay] = pts[i - 1], [bx, by] = pts[i], seg = Math.abs(bx - ax) + Math.abs(by - ay), u = seg ? Math.min(1, left / seg) : 1;
      g.lineTo(ax + (bx - ax) * u, ay + (by - ay) * u); left -= seg;
    }
    g.stroke();
  }
  function frame(t) {
    const fade = clamp((CYCLE - t) / FADE, 0, 1);
    g.setTransform(dpr, 0, 0, dpr, 0, 0); g.clearRect(0, 0, W, H); g.lineWidth = 1;
    for (const n of nets) {
      const age = t - n.wait, p = clamp(age / DRAW, 0, 1), glow = clamp(1 - (age - DRAW) / GLOW, 0, 1);
      if (p <= 0) continue;
      g.globalAlpha = fade; g.strokeStyle = 'rgba(15,26,31,.075)'; trace(n, p);
      if (glow > 0) { g.globalAlpha = fade * glow * (p < 1 ? .9 : .6); g.strokeStyle = 'rgba(15,26,31,.12)'; trace(n, p); }
    }
    g.globalAlpha = 1;
  }
  const rest = LAYERS * STEP + DRAW + GLOW;   // everything drawn: the still picture for reduced motion
  const tick = now => {
    const t = (now - t0) / 1000, r = Math.floor(t / CYCLE);
    if (r !== round) { round = r; route(); }
    frame(t % CYCLE);
  };
  const size = () => {
    const b = cv.getBoundingClientRect(); if (!b.width) return;
    W = b.width; H = b.height; cv.width = W * dpr; cv.height = H * dpr; route();
    if (reduce) frame(rest); else tick(performance.now());
  };
  const loop = now => { raf = 0; if (!on) return; tick(now); raf = requestAnimationFrame(loop); };
  const roL = new ResizeObserver(size); roL.observe(cv); document.fonts?.ready.then(size);
  if (!reduce) onView(cv, v => { on = v; if (on && !raf) raf = requestAnimationFrame(loop); });
}
// on a phone the chip has its own white panel under the text: the wires go in there with it
const small = matchMedia('(max-width: 900px)');
{
  const place = () => (small.matches ? $('stage') : $('top')).prepend($('hlines'));
  small.addEventListener('change', place); place();
}
wires($('hlines'), [...document.querySelectorAll('.hero > *')], () => small.matches ? 0 : 84);
wires($('flines'), [...document.querySelectorAll('#start .wrap > *')], () => 0);
}
