// Esperimento 3: analisi oggetto per oggetto dell'heap dell'executor Spark.
//
// Uso: java -Xmx11g HprofCold <dump.hprof> <copia_memoria_dir> <partizioni_fredde.txt> <uscita_dir> [rddId]
//
// - legge tutto l'hprof (classi, oggetti, riferimenti, radici del GC);
// - trova i blocchi in cache (MemoryStore: LinkedHashMap$Entry con chiave RDDBlockId e valore *MemoryEntry);
// - FREDDO = raggiungibile dai blocchi delle partizioni fredde e NON raggiungibile dal resto
//   (radici del GC senza passare dai blocchi freddi). Le statistiche dei batch colonnari
//   (DefaultCachedBatch.stats) sono lette da ogni query filtrata, quindi contano come calde.
// - prende i byte veri di ogni oggetto dalla copia della memoria (fatta con il processo fermo)
//   e scrive gli oggetti freddi in fila, in ordine di indirizzo (cold.bin);
// - per ogni pagina da 4 KB dell'heap: byte freddi e caldi (pages.bin);
// - conta i riferimenti freddo->caldo e caldo->freddo per campo.
//
// Dimensioni in memoria (ZGC: niente compressed oops, si' compressed class pointers):
// istanza = align8(12 + campi, riferimenti da 8), array = align8(16 + n * elemento).
import java.io.*;
import java.nio.*;
import java.nio.channels.FileChannel;
import java.nio.file.*;
import java.util.*;

public class HprofCold {
    static final int ID = 8;
    // --- classi
    static Map<Long, String> utf8 = new HashMap<>();
    static Map<Long, Long> classNameId = new HashMap<>();
    static Map<Long, Integer> classIdx = new HashMap<>();
    static List<long[]> clsInfo = new ArrayList<>(); // {classId, superId, instanceSize}
    static List<long[]> clsFieldNames = new ArrayList<>();
    static List<byte[]> clsFieldTypes = new ArrayList<>();
    static List<long[]> clsStaticRefs = new ArrayList<>();
    static List<String> clsNames = new ArrayList<>();
    // campi appiattiti (classe + superclassi) per ogni classe
    static long[][] flatNames; static byte[][] flatTypes; static int[] instBytes;

    static int tsize(int t) {
        return switch (t) { case 2 -> ID; case 4, 8 -> 1; case 5, 9 -> 2; case 6, 10 -> 4; case 7, 11 -> 8; default -> throw new RuntimeException("tipo " + t); };
    }

    // lettore veloce
    static final class In {
        final FileChannel ch; final ByteBuffer b = ByteBuffer.allocateDirect(1 << 24); long pos;
        In(Path p) throws IOException { ch = FileChannel.open(p); b.limit(0); }
        void need(int n) throws IOException {
            if (b.remaining() >= n) return;
            b.compact(); while (b.position() < n) { if (ch.read(b) < 0) break; } b.flip();
            if (b.remaining() < n) throw new EOFException();
        }
        int u1() throws IOException { need(1); pos++; return b.get() & 0xff; }
        int u2() throws IOException { need(2); pos += 2; return b.getShort() & 0xffff; }
        int u4() throws IOException { need(4); pos += 4; return b.getInt(); }
        long u8() throws IOException { need(8); pos += 8; return b.getLong(); }
        long id() throws IOException { return u8(); }
        void skip(long n) throws IOException {
            while (n > 0) { int k = (int) Math.min(n, 1 << 20); need(k); b.position(b.position() + k); pos += k; n -= k; }
        }
        byte[] bytes(int n) throws IOException { byte[] r = new byte[n]; int o = 0; while (o < n) { int k = Math.min(n - o, 1 << 20); need(k); b.get(r, o, k); o += k; } pos += n; return r; }
    }

    // --- oggetti
    static int n = 0, cap = 1 << 22;
    static long[] addr = new long[cap]; static int[] ocls = new int[cap]; static int[] osize = new int[cap];
    static long[] refStart = new long[cap + 1];
    static long ne = 0; static long[] etgt = new long[1 << 24]; static short[] eslot = new short[1 << 24];
    static List<Long> roots = new ArrayList<>();
    static Map<Long, int[]> blockIds = new HashMap<>(); // indirizzo RDDBlockId -> {rddId, split}
    static int rddBlockCls = -2;

    static void addObj(long a, int c, int size) {
        if (n == cap) {
            cap *= 2; addr = Arrays.copyOf(addr, cap); ocls = Arrays.copyOf(ocls, cap); osize = Arrays.copyOf(osize, cap);
            refStart = Arrays.copyOf(refStart, cap + 1);
        }
        addr[n] = a; ocls[n] = c; osize[n] = size; refStart[n] = ne; n++;
    }
    static void addRef(long t, int slot) {
        if (t == 0) return;
        if (ne == etgt.length) { etgt = Arrays.copyOf(etgt, etgt.length * 2); eslot = Arrays.copyOf(eslot, eslot.length * 2); }
        etgt[(int) ne] = t; eslot[(int) ne] = (short) slot; ne++;
    }
    static int a8(long x) { return (int) ((x + 7) & ~7L); }

    static void parse(Path p, boolean objects) throws IOException {
        In in = new In(p);
        while (in.u1() != 0) ;
        in.u4(); in.u8();
        Map<Long, Integer> arrCls = new HashMap<>();
        while (true) {
            int tag; try { tag = in.u1(); } catch (EOFException e) { break; }
            in.u4(); long len = in.u4() & 0xffffffffL;
            if (tag == 0x01 && !objects) { long id = in.id(); utf8.put(id, new String(in.bytes((int) len - ID), "UTF-8")); }
            else if (tag == 0x02 && !objects) { in.u4(); long cid = in.id(); in.u4(); classNameId.put(cid, in.id()); }
            else if (tag == 0x0C || tag == 0x1C) {
                long end = in.pos + len;
                while (in.pos < end) {
                    int st = in.u1();
                    switch (st) {
                        case 0xFF, 0x05, 0x07 -> { long r = in.id(); if (objects) roots.add(r); }
                        case 0x01 -> { long r = in.id(); in.id(); if (objects) roots.add(r); }
                        case 0x02, 0x03, 0x08 -> { long r = in.id(); in.u4(); in.u4(); if (objects) roots.add(r); }
                        case 0x04, 0x06 -> { long r = in.id(); in.u4(); if (objects) roots.add(r); }
                        case 0x20 -> {
                            long cid = in.id(); in.u4(); long sup = in.id(); long loader = in.id(); in.id(); in.id(); in.id(); in.id();
                            int isz = in.u4();
                            int cp = in.u2(); for (int i = 0; i < cp; i++) { in.u2(); int t = in.u1(); in.skip(tsize(t)); }
                            int ns = in.u2(); List<Long> srefs = new ArrayList<>();
                            for (int i = 0; i < ns; i++) { in.id(); int t = in.u1(); if (t == 2) srefs.add(in.id()); else in.skip(tsize(t)); }
                            int nf = in.u2(); long[] fn = new long[nf]; byte[] ft = new byte[nf];
                            for (int i = 0; i < nf; i++) { fn[i] = in.id(); ft[i] = (byte) in.u1(); }
                            if (!objects) {
                                classIdx.put(cid, clsInfo.size()); clsInfo.add(new long[]{cid, sup, isz});
                                clsFieldNames.add(fn); clsFieldTypes.add(ft);
                                long[] sr = new long[srefs.size() + 2]; for (int i = 0; i < srefs.size(); i++) sr[i] = srefs.get(i);
                                sr[srefs.size()] = sup; sr[srefs.size() + 1] = loader; clsStaticRefs.add(sr);
                            } else {
                                int ci = classIdx.get(cid);
                                addObj(cid, -1 - ci, 0);
                                for (long r : clsStaticRefs.get(ci)) addRef(r, 0xFFFF);
                                roots.add(cid);
                            }
                        }
                        case 0x21 -> {
                            long id = in.id(); in.u4(); long cid = in.id(); int nb = in.u4();
                            if (!objects) { in.skip(nb); break; }
                            int ci = classIdx.get(cid);
                            addObj(id, ci, instBytes[ci]);
                            long[] fn = flatNames[ci]; byte[] ft = flatTypes[ci];
                            int split = -1, rdd = -1;
                            for (int i = 0; i < ft.length; i++) {
                                int t = ft[i];
                                if (t == 2) addRef(in.id(), i);
                                else if (ci == rddBlockCls && t == 10) {
                                    int v = in.u4(); String nm = utf8.get(fn[i]);
                                    if ("rddId".equals(nm)) rdd = v; else if ("splitIndex".equals(nm)) split = v;
                                } else in.skip(tsize(t));
                            }
                            if (ci == rddBlockCls) blockIds.put(id, new int[]{rdd, split});
                        }
                        case 0x22 -> {
                            long id = in.id(); in.u4(); int cnt = in.u4(); long acid = in.id();
                            if (!objects) { in.skip((long) cnt * ID); break; }
                            Integer ci = classIdx.get(acid);
                            addObj(id, ci == null ? 0 : ci, a8(16L + 8L * cnt));
                            for (int i = 0; i < cnt; i++) addRef(in.id(), 0xFFFF);
                        }
                        case 0x23 -> {
                            long id = in.id(); in.u4(); int cnt = in.u4(); int t = in.u1();
                            in.skip((long) cnt * tsize(t));
                            if (objects) addObj(id, primCls(t), a8(16L + (long) tsize(t) * cnt));
                        }
                        default -> throw new RuntimeException("sottorecord sconosciuto " + st + " a " + in.pos);
                    }
                }
            } else in.skip(len);
        }
        refStart[n] = ne;
    }

    static Map<Integer, Integer> primIdx = new HashMap<>();
    static int primCls(int t) {
        return primIdx.computeIfAbsent(t, k -> {
            String nm = switch (k) { case 4 -> "boolean[]"; case 5 -> "char[]"; case 6 -> "float[]"; case 7 -> "double[]"; case 8 -> "byte[]"; case 9 -> "short[]"; case 10 -> "int[]"; default -> "long[]"; };
            clsNames.add(nm); return clsNames.size() - 1;
        });
    }

    static String cname(int c) { return c < 0 ? "java.lang.Class" : clsNames.get(c); }

    static String fieldName(int c, int slot) {
        if (slot == 0xFFFF || c < 0 || c >= flatNames.length) return "[]";
        return utf8.getOrDefault(flatNames[c][slot], "?");
    }

    public static void main(String[] a) throws Exception {
        Path hprof = Paths.get(a[0]), mem = Paths.get(a[1]), out = Paths.get(a[3]);
        Set<Integer> coldParts = new HashSet<>();
        for (String l : Files.readAllLines(Paths.get(a[2]))) if (!l.isBlank()) coldParts.add(Integer.parseInt(l.trim()));
        Files.createDirectories(out);
        long t0 = System.currentTimeMillis();
        parse(hprof, false);
        int nc = clsInfo.size();
        for (int i = 0; i < nc; i++) {
            Long nid = classNameId.get(clsInfo.get(i)[0]);
            clsNames.add(nid == null ? "?" : utf8.getOrDefault(nid, "?").replace('/', '.'));
        }
        flatNames = new long[nc][]; flatTypes = new byte[nc][]; instBytes = new int[nc];
        for (int i = 0; i < nc; i++) {
            List<Long> fnl = new ArrayList<>(); ByteArrayOutputStream ftl = new ByteArrayOutputStream();
            int bytes = 0;
            for (Integer c = i; c != null; c = classIdx.get(clsInfo.get(c)[1])) {
                long[] fn = clsFieldNames.get(c); byte[] ft = clsFieldTypes.get(c);
                for (int k = 0; k < fn.length; k++) { fnl.add(fn[k]); ftl.write(ft[k]); bytes += tsize(ft[k]); }
            }
            flatNames[i] = fnl.stream().mapToLong(x -> x).toArray(); flatTypes[i] = ftl.toByteArray();
            instBytes[i] = a8(12L + bytes);
            if (clsNames.get(i).equals("org.apache.spark.storage.RDDBlockId")) rddBlockCls = i;
        }
        parse(hprof, true);
        System.out.printf("letti: %d oggetti, %d riferimenti, %d radici, %d classi, %d s%n", n, ne, roots.size(), nc, (System.currentTimeMillis() - t0) / 1000);

        // --- ordino per indirizzo
        long[] sorted = Arrays.copyOf(addr, n); Arrays.sort(sorted);
        int[] pos = new int[n];
        for (int i = 0; i < n; i++) pos[i] = Arrays.binarySearch(sorted, addr[i]);
        // indice dell'oggetto in posizione p
        int[] at = new int[n]; for (int i = 0; i < n; i++) at[pos[i]] = i;
        int[] tgt = new int[(int) ne];
        long missing = 0;
        for (int e = 0; e < ne; e++) {
            int p = Arrays.binarySearch(sorted, etgt[e]);
            if (p < 0) { tgt[e] = -1; missing++; } else tgt[e] = at[p];
        }
        etgt = null;
        System.out.println("riferimenti a oggetti non presenti nel dump: " + missing);

        // --- blocchi in cache
        Map<Integer, Integer> blocksPerRdd = new HashMap<>();
        List<int[]> blocks = new ArrayList<>(); // {rdd, split, valueObj}
        for (int i = 0; i < n; i++) {
            int c = ocls[i];
            if (c < 0 || !cname(c).equals("java.util.LinkedHashMap$Entry")) continue;
            int key = -1, val = -1;
            for (long e = refStart[i]; e < refStart[i + 1]; e++) {
                String f = fieldName(c, eslot[(int) e] & 0xffff);
                if (f.equals("key")) key = tgt[(int) e]; else if (f.equals("value")) val = tgt[(int) e];
            }
            if (key < 0 || val < 0 || ocls[key] != rddBlockCls) continue;
            if (!cname(ocls[val]).endsWith("MemoryEntry")) continue;
            int[] b = blockIds.get(addr[key]);
            blocks.add(new int[]{b[0], b[1], val});
            blocksPerRdd.merge(b[0], 1, Integer::sum);
        }
        int rddId = a.length > 4 ? Integer.parseInt(a[4]) :
                blocksPerRdd.entrySet().stream().max(Map.Entry.comparingByValue()).get().getKey();
        System.out.println("blocchi per rdd: " + blocksPerRdd + " -> uso rdd " + rddId);

        // --- visita calda: dalle radici, senza entrare nei blocchi freddi
        byte[] mark = new byte[n]; // 1 = caldo raggiungibile, 2 = freddo
        boolean[] coldRoot = new boolean[n];
        int nColdBlocks = 0, nHotBlocks = 0;
        for (int[] b : blocks) if (b[0] == rddId) { if (coldParts.contains(b[1])) { coldRoot[b[2]] = true; nColdBlocks++; } else nHotBlocks++; }
        int statsSlotCls = -3;
        for (int i = 0; i < clsNames.size(); i++) if (clsNames.get(i).endsWith("DefaultCachedBatch")) statsSlotCls = i;
        int[] stack = new int[1 << 20]; int sp;
        sp = 0;
        for (long r : roots) { int p = Arrays.binarySearch(sorted, r); if (p >= 0) { int o = at[p]; if (!coldRoot[o] && mark[o] == 0) { mark[o] = 1; stack = push(stack, sp++, o); } } }
        while (sp > 0) {
            int o = stack[--sp];
            for (long e = refStart[o]; e < refStart[o + 1]; e++) {
                int t = tgt[(int) e]; if (t < 0 || mark[t] != 0 || coldRoot[t]) continue;
                mark[t] = 1; stack = push(stack, sp++, t);
            }
        }
        // --- visita fredda
        for (int i = 0; i < n; i++) if (coldRoot[i]) { mark[i] = 2; stack = push(stack, sp++, i); }
        while (sp > 0) {
            int o = stack[--sp];
            for (long e = refStart[o]; e < refStart[o + 1]; e++) {
                int t = tgt[(int) e]; if (t < 0 || mark[t] != 0) continue;
                if (ocls[o] == statsSlotCls && fieldName(ocls[o], eslot[(int) e] & 0xffff).equals("stats")) continue; // lette da ogni query
                mark[t] = 2; stack = push(stack, sp++, t);
            }
        }

        // --- copia della memoria
        List<long[]> regs = new ArrayList<>(); // {start, end, fileOff}
        for (String l : Files.readAllLines(mem.resolve("regions.txt"))) { String[] p = l.trim().split("\\s+"); regs.add(new long[]{Long.parseLong(p[0]), Long.parseLong(p[1]), Long.parseLong(p[2])}); }
        long totPages = 0; for (long[] r : regs) totPages += (r[1] - r[0]) >> 12;
        int[] coldB = new int[(int) totPages], hotB = new int[(int) totPages];
        long[] regPage0 = new long[regs.size()]; { long s = 0; for (int i = 0; i < regs.size(); i++) { regPage0[i] = s; s += (regs.get(i)[1] - regs.get(i)[0]) >> 12; } }
        FileChannel heap = FileChannel.open(mem.resolve("heap.bin"));
        long hsz = heap.size(); maps = new MappedByteBuffer[(int) ((hsz >> 30) + 1)];
        for (int i = 0; i < maps.length; i++) { long o = (long) i << 30; maps[i] = heap.map(FileChannel.MapMode.READ_ONLY, o, Math.min(1L << 30, hsz - o)); maps[i].order(ByteOrder.LITTLE_ENDIAN); }
        BufferedOutputStream coldOut = new BufferedOutputStream(new FileOutputStream(out.resolve("cold.bin").toFile()), 1 << 22);
        // parola di classe (narrow klass a +8): per ogni classe conto il valore piu' frequente
        Map<Integer, Map<Integer, Integer>> kw = new HashMap<>();
        long outside = 0, coldBytes = 0, hotBytes = 0, overlap = 0;
        long[] byClsCold = new long[clsNames.size() + 1], byClsHot = new long[clsNames.size() + 1];
        int[] kwOf = new int[n];
        ByteBuffer buf = ByteBuffer.allocate(1 << 20).order(ByteOrder.LITTLE_ENDIAN);
        int ri = 0; long prevEnd = 0;
        for (int p = 0; p < n; p++) {
            int o = at[p]; long s = sorted[p]; int sz = osize[o];
            if (ocls[o] < 0) { sz = 0; }
            if (s < prevEnd) overlap++;
            prevEnd = Math.max(prevEnd, s + sz);
            while (ri < regs.size() && regs.get(ri)[1] <= s) ri++;
            boolean in = ri < regs.size() && s >= regs.get(ri)[0] && s + sz <= regs.get(ri)[1];
            boolean isCold = mark[o] == 2;
            int ck = ocls[o] < 0 ? clsNames.size() : ocls[o];
            if (isCold) { coldBytes += sz; byClsCold[ck] += sz; } else { hotBytes += sz; byClsHot[ck] += sz; }
            if (!in) { if (sz > 0) outside++; continue; }
            long[] r = regs.get(ri);
            long off = r[2] + (s - r[0]);
            if (sz > 0) {
                kwOf[o] = (mb(off + 8) & 0xff) | (mb(off + 9) & 0xff) << 8 | (mb(off + 10) & 0xff) << 16 | (mb(off + 11) & 0xff) << 24;
                if (ocls[o] >= 0) kw.computeIfAbsent(ocls[o], k -> new HashMap<>()).merge(kwOf[o], 1, Integer::sum);
            }
            // pagine
            for (long x = s; x < s + sz; ) {
                long pe = Math.min(s + sz, ((x >> 12) + 1) << 12);
                int pg = (int) (regPage0[ri] + ((x - r[0]) >> 12));
                if (isCold) coldB[pg] += (int) (pe - x); else hotB[pg] += (int) (pe - x);
                x = pe;
            }
            if (isCold && sz > 0) {
                for (long x = off; x < off + sz; x++) coldOut.write(mb(x));
            }
        }
        coldOut.close();
        long coherent = 0, incoherent = 0;
        Map<Integer, Integer> best = new HashMap<>();
        for (var e : kw.entrySet()) best.put(e.getKey(), e.getValue().entrySet().stream().max(Map.Entry.comparingByValue()).get().getKey());
        for (int o = 0; o < n; o++) if (ocls[o] >= 0 && osize[o] > 0 && best.containsKey(ocls[o])) { if (kwOf[o] == best.get(ocls[o])) coherent++; else incoherent++; }
        // controllo: la stessa parola di classe non deve comparire per due classi diverse
        Map<Integer, Integer> kwUse = new HashMap<>(); for (int v : best.values()) kwUse.merge(v, 1, Integer::sum);
        long dupKw = kwUse.values().stream().filter(v -> v > 1).count();

        try (DataOutputStream d = new DataOutputStream(new BufferedOutputStream(new FileOutputStream(out.resolve("pages.bin").toFile())))) {
            ByteBuffer bb = ByteBuffer.allocate(8 * coldB.length).order(ByteOrder.LITTLE_ENDIAN);
            for (int i = 0; i < coldB.length; i++) { bb.putInt(coldB[i]); bb.putInt(hotB[i]); }
            d.write(bb.array());
        }

        // --- riferimenti freddo <-> caldo per campo
        Map<String, Long> c2h = new HashMap<>(), h2c = new HashMap<>();
        long nc2h = 0, nh2c = 0;
        for (int o = 0; o < n; o++) {
            for (long e = refStart[o]; e < refStart[o + 1]; e++) {
                int t = tgt[(int) e]; if (t < 0) continue;
                boolean so = mark[o] == 2, to = mark[t] == 2;
                if (so == to) continue;
                String k = cname(ocls[o]) + "." + fieldName(ocls[o], eslot[(int) e] & 0xffff) + " -> " + cname(ocls[t]);
                if (so) { nc2h++; c2h.merge(k, 1L, Long::sum); } else { nh2c++; h2c.merge(k, 1L, Long::sum); }
            }
        }
        try (PrintWriter w = new PrintWriter(out.resolve("analysis.txt").toFile())) {
            w.printf("oggetti %d riferimenti %d radici %d%n", n, ne, roots.size());
            w.printf("blocchi rdd %d: freddi %d caldi %d (blocchi per rdd %s)%n", rddId, nColdBlocks, nHotBlocks, blocksPerRdd);
            w.printf("byte freddi %d caldi %d totale %d quota_fredda %.4f%n", coldBytes, hotBytes, coldBytes + hotBytes, coldBytes / (double) (coldBytes + hotBytes));
            w.printf("controllo parola di classe: coerenti %d non coerenti %d fuori copia %d sovrapposti %d parole condivise da piu' classi %d%n", coherent, incoherent, outside, overlap, dupKw);
            w.printf("riferimenti freddo->caldo %d caldo->freddo %d%n", nc2h, nh2c);
            w.println("--- freddo per classe (MB)"); top(w, byClsCold, 15);
            w.println("--- caldo per classe (MB)"); top(w, byClsHot, 15);
            w.println("--- freddo->caldo per campo"); topm(w, c2h, 12);
            w.println("--- caldo->freddo per campo"); topm(w, h2c, 12);
        }
        System.out.println(Files.readString(out.resolve("analysis.txt")));
    }

    static MappedByteBuffer[] maps;
    static byte mb(long off) { return maps[(int) (off >> 30)].get((int) (off & ((1 << 30) - 1))); }
    static int[] push(int[] s, int sp, int v) { if (sp == s.length) s = Arrays.copyOf(s, s.length * 2); s[sp] = v; return s; }
    static void top(PrintWriter w, long[] by, int k) {
        Integer[] ix = new Integer[by.length]; for (int i = 0; i < ix.length; i++) ix[i] = i;
        Arrays.sort(ix, (x, y) -> Long.compare(by[y], by[x]));
        for (int i = 0; i < k && by[ix[i]] > 0; i++) w.printf("%10.1f  %s%n", by[ix[i]] / 1048576.0, ix[i] == clsNames.size() ? "java.lang.Class" : clsNames.get(ix[i]));
    }
    static void topm(PrintWriter w, Map<String, Long> m, int k) {
        m.entrySet().stream().sorted((x, y) -> Long.compare(y.getValue(), x.getValue())).limit(k).forEach(e -> w.printf("%12d  %s%n", e.getValue(), e.getKey()));
    }
}
