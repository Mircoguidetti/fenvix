// Keeps a TypeScript language server alive, like an agent's editor tooling.
// Reads commands from a named pipe: "open <abs-path>" opens the file and asks for hover info.
// Answers the server's own requests so it fully loads the project.
import { spawn } from "node:child_process";
import { createReadStream, readFileSync, appendFileSync } from "node:fs";
import { createInterface } from "node:readline";

const [, , tscBin, rootDir, fifo, logFile] = process.argv;
const log = (s) => logFile && appendFileSync(logFile, `${Date.now()} ${s}\n`);
const ls = spawn(tscBin, ["--lsp", "--stdio"], { cwd: rootDir, stdio: ["pipe", "pipe", "pipe"] });
ls.stderr.on("data", (d) => log(`stderr ${String(d).slice(0, 200)}`));
ls.on("exit", (c) => { log(`server exit ${c}`); process.exit(1); });

const write = (msg) => {
  const body = JSON.stringify({ jsonrpc: "2.0", ...msg });
  ls.stdin.write(`Content-Length: ${Buffer.byteLength(body)}\r\n\r\n${body}`);
};
let id = 0;
const request = (method, params) => write({ id: ++id, method, params });
const notify = (method, params) => write({ method, params });

// Parse framed messages coming from the server.
let buf = Buffer.alloc(0);
ls.stdout.on("data", (chunk) => {
  buf = Buffer.concat([buf, chunk]);
  for (;;) {
    const sep = buf.indexOf("\r\n\r\n");
    if (sep < 0) return;
    const len = Number(/Content-Length: (\d+)/i.exec(buf.slice(0, sep).toString())?.[1]);
    if (buf.length < sep + 4 + len) return;
    const msg = JSON.parse(buf.slice(sep + 4, sep + 4 + len).toString());
    buf = buf.slice(sep + 4 + len);
    if (msg.method && msg.id !== undefined) {
      // A request from the server: answer it.
      const result = msg.method === "workspace/configuration" ? (msg.params?.items ?? []).map(() => null) : null;
      write({ id: msg.id, result });
      log(`answered ${msg.method}`);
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
setTimeout(() => notify("initialized", {}), 500);

const open = (path) => {
  const uri = `file://${path}`;
  notify("textDocument/didOpen", { textDocument: { uri, languageId: "typescript", version: 1, text: readFileSync(path, "utf8") } });
  request("textDocument/hover", { textDocument: { uri }, position: { line: 5, character: 10 } });
  log(`open ${path}`);
};

const listen = () => {
  const rl = createInterface({ input: createReadStream(fifo) });
  rl.on("line", (l) => { if (l.startsWith("open ")) open(l.slice(5).trim()); });
  rl.on("close", listen); // reopen the pipe after each writer closes
};
listen();
