import java.nio.ByteBuffer;
import java.util.*;
import java.util.concurrent.*;

// Step C: hot records (top hotFrac by popularity) stay on the Java heap as objects;
// cold records live OFF-heap in direct buffers (an append-only log + offset index),
// so the GC never traces them and the kernel can compress those pages freely.
// Emulates a JVM that separates hot/cold AND skips cold regions during GC.
// Hot/cold split uses the known popularity rank (oracle classification).
public class CacheServiceD {
    static final class Rec { final long id; byte[] payload; long version; Rec(long id, byte[] p){this.id=id;this.payload=p;} }
    static Map<String,String> A = new HashMap<>();
    static String arg(String k, String d){ return A.getOrDefault(k, d); }
    static final int CHUNK = 1 << 30;
    static ByteBuffer[] chunks; static long logEnd;

    static synchronized long append(byte[] p) {
        int need = 2 + p.length;
        long off = logEnd;
        int ci = (int)(off / CHUNK), co = (int)(off % CHUNK);
        if (co + need > CHUNK) { ci++; co = 0; off = (long)ci * CHUNK; }
        ByteBuffer b = chunks[ci];
        b.putShort(co, (short)p.length);
        b.put(co + 2, p);
        logEnd = off + need;
        return off;
    }

    public static void main(String[] args) throws Exception {
        for (String s : args) { String[] kv = s.split("=",2); A.put(kv[0], kv[1]); }
        final int n = Integer.parseInt(arg("n","12000000"));
        final double rate = Double.parseDouble(arg("rate","20000"));
        final int seconds = Integer.parseInt(arg("seconds","120"));
        final int warm = Integer.parseInt(arg("warm","20"));
        final double writeFrac = Double.parseDouble(arg("write","0.10"));
        final int threads = Integer.parseInt(arg("threads","4"));
        final double hotFrac = Double.parseDouble(arg("hot","0.10"));
        final String tag = arg("tag","run");
        final int H = (int)(n * hotFrac);        // keys [0,H) hot on-heap; [H,n) cold off-heap (key == popularity rank)

        long t0 = System.nanoTime();
        SplittableRandom r0 = new SplittableRandom(42);
        int[] len = new int[n]; long coldBytes = 0;
        for (int i = 0; i < n; i++) { len[i] = 100 + r0.nextInt(200); if (i >= H) coldBytes += 2 + len[i]; }
        long cap = coldBytes + (256L << 20);
        int nch = (int)((cap + CHUNK - 1) / CHUNK);
        chunks = new ByteBuffer[nch];
        for (int i = 0; i < nch; i++) chunks[i] = ByteBuffer.allocateDirect((int)Math.min(CHUNK, cap - (long)i * CHUNK + 4096));
        final Rec[] hot = new Rec[H];
        final long[] coldOff = new long[n - H];
        for (int i = 0; i < n; i++) {
            byte[] p = new byte[len[i]]; p[0] = (byte)i;
            if (i < H) hot[i] = new Rec(i, p); else coldOff[i - H] = append(p);
        }
        len = null;
        System.out.printf("LOADED n=%d hot=%d coldMB=%d in %.1fs%n", n, H, coldBytes >> 20, (System.nanoTime()-t0)/1e9);
        System.out.flush();

        final double logN = Math.log(n + 1.0);
        final long interval = (long)(1e9 * threads / rate);
        final int total = (int)((seconds + warm) * rate / threads);
        final long start = System.nanoTime() + 200_000_000L;
        final long warmEnd = start + warm * 1_000_000_000L;
        final long[][] lat = new long[threads][]; final long[][] when = new long[threads][]; final long[][] svc = new long[threads][]; final long[][] que = new long[threads][]; final byte[][] kind = new byte[threads][];
        ExecutorService ex = Executors.newFixedThreadPool(threads);
        List<Future<?>> fs = new ArrayList<>();
        for (int t = 0; t < threads; t++) {
            final int tid = t;
            fs.add(ex.submit(() -> {
                SplittableRandom rnd = new SplittableRandom(1000 + tid);
                long[] L = new long[total]; long[] W = new long[total]; long[] S = new long[total]; long[] Q = new long[total]; byte[] K = new byte[total]; int c = 0; long sink = 0;
                for (int j = 0; j < total; j++) {
                    long sched = start + j * interval + tid * (interval / threads);
                    long now;
                    while ((now = System.nanoTime()) < sched) { if (sched - now > 200_000) java.util.concurrent.locks.LockSupport.parkNanos(sched - now - 100_000); }
                    long t1 = System.nanoTime(); int key = (int)(Math.exp(rnd.nextDouble() * logN)) - 1;
                    if (key < 0) key = 0; if (key >= n) key = n - 1;
                    byte[] tmp = new byte[256];
                    boolean write = rnd.nextDouble() < writeFrac;
                    if (key < H) {
                        Rec rec = hot[key];
                        if (write) { byte[] p = new byte[100 + rnd.nextInt(200)]; p[0] = (byte)j; rec.payload = p; rec.version++; }
                        else { byte[] p = rec.payload; long s = 0; for (int k = 0; k < p.length; k += 8) s += p[k]; tmp[0] = (byte)s; sink += s; }
                    } else {
                        int ci = key - H;
                        if (write) { byte[] p = new byte[100 + rnd.nextInt(200)]; p[0] = (byte)j; coldOff[ci] = append(p); }
                        else {
                            long off = coldOff[ci]; ByteBuffer b = chunks[(int)(off / CHUNK)]; int co = (int)(off % CHUNK);
                            int l = b.getShort(co); long s = 0; for (int k = 0; k < l; k += 8) s += b.get(co + 2 + k);
                            tmp[0] = (byte)s; sink += s;
                        }
                    }
                    sink += tmp[0];
                    long end = System.nanoTime();
                    if (sched >= warmEnd) { L[c] = end - sched; W[c] = (sched - warmEnd) / 1_000_000_000L; S[c] = end - t1; Q[c] = t1 - sched; K[c] = (byte)((key < H ? 0 : 2) + (write ? 1 : 0)); c++; }
                }
                lat[tid] = Arrays.copyOf(L, c); when[tid] = Arrays.copyOf(W, c); svc[tid] = Arrays.copyOf(S, c); que[tid] = Arrays.copyOf(Q, c); kind[tid] = Arrays.copyOf(K, c);
                if (sink == 42) System.out.print("");
                return null;
            }));
        }
        for (Future<?> f : fs) f.get();
        ex.shutdown();
        int tot = 0; for (long[] l : lat) tot += l.length;
        long[] all = new long[tot]; int k = 0;
        TreeMap<Long, List<Long>> buckets = new TreeMap<>();
        for (int t = 0; t < threads; t++) for (int i = 0; i < lat[t].length; i++) {
            all[k++] = lat[t][i]; buckets.computeIfAbsent(when[t][i] / 10, x -> new ArrayList<>()).add(lat[t][i]);
        }
        Arrays.sort(all);
        System.out.printf("RESULT tag=%s requests=%d p50_us=%.0f p90_us=%.0f p99_us=%.0f p999_us=%.0f max_ms=%.1f%n", tag, tot,
            pct(all,0.50)/1e3, pct(all,0.90)/1e3, pct(all,0.99)/1e3, pct(all,0.999)/1e3, all[tot-1]/1e6);
        String[] names = {"hot_read","hot_write","cold_read","cold_write"};
        for (int kd = 0; kd < 4; kd++) {
            int cnt = 0; for (int t = 0; t < threads; t++) for (byte b : kind[t]) if (b == kd) cnt++;
            long[] v = new long[cnt]; int q = 0;
            for (int t = 0; t < threads; t++) for (int i = 0; i < kind[t].length; i++) if (kind[t][i] == kd) v[q++] = svc[t][i];
            Arrays.sort(v);
            if (cnt > 0) System.out.printf("SERVICE %s share=%.1f%% p50_us=%.1f p90_us=%.1f p99_us=%.1f p999_us=%.1f max_ms=%.2f%n", names[kd], 100.0*cnt/tot,
                pct(v,0.5)/1e3, pct(v,0.9)/1e3, pct(v,0.99)/1e3, pct(v,0.999)/1e3, v[cnt-1]/1e6);
        }
        { long[] v = new long[tot]; int q = 0; for (long[] a : que) for (long x : a) v[q++] = x; Arrays.sort(v);
          int late = 0; for (long x : v) if (x > 50_000) late++;
          System.out.printf("QUEUE p50_us=%.1f p90_us=%.1f p99_us=%.1f p999_us=%.1f late_over_50us=%.2f%%%n", pct(v,0.5)/1e3, pct(v,0.9)/1e3, pct(v,0.99)/1e3, pct(v,0.999)/1e3, 100.0*late/tot); }
        for (Map.Entry<Long, List<Long>> e : buckets.entrySet()) {
            long[] b = e.getValue().stream().mapToLong(Long::longValue).sorted().toArray();
            System.out.printf("WINDOW t=%ds p50_us=%.0f p99_us=%.0f max_ms=%.1f%n", e.getKey()*10, pct(b,0.5)/1e3, pct(b,0.99)/1e3, b[b.length-1]/1e6);
        }
    }
    static double pct(long[] s, double p) { return s[Math.min(s.length-1, (int)(p * s.length))]; }
}
