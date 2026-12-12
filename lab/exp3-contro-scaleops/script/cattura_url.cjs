// Apre l'anteprima con Chromium e salva la lista dei file chiesti al dev server (stesso host:porta).
// Uso: node cattura_url.cjs http://127.0.0.1:8080/ uscita.txt
const { chromium } = require('playwright');
(async () => {
  const [url, out] = process.argv.slice(2);
  const b = await chromium.launch(); const p = await b.newPage();
  const base = new URL(url).origin; const seen = new Set();
  p.on('request', r => { if (r.url().startsWith(base)) seen.add(r.url()); });
  await p.goto(url, { waitUntil: 'networkidle', timeout: 120000 });
  await p.waitForTimeout(2000);
  require('fs').writeFileSync(out, [...seen].join('\n') + '\n');
  console.log('url', seen.size); await b.close();
})();
