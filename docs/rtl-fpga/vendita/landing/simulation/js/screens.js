// Two screens, one chip booting Linux. Both print the same log, letter by letter: Fenvix in RUN seconds, Verilator in RUN * SPEED.
// One world unit is one CSS pixel at z = 0, so each screen fills the .scr box the page gives it.
import * as THREE from '../vendor/three.module.min.js';

const SPEED = 5.5, RUN = 5, WAIT = .4, HOLD = 5;
const LOG = [
  'OpenSBI v1.5.1',
  '[0.000000] Linux version 6.12.0 (riscv64)',
  '[0.000000] Memory: 2048MB available',
  '[0.004127] smp: Brought up 1 node, 64 CPUs',
  '[0.048213] clocksource: riscv_clocksource',
  '[0.090442] NET: Registered PF_INET family',
  '[0.164051] virtio_blk virtio0: [vda] 1 GiB',
  '[0.210338] EXT4-fs (vda): mounted filesystem',
  '[0.262114] Run /sbin/init as init process',
  'soc login: '
];
const COLS = 46, CHARS = LOG.join('').length, END = WAIT + RUN * SPEED + HOLD;
const $ = id => document.getElementById(id), duel = $('duel'), canvas = $('stage');
const reduce = matchMedia('(prefers-reduced-motion: reduce)').matches;
const clamp = (v, a = 0, b = 1) => Math.min(b, Math.max(a, v));
const mix = (a, b, t) => a + (b - a) * t;
const ease = t => 1 - (1 - t) ** 3;
const rgb = (a, b, t) => `rgb(${a.map((v, i) => Math.round(mix(v, b[i], t))).join()})`;
const INK = [15, 26, 31], BLUE = [47, 100, 240];

const D = 1500, BLEED = 110, EYE = 640;
const flat = on => document.documentElement.classList.toggle('no3d', on);     // still pictures in place of the 3D
let renderer;
try { renderer = new THREE.WebGLRenderer({ canvas, antialias: true, alpha: true }); } catch (e) { flat(true); throw e; }
canvas.addEventListener('webglcontextlost', () => flat(true));
canvas.addEventListener('webglcontextrestored', () => { flat(false); draw(true); });
renderer.setPixelRatio(Math.min(devicePixelRatio || 1, 2));
const scene = new THREE.Scene(), cam = new THREE.PerspectiveCamera(40, 1, 100, 4000);
cam.position.set(0, EYE, D);
scene.add(new THREE.HemisphereLight(0xffffff, 0x98a2a7, 2.0));
const sun = new THREE.DirectionalLight(0xffffff, 1.9); sun.position.set(-300, 900, 700); scene.add(sun);

const round = (w, h, r) => {
  const s = new THREE.Shape(), x = -w / 2, y = -h / 2;
  s.moveTo(x + r, y).lineTo(x + w - r, y).absarc(x + w - r, y + r, r, -Math.PI / 2, 0).lineTo(x + w, y + h - r).absarc(x + w - r, y + h - r, r, 0, Math.PI / 2)
    .lineTo(x + r, y + h).absarc(x + r, y + h - r, r, Math.PI / 2, Math.PI).lineTo(x, y + r).absarc(x + r, y + r, r, Math.PI, Math.PI * 1.5);
  return s;
};
const blob = colour => {                                            // a soft spot on the floor
  const c = document.createElement('canvas'); c.width = c.height = 256; const g = c.getContext('2d'), f = g.createRadialGradient(128, 128, 0, 128, 128, 128);
  for (let i = 0; i <= 8; i++) f.addColorStop(i / 8, `rgba(${colour.join()},${(1 - i / 8) ** 2})`);
  g.fillStyle = f; g.fillRect(0, 0, 256, 256); return new THREE.CanvasTexture(c);
};
const DARK = blob(INK), GLOW = blob(BLUE);

class Screen {
  constructor(box, side, speed) {
    Object.assign(this, { box, side, speed, chars: -1, lit: 0, key: '' });
    this.cv = document.createElement('canvas'); this.g = this.cv.getContext('2d');
    this.root = new THREE.Group(); this.slab = new THREE.Group(); this.root.add(this.slab); scene.add(this.root);
  }
  build(x, y, w, h) {
    for (const o of [...this.slab.children, ...this.root.children.filter(c => c !== this.slab)]) { o.geometry.dispose(); o.material.map?.source === this.tex?.source && this.tex.dispose(); o.material.dispose(); o.removeFromParent(); }
    this.w = w; this.h = h; this.root.position.set(x, y - h / 2, 0); this.slab.position.y = h / 2;
    const k = Math.min(renderer.getPixelRatio() * 1.1, 2.2), r = clamp(w * .028, 10, 18), pad = 4, thick = w * .052;
    this.cv.width = Math.round((w - pad * 2) * k); this.cv.height = Math.round((h - pad * 2) * k); this.key = '';
    this.tex = new THREE.CanvasTexture(this.cv); this.tex.colorSpace = THREE.SRGBColorSpace; this.tex.anisotropy = renderer.capabilities.getMaxAnisotropy();
    const body = new THREE.Mesh(new THREE.ExtrudeGeometry(round(w - 6, h - 6, r - 1), { depth: thick, bevelThickness: 3, bevelSize: 3, bevelSegments: 6, curveSegments: 24 }), new THREE.MeshStandardMaterial({ color: 0xc3cbcf, roughness: .7, metalness: 0 }));
    body.position.z = -thick;
    const face = new THREE.ShapeGeometry(round(w - pad * 2, h - pad * 2, r - 3), 20), p = face.attributes.position, uv = face.attributes.uv;
    for (let i = 0; i < p.count; i++) uv.setXY(i, p.getX(i) / (w - pad * 2) + .5, p.getY(i) / (h - pad * 2) + .5);
    const glass = new THREE.Mesh(face, new THREE.MeshBasicMaterial({ map: this.tex })); glass.position.z = 3.4;
    this.slab.add(body, glass);
    const spot = (map, sx, sz, z, o) => { const m = new THREE.Mesh(new THREE.PlaneGeometry(sx, sz), new THREE.MeshBasicMaterial({ map, transparent: true, opacity: o, depthWrite: false })); m.rotation.x = -Math.PI / 2; m.position.set(0, -1, z); this.root.add(m); return m; };
    spot(DARK, w * 1.2, w * .5, 0, .3); spot(DARK, w * 1.06, w * .16, -thick / 2, .8);
    this.glow = spot(GLOW, w * 1.4, w * .85, w * .06, 0);
  }
  /* what the simulated chip has printed by time t */
  write(t, on) {
    const p = clamp(t / (RUN * this.speed)), n = Math.floor(p * CHARS), lit = this.speed === 1 ? ease(clamp((t - RUN - .1) / .7)) : 0;
    this.done = p >= 1;
    const key = `${n}|${lit.toFixed(2)}|${on}`; if (key === this.key) return false;
    this.key = key; this.chars = n; this.lit = lit; this.glow.material.opacity = lit * .7;
    const { g, cv } = this, W = cv.width, H = cv.height, m = W * .042, bar = H * .13, rows = LOG.length + .5;
    const lh = (H - bar - m * .7) / rows, fs = Math.min(lh * .72, (W - m * 2) / COLS / .6);
    const back = g.createLinearGradient(0, 0, W * .3, H);
    back.addColorStop(0, rgb([27, 41, 48], [84, 131, 255], lit)); back.addColorStop(1, rgb([10, 18, 22], [38, 84, 226], lit));
    g.fillStyle = back; g.fillRect(0, 0, W, H);
    g.fillStyle = 'rgba(255,255,255,.07)'; g.fillRect(0, 0, W, bar);
    g.textBaseline = 'middle'; g.font = `600 ${fs * 1.02}px "JetBrains Mono",ui-monospace,Menlo,Consolas,monospace`;
    g.fillStyle = '#fff'; g.fillText('linux_boot', m, bar / 2);
    g.textAlign = 'right'; g.fillStyle = this.done ? '#fff' : 'rgba(255,255,255,.66)'; g.fillText(this.done ? 'passed' : 'running', W - m, bar / 2);
    const tw = g.measureText('passed').width; g.textAlign = 'left';
    if (this.done) { g.strokeStyle = '#fff'; g.lineWidth = fs * .13; g.lineCap = g.lineJoin = 'round'; const x = W - m - tw - fs * 1.15, y = bar / 2; g.beginPath(); g.moveTo(x, y); g.lineTo(x + fs * .26, y + fs * .27); g.lineTo(x + fs * .76, y - fs * .3); g.stroke(); }
    g.font = `500 ${fs}px "JetBrains Mono",ui-monospace,Menlo,Consolas,monospace`;
    let left = n, y = bar + lh * .85;
    for (const line of LOG) {
      const s = line.slice(0, left), stamp = s.startsWith('[') ? s.slice(0, 10) : '';
      g.fillStyle = `rgba(255,255,255,${mix(.45, .68, lit)})`; g.fillText(stamp, m, y);
      g.fillStyle = '#fff'; g.fillText(s.slice(stamp.length), m + g.measureText(stamp).width, y);
      left -= s.length;
      if (s.length < line.length || (left <= 0 && line === LOG.at(-1))) { if (on) g.fillRect(m + g.measureText(s).width + fs * .08, y - fs * .55, fs * .58, fs * 1.08); break; }
      y += lh;
    }
    const sheen = g.createLinearGradient(W * .45, 0, W, H * .8);    // light on the glass
    sheen.addColorStop(0, 'rgba(255,255,255,0)'); sheen.addColorStop(.35, 'rgba(255,255,255,.055)'); sheen.addColorStop(.36, 'rgba(255,255,255,0)');
    g.fillStyle = sheen; g.fillRect(0, 0, W, H);
    this.tex.needsUpdate = true; return true;
  }
}
const screens = [new Screen($('vScr'), 1, SPEED), new Screen($('fScr'), -1, 1)];

let clock = 0, tx = 0, ty = 0, ax = 0, ay = 0, stacked = false, was = '';
function size() {
  const r = duel.getBoundingClientRect(), vw = document.documentElement.clientWidth; if (!r.width) return;
  const boxes = screens.map(s => s.box.getBoundingClientRect()), now = [vw, r.height, boxes[0].width, boxes[0].height].join(); if (now === was) return; was = now;
  const W = vw, H = r.height + BLEED * 2;
  Object.assign(canvas.style, { left: -r.left + 'px', top: -BLEED + 'px', width: W + 'px', height: H + 'px' });
  renderer.setSize(W, H, false); cam.aspect = W / H; cam.fov = 2 * Math.atan(H / 2 / D) * 180 / Math.PI; cam.updateProjectionMatrix();
  cam.projectionMatrix.elements[9] = -cam.projectionMatrix.elements[5] * EYE / D;   // the eye is above, the picture stays where the page wants it
  cam.projectionMatrixInverse.copy(cam.projectionMatrix).invert();
  stacked = boxes[1].top > boxes[0].top + 20;
  boxes.forEach((b, i) => screens[i].build(b.left + b.width / 2 - W / 2, H / 2 - (b.top - r.top + BLEED + b.height / 2), b.width * .975, b.height));
  draw(true);
}
function draw(force) {
  const t = clock - WAIT, on = reduce || clock % 1.06 < .6;
  let fresh = force; for (const s of screens) fresh = s.write(t, on) || fresh;
  ax += (tx - ax) * .08; ay += (ty - ay) * .08;
  if (!fresh && Math.abs(tx - ax) + Math.abs(ty - ay) < .0005) return;
  for (const s of screens) { s.slab.rotation.set(ay * .03 - .045, (stacked ? .06 : .105) * s.side + ax * .06, 0); }
  renderer.render(scene, cam);
}
document.fonts?.load('500 20px "JetBrains Mono"').then(() => { for (const s of screens) s.key = ''; draw(true); });
if (reduce) clock = WAIT + RUN + 1;                                 // still: Fenvix done, Verilator near the start
size(); const ro = new ResizeObserver(size); ro.observe(duel);

if (!reduce) {
  let last = 0, raf = 0, seen = false;
  const loop = now => { raf = 0; if (!seen) return; clock += Math.min((now - last) / 1000, .1); last = now; if (clock > END) clock = 0; draw(); raf = requestAnimationFrame(loop); };
  const io = new IntersectionObserver(es => { seen = es[0].isIntersecting; if (seen && !raf) { last = performance.now(); raf = requestAnimationFrame(loop); } }); io.observe(duel);
  if (matchMedia('(hover:hover) and (pointer:fine)').matches) addEventListener('pointermove', e => { tx = e.clientX / innerWidth * 2 - 1; ty = e.clientY / innerHeight * 2 - 1; }, { passive: true });
}
window.fenvixScreens = { get clock() { return clock; }, set(c) { clock = c; draw(true); }, screens, LOG };
