// Esperimento 1: spegnere il dev server (Vite, come in Open Lovable) rompe l'anteprima?
// Uso: node prova_anteprima.cjs <cartella_app> <file_risultato.json>
const { spawn, execSync } = require('child_process');
const fs = require('fs');
const http = require('http');
const { chromium } = require('playwright');

const APP = process.argv[2];
const OUT = process.argv[3];
const URL = 'http://127.0.0.1:5173/';
const sleep = (ms) => new Promise((r) => setTimeout(r, ms));
const now = () => Number(process.hrtime.bigint() / 1000000n);

function get(url) {
  return new Promise((res) => {
    const req = http.get(url, { headers: { Accept: 'text/html' } }, (r) => { r.resume(); r.on('end', () => res(r.statusCode)); });
    req.on('error', () => res(0));
    req.setTimeout(2000, () => { req.destroy(); res(0); });
  });
}
async function waitUp(t0) {
  while (now() - t0 < 60000) { if ((await get(URL)) === 200) return now() - t0; await sleep(20); }
  throw new Error('dev server non risponde dopo 60 s');
}
async function waitDown() {
  for (let i = 0; i < 200; i++) { if ((await get(URL)) === 0) return true; await sleep(50); }
  return false;
}
function treeRssKiB(rootPid) {
  // somma VmRSS (tot_kib) e Pss (pss_kib) del processo e di tutti i discendenti
  const kids = {};
  for (const d of fs.readdirSync('/proc')) {
    if (!/^\d+$/.test(d)) continue;
    try {
      const st = fs.readFileSync(`/proc/${d}/stat`, 'utf8');
      const ppid = Number(st.slice(st.lastIndexOf(')') + 2).split(' ')[1]);
      (kids[ppid] = kids[ppid] || []).push(Number(d));
    } catch {}
  }
  const procs = [];
  const walk = (p) => { procs.push(p); (kids[p] || []).forEach(walk); };
  walk(rootPid);
  let tot = 0; let totPss = 0; const per = [];
  for (const p of procs) {
    try {
      const s = fs.readFileSync(`/proc/${p}/status`, 'utf8');
      const rss = Number((s.match(/VmRSS:\s+(\d+)/) || [0, 0])[1]);
      const name = (s.match(/Name:\s+(\S+)/) || [0, '?'])[1];
      let pss = 0;
      try { pss = Number((fs.readFileSync(`/proc/${p}/smaps_rollup`, 'utf8').match(/^Pss:\s+(\d+)/m) || [0, 0])[1]); } catch {}
      tot += rss; totPss += pss; per.push({ pid: p, name, rss_kib: rss, pss_kib: pss });
    } catch {}
  }
  return { tot_kib: tot, pss_kib: totPss, per };
}
function start() {
  return spawn('npm', ['run', 'dev'], { cwd: APP, env: { ...process.env, FORCE_COLOR: '0' }, stdio: 'ignore', detached: true });
}
function stop(child) {
  // come Open Lovable: termina tutti i processi vite (pkill -f vite) e il gruppo npm
  try { process.kill(-child.pid, 'SIGTERM'); } catch {}
  try { execSync('pkill -f "node_modules/.bin/vite"'); } catch {}
}


const log = (...a) => console.error(new Date().toISOString(), ...a);
(async () => {
  const r = { app: APP, data: new Date().toISOString(), freddo: process.env.FREDDO === '1' };
  let dev = null;
  const fine = async (code) => { if (dev) stop(dev); process.exit(code); };
  process.removeAllListeners('unhandledRejection');
  process.on('unhandledRejection', (e) => { console.error('ERR', e); fine(2); });
  const libera = async () => { if ((await get(URL)) !== 0) throw new Error('porta 5173 gia occupata'); };

  // avvio (a freddo solo se FREDDO=1: cache .vite cancellata prima dal chiamante)
  await libera();
  let t0 = now();
  dev = start();
  r.avvio_ms = await waitUp(t0); log('su', r.avvio_ms);

  const browser = await chromium.launch();
  const page = await browser.newPage();
  const pageErrors = [];
  page.on('pageerror', (e) => pageErrors.push(String(e).slice(0, 200)));
  t0 = now();
  await page.goto(URL);
  await page.waitForSelector('#title');
  r.prima_pagina_ms = now() - t0;
  await sleep(3000);
  r.ram_dev_server = treeRssKiB(dev.pid);
  await page.click('#inc'); // contatore = 1 prima dello spegnimento
  const origine1 = await page.evaluate(() => performance.timeOrigin);

  // --- A: dev server spento mentre l'utente guarda, senza ricaricare ---
  stop(dev); dev = null;
  r.spento = await waitDown(); log('spento', r.spento);
  if (!r.spento) throw new Error('il dev server non si e spento');
  await sleep(5000);
  r.A_titolo_visibile = await page.isVisible('#title');
  await page.click('#inc');
  r.A_click_funziona = (await page.textContent('#inc')).trim() === 'Cliccato 2';

  // riaccensione senza toccare la pagina: si ricarica da sola? (client Vite: polling + location.reload)
  t0 = now();
  dev = start();
  r.riavvio_ms = await waitUp(t0); log('riavviato', r.riavvio_ms);
  await sleep(5000);
  const origine2 = await page.evaluate(() => performance.timeOrigin).catch(() => null);
  r.A_pagina_ricaricata_da_sola = origine2 !== null && origine2 !== origine1;
  r.A_contatore_dopo_riavvio = (await page.textContent('#inc').catch(() => '')).trim();
  await page.click('#lazy');
  r.A_pagina_extra_dopo_riavvio = await page.waitForSelector('#extra', { timeout: 10000 }).then(() => true).catch(() => false);

  // --- B: pezzo caricato al volo mentre il dev server e spento ---
  await page.goto(URL); await page.waitForSelector('#title');
  stop(dev); dev = null;
  if (!(await waitDown())) throw new Error('il dev server non si e spento (B)');
  await page.click('#lazy');
  await sleep(3000);
  r.B_pagina_extra_da_spento = await page.isVisible('#extra');
  r.B_app_in_piedi_dopo_fallimento = await page.isVisible('#title');

  // --- C: ricarica della pagina mentre il dev server e spento ---
  let reloadOk = true;
  try { await page.reload({ timeout: 3000 }); } catch (e) { reloadOk = false; }
  r.C_ricarica_da_spento_ok = reloadOk && (await page.isVisible('#title').catch(() => false));

  t0 = now();
  dev = start();
  await waitUp(t0);
  t0 = now();
  await page.goto(URL);
  await page.waitForSelector('#title');
  r.prima_pagina_dopo_riavvio_ms = now() - t0;
  r.errori_pagina = pageErrors;
  await browser.close();
  stop(dev); dev = null;
  fs.writeFileSync(OUT, JSON.stringify(r, null, 2));
  console.log(JSON.stringify({ ...r, ram_dev_server: { rss_kib: r.ram_dev_server.tot_kib, pss_kib: r.ram_dev_server.pss_kib } }));
})();
