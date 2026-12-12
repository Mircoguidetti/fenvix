// Simulated coding agent. Plays the rhythm of a real agent:
// run one tool, keep its output in the transcript, then wait for the "model" to answer.
// It never calls a real model: the wait is a pause of random length.
import { execSync } from "node:child_process";
import { appendFileSync, readdirSync, writeFileSync, readFileSync, existsSync } from "node:fs";

const [, , repo, fifo, phaseLog, turnsArg, waitMinArg, waitMaxArg, seedArg] = process.argv;
const turns = Number(turnsArg), waitMin = Number(waitMinArg), waitMax = Number(waitMaxArg);
const core = `${repo}/pkgs/core`;
const bin = `${repo}/node_modules/.bin`;
const fns = readdirSync(`${core}/src`).filter((d) => /^[a-z]/.test(d) && existsSync(`${core}/src/${d}/index.ts`) && existsSync(`${core}/src/${d}/test.ts`));

let seed = Number(seedArg ?? 1);
const rand = () => ((seed = (seed * 1103515245 + 12345) % 2147483648) / 2147483648);
const pick = (a) => a[Math.floor(rand() * a.length)];
const transcript = []; // the agent keeps every tool result, like a real harness

// Imitate the weight of a real agent program: load a large real library and keep
// a parsed copy of every source file it has seen (real agent programs cache file state).
const { createRequire } = await import("node:module");
const ts = createRequire(import.meta.url)("typescript");
const fileState = new Map();
for (const f of fns) {
  const p = `${core}/src/${f}/index.ts`;
  const text = readFileSync(p, "utf8");
  fileState.set(p, { text, ast: ts.createSourceFile(p, text, ts.ScriptTarget.Latest, true) });
}
appendFileSync(phaseLog, `${Date.now()} ready files=${fileState.size} rss_mb=${Math.round(process.memoryUsage().rss / 1048576)}\n`);

const run = (cmd) => {
  try { return execSync(cmd, { cwd: core, encoding: "utf8", stdio: ["ignore", "pipe", "pipe"], maxBuffer: 64e6, timeout: 300000 }); }
  catch (e) { return String(e.stdout ?? "") + String(e.stderr ?? ""); }
};

const tools = [
  () => { const f = pick(fns); return ["read", readFileSync(`${core}/src/${f}/index.ts`, "utf8")]; },
  () => ["grep", run(`grep -rn "${pick(["toDate", "constructFrom", "options", "Interval"])}" src | head -200`)],
  () => { const f = pick(fns); writeFileSync(fifo, `open ${core}/src/${f}/index.ts\n`); return ["lsp", f]; },
  () => ["test", run(`${bin}/vitest run src/${pick(fns)} 2>&1 | tail -40`)],
  () => ["typecheck", run(`${bin}/tsc --build --pretty false 2>&1 | tail -40`)],
  () => {
    const f = `${core}/src/${pick(fns)}/index.ts`; const orig = readFileSync(f, "utf8");
    writeFileSync(f, orig + "\n// agent edit\n");
    const out = run(`${bin}/vitest run ${f.replace(/index\.ts$/, "")} 2>&1 | tail -20`);
    writeFileSync(f, orig);
    return ["edit+test", out];
  },
];

const phase = (p, info = "") => appendFileSync(phaseLog, `${Date.now()} ${p} ${info}\n`);
const sleep = (ms) => new Promise((r) => setTimeout(r, ms));

for (let t = 1; t <= turns; t++) {
  phase("work", `turn=${t}`);
  const [name, out] = pick(tools)();
  transcript.push({ t, name, out });
  const wait = Math.round((waitMin + rand() * (waitMax - waitMin)) * 1000);
  phase("wait", `turn=${t} tool=${name} wait_ms=${wait}`);
  await sleep(wait);
}
phase("done", `transcript_items=${transcript.length}`);
