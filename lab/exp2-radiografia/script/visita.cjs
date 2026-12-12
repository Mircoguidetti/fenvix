// Apre l'anteprima e visita fino a 8 link interni, come un utente che guarda l'app.
// Uso: node visita.cjs <url>
const { chromium } = require('playwright');
(async () => {
  const base = process.argv[2];
  const b = await chromium.launch();
  const p = await b.newPage();
  await p.goto(base, { waitUntil: 'networkidle', timeout: 120000 });
  const links = [...new Set(await p.$$eval('a[href^="/"]', (as) => as.map((a) => a.getAttribute('href'))))].slice(0, 8);
  for (const l of links) {
    try { await p.goto(new URL(l, base).href, { waitUntil: 'networkidle', timeout: 60000 }); } catch (e) {}
  }
  console.log('pagine visitate', 1 + links.length, links.join(' '));
  await b.close();
})();
