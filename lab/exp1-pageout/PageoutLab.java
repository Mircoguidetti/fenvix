import java.io.BufferedReader;
import java.io.InputStreamReader;
import java.nio.charset.StandardCharsets;
import java.util.SplittableRandom;

/**
 * Esperimento 1: la JVM normale (ZGC generazionale, nessuna modifica) tiene
 * in memoria N record. Una parte (hotFraction) viene letta di continuo, il
 * resto mai. Il processo esterno chiede a Linux di comprimere l'heap e misura.
 *
 * Argomenti: kind (random|text|zeros) placement (mixed|segregated) records hotFraction
 *  - random:  payload casuali, incomprimibili
 *  - text:    record testuali simili a metadati (percorsi, utenti, date), comprimibili
 *  - zeros:   payload quasi tutti zeri, come le vecchie prove (sbagliate)
 *  - mixed:      i record caldi sono sparsi tra i freddi (come in una JVM normale)
 *  - segregated: i record caldi sono allocati per primi, contigui (emula la separazione del prodotto)
 *
 * Comandi su stdin: "hot <secondi>" legge i record caldi; "quit" termina.
 */
public class PageoutLab {
    static final class Rec {
        final long id;
        final byte[] payload;
        Rec(long id, byte[] payload) { this.id = id; this.payload = payload; }
    }

    static final String[] USERS = {"etl", "analytics", "hive", "spark", "alice.rossi", "bob.smith",
            "data-eng", "ml-train", "reporting", "billing", "audit", "ingest"};
    static final String[] DIRS = {"warehouse", "raw", "staging", "logs", "events", "sales", "clicks",
            "users", "orders", "inventory", "metrics", "tmp"};
    static final String[] EXT = {".parquet", ".orc", ".avro", ".json.gz", ".csv", ".log"};

    static byte[] makePayload(String kind, long i, SplittableRandom r) {
        int len = 120 + r.nextInt(200); // 120-319 byte
        switch (kind) {
            case "random": {
                byte[] p = new byte[len];
                r.nextBytes(p);
                return p;
            }
            case "zeros": {
                byte[] p = new byte[len];
                p[0] = (byte) i;
                return p;
            }
            case "text": {
                StringBuilder sb = new StringBuilder(len + 64);
                sb.append("id=").append(i)
                  .append(";path=/data/").append(DIRS[r.nextInt(DIRS.length)])
                  .append('/').append(DIRS[r.nextInt(DIRS.length)])
                  .append("/dt=2026-").append(1 + r.nextInt(12)).append('-').append(1 + r.nextInt(28))
                  .append("/part-").append(String.format("%05d", r.nextInt(100000)))
                  .append('-').append(Long.toHexString(r.nextLong()))
                  .append(EXT[r.nextInt(EXT.length)])
                  .append(";owner=").append(USERS[r.nextInt(USERS.length)])
                  .append(";group=").append(USERS[r.nextInt(USERS.length)])
                  .append(";perm=rw-r-----;repl=3;size=").append(r.nextInt(1 << 30))
                  .append(";mtime=").append(1_700_000_000_000L + r.nextInt(1 << 30))
                  .append(";blocks=").append(r.nextLong() & 0xffffffffL).append(',').append(r.nextLong() & 0xffffffffL);
                byte[] b = sb.toString().getBytes(StandardCharsets.US_ASCII);
                return b;
            }
            default:
                throw new IllegalArgumentException(kind);
        }
    }

    public static void main(String[] a) throws Exception {
        String kind = a[0];
        String placement = a[1];
        int n = Integer.parseInt(a[2]);
        double hotFraction = Double.parseDouble(a[3]);
        int nHot = (int) (n * hotFraction);

        SplittableRandom r = new SplittableRandom(42);
        Rec[] all = new Rec[n];
        int[] hot = new int[nHot];

        if (placement.equals("segregated")) {
            // i caldi allocati per primi: finiscono in pagine proprie
            for (int i = 0; i < n; i++) all[i] = new Rec(i, makePayload(kind, i, r));
            for (int h = 0; h < nHot; h++) hot[h] = h;
        } else {
            for (int i = 0; i < n; i++) all[i] = new Rec(i, makePayload(kind, i, r));
            // caldi sparsi a caso tra tutti i record
            SplittableRandom hr = new SplittableRandom(7);
            for (int h = 0; h < nHot; h++) hot[h] = hr.nextInt(n);
        }

        long bytes = 0;
        for (Rec x : all) bytes += x.payload.length;
        System.gc();
        System.out.println("READY pid=" + ProcessHandle.current().pid() + " records=" + n
                + " hot=" + nHot + " payloadMB=" + (bytes >> 20));
        System.out.flush();

        BufferedReader in = new BufferedReader(new InputStreamReader(System.in));
        String line;
        long sink = 0;
        while ((line = in.readLine()) != null) {
            String[] c = line.trim().split("\\s+");
            if (c[0].equals("quit")) break;
            if (c[0].equals("hot")) {
                long end = System.nanoTime() + (long) (Double.parseDouble(c[1]) * 1e9);
                long reads = 0;
                SplittableRandom q = new SplittableRandom(99);
                while (System.nanoTime() < end) {
                    for (int k = 0; k < 10_000; k++) {
                        Rec x = all[hot[q.nextInt(nHot)]];
                        sink += x.payload[x.payload.length - 1] + x.id;
                        reads++;
                    }
                }
                System.out.println("HOTDONE reads=" + reads + " sink=" + (sink & 1));
                System.out.flush();
            }
        }
    }
}
