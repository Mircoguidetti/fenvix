import java.util.*;
import java.util.concurrent.*;

// Simulated in-memory cache service: many records, Zipf-skewed access (few hot, many cold),
// hot keys scattered across the heap. Open-loop load at fixed rate; latency measured from the
// scheduled time (no coordinated omission). Some requests update records -> old-gen garbage -> GC marking.
public class CacheService {
    static final class Rec { final long id; byte[] payload; long version; Rec(long id, byte[] p){this.id=id;this.payload=p;} }
    static Map<String,String> A = new HashMap<>();
    static String arg(String k, String d){ return A.getOrDefault(k, d); }

    public static void main(String[] args) throws Exception {
        for (String s : args) { String[] kv = s.split("=",2); A.put(kv[0], kv[1]); }
        final int n = Integer.parseInt(arg("n","12000000"));
        final double rate = Double.parseDouble(arg("rate","20000"));
        final int seconds = Integer.parseInt(arg("seconds","120"));
        final int warm = Integer.parseInt(arg("warm","20"));
        final double writeFrac = Double.parseDouble(arg("write","0.10"));
        final int threads = Integer.parseInt(arg("threads","4"));
        final String tag = arg("tag","run");

        long t0 = System.nanoTime();
        final Rec[] table = new Rec[n];
        SplittableRandom r0 = new SplittableRandom(42);
        for (int i = 0; i < n; i++) { byte[] p = new byte[100 + r0.nextInt(200)]; p[0]=(byte)i; table[i] = new Rec(i, p); }
        final int[] perm = new int[n];               // popularity rank -> key (hot keys scattered)
        for (int i = 0; i < n; i++) perm[i] = i;
        // sorted=1: popularity rank == key index, so hot records sit together in the heap
        // (G1 copies objects in table-index order, so the layout follows key order)
        if (!"1".equals(arg("sorted","0")))
            for (int i = n - 1; i > 0; i--) { int j = r0.nextInt(i + 1); int t = perm[i]; perm[i] = perm[j]; perm[j] = t; }
        System.out.printf("LOADED n=%d in %.1fs%n", n, (System.nanoTime()-t0)/1e9);
        System.out.flush();

        final double logN = Math.log(n + 1.0);
        final long interval = (long)(1e9 * threads / rate);   // per-thread schedule
        final int total = (int)((seconds + warm) * rate / threads);
        final long start = System.nanoTime() + 200_000_000L;
        final long warmEnd = start + warm * 1_000_000_000L;
        final long[][] lat = new long[threads][];
        final long[][] when = new long[threads][];
        ExecutorService ex = Executors.newFixedThreadPool(threads);
        List<Future<?>> fs = new ArrayList<>();
        for (int t = 0; t < threads; t++) {
            final int tid = t;
            fs.add(ex.submit(() -> {
                SplittableRandom rnd = new SplittableRandom(1000 + tid);
                long[] L = new long[total]; long[] W = new long[total]; int c = 0;
                long sink = 0;
                for (int j = 0; j < total; j++) {
                    long sched = start + j * interval + tid * (interval / threads);
                    long now;
                    while ((now = System.nanoTime()) < sched) { if (sched - now > 200_000) LockSupport_park(sched - now - 100_000); }
                    int rank = (int)(Math.exp(rnd.nextDouble() * logN)) - 1;
                    if (rank < 0) rank = 0; if (rank >= n) rank = n - 1;
                    Rec rec = table[perm[rank]];
                    byte[] tmp = new byte[256];               // per-request garbage (young gen)
                    if (rnd.nextDouble() < writeFrac) {
                        byte[] p = new byte[100 + rnd.nextInt(200)];
                        p[0] = (byte)j; rec.payload = p; rec.version++;
                    } else {
                        byte[] p = rec.payload; long s = 0;
                        for (int k = 0; k < p.length; k += 8) s += p[k];
                        tmp[0] = (byte)s; sink += s;
                    }
                    sink += tmp[0];
                    long end = System.nanoTime();
                    if (sched >= warmEnd) { L[c] = end - sched; W[c] = (sched - warmEnd) / 1_000_000_000L; c++; }
                }
                lat[tid] = Arrays.copyOf(L, c); when[tid] = Arrays.copyOf(W, c);
                if (sink == 42) System.out.print("");
                return null;
            }));
        }
        for (Future<?> f : fs) f.get();
        ex.shutdown();

        // overall percentiles + per-10s p99 timeline
        int tot = 0; for (long[] l : lat) tot += l.length;
        long[] all = new long[tot]; int k = 0;
        TreeMap<Long, List<Long>> buckets = new TreeMap<>();
        for (int t = 0; t < threads; t++) for (int i = 0; i < lat[t].length; i++) {
            all[k++] = lat[t][i];
            buckets.computeIfAbsent(when[t][i] / 10, x -> new ArrayList<>()).add(lat[t][i]);
        }
        Arrays.sort(all);
        System.out.printf("RESULT tag=%s requests=%d p50_us=%.0f p90_us=%.0f p99_us=%.0f p999_us=%.0f max_ms=%.1f%n", tag, tot,
            pct(all,0.50)/1e3, pct(all,0.90)/1e3, pct(all,0.99)/1e3, pct(all,0.999)/1e3, all[tot-1]/1e6);
        for (Map.Entry<Long, List<Long>> e : buckets.entrySet()) {
            long[] b = e.getValue().stream().mapToLong(Long::longValue).sorted().toArray();
            System.out.printf("WINDOW t=%ds p50_us=%.0f p99_us=%.0f max_ms=%.1f%n", e.getKey()*10, pct(b,0.5)/1e3, pct(b,0.99)/1e3, b[b.length-1]/1e6);
        }
    }
    static void LockSupport_park(long ns) { java.util.concurrent.locks.LockSupport.parkNanos(ns); }
    static double pct(long[] s, double p) { return s[Math.min(s.length-1, (int)(p * s.length))]; }
}
