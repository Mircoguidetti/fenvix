// node tests/check.js  (needs Playwright and Chromium; serves this folder by itself)
const { chromium } = require('playwright'), http = require('http'), fs = require('fs'), path = require('path');
const root = path.join(__dirname, '..'), types = { html: 'text/html', css: 'text/css', js: 'text/javascript' };
const server = http.createServer((q, r) => { const f = path.join(root, q.url === '/' ? 'index.html' : decodeURI(q.url.split('?')[0])); fs.readFile(f, (e, d) => { r.writeHead(e ? 404 : 200, { 'content-type': types[f.split('.').pop()] || 'text/plain' }); r.end(d); }); });
let failed = 0;
const ok = (name, pass, info = '') => { if (!pass) failed++; console.log(pass ? 'ok  ' : 'FAIL', name, info); };
(async () => {
  await new Promise(r => server.listen(0, r));
  const url = `http://localhost:${server.address().port}/`, b = await chromium.launch(), shots = process.argv[2];
  const html = fs.readFileSync(path.join(root, 'index.html'), 'utf8');
  const mult = [...html.matchAll(/\d+(?:\.\d+)?[x×](?![\w])/g)].map(m => m[0]);
  ok('only 5.5x', mult.length > 0 && mult.every(m => m === '5.5x'), mult.join(' '));
  const home = fs.readFileSync(path.join(root, '../home-v3-opus/index.html'), 'utf8');
  const targets = [...html.matchAll(/href="https:\/\/claude\.ai[^"#]*#([\w-]+)"/g)].map(m => m[1]);
  ok('home sections exist', targets.length > 0 && targets.every(t => home.includes(`id="${t}"`)), [...new Set(targets)].join(' '));
  await Promise.all([[1440, 900], [1024, 768], [768, 1024], [390, 844], [360, 740]].map(async ([w, h]) => {
    const p = await b.newPage({ viewport: { width: w, height: h }, reducedMotion: 'reduce' }), errors = [];
    p.on('pageerror', e => errors.push(e.message)); p.on('console', m => m.type() === 'error' && errors.push(m.text()));
    await p.goto(url); await p.evaluate(() => document.fonts.ready); await p.waitForTimeout(300);
    const r = await p.evaluate(() => {
      const sp = [...document.querySelectorAll('#fig span')].map(e => [e.textContent, e.getBoundingClientRect()]), hit = [];
      sp.forEach(([a, x], i) => { if (x.left < 0 || x.right > innerWidth) hit.push(a + ' out'); sp.slice(i + 1).forEach(([c, y]) => { if (x.left < y.right - 1 && y.left < x.right - 1 && x.top < y.bottom - 1 && y.top < x.bottom - 1) hit.push(a + '/' + c); }); });
      const wide = [...document.querySelectorAll('main *')].filter(e => e.getBoundingClientRect().right > innerWidth + 1 && !e.closest('.skip')).map(e => e.tagName + '.' + e.className);
      const cv = document.getElementById('cycles'), d = cv.getContext('2d').getImageData(0, 0, cv.width, cv.height).data; let lit = 0; for (let i = 3; i < d.length; i += 4) if (d[i] > 200) lit++;
      return { over: document.documentElement.scrollWidth - innerWidth, hit, wide, n: sp.length, lit: lit / (d.length / 4), fig: document.getElementById('fig').getBoundingClientRect().bottom, btn: document.querySelectorAll('main .btn').length };
    });
    ok(`${w}: no sideways scroll`, r.over <= 0 && !r.wide.length, r.wide.join(' '));
    ok(`${w}: labels clear of each other`, r.n >= 14 && !r.hit.length, r.hit.join(' '));
    ok(`${w}: still figure fully drawn`, r.lit > .08, r.lit.toFixed(3));
    ok(`${w}: no buttons in the page`, r.btn === 0);
    if (w === 1440) ok('1440: figure inside the first screen', r.fig <= 900, r.fig);
    ok(`${w}: no console errors`, !errors.length, errors.join(' | '));
    if (w < 900) { await p.click('#menu'); ok(`${w}: menu opens`, await p.isVisible('#ddp a')); } else { await p.focus('#ddb'); await p.keyboard.press('Enter'); await p.waitForTimeout(250); ok(`${w}: menu opens with the keyboard`, await p.isVisible('#ddp a')); }
    await p.keyboard.press('Escape');
    if (shots) await p.screenshot({ path: `${shots}-${w}.jpg`, type: 'jpeg', quality: 80, fullPage: true });
    await p.close();
  }));
  const c = await b.newContext({ javaScriptEnabled: false, viewport: { width: 1440, height: 900 } }), q = await c.newPage(); await q.goto(url);
  ok('no JavaScript: text and table', await q.isVisible('table') && await q.isVisible('.keys') && !await q.isVisible('.count'));
  const p = await b.newPage({ viewport: { width: 390, height: 844 } }), cdp = await p.context().newCDPSession(p);
  await p.goto(url); await cdp.send('Emulation.setCPUThrottlingRate', { rate: 4 }); await p.waitForTimeout(3500);
  const med = await p.evaluate(() => new Promise(r => { const t = []; let a = performance.now(); const f = n => { t.push(n - a); a = n; t.length < 90 ? requestAnimationFrame(f) : r(t.sort((x, y) => x - y)[45]); }; requestAnimationFrame(f); }));
  ok('390, CPU 4x slower: median frame under 20 ms', med < 20, med.toFixed(1));
  await cdp.send('Emulation.setCPUThrottlingRate', { rate: 1 });
  const snap = () => p.evaluate(() => document.getElementById('cycles').toDataURL());
  const a1 = await snap(); await p.waitForTimeout(300); const a2 = await snap(); ok('moves while visible', a1 !== a2);
  await p.evaluate(() => scrollTo(0, 3000)); await p.waitForTimeout(400); const b1 = await snap(); await p.waitForTimeout(400); ok('stops out of view', b1 === await snap());
  await b.close(); server.close(); console.log(failed ? `${failed} FAILED` : 'ALL PASS'); process.exit(failed ? 1 : 0);
})();
