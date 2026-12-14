// Generazione dati PageRank: stessa logica di spark-bench PageRank/src/main/scala/pageRankDataGen.scala
// (GraphGenerators.logNormalGraph, righe "s.srcId s.dstId s.attr"). Parametri da variabili d'ambiente.
import org.apache.spark.graphx.util.GraphGenerators
val out = sys.env("PR_OUT"); val numV = sys.env("PR_NUMV").toInt; val numPar = sys.env("PR_PARTS").toInt
val mu = sys.env.getOrElse("PR_MU", "4.0").toDouble; val sigma = sys.env.getOrElse("PR_SIGMA", "1.3").toDouble
val graph = GraphGenerators.logNormalGraph(sc, numV, numPar, mu, sigma)
graph.edges.map(s => s.srcId.toString + " " + s.dstId.toString + " " + s.attr.toString).saveAsTextFile(out)
println("GEN_FATTO " + out)
System.exit(0)
