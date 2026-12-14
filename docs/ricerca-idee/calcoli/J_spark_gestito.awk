# Secondo modo, indipendente dal primo: nessun ingresso in comune. Una sola fonte e una sola categoria: la classifica
# "Big Data Analytics" di 6sense (K13): Databricks 30.374 domini, Azure Databricks 29.711, Apache Hadoop 12.174,
# Apache Spark SQL 6.155. Si confronta Databricks con chi usa Spark/Hadoop "da solo" nella stessa categoria.
# Limiti: domini, non RAM; i domini si sovrappongono (limite basso: solo Databricks; limite alto: Databricks + Azure).
BEGIN {
  d1 = 30374; d2 = 30374 + 29711; fuori = 12174 + 6155
  printf "Quota Databricks (6sense, stessa categoria): %.0f%% - %.0f%%\n", 100*d1/(d1+fuori), 100*d2/(d2+fuori)
  printf "Domini Hadoop + Spark SQL fuori da Databricks: %d\n", fuori
}
