{
const reduce = matchMedia('(prefers-reduced-motion: reduce)').matches;
const dpr = Math.max(1, Math.min(devicePixelRatio || 1, 2));
const fit = (cv, w, h) => { cv.width = Math.round(w * dpr); cv.height = Math.round(h * dpr); const g = cv.getContext('2d'); g.setTransform(dpr, 0, 0, dpr, 0, 0); return g; };

/* ---------- one run: the testbench on top, eight FPGAs below, the machine's memory between them ---------- */
{
  const box = document.getElementById('fig'), cv = document.getElementById('cycles');
  const ROWS = 10, BLUES = ['#2F64F0', '#2F64F0', '#4A7AF5', '#6E98FA', '#8DB3FF', '#C3D6FF'];
  let seed = 7;
  const rnd = () => (seed = (seed * 16807) % 2147483647) / 2147483647;
  // every processor repeats the same program in every cycle, so one pattern is made and drawn once per cycle
  const LINES = [...Array(8 * ROWS)].map(() => {
    const end = .5 + .44 * rnd() ** .8, parts = [];
    for (let t = 0; t < end;) { const e = Math.min(end, t + .02 + rnd() * .13); parts.push([t, e, BLUES[Math.floor(rnd() * BLUES.length)]]); t = e; }
    return parts;
  });
  LINES[2 * ROWS + 4] = [[0, .965, '#FFFFFF']];   // the line that the label points at
  const SENDS = [[2, 7, .14, 5, 3, .36], [5, 6, .3, 3, 2, .54], [3, 5, .47, 6, 5, .72], [4, 2, .66, 1, 8, .84]];   // from FPGA, line, time, to FPGA, line, time
  let W = 0, H = 0, full = null, x0 = 0, xe = 0, cycles = [], raf = 0, seen = false, clock = 0, last = 0;

  function build() {
    W = box.clientWidth; H = box.clientHeight; if (!W) return;
    const small = W < 620, lab = small ? 58 : W < 900 ? 84 : 118, n = small ? 2 : 3;
    x0 = lab; xe = W;
    const span = W - lab, first = span * (small ? .15 : .125), end = span * (small ? .17 : .145), dots = span * (small ? .1 : .075), cw = (span - first - end - dots) / n;
    cycles = [...Array(n)].map((_, i) => lab + first + i * cw);
    const stop = lab + first + n * cw, back = W - end;
    const top = 28, th = 38, mem = 34, gap = 7, b = (H - top - th - 16 - mem - 2 * 12 - 6 * gap) / 8, pitch = b / ROWS;
    const band = i => top + th + 16 + i * (b + gap) + (i > 3 ? mem + 24 - gap : 0), ym = band(3) + b + 12 + mem / 2, yt = top + th / 2;
    const rowY = (f, r) => band(f) + (r + .5) * pitch;
    full = document.createElement('canvas');
    const g = fit(full, W, H);

    g.fillStyle = 'rgba(255,255,255,.07)'; g.beginPath(); g.roundRect(lab, ym - mem / 2, W - lab, mem, 8); g.fill();
    g.fillStyle = '#fff'; g.beginPath(); g.roundRect(lab, top, first - 8, th, 7); g.roundRect(back + 8, top, end - 8, th, 7); g.fill();
    g.strokeStyle = '#9AABB2'; g.lineWidth = 1.5; g.setLineDash([2, 6]); g.beginPath(); g.moveTo(lab + first + 4, yt); g.lineTo(back - 2, yt); g.stroke(); g.setLineDash([]);

    cycles.forEach(cx => {
      LINES.forEach((parts, k) => {
        const y = rowY(Math.floor(k / ROWS), k % ROWS), white = parts[0][2] === '#FFFFFF', h = white ? Math.max(2.5, pitch * .72) : pitch * .6, len = cw - 6;
        g.fillStyle = 'rgba(255,255,255,.1)'; g.fillRect(cx + 3, y - .5, len, 1);
        for (const [a, e, c] of parts) { g.fillStyle = c; g.fillRect(cx + 3 + a * len, y - h / 2, Math.max(1.5, (e - a) * len - 1.2), h); }
      });
      g.strokeStyle = 'rgba(255,255,255,.85)'; g.lineWidth = 1.5; g.beginPath(); g.moveTo(cx, band(0) - 5); g.lineTo(cx, band(3) + b + 5); g.moveTo(cx, band(4) - 5); g.lineTo(cx, band(7) + b + 5); g.stroke();
      SENDS.slice(0, small ? 2 : 4).forEach(([f, r, t, f2, r2, t2], i, all) => {
        const xa = cx + t * cw, xb = cx + t2 * cw, ya = rowY(f, r), yb = rowY(f2, r2), yl = ym + (i - (all.length - 1) / 2) * 5;
        g.strokeStyle = '#0F1A1F'; g.lineWidth = 4; const p = new Path2D(); p.moveTo(xa, ya); p.lineTo(xa, yl); p.lineTo(xb, yl); p.lineTo(xb, yb); g.stroke(p);
        g.strokeStyle = '#fff'; g.lineWidth = 1.3; g.stroke(p);
        for (const [x, y] of [[xa, ya], [xb, yb]]) { g.beginPath(); g.arc(x, y, 3.6, 0, 7); g.fillStyle = '#fff'; g.fill(); g.lineWidth = 1.5; g.strokeStyle = '#0F1A1F'; g.stroke(); }
      });
    });
    g.fillStyle = '#fff';
    for (let i = 0; i < 8; i++) for (const d of [-1, 0, 1]) { g.beginPath(); g.arc((stop + back) / 2 + d * (small ? 7 : 10), band(i) + b / 2, small ? 1.6 : 2.2, 0, 7); g.fill(); }

    const s = (cls, x, y, text, more = '') => `<span class="${cls}" style="left:${x}px;top:${y}px;${more}">${text}</span>`;
    const inTb = small ? ['in', 'out'] : W < 900 ? ['Inputs', 'Checks'] : ['Sets the inputs', 'Checks the outputs'];
    box.querySelectorAll('span').forEach(e => e.remove());
    box.insertAdjacentHTML('beforeend',
      s('name', 0, yt, small ? 'Test' : W < 900 ? 'Testbench' : 'Testbench, CPU') + [...Array(8)].map((_, i) => s('name', 0, band(i) + b / 2, 'FPGA ' + (i + 1))).join('') + s('name', 0, ym, 'Memory') +
      cycles.map((x, i) => s('cy', x, 0, 'Cycle ' + (i + 1))).join('') + (small ? '' : s('cy', back + 8, 0, 'Millions later')) +
      s('tb', lab + (small ? 8 : 12), yt, inTb[0]) + s('tb', back + (small ? 15 : 20), yt, inTb[1]) +
      (small ? '' : s('tag wait', (cycles[0] + stop) / 2, yt, 'waits while the chip runs by itself', 'transform:translate(-50%,-50%);background:var(--ink);padding:0 12px;white-space:nowrap')) +
      (W < 900 ? '' : s('tag', lab, rowY(2, 4), 'one processor', `width:${first - 12}px;text-align:right`) + s('tag', lab, band(6), 'all start<br>together', `width:${first - 12}px;text-align:right`)));
    paint(1);
  }

  // the light goes from left to right; what it has not reached yet stays visible, but dim
  function paint(p) {
    if (!full) return;
    const g = fit(cv, W, H), at = p >= 1 ? W : x0 + (xe - x0) * p;
    g.globalAlpha = .5; if (p < 1) g.drawImage(full, 0, 0, W, H);
    g.globalAlpha = 1; g.save(); g.beginPath(); g.rect(0, 0, at, H); g.clip(); if (p < 1) g.clearRect(0, 0, at, H); g.drawImage(full, 0, 0, W, H); g.restore();
    if (p > 0 && p < 1) { g.fillStyle = '#fff'; g.fillRect(at - 1, 24, 2, H - 24); }
    box.querySelectorAll('.cy').forEach((e, i) => e.classList.toggle('on', p < 1 && at >= (cycles[i] ?? xe) && at < (cycles[i + 1] ?? xe)));
  }
  const REST = 3, SWEEP = 7;   // seconds: the finished picture first, then one pass
  const tick = now => {
    raf = 0; if (!seen || document.hidden) return;
    clock += Math.min(.1, (now - last) / 1000); last = now;
    const t = clock % (REST + SWEEP);
    paint(t < REST ? 1 : (t - REST) / SWEEP);
    raf = requestAnimationFrame(tick);
  };
  const go = () => { if (!reduce && seen && !raf && !document.hidden) { last = performance.now(); raf = requestAnimationFrame(tick); } };
  const roF = new ResizeObserver(build); roF.observe(box); build();
  const ioF = new IntersectionObserver(es => { seen = es.at(-1).isIntersecting; go(); }); ioF.observe(box);
  document.addEventListener('visibilitychange', go);
  box.dataset.ready = 1;
}

/* ---------- the two machines, one square for each thread or processor ---------- */
{
  const cpu = document.getElementById('cpu'), fpga = document.getElementById('fpga');
  const draw = () => {
    const w1 = cpu.clientWidth, w2 = fpga.clientWidth; if (!w1 || !w2) return;
    // eight blocks in two rows of four; 266 = 14 x 19
    const gap = 12, bw = (w2 - 3 * gap) / 4, c = bw / 14, bh = c * 19, h = 2 * bh + gap;
    fpga.style.height = cpu.style.height = h + 'px';
    const g = fit(fpga, w2, h); g.fillStyle = '#2F64F0';
    for (let b = 0; b < 8; b++) for (let i = 0; i < 266; i++) g.fillRect((b % 4) * (bw + gap) + (i % 14) * c, (b >> 2) * (bh + gap) + Math.floor(i / 14) * c, c * .74, c * .74);
    const k = fit(cpu, w1, h), s = Math.min(w1 / 4, h / 7); k.fillStyle = '#0F1A1F';
    for (let i = 0; i < 28; i++) { k.beginPath(); k.roundRect((i % 4) * s, Math.floor(i / 4) * s, s * .84, s * .84, 3); k.fill(); }
  };
  const roC = new ResizeObserver(draw); roC.observe(fpga); draw();
}
}
