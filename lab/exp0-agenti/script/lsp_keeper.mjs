// Keeps a TypeScript language server for the agent, like an agent's editor tooling.
// Commands from a named pipe:
//   "open <abs-path>"  open the file and ask for hover info (starts the server first if it is stopped)
//   "stop"             stop the server and free its memory (used by the "ricalcolo" mode)
//   "start"            start the server again and let it load the project
// Log lines: "open", "response id=N ok", "started", "ready <ms>", "stopped".
import { spawn } from "node:child_process";
import { createReadStream, readFileSync, appendFileSync } from "node:fs";
import { createInterface } from "node:readline";

const [, , tscBin, rootDir, fifo, logFile] = process.argv;
const log = (s) => logFile && appendFileSync(logFile, `${Date.now()} ${s}\n`);

let ls = null, id = 0, ready = false, startedAt = 0, queue = [];
const firstStart = Date.now() + 1000;   // the first start at launch is not warmed (same as before)

const write = (msg) => {
  const body = JSON.stringify({ jsonrpc: "2.0", ...msg });
  ls.stdin.write(`Content-Length: ${Buffer.byteLength(body)}\r\n\r\n${body}`);
};
const request = (method, params) => write({ id: ++id, method, params });
const notify = (method, params) => write({ method, params });

function start() {
  if (ls) return;
  startedAt = Date.now(); ready = false;
  const proc = spawn(tscBin, ["--lsp", "--stdio"], { cwd: rootDir, stdio: ["pipe", "pipe", "pipe"] });
  ls = proc;
  log("started");
  proc.stderr.on("data", (d) => log(`stderr ${String(d).slice(0, 200)}`));
  proc.on("exit", (c) => { log(`server exit ${c}`); if (ls === proc) { ls = null; ready = false; } });
  let buf = Buffer.alloc(0);
  proc.stdout.on("data", (chunk) => {
    buf = Buffer.concat([buf, chunk]);
    for (;;) {
      const sep = buf.indexOf("\r\n\r\n");
      if (sep < 0) return;
      const len = Number(/Content-Length: (\d+)/i.exec(buf.slice(0, sep).toString())?.[1]);
      if (buf.length < sep + 4 + len) return;
      const msg = JSON.parse(buf.slice(sep + 4, sep + 4 + len).toString());
      buf = buf.slice(sep + 4 + len);
      if (proc !== ls) return;
      if (msg.method && msg.id !== undefined) {
        const result = msg.method === "workspace/configuration" ? (msg.params?.items ?? []).map(() => null) : null;
        write({ id: msg.id, result });
      } else if (msg.id !== undefined) {
        log(`response id=${msg.id} ${msg.error ? "error " + msg.error.message : "ok"}`);
      }
    }
  });
  request("initialize", {
    processId: process.pid,
    rootUri: `file://${rootDir}`,
    workspaceFolders: [{ uri: `file://${rootDir}`, name: "core" }],
    capabilities: { workspace: { configuration: true, didChangeConfiguration: { dynamicRegistration: true } }, textDocument: { hover: {} } },
  });
  setTimeout(() => {
    if (proc !== ls) return;
    notify("initialized", {});
    ready = true; log(`ready ${Date.now() - startedAt}`);
    // Warm-up: open one file right away so the server loads the project before the agent asks.
    const warm = process.env.LSP_WARM_FILE;
    if (warm && startedAt > firstStart) {
      const uri = `file://${warm}`;
      notify("textDocument/didOpen", { textDocument: { uri, languageId: "typescript", version: 1, text: readFileSync(warm, "utf8") } });
      request("textDocument/hover", { textDocument: { uri }, position: { line: 5, character: 10 } });
      log("warm");
    }
    const q = queue; queue = []; q.forEach(open);
  }, 500);
}

function stop() {
  if (!ls) return;
  const proc = ls; ls = null; ready = false;
  proc.kill("SIGKILL");
  log("stopped");
}

function open(path) {
  if (!ls) start();
  if (!ready) { queue.push(path); return; }
  const uri = `file://${path}`;
  notify("textDocument/didOpen", { textDocument: { uri, languageId: "typescript", version: 1, text: readFileSync(path, "utf8") } });
  request("textDocument/hover", { textDocument: { uri }, position: { line: 5, character: 10 } });
  log(`open ${path}`);
}

start();
const listen = () => {
  const rl = createInterface({ input: createReadStream(fifo) });
  rl.on("line", (l) => {
    if (l.startsWith("open ")) { log(`want ${l.slice(5).trim()}`); open(l.slice(5).trim()); }
    else if (l === "stop") stop();
    else if (l === "start") start();
  });
  rl.on("close", listen); // reopen the pipe after each writer closes
};
listen();
