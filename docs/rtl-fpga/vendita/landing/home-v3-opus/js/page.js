{
const $ = id => document.getElementById(id);
const reduce = matchMedia('(prefers-reduced-motion: reduce)').matches;
const dpr = Math.min(devicePixelRatio || 1, 2);
const icon = n => `<svg class="i" aria-hidden="true"><use href="#i-${n}"/></svg>`;
const clamp = (v, a, b) => Math.min(b, Math.max(a, v));
const onView = (el, fn, opt) => { const io = new IntersectionObserver(es => es.forEach(e => fn(e.isIntersecting, io)), opt); io.observe(el); return io; };
const motion = !reduce && !!window.gsap;
if (motion) document.documentElement.classList.add('motion');

/* one clock for every loop, so "Pause motion" can stop them all */
const clock = window.fenvixClock = { off: false, lost: 0, at: 0, now() { return (this.off ? this.at : performance.now()) - this.lost; },
  toggle() { const t = performance.now(); if (this.off) this.lost += t - this.at; else this.at = t; this.off = !this.off; return this.off; } };
$('pause').addEventListener('click', e => {
  const off = clock.toggle();
  if (off) gsap.globalTimeline.pause(); else gsap.globalTimeline.resume();
  e.currentTarget.textContent = off ? 'Resume motion' : 'Pause motion';
});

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
$('again').addEventListener('click', () => { if (clock.off) $('pause').click(); playDay(); });
drawDay();
if (motion) onView(day, (v, io) => { if (v && !clock.off) { io.disconnect(); playDay(); } }, { rootMargin: '0px 0px -8% 0px' });

/* ---------- the same waveform twice, under a line you can drag ---------- */
// PicoRV32 running the counter loop of its own testbench_ez.v, traced with Verilator 5.020 (see README)
const T = {"mem_valid":[0,1,1,0,0,1,1,0,1,1,0,0,1,1,0,0,1,1,0,1,1,0,0,1,1,0,0,1,1,0,1,1,0,0,1,1,0,0,1,1,0,1,1,0,0,1,1,0],"mem_ready":[0,0,1,0,0,0,1,0,0,1,0,0,0,1,0,0,0,1,0,0,1,0,0,0,1,0,0,0,1,0,0,1,0,0,0,1,0,0,0,1,0,0,1,0,0,0,1,0],"mem_addr":[1020,16,16,16,16,20,20,20,1020,1020,1020,1020,8,8,8,8,12,12,12,1020,1020,1020,1020,16,16,16,16,20,20,20,1020,1020,1020,1020,8,8,8,8,12,12,12,1020,1020,1020,1020,16,16,16],"mem_rdata":[14,14,2138147,2138147,2138147,2138147,4284477551,4284477551,4284477551,14,14,14,14,41219,41219,41219,41219,1114387,1114387,1114387,15,15,15,15,2138147,2138147,2138147,2138147,4284477551,4284477551,4284477551,15,15,15,15,41219,41219,41219,41219,1114387,1114387,1114387,16,16,16,16,2138147,2138147],"reg_pc":[12,12,12,16,16,16,16,16,16,16,16,20,8,8,8,8,8,8,8,8,8,8,12,12,12,16,16,16,16,16,16,16,16,20,8,8,8,8,8,8,8,8,8,8,12,12,12,16]};
const plot = $('plot'), wipe = $('wipe'), hex = v => (v >>> 0).toString(16).padStart(8, '0');
const ROWS = [['clk', 'clk'], ['mem_valid', 'bit'], ['mem_ready', 'bit'], ['mem_addr', 'bus'], ['mem_rdata', 'bus'], ['reg_pc', 'bus']];
$('sig').innerHTML = ROWS.map(r => `<div>${r[0]}</div>`).join('');
function drawWaves() {
  const w = plot.clientWidth, narrow = innerWidth <= 600, n = narrow ? 18 : 48, sx = w / n, rh = 54, y0 = 52;
  let s = '';
  ROWS.forEach(([name, kind], i) => {
    const hi = y0 + i * rh + (narrow ? 22 : 14), lo = y0 + i * rh + (narrow ? 45 : 40), mid = (hi + lo) / 2;
    if (narrow) s += `<text x="12" y="${y0 + i * rh + 14}">${name}</text>`;
    if (kind === 'clk') { let d = ''; for (let k = 0; k < n; k++) d += `M${k * sx} ${lo}V${hi}h${sx / 2}V${lo}h${sx / 2}`; s += `<path d="${d}"/>`; return; }
    const v = T[name];
    if (kind === 'bit') { let d = `M0 ${v[0] ? hi : lo}`; for (let k = 1; k < n; k++) if (v[k] !== v[k - 1]) d += `H${k * sx}V${v[k] ? hi : lo}`; s += `<path d="${d}H${w}"/>`; return; }
    for (let a = 0; a < n;) {
      let b = a + 1; while (b < n && v[b] === v[a]) b++;
      const x = a * sx, y = b * sx, e = 4;
      s += `<path d="M${x + e} ${hi}H${y - e}L${y} ${mid}L${y - e} ${lo}H${x + e}L${x} ${mid}Z"/>`;
      if (y - x > 84) s += `<text x="${x + 11}" y="${mid + 4.5}">${hex(v[a])}</text>`;
      else if (y - x > 58) s += `<text x="${x + 10}" y="${mid + 4.5}">+${hex(v[a]).slice(-4)}</text>`; // cut on the left, marked as GTKWave does
      a = b;
    }
  });
  for (const id of ['wv', 'wf']) { $(id).setAttribute('viewBox', `0 0 ${w} 388`); $(id).innerHTML = s; }
}
let sway, touched = false, drag = null, was = 50;
const setWipe = v => { const edge = 28 / plot.clientWidth * 100; plot.style.setProperty('--w', clamp(v, edge, 100 - edge) + '%'); };
const take = () => { touched = true; sway?.kill(); };
wipe.addEventListener('input', () => { take(); setWipe(+wipe.value); });
// the whole plot is the handle; the range input stays for the keyboard and screen readers
const dragTo = e => { const r = plot.getBoundingClientRect(); wipe.value = (e.clientX - r.left) / r.width * 100; setWipe(+wipe.value); };
plot.addEventListener('pointerdown', e => { if (e.button) return; take(); was = wipe.value; drag = e.pointerId; plot.setPointerCapture(drag); if (e.pointerType === 'mouse') dragTo(e); });
plot.addEventListener('pointermove', e => { if (e.pointerId === drag) dragTo(e); });
for (const t of ['pointerup', 'pointercancel']) plot.addEventListener(t, e => { if (e.pointerId !== drag) return; drag = null; if (t === 'pointercancel') { wipe.value = was; setWipe(+was); } });
addEventListener('pageshow', () => { if ($('hoursOut').textContent !== hours.value + ' h') drawDay(); if (!sway?.isActive()) setWipe(+wipe.value); });
const roW = new ResizeObserver(drawWaves); roW.observe(plot);
if (motion) onView(plot, (v, io) => {
  if (!v) return; io.disconnect(); if (touched) return;
  const s = { x: 50 };
  sway = gsap.timeline({ onUpdate: () => { setWipe(s.x); wipe.value = s.x; } })
    .to(s, { x: 82, duration: 1.5, ease: 'power2.inOut' }).to(s, { x: 20, duration: 2.1, ease: 'power2.inOut' }).to(s, { x: 50, duration: 1.4, ease: 'power2.inOut' });
}, { rootMargin: '0px 0px -30% 0px' });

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
  onView(run, v => { if (!v) tl.pause(); else if (!seen && !clock.off) { seen = true; tl.restart(); } else tl.play(); }, { threshold: .35 });
}

/* ---------- rolling window: cycles stream in, old ones fall away, a failure freezes it ---------- */
{
  const cv = $('tapec'), g = cv.getContext('2d'), tape = $('tape'), win = $('win'), label = $('tcyc');
  const PX = 13, FAIL = 48213907, RUN = 7.5, HOLD = 4.5, V = 5.2;   // V = columns per second
  let W, H, L, R, rows, on = false, raf = 0, t0 = 0, cols = 0;
  const hash = (c, r) => { let x = (c * 374761393 + r * 668265263) | 0; x = Math.imul(x ^ (x >>> 13), 1274126177); return ((x ^ (x >>> 16)) >>> 0) / 4294967296; };
  // a signal keeps its value for a few cycles, like real state does
  const value = (c, r) => { const len = 2 + Math.floor(hash(r, 991) * 9), k = Math.floor((c + r * 3) / len); return hash(k, r); };
  const size = () => {
    const b = cv.getBoundingClientRect(), t = win.getBoundingClientRect();
    W = b.width; H = b.height; L = t.left - b.left; R = t.right - b.left;
    cv.width = W * dpr; cv.height = H * dpr; rows = Math.floor((H - 78) / PX); cols = Math.ceil((R + 200) / PX);
    frame(reduce || !on ? RUN + 1 : (clock.now() - t0) / 1000);
  };
  function frame(sec) {
    const t = sec % (RUN + HOLD), hit = t >= RUN, head = FAIL - Math.max(0, RUN - t) * V, c0 = Math.floor(head), sub = head - c0;
    tape.classList.toggle('hit', hit);
    label.textContent = 'cycle ' + c0.toLocaleString('en-US');
    g.setTransform(dpr, 0, 0, dpr, 0, 0); g.clearRect(0, 0, W, H);
    for (let k = 0; k < cols; k++) {
      const c = c0 - k, x = R - 16 - (k + sub) * PX, out = clamp((L + 6 - x) / Math.max(90, L), 0, 1);
      if (x < -PX || out >= 1) continue;
      const enter = k === 0 ? clamp(sub * 3 + (hit ? 1 : 0), .15, 1) : 1;
      for (let r = 0; r < rows; r++) {
        const v = value(c, r), y = 54 + r * PX + out * out * (30 + hash(c, r) * 120);
        const last = hit && k === 0;
        if (v < .34 && !last) { g.globalAlpha = (1 - out) * enter; g.fillStyle = '#E4E9EA'; g.fillRect(x + 3.5, y + 3.5, 3, 3); continue; }
        g.globalAlpha = (1 - out) * enter;
        g.fillStyle = last ? '#C9262C' : v > .82 ? '#2F64F0' : v > .6 ? '#B4C8FA' : '#0F1A1F';
        g.fillRect(x, y, PX - 3, PX - 3);
      }
    }
    g.globalAlpha = 1;
  }
  const loop = () => { raf = 0; if (!on) return; frame((clock.now() - t0) / 1000); raf = requestAnimationFrame(loop); };
  const roT = new ResizeObserver(size); roT.observe(cv);
  if (!reduce) onView(tape, v => { if (v && !on && !clock.off) t0 = clock.now(); on = v; if (on && !raf) raf = requestAnimationFrame(loop); });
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
      if (clock.off || document.hidden) return;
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

/* ---------- a week of use: tall bars are the hours with a test running ---------- */
{
  const RUNS = [[10, 2], [15, 2], [33, 3], [39, 2], [57, 2], [61, 4], [83, 2], [87, 3], [105, 2], [110, 6], [130, 3]];
  const billed = new Set(RUNS.flatMap(([a, n]) => [...Array(n).keys()].map(i => a + i))), row = $('hrs'), out = $('billed');
  row.innerHTML = [...Array(168).keys()].map(h => `<i class="${billed.has(h) ? 'b' : ''}"></i>`).join('');
  out.textContent = billed.size;
  if (motion) onView(row, (v, io) => {
    if (!v || clock.off) return; io.disconnect();
    const s = { h: 0 }, bars = [...row.children], order = [...billed].sort((a, b) => a - b);
    order.forEach(h => bars[h].classList.remove('b'));
    gsap.to(s, { h: 168, duration: 3, ease: 'none', onUpdate() {
      const past = order.filter(h => h < s.h); past.forEach(h => bars[h].classList.add('b')); out.textContent = past.length;
    } });
  }, { rootMargin: '0px 0px -4% 0px' });
}

/* ---------- copy ---------- */
let back = 0;
$('copy').addEventListener('click', e => {
  const b = e.currentTarget, t = b.querySelector('span');
  const say = (msg, ok) => { t.textContent = msg; b.classList.toggle('done', ok); clearTimeout(back); back = setTimeout(() => { t.textContent = 'Copy'; b.classList.remove('done'); }, 1600); };
  (navigator.clipboard?.writeText($('cmd').textContent) ?? Promise.reject()).then(() => say('Copied', true), () => {
    getSelection().selectAllChildren($('cmd')); say('Selected', false);
  });
});

/* ---------- a wafer under test, die by die ---------- */
{
  const cv = $('wafer'), g = cv.getContext('2d');
  let W, H, dies = [], on = false, raf = 0, t0 = clock.now(), Rr, cx, cy;
  const size = () => {
    const b = cv.getBoundingClientRect(); W = b.width; H = b.height; cv.width = W * dpr; cv.height = H * dpr;
    Rr = Math.min(W * .46, 620); if (W < 600) Rr = W * .62; cx = W / 2; cy = Rr + 6;
    const d = Rr / (W < 600 ? 7.5 : 11.5), dw = d, dh = d * .84; dies = [];
    for (let r = 0, y = cy - Rr + dh * .55; y < H; y += dh, r++) {
      const line = [];
      for (let i = -14; i <= 14; i++) {
        const x = cx + i * dw - dw / 2, ex = Math.max(Math.abs(x - cx), Math.abs(x + dw - cx)), ey = Math.max(Math.abs(y - cy), Math.abs(y + dh - cy));
        if (Math.hypot(ex, ey) < Rr - 8) line.push([x, y, dw, dh]);
      }
      if (r % 2) line.reverse(); dies.push(...line);
    }
    frame(reduce ? 1e6 : (clock.now() - t0) / 1000);
  };
  function frame(sec) {
    const n = dies.length, cyc = n / 9 + 3, k = reduce ? n * .62 : (sec % cyc) * 9, fade = reduce ? 1 : clamp((cyc - sec % cyc) / 1, 0, 1);
    g.setTransform(dpr, 0, 0, dpr, 0, 0); g.clearRect(0, 0, W, H);
    g.lineWidth = 1.5; g.strokeStyle = '#C9D2D3'; g.beginPath(); g.arc(cx, cy, Rr, 0, 7); g.stroke();
    dies.forEach(([x, y, w, h], i) => {
      const age = k - i, X = x + 2, Y = y + 2, w2 = w - 4, h2 = h - 4;
      g.globalAlpha = 1; g.strokeStyle = '#DCE2E3'; g.lineWidth = 1; g.strokeRect(X + .5, Y + .5, w2 - 1, h2 - 1);
      if (age <= 0) return;
      const hot = Math.exp(-age / 5);
      g.globalAlpha = fade * .16; g.fillStyle = '#2F64F0'; g.fillRect(X, Y, w2, h2);
      g.globalAlpha = fade * hot; g.fillRect(X, Y, w2, h2);
      g.globalAlpha = fade * (.35 + hot * .65); g.fillStyle = hot > .3 ? '#fff' : '#2F64F0';
      const u = w2 / 8; g.fillRect(X + u, Y + u, u * 2, h2 - u * 2); g.fillRect(X + u * 5, Y + u, u * 2, h2 - u * 2); g.fillRect(X + u * 3.4, Y + u, u * 1.2, h2 * .4);
    });
    g.globalAlpha = 1;
  }
  const loop = () => { raf = 0; if (!on) return; frame((clock.now() - t0) / 1000); raf = requestAnimationFrame(loop); };
  const roF = new ResizeObserver(size); roF.observe(cv);
  if (!reduce) onView(cv, v => { if (v && !on && !clock.off) t0 = clock.now(); on = v; if (on && !raf) raf = requestAnimationFrame(loop); });
}
}
