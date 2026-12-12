// "Pulizia": loaded into every Node program of the sandbox through NODE_OPTIONS.
// On SIGUSR2 it runs a full garbage collection, so dead objects are dropped
// before the memory is compressed. If GC_HOOK_LOG is set, it logs one line per cleaning:
// pid ms rss_before_mb rss_after_mb rss_after_1s_mb heap_used_before_mb heap_used_after_mb heap_total_before_mb heap_total_after_mb
if (typeof globalThis.gc === "function") {
  const fs = require("node:fs");
  const logf = process.env.GC_HOOK_LOG;
  const MB = 1048576;
  process.on("SIGUSR2", () => {
    const a = process.memoryUsage(), t = Date.now();
    if (process.env.GC_HOOK_TYPE === "minor") globalThis.gc({ type: "minor" });   // young objects only
    else { globalThis.gc(); globalThis.gc(); }                                      // full collection
    if (logf) {
      const b = process.memoryUsage();
      setTimeout(() => {
        const c = process.memoryUsage().rss;
        fs.appendFileSync(logf, [Date.now(), process.pid, Date.now() - t, a.rss / MB, b.rss / MB, c / MB, a.heapUsed / MB, b.heapUsed / MB, a.heapTotal / MB, b.heapTotal / MB].map((x) => Math.round(x)).join(" ") + "\n");
      }, 1000).unref();
    }
  });
}
