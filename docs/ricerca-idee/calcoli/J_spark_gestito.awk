# Secondo modo, con numeratore e denominatore da UNA sola fonte con la stessa unita' (domini contati da 6sense), diversa
# dal numero dichiarato da Databricks usato nel modo 1.
# Databricks 30.374 domini; Azure Databricks 29.711 (K13, 6sense, si sovrappongono in parte: limite basso solo
# Databricks, limite alto la somma). Fuori: EMR 9.713-9.813, Dataproc 2.648, Cloudera 8.677 (6sense, Q5-spark-spesa.md r.101-105).
BEGIN {
  dmin = 30374; dmax = 30374 + 29711
  fmin = 9713 + 2648 + 8677; fmax = 9813 + 2648 + 8677
  printf "Quota Databricks (6sense): %.0f%% - %.0f%%\n", 100*dmin/(dmin+fmax), 100*dmax/(dmax+fmin)
  printf "Domini fuori da Databricks (6sense, con doppioni): %d - %d\n", fmin, fmax
}
