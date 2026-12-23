// The 3D chip: one SoC floorplan that opens up, spreads over eight FPGAs and runs.
// 576 instanced cells do the whole story. `p` goes from 0 to 4, one unit per caption:
//   0 hero, a pale watermark in eight parts   1 floorplan   2 split into small processors   3 placed on eight FPGAs   4 running in step
import * as THREE from '../vendor/three.module.min.js';

const N = 24, CELLS = N * N;
const INK = 0x0f1a1f, BLUE = 0x2f64f0;

const clamp = (v, a = 0, b = 1) => Math.min(b, Math.max(a, v));
const smooth = v => { v = clamp(v); return v * v * (3 - 2 * v); };
const mix = (a, b, t) => a + (b - a) * t;

// The opening, once, when the page loads. Seconds: a few thin traces come in from the page and draw the eight parts, the
// blocks rise from them in a wave, then the chip opens in eight and the traces from outside stay, lighter.
const RISE = .8, RUN = 1.5, WHOLE = 3.2;
export const BUILT = 4.4;
const rising = c => 1.65 + (c.x0 - c.z0 + N) / (2 * N) * .7;

let seed = 20261223;
const rnd = () => (seed = (seed * 16807) % 2147483647) / 2147483647;

/* ---------- floorplan: x, z, width, depth (in cells), height, colour ---------- */
// greys only; blue is kept for the two blue blocks and for whatever is working right now
const WHITE = 0xffffff, PALE = 0xe9ebec, SLATE = 0x50565a, MID = 0xd3d6d8;
const blocks = [
  { x: 0, z: 0, w: 9, d: 4, h: .7, c: SLATE, name: 'ddr' },
  { x: 9, z: 0, w: 6, d: 4, h: 1.0, c: BLUE, name: 'pcie' },
  { x: 15, z: 0, w: 9, d: 4, h: .7, c: SLATE, name: 'ddr2' },
  { x: 0, z: 20, w: 7, d: 4, h: .8, c: MID, name: 'eth' },
  { x: 7, z: 20, w: 5, d: 4, h: 1.1, c: BLUE, name: 'irq' },
  { x: 12, z: 20, w: 5, d: 4, h: .8, c: MID, name: 'rom' },
  { x: 17, z: 20, w: 7, d: 4, h: .7, c: SLATE, name: 'io' }
];
for (let r = 0; r < 4; r++) for (let c = 0; c < 2; c++) blocks.push({ x: 8 + c * 4, z: 4 + r * 4, w: 4, d: 4, h: .9, c: PALE, name: 'l2' });
for (const x0 of [0, 16]) for (let r = 0; r < 8; r++) for (let c = 0; c < 4; c++) blocks.push({ x: x0 + c * 2, z: 4 + r * 2, w: 2, d: 2, h: 1.35, c: WHITE, name: 'core' });

/* ---------- where every cell sits in each act ---------- */
const BOARD_W = 12, BOARD_D = 6, GAP_X = 3.2, GAP_Z = 2.5;
const boardPos = b => {
  const c = b % 2, r = b >> 1;
  return { gx: (c - .5) * 1.5, gz: (r - 1.5) * 1.2, x0: (c - .5) * BOARD_W, z0: (r - 1.5) * BOARD_D, x: (c - .5) * (BOARD_W + GAP_X), z: (r - 1.5) * (BOARD_D + GAP_Z) };
};
const cells = [];
for (const b of blocks) {
  const inset = b.name === 'core' ? .13 : .16;
  const cw = (b.w - inset * 2) / b.w, cd = (b.d - inset * 2) / b.d;
  for (let i = 0; i < b.w; i++) for (let j = 0; j < b.d; j++) {
    // small height and colour steps give each block its own texture: core with its cache, memory banks, PHY strips
    let h = b.h, tint = b.c;
    if (b.name === 'core') { if (i === 1 && j === 1) { h = b.h - .35; tint = 0xc6cacc; } else if (i === 0 && j === 1) h = b.h - .12; }
    else if (b.name === 'l2') h = b.h - (j % 2 ? .14 : 0);
    else if (b.c === SLATE) { h = b.h - (i % 3 === 2 ? .22 : 0); if (j === 3) tint = 0x6f767a; }
    else if (b.c === MID && (i + j) % 4 === 0) { h = b.h + .22; tint = 0xf0f1f2; }
    else if (b.c === BLUE && j === 0) { h = b.h - .2; tint = 0x5b86f5; }
    // in the hero the die is calmer: one low height, and the cores drawn four by two instead of one by one
    const core = b.name === 'core', gx = core ? b.x - b.x % 4 : b.x, gw = core ? 4 : b.w, gc = (gw - inset * 2) / gw;
    cells.push({
      xg: gx + inset + gc * (b.x + i - gx + .5) - N / 2, sg: gc,
      x0: b.x + inset + cw * (i + .5) - N / 2, z0: b.z + inset + cd * (j + .5) - N / 2, sx: cw, sz: cd, h,
      col: new THREE.Color(tint), lift: 1.5 + rnd() * 5.5, r: rnd(), r2: rnd()
    });
  }
}
const slots = [...Array(CELLS).keys()];
for (let i = CELLS - 1; i > 0; i--) { const j = Math.floor(rnd() * (i + 1)); [slots[i], slots[j]] = [slots[j], slots[i]]; }
cells.forEach((c, i) => {
  c.at = rising(c);
  const s = slots[i], b = Math.floor(s / 72), k = s % 72, B = boardPos(b);
  // which of the eight parts of the die it belongs to, and its place in that part
  const u = c.x0 < 0 ? 0 : 1, q = Math.min(3, Math.floor((c.z0 + N / 2) / BOARD_D)), part = boardPos(q * 2 + u);
  c.sx0 = part.gx; c.sz0 = part.gz; c.lx = c.x0 + N / 2 - u * BOARD_W; c.lz = c.z0 + N / 2 - q * BOARD_D;
  c.x3 = B.x + (k % 12 - 5.5) * .96; c.z3 = B.z + (Math.floor(k / 12) - 2.5) * .96;
  c.x2 = c.x0 * 1.16 + (c.r - .5) * .5; c.z2 = c.z0 * 1.16 + (c.r2 - .5) * .5;
});

/* ---------- the traces of the hero: a few come in from the page and stay, the others draw the edges of the eight parts ---------- */
const traces = [];
{
  const add = (pts, part, wait) => {
    const legs = []; let len = 0;
    for (let i = 1; i < pts.length; i++) {
      const [x, z] = pts[i - 1], dx = pts[i][0] - x, dz = pts[i][1] - z, l = Math.abs(dx) + Math.abs(dz);
      legs.push({ x: x - N / 2, z: z - N / 2, ux: dx / l, uz: dz / l, at: len, l }); len += l;
    }
    traces.push({ legs, len, part, wait });
  };
  // [x, z] where it meets the die, the way out, how far to the turn, the turn, how far beyond it
  for (const [x, z, ox, oz, go, turn, far, wait] of [
    [0, 9, -1, 0, 4, -3, 15, 0], [0, 15, -1, 0, 7, 3, 9, .25], [0, 21, -1, 0, 3, 3, 20, .1],
    [5, 24, 0, 1, 3, -2, 18, .3], [16, 24, 0, 1, 5, 3, 12, .05], [21, 24, 0, 1, 2, 5, 10, .35],
    [24, 15, 1, 0, 4, 3, 14, .15], [24, 5, 1, 0, 3, -2, 20, .4], [3, 0, 0, -1, 3, -5, 9, .2]
  ]) {
    const kx = x + ox * go, kz = z + oz * go, qx = ox ? kx : kx + turn, qz = ox ? kz + turn : kz;
    add([[qx + ox * far, qz + oz * far], [qx, qz], [kx, kz], [x, z]], boardPos(Math.min(3, Math.floor(z / BOARD_D)) * 2 + (x < 12 ? 0 : 1)), wait);
  }
  add([[0, 0], [24, 0], [24, 24]], null, .5); add([[0, 0], [0, 24], [24, 24]], null, .5);
  add([[12, 0], [12, 24]], null, .8); [6, 12, 18].forEach((z, i) => add(i % 2 ? [[24, z], [0, z]] : [[0, z], [24, z]], null, .7 + i * .12));
}
const LEGS = traces.reduce((n, t) => n + t.legs.length * 2, 0);   // each leg and the signal that runs on it

/* ---------- camera per act: yaw, pitch, units across, centre x/y offset as a share of the view ---------- */
const VIEWS = [
  { yaw: -34, pitch: 46 },   // behind the hero text: placed by heroFrame()
  { yaw: -20, pitch: 58, span: 42, ox: .09, oy: 0 },
  { yaw: -34, pitch: 38, span: 50, ox: .07, oy: -.05 },
  { yaw: -30, pitch: 46, span: 50, ox: .075, oy: 0 },
  { yaw: -42, pitch: 41, span: 50, ox: .07, oy: 0 }
];

export function createChip(canvas, { reduce = false, small = false } = {}) {
  const renderer = new THREE.WebGLRenderer({ canvas, antialias: true, alpha: true, preserveDrawingBuffer: false, powerPreference: 'high-performance' });
  renderer.setPixelRatio(Math.min(devicePixelRatio || 1, 2));
  renderer.shadowMap.enabled = true;
  renderer.shadowMap.type = THREE.PCFSoftShadowMap;
  const scene = new THREE.Scene();
  const cam = new THREE.OrthographicCamera(-1, 1, 1, -1, 1, 220);

  scene.add(new THREE.HemisphereLight(0xffffff, 0xbcbfc1, 1.75));
  const sun = new THREE.DirectionalLight(0xffffff, 1.85);
  sun.position.set(-26, 46, 14);
  sun.castShadow = true;
  sun.shadow.mapSize.setScalar(small ? 1024 : 2048);
  Object.assign(sun.shadow.camera, { left: -32, right: 32, top: 32, bottom: -32, near: 1, far: 120 });
  sun.shadow.radius = 5; sun.shadow.bias = -.0006; sun.shadow.normalBias = .03;
  scene.add(sun);

  const floor = new THREE.Mesh(new THREE.PlaneGeometry(240, 240), new THREE.ShadowMaterial({ color: INK, opacity: .13 }));
  floor.rotation.x = -Math.PI / 2; floor.position.y = -2.1; floor.receiveShadow = true;
  scene.add(floor);

  /* eight dark slabs: together they are the die, apart they are the FPGAs */
  const slabGeo = roundedSlab(1, 1, .9);
  const slabMat = new THREE.MeshStandardMaterial({ color: INK, roughness: .5, metalness: .15 });
  const slabs = [...Array(8).keys()].map(() => { const m = new THREE.Mesh(slabGeo, slabMat); m.castShadow = m.receiveShadow = true; scene.add(m); return m; });
  const carrier = new THREE.Mesh(roundedSlab(28, 28, .5, 1.1), new THREE.MeshStandardMaterial({ color: 0xf5f6f6, roughness: .8, transparent: true }));
  carrier.castShadow = carrier.receiveShadow = true; scene.add(carrier);

  const box = new THREE.BoxGeometry(1, 1, 1); box.translate(0, .5, 0);
  const inst = new THREE.InstancedMesh(box, new THREE.MeshStandardMaterial({ roughness: .55 }), CELLS);
  inst.castShadow = inst.receiveShadow = true; inst.frustumCulled = false;
  inst.instanceMatrix.setUsage(THREE.DynamicDrawUsage);
  scene.add(inst);

  const wireMat = new THREE.MeshBasicMaterial({ transparent: true, depthTest: false });
  const wires = new THREE.InstancedMesh(new THREE.BoxGeometry(1, .001, 1), wireMat, LEGS);
  wires.frustumCulled = false; wires.renderOrder = 2; scene.add(wires);

  /* links between neighbouring FPGAs, with one packet each */
  const pairs = [[0, 1], [2, 3], [4, 5], [6, 7], [0, 2], [2, 4], [4, 6], [1, 3], [3, 5], [5, 7]];
  const linkMat = new THREE.MeshBasicMaterial({ color: 0xc3c8ca, transparent: true });
  const packMat = new THREE.MeshBasicMaterial({ color: BLUE, transparent: true });
  const links = pairs.map(([a, b], i) => {
    const A = boardPos(a), B = boardPos(b), horiz = A.z === B.z, len = horiz ? GAP_X - .7 : GAP_Z - .7;
    const line = new THREE.Mesh(new THREE.BoxGeometry(horiz ? len : .9, .05, horiz ? .9 : len), linkMat);
    line.position.set((A.x + B.x) / 2, -1.05, (A.z + B.z) / 2);
    const pack = new THREE.Mesh(new THREE.BoxGeometry(.62, .3, .62), packMat);
    scene.add(line, pack);
    return { line, pack, horiz, len, dir: i % 2 ? 1 : -1 };
  });

  const inkC = new THREE.Color(INK), paper = new THREE.Color(0xffffff), mist = new THREE.Color(0xeef1f3);
  const M = new THREE.Matrix4(), col = new THREE.Color(), blue = new THREE.Color(BLUE), hot = new THREE.Color(0x4d7dff);
  let W = 1, H = 1, px = 0, py = 0, centred = false, slot = { x: 0, y: 0, w: 1, h: 1 };

  function resize() {
    const r = canvas.getBoundingClientRect();
    if (!r.width) return;
    W = r.width; H = r.height;
    renderer.setSize(W, H, false);
  }

  function view(p) {
    const i = Math.min(3, Math.floor(p)), t = smooth(p - i), a = VIEWS[i], b = VIEWS[i + 1], v = {};
    v.yaw = mix(a.yaw, b.yaw, t); v.pitch = mix(a.pitch, b.pitch, t);
    // a frame is the size of one unit in pixels and where the middle of the chip falls on the canvas
    const A = i ? slotFrame(a) : heroFrame(), B = slotFrame(b);
    v.px = Math.exp(mix(Math.log(A.px), Math.log(B.px), t)); v.x = mix(A.x, B.x, t); v.y = mix(A.y, B.y, t);
    return v;
  }
  function slotFrame(v) {
    const px = slot.w / Math.max(v.span, v.span * .92 * slot.w / slot.h);
    return { px, x: slot.x + slot.w * (.5 + (centred ? 0 : v.ox)), y: slot.y + slot.h / 2 + v.oy * v.span * px };
  }
  const heroFrame = () => ({ px: centred ? Math.max(W * .024, H * .022) : Math.max(W * .0225, H * .024), x: W / 2, y: H * .52 });

  // `built`: seconds since the build began, BUILT or more once the chip is whole
  function draw(p, time, built = BUILT) {
    const place = clamp(p - 2), run = smooth((p - 3) * 1.4);
    // the hero: pale, low and open in eight; on the way to act 1 it closes and takes its colours
    const ghost = 1 - smooth((p - .3) / .65), split = smooth((built - WHOLE - .2) / .9) * (1 - smooth(p / .8));
    // cells
    const beat = (time * .9) % 1, hop = run * Math.exp(-beat * 7) * Math.min(1, beat * 30);
    for (let i = 0; i < CELLS; i++) {
      const c = cells[i];
      const a = smooth(clamp((p - 1) * 1.5 - c.r * .5));
      const b = smooth(clamp(place * 1.7 - c.r2 * .7));
      let x = mix(c.x0, c.x2, a), z = mix(c.z0, c.z2, a), y = mix(0, c.lift + (reduce ? 0 : Math.sin(time * .9 + c.r * 6.28) * .22), a);
      let sx = mix(c.sx, .7, a), sz = mix(c.sz, .7, a), h = mix(c.h, .7, a);
      if (b > 0) {
        x = mix(x, c.x3, b); z = mix(z, c.z3, b); y = mix(y, 0, b) + Math.sin(b * Math.PI) * 2.2;
        h = mix(h, .55, b); sx = mix(sx, .74, b); sz = mix(sz, .74, b);
      }
      // activity: a wave that crosses the die while it is whole, one common beat once it runs
      let glow = 0;
      if (p < 1.6) {
        const d = Math.hypot(c.x0 + 9, c.z0 - 11), w = (time * 9) % 62 - 6;
        glow = Math.exp(-Math.pow((d - w) / 2.1, 2)) * .85 * (1 - a) * (c.r > .3 ? 1 : .35) * (1 - ghost);
        // the same sweep in all eight parts at once
        const e = c.lx + c.lz * .4, u = (time * .3) % 1 * 26 - 5;
        glow += Math.exp(-(((e - u) / 1.7) ** 2)) * .24 * ghost * split * (c.r > .3 ? 1 : .4);
      }
      if (run > 0) glow = Math.max(glow, run * Math.exp(-beat * 4.2) * (c.r > .42 ? .95 : .12));
      x += c.sx0 * split; z += c.sz0 * split; h = mix(h, .2, ghost);
      x += (c.xg - c.x0) * ghost; sx = mix(sx, c.sg, ghost);
      const f = built < WHOLE ? smooth((built - c.at) / RISE) : 1;
      if (f < 1) { h *= f; if (!f) sx = sz = h = 1e-4; }
      M.makeScale(sx, h + hop * .5 * (c.r > .42 ? 1 : .2), sz); M.setPosition(x, y, z);
      inst.setMatrixAt(i, M);
      col.copy(c.col);
      col.lerp(paper, ghost * .92);
      col.lerp(c.col.b > .98 && c.col.r < .1 ? hot : blue, glow);
      if (f < 1) col.lerp(paper, 1 - f);
      inst.setColorAt(i, col);
    }
    inst.instanceMatrix.needsUpdate = true; inst.instanceColor.needsUpdate = true;

    // the traces: they draw themselves once; those from outside stay, very light, with a slow signal running into the chip
    const v = view(p), away = 1 - smooth(p / .6);
    wires.visible = built > 0 && away > 0;
    if (wires.visible) {
      let n = 0;
      wireMat.opacity = away;
      const seams = 1 - smooth((built - 2) / .9), calm = smooth((built - 1.8) / 1.4);
      const leg = (g, t, a, b, ink) => {
        const from = Math.max(a - g.at, 0), to = Math.min(b - g.at, g.l), l = ink > .01 ? Math.max(to - from, 0) : 0, m = (from + to) / 2;
        M.makeScale(l && (g.ux ? l : 1 / v.px), 1, l && (g.uz ? l : 1.25 / v.px));
        M.setPosition(g.x + g.ux * m + (t.part ? t.part.gx * split : 0), t.part ? -.1 : .22, g.z + g.uz * m + (t.part ? t.part.gz * split : 0));
        wires.setMatrixAt(n, M); wires.setColorAt(n++, col.copy(paper).lerp(inkC, ink));
      };
      for (const t of traces) {
        const u = clamp((built - t.wait) / RUN), head = t.len * (t.part ? 1 - (1 - u) ** 2.4 : smooth(u));
        const ink = t.part ? mix(.62, .3, calm) : .34 * seams;
        const s = reduce || !t.part ? -9 : ((time * .16 + t.wait) % 1) * (t.len + 8) - 4;
        for (const g of t.legs) { leg(g, t, 0, head, ink); leg(g, t, s, s + 4, t.part ? .55 * calm : 0); }
      }
      wires.instanceMatrix.needsUpdate = true; wires.instanceColor.needsUpdate = true;
    }

    // die -> FPGAs
    const solid = built < WHOLE ? smooth((built - 2) / 1) : 1;
    const s = smooth((p - 1.25) / 1.1), thin = Math.max(1e-3, (1 - .78 * ghost) * solid);
    slabs.forEach((m, b) => {
      const B = boardPos(b);
      m.visible = solid > 0;
      m.position.set(mix(B.x0, B.x, s) + B.gx * split, -.9 * thin - Math.sin(s * Math.PI) * 1, mix(B.z0, B.z, s) + B.gz * split);
      m.scale.set(mix(BOARD_W, BOARD_W + .7, s), thin, mix(BOARD_D, BOARD_D + .7, s));
    });
    slabMat.color.copy(inkC).lerp(mist, ghost).lerp(paper, 1 - solid); floor.material.opacity = .13 - .11 * ghost; floor.position.y = -2.1 + 1.7 * ghost;
    const gone = Math.max(ghost, smooth((p - 1.1) / .5));
    carrier.visible = gone < 1; carrier.castShadow = gone < .5; carrier.material.opacity = 1 - gone; carrier.position.y = -1.4 - gone * .6;

    // links
    const la = smooth((p - 2.75) / .3);
    linkMat.opacity = la; packMat.opacity = la * run;
    links.forEach(l => {
      l.line.visible = la > 0; l.pack.visible = la * run > .02;
      const u = (smooth(clamp((beat - .25) / .6)) - .5) * l.dir * (l.len - .5);
      l.pack.position.set(l.line.position.x + (l.horiz ? u : 0), -.95, l.line.position.z + (l.horiz ? 0 : u));
    });

    // camera
    const idle = reduce ? 0 : Math.sin(time * .35) * 1.6;
    const yaw = (v.yaw + idle + px * 5) * Math.PI / 180, pitch = (v.pitch + py * 3) * Math.PI / 180;
    cam.left = -v.x / v.px; cam.right = (W - v.x) / v.px; cam.top = v.y / v.px; cam.bottom = (v.y - H) / v.px;
    cam.position.set(Math.sin(yaw) * Math.cos(pitch) * 90, Math.sin(pitch) * 90, Math.cos(yaw) * Math.cos(pitch) * 90);
    cam.lookAt(0, 0, 0); cam.updateProjectionMatrix();
    renderer.setRenderTarget(null);   // a context lost while the shadows were being drawn leaves their target set
    renderer.render(scene, cam);
  }

  resize();
  return { draw, resize, place(on, r) { centred = on; slot = r; }, pointer(x, y) { px = x; py = y; } };
}

function roundedSlab(w, d, h, r = .05) {
  const s = new THREE.Shape(), x = -w / 2, y = -d / 2;
  s.moveTo(x + r, y); s.lineTo(x + w - r, y); s.quadraticCurveTo(x + w, y, x + w, y + r); s.lineTo(x + w, y + d - r);
  s.quadraticCurveTo(x + w, y + d, x + w - r, y + d); s.lineTo(x + r, y + d); s.quadraticCurveTo(x, y + d, x, y + d - r);
  s.lineTo(x, y + r); s.quadraticCurveTo(x, y, x + r, y);
  const g = new THREE.ExtrudeGeometry(s, { depth: h, bevelEnabled: false, curveSegments: 8 });
  g.rotateX(-Math.PI / 2);
  return g;
}
