// Agente finto dentro la sandbox: tiene ~150 MiB di heap vivo, apre tsserver sul progetto, e su comando
// (HTTP 127.0.0.1:8099) legge lo stream del "modello" finto o chiede un completamento a tsserver.
const http = require('http'), { spawn } = require('child_process'), path = require('path');
const MB = parseInt(process.env.AGENTE_MB || '150');
const heap = []; for (let i = 0; i < MB * 16; i++) { const a = new Array(8192); for (let j = 0; j < 8192; j++) a[j] = i * 8192 + j + 0.5; heap.push(a); } // ~MB MiB di numeri (revisione: le stringhe con repeat non occupavano RAM)
globalThis.heap = heap; // tenuto vivo: senza questo, finito il modulo, V8 lo raccoglieva dopo ~6 s (prima tornata della prova 4 scartata)
// parte dopo 2 s di sonno: in quel tempo il banco lo mette nel suo cgroup di memoria (vedi prova.py)
const ts = spawn('sh', ['-c', 'sleep 2; exec node /app/node_modules/typescript/lib/tsserver.js --disableAutomaticTypingAcquisition'],
                 { cwd: '/app', stdio: ['pipe', 'pipe', 'ignore'] });
let seq = 0, buf = '', attese = {};
ts.stdout.setEncoding('utf8');
ts.stdout.on('data', d => {
  buf += d.toString();
  for (;;) {
    const m = buf.match(/Content-Length: (\d+)\r\n\r\n/); if (!m) break;
    const start = m.index + m[0].length, len = parseInt(m[1]);
    if (Buffer.byteLength(buf.slice(start)) < len) break;
    const body = Buffer.from(buf.slice(start)).subarray(0, len).toString(); buf = Buffer.from(buf.slice(start)).subarray(len).toString();
    try { const j = JSON.parse(body); if (j.type === 'response' && attese[j.request_seq]) { attese[j.request_seq](j); delete attese[j.request_seq]; } } catch (e) {}
  }
});
function req(command, args) {
  return new Promise(r => { const s = ++seq; attese[s] = r; ts.stdin.write(JSON.stringify({ seq: s, type: 'request', command, arguments: args }) + '\n'); });
}
const FILE = '/app/src/App.tsx';
async function completamento() {
  const t = Date.now();
  const r = await req('completionInfo', { file: FILE, line: 1, offset: 1 });
  return { ms: Date.now() - t, ok: !!(r && r.success) };
}
http.createServer(async (q, s) => {
  const u = new URL(q.url, 'http://x');
  if (u.pathname === '/lavoro') { const t = Date.now(); let x = 0; for (const b of heap) for (let j = 0; j < b.length; j += 512) x += b[j]; s.end(JSON.stringify({ ms: Date.now() - t, x })); return; }
  if (u.pathname === '/heap') { let x = 0; for (let i = 0; i < heap.length; i += 64) x += heap[i][4096]; s.end(JSON.stringify({ n: heap.length, somma: x })); return; }
  if (u.pathname === '/ts') { s.end(JSON.stringify(await completamento())); return; }
  if (u.pathname === '/attesa') {
    const w = u.searchParams.get('w'); const t0 = Date.now(); let n = 0, last = t0, maxgap = 0;
    http.get(`http://127.0.0.1:8098/stream?w=${w}`, r => {
      r.on('data', d => { const now = Date.now(); maxgap = Math.max(maxgap, now - last); last = now; n += d.toString().split('\n').length - 1; });
      r.on('end', () => { maxgap = Math.max(maxgap, Date.now() - last); s.end(JSON.stringify({ pezzi: n, maxgap_ms: maxgap, durata_ms: Date.now() - t0 })); });
    }).on('error', e => s.end(JSON.stringify({ errore: String(e) })));
    return;
  }
  s.end('{}');
}).listen(8099, '127.0.0.1', async () => {
  await req('open', { file: FILE }); await completamento(); await completamento();
  console.log('pronto');
});
