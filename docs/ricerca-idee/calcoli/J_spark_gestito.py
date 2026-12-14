# Cosa si conta: quale parte delle organizzazioni che usano Spark sta su Databricks (dove cambiare la JVM e' piu'
# difficile: con i container personalizzati, non su serverless, ML e Graviton) e quale su piattaforme dove la JVM si cambia (EMR via JAVA_HOME,
# Dataproc, Cloudera/Kubernetes/server propri). ATTENZIONE: i conteggi hanno unita' diverse (organizzazioni, domini,
# aziende da annunci di lavoro) e si sovrappongono (una azienda puo' usare piu' piattaforme): e' solo un ordine di grandezza.
# Numeratore: numero dichiarato da Databricks. Fonti (Q5-spark-spesa.md, ramo festive-planck-nqs3n9, r.101-108): Databricks >20.000 organizzazioni (Q5024);
# EMR 3.525-9.813 (Enlyft, Sumble, 6sense); Dataproc 190-2.648; Cloudera 8.677 domini (6sense).
dbx = 20000
altri_min = 3525 + 190 + 8677
altri_max = 9813 + 2648 + 8677
print(f"Quota Databricks sul totale contato: {dbx/(dbx+altri_max):.0%} - {dbx/(dbx+altri_min):.0%}")
print(f"Organizzazioni fuori da Databricks (somma con doppioni): {altri_min:,} - {altri_max:,}")
