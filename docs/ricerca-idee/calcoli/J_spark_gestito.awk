# Secondo modo, con un denominatore diverso: tutte le aziende che usano Spark secondo 6sense (33.833 domini, che
# comprende chi usa Databricks; Q5-spark-spesa.md r.106). Quota Databricks = 20.000 / 33.833; il resto e' "fuori".
BEGIN {
  tot = 33833; dbx = 20000
  printf "Quota Databricks su tutti gli utenti Spark (6sense): %.0f%%\n", 100*dbx/tot
  printf "Aziende Spark fuori da Databricks: %d\n", tot - dbx
}
