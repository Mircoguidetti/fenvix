import java.io.*;
import java.net.InetSocketAddress;
import java.nio.file.*;
import java.util.*;
import java.util.concurrent.*;
import java.util.concurrent.atomic.*;

import org.apache.hadoop.conf.Configuration;
import org.apache.hadoop.fs.FileSystem;
import org.apache.hadoop.hdfs.DFSConfigKeys;
import org.apache.hadoop.hdfs.DistributedFileSystem;
import org.apache.hadoop.hdfs.HdfsConfiguration;
import org.apache.hadoop.hdfs.protocol.*;
import org.apache.hadoop.hdfs.protocolPB.DatanodeProtocolClientSideTranslatorPB;
import org.apache.hadoop.hdfs.security.token.block.ExportedBlockKeys;
import org.apache.hadoop.hdfs.server.datanode.DataNode;
import org.apache.hadoop.hdfs.server.datanode.DataStorage;
import org.apache.hadoop.hdfs.server.protocol.*;
import org.apache.hadoop.net.DNS;
import org.apache.hadoop.util.VersionInfo;

/**
 * Carico per la NameNode (esperimento 2b).
 * - DN DataNode finti; il blocco i sta sui DN i%DN, (i+7)%DN, (i+13)%DN (DN=20).
 *   id = BLOCK0+i, genstamp = 1001 + i/1000, lunghezza come gen_fsimage_xml.py.
 * - heartbeat ogni 3 s; rapporto completo di ogni DN all'avvio, poi uno ogni REPORT_SEC a rotazione
 *   (REPORT_SEC=0: nessun rapporto dopo il primo giro).
 * - READS getBlockLocations al secondo su percorsi casuali di hot_paths.txt.
 * Uso: NNDriver <hot_paths.txt> <nblocks> <REPORT_SEC> <READS> <seconds> [statsFile]
 */
public class NNDriver {
  static final long BLOCK0 = 1073741825L, BS = 134217728L;
  static final int DN = 20;
  static long gs(long i) { return 1001 + i / 1000; }

  public static void main(String[] a) throws Exception {
    String hotFile = a[0];
    final long nblocks = Long.parseLong(a[1]);
    final int reportSec = Integer.parseInt(a[2]);
    final int reads = Integer.parseInt(a[3]);
    final long seconds = Long.parseLong(a[4]);
    final PrintStream stats = a.length > 5 ? new PrintStream(new FileOutputStream(a[5], true)) : System.out;

    // lunghezza: l'ultimo blocco di ogni file e' parziale. File pari = 1 blocco, dispari = 2 blocchi.
    // Ricostruisce quale blocco e' l'ultimo del suo file con lo stesso schema del generatore.
    final BitSet isLast = new BitSet((int) nblocks);
    long b = 0; long f = 0;
    while (b < nblocks) { int nb = (f % 2 == 0) ? 1 : 2; b += nb; isLast.set((int) (b - 1)); f++; }

    Configuration conf = new HdfsConfiguration();
    conf.setInt("ipc.maximum.data.length", 512 * 1024 * 1024);
    InetSocketAddress nn = new InetSocketAddress("localhost", 9000);
    final DatanodeProtocolClientSideTranslatorPB dnp = new DatanodeProtocolClientSideTranslatorPB(nn, conf);
    final NamespaceInfo ns = dnp.versionRequest();
    final String bpid = ns.getBlockPoolID();
    final DatanodeRegistration[] reg = new DatanodeRegistration[DN];
    final DatanodeStorage[] st = new DatanodeStorage[DN];
    for (int d = 0; d < DN; d++) {
      DatanodeRegistration r = new DatanodeRegistration(
          new DatanodeID(DNS.getDefaultIP("default"), "dn" + d, DataNode.generateUuid(), 1 + d,
              DFSConfigKeys.DFS_DATANODE_HTTP_DEFAULT_PORT, DFSConfigKeys.DFS_DATANODE_HTTPS_DEFAULT_PORT,
              DFSConfigKeys.DFS_DATANODE_IPC_DEFAULT_PORT),
          new DataStorage(ns), new ExportedBlockKeys(), VersionInfo.getVersion());
      r = dnp.registerDatanode(r);
      r.setNamespaceInfo(ns);
      reg[d] = r;
      st[d] = new DatanodeStorage(DatanodeStorage.generateUuid());
      heartbeat(dnp, r, st[d]);
    }
    final AtomicLong reportsDone = new AtomicLong(), reportMs = new AtomicLong(), readsDone = new AtomicLong(), readErr = new AtomicLong();

    ScheduledExecutorService ses = Executors.newScheduledThreadPool(4);
    ses.scheduleAtFixedRate(() -> {
      for (int d = 0; d < DN; d++) try { heartbeat(dnp, reg[d], st[d]); } catch (Exception e) { System.err.println("hb " + e); }
    }, 3, 3, TimeUnit.SECONDS);

    // primo giro di rapporti completi
    for (int d = 0; d < DN; d++) {
      long t0 = System.currentTimeMillis();
      report(dnp, reg[d], st[d], bpid, d, nblocks, isLast);
      long dt = System.currentTimeMillis() - t0;
      stats.printf("initial_report dn=%d ms=%d%n", d, dt); stats.flush();
    }
    stats.printf("READY %d%n", System.currentTimeMillis()); stats.flush();

    if (reportSec > 0) {
      final AtomicInteger next = new AtomicInteger();
      ses.scheduleAtFixedRate(() -> {
        int d = next.getAndIncrement() % DN;
        long t0 = System.currentTimeMillis();
        try { report(dnp, reg[d], st[d], bpid, d, nblocks, isLast); } catch (Exception e) { System.err.println("br " + e); }
        reportsDone.incrementAndGet(); reportMs.addAndGet(System.currentTimeMillis() - t0);
      }, reportSec, reportSec, TimeUnit.SECONDS);
    }

    final List<String> hot = Files.readAllLines(Paths.get(hotFile));
    FileSystem fs = FileSystem.get(java.net.URI.create("hdfs://localhost:9000"), conf);
    final ClientProtocol cp = ((DistributedFileSystem) fs).getClient().getNamenode();
    int threads = 4;
    final long end = System.currentTimeMillis() + seconds * 1000;
    Thread[] ts = new Thread[threads];
    for (int t = 0; t < threads; t++) {
      final int tid = t;
      ts[t] = new Thread(() -> {
        Random rnd = new Random(1000 + tid);
        double perThread = reads / (double) threads;
        long start = System.nanoTime(); long n = 0;
        while (System.currentTimeMillis() < end) {
          if (reads <= 0) { try { Thread.sleep(1000); } catch (InterruptedException e) {} continue; }
          long due = start + (long) (n * 1e9 / perThread);
          long now = System.nanoTime();
          if (due > now) { try { Thread.sleep((due - now) / 1000000, (int) ((due - now) % 1000000)); } catch (InterruptedException e) {} }
          String p = hot.get(rnd.nextInt(hot.size()));
          try { cp.getBlockLocations(p, 0, Long.MAX_VALUE); readsDone.incrementAndGet(); }
          catch (Exception e) { readErr.incrementAndGet(); }
          n++;
        }
      });
      ts[t].start();
    }
    ses.scheduleAtFixedRate(() -> {
      long r = reportsDone.get();
      stats.printf("t=%d reads=%d readErr=%d reports=%d avgReportMs=%.0f%n", System.currentTimeMillis(),
          readsDone.get(), readErr.get(), r, r == 0 ? 0.0 : reportMs.get() / (double) r);
      stats.flush();
    }, 10, 10, TimeUnit.SECONDS);
    for (Thread t : ts) t.join();
    stats.printf("DONE reads=%d readErr=%d reports=%d%n", readsDone.get(), readErr.get(), reportsDone.get());
    stats.flush();
    System.exit(0);
  }

  static void heartbeat(DatanodeProtocolClientSideTranslatorPB dnp, DatanodeRegistration r, DatanodeStorage s) throws IOException {
    long cap = 100L << 40;
    StorageReport[] rep = { new StorageReport(s, false, cap, cap / 2, cap / 2, cap / 2, 0L) };
    dnp.sendHeartbeat(r, rep, 0L, 0L, 0, 0, 0, null, false,
        SlowPeerReports.EMPTY_REPORT, SlowDiskReports.EMPTY_REPORT);
  }

  static void report(DatanodeProtocolClientSideTranslatorPB dnp, DatanodeRegistration r, DatanodeStorage s,
                     String bpid, int d, long nblocks, BitSet isLast) throws IOException {
    BlockListAsLongs.Builder bld = BlockListAsLongs.builder();
    for (long i = 0; i < nblocks; i++) {
      long m = i % DN;
      if (m == d || (i + 7) % DN == d || (i + 13) % DN == d) {
        long len = isLast.get((int) i) ? 1 + (i * 2654435761L) % BS : BS;
        bld.add(new FinalizedReplicaLite(BLOCK0 + i, len, gs(i)));
      }
    }
    StorageBlockReport[] reports = { new StorageBlockReport(s, bld.build()) };
    dnp.blockReport(r, bpid, reports, new BlockReportContext(1, 0, System.nanoTime(), 0L));
  }

  /** Replica minima FINALIZED per BlockListAsLongs.Builder. */
  static class FinalizedReplicaLite extends org.apache.hadoop.hdfs.protocol.BlockListAsLongs.BlockReportReplica {
    FinalizedReplicaLite(long id, long len, long gs) { super(new Block(id, len, gs)); }
  }
}
