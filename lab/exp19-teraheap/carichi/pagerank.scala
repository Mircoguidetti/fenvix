// PageRank: stessa logica di spark-bench PageRank/src/main/scala/pagerankApp.scala (righe 55-76):
// GraphLoader.edgeListFile con livello di cache, partitionBy EdgePartition2D, staticPageRank.
// Aggiunte (PIANO.md, passo 2 e Misure): tempo misurato qui dentro e controllo del risultato
// (somma dei ranghi e nodo con rango piu alto), perche l'originale non salva niente e abbassa i log a WARN.
// Tutto in un solo blocco try: il REPL di spark-shell -i continua dopo un errore, cosi un errore esce con 1.
import org.apache.spark.graphx._
import org.apache.spark.storage.StorageLevel
val input = sys.env("PR_IN"); val iters = sys.env.getOrElse("PR_ITERS", "6").toInt
val reset = 0.15; val minEdge = sys.env.getOrElse("PR_MINEDGE", "32").toInt
val sl = StorageLevel.fromString(sys.env.getOrElse("PR_SL", "MEMORY_ONLY"))
try {
  val t0 = System.nanoTime()
  val graph = GraphLoader.edgeListFile(sc, input, true, minEdge, sl, sl)
  val partGraph = graph.partitionBy(PartitionStrategy.fromString("EdgePartition2D"))
  val ranks = partGraph.staticPageRank(iters, reset)
  partGraph.vertices.count
  val t1 = System.nanoTime()
  val somma = ranks.vertices.map(_._2).sum
  val top = ranks.vertices.reduce((a, b) => if (a._2 > b._2 || (a._2 == b._2 && a._1 < b._1)) a else b)
  println(f"PR_TEMPO_S ${(t1 - t0) / 1e9}%.3f")
  println(f"PR_SOMMA ${somma}%.6f")
  println(f"PR_TOP ${top._1} ${top._2}%.6f")
  System.exit(0)
} catch { case e: Throwable => e.printStackTrace(); println("PR_ERRORE " + e); System.exit(1) }
System.exit(2)  // non si arriva qui
