// Tiene aperto un browser vero. A ogni riga "go" su stdin apre l'anteprima e misura i ms finché l'app è disegnata
// (#root ha figli). Stampa "ms <n>". Il browser parte prima dell'attesa, quindi il suo avvio non entra nel tempo.
const { chromium } = require('playwright');
const readline = require('readline');
(async () => {
  const url = process.argv[2];
  const b = await chromium.launch();
  const p = await b.newPage();
  console.log('pronto'); 
  const rl = readline.createInterface({ input: process.stdin });
  for await (const line of rl) {
    if (line.trim() !== 'go') break;
    const t = Date.now(); let ms = -1;
    for (;;) {
      try {
        await p.goto(url, { waitUntil: 'load', timeout: 60000 });
        await p.waitForFunction(() => { const r = document.querySelector('#root'); return r && r.children.length > 0; }, null, { timeout: 60000 });
        ms = Date.now() - t; break;
      } catch (e) {
        if (Date.now() - t > 60000) break;
        await new Promise(r => setTimeout(r, 20));
      }
    }
    console.log('ms ' + ms);
  }
  await b.close();
})();
