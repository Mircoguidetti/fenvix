// Ties the 3D chip to the scroll position of the captions beside it.
import { createChip, BUILT } from './chip.js';

const $ = id => document.getElementById(id);
const reduce = matchMedia('(prefers-reduced-motion: reduce)').matches;
const phone = matchMedia('(max-width: 900px)');
const stage = $('stage'), canvas = $('chip'), cyc = $('cyc'), slot = $('slot'), hero = $('hero'), cycN = cyc.querySelector('b');
const acts = [...document.querySelectorAll('[data-act]')];

let chip = null;
try { chip = createChip(canvas, { reduce, small: phone.matches }); } catch (e) { document.documentElement.classList.add('no3d'); }

if (chip) {
  let marks = [], line = 0, p = 0, on = true, lost = false, raf = 0, then = 0, mx = 0, my = 0, tx = 0, ty = 0;
  let built = reduce ? BUILT : -.35, zero = 0;   // the opening waits for the canvas to fade in; `zero` is when the chip starts working

  const measure = () => {
    line = innerHeight * (phone.matches ? .74 : .5);
    marks = acts.map((el, i) => {
      const r = el.getBoundingClientRect(), top = r.top + scrollY;
      if (i === 0) return line;   // the page opens on act 0, at every size
      return phone.matches ? top + Math.min(r.height, innerHeight * .4) / 2 : top + r.height / 2;
    });
  };
  // each caption holds its act for a while, the change happens between two captions
  const target = () => {
    const y = scrollY + line;
    if (y <= marks[0]) return 0;
    for (let i = 0; i < marks.length - 1; i++) if (y < marks[i + 1]) {
      const f = (y - marks[i]) / (marks[i + 1] - marks[i]);
      return i + Math.min(1, Math.max(0, (f - .16) / .62));
    }
    return marks.length - 1;
  };

  const paint = time => {
    chip.draw(p, time, built);
    const on = Math.min(1, Math.max(0, (p - .15) / .7));
    stage.style.setProperty('--in', on.toFixed(3));                       // the veil goes, the phone panel closes to its height
    stage.style.setProperty('--veil', Math.min(1, Math.max(.7, .7 + (built - 1.6) / 4)).toFixed(3));   // thinner while the traces draw
    const seen = 1 - Math.min(1, Math.max(0, (p - .12) / .45));           // the text leaves before the chip takes its colours
    hero.style.setProperty('--seen', seen.toFixed(3)); hero.style.pointerEvents = seen < .3 ? 'none' : '';   // its buttons lie over the chip on phones
    const running = p > 3.45;
    cyc.classList.toggle('show', running);
    if (running && !reduce) cycN.textContent = (48213907 + Math.floor(time * 8200)).toLocaleString('en-US');
  };
  const loop = now => {
    raf = 0;
    if (!on || lost) return;
    const dt = Math.min(.1, (now - then) / 1000), ease = 1 - Math.exp(-dt * 9), goal = target();
    then = now;
    p += (goal - p) * ease; if (Math.abs(goal - p) < .0008) p = goal;
    mx += (tx - mx) * ease * .4; my += (ty - my) * ease * .4; chip.pointer(mx, my);
    if (built < BUILT) {
      built = built < 0 && goal > .8 ? BUILT : built + dt * (1 + p * 4);   // opened further down: nothing to show. Faster if the reader moves on
      zero = now;
    }
    paint((now - zero) / 1000);
    raf = requestAnimationFrame(loop);
  };
  const still = force => { if (lost) return; const q = Math.round(target()); if (q === p && force !== true) return; p = q; chip.pointer(0, 0); paint(3.1); };

  const refresh = () => { measure(); chip.place(phone.matches, { x: slot.offsetLeft, y: slot.offsetTop, w: slot.offsetWidth, h: slot.offsetHeight }); chip.resize(); if (reduce) still(true); };
  new ResizeObserver(refresh).observe(stage);
  addEventListener('resize', refresh);
  document.fonts?.ready.then(refresh);
  refresh();

  if (reduce) addEventListener('scroll', still, { passive: true });
  else {
    p = target();
    new IntersectionObserver(es => { on = es[0].isIntersecting; if (on && !raf) raf = requestAnimationFrame(loop); }).observe(stage);
    if (matchMedia('(hover: hover) and (pointer: fine)').matches)
      addEventListener('pointermove', e => { tx = e.clientX / innerWidth * 2 - 1; ty = e.clientY / innerHeight * 2 - 1; }, { passive: true });
  }
  // three.js rebuilds its state by itself after a restore: meanwhile the still picture (on phones no picture: it would move the text)
  canvas.addEventListener('webglcontextlost', () => { lost = true; built = BUILT; cyc.classList.remove('show'); hero.style.removeProperty('--seen'); hero.style.pointerEvents = ''; document.documentElement.classList.add('lost'); });
  canvas.addEventListener('webglcontextrestored', () => setTimeout(() => {
    lost = false; document.documentElement.classList.remove('lost'); refresh();
    if (reduce) still(true); else { if (on && !raf) raf = requestAnimationFrame(loop); }
  }));
  requestAnimationFrame(() => requestAnimationFrame(() => stage.classList.add('on')));
}
