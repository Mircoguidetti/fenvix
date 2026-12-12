# fenvix-java

Una JVM che separa i dati caldi da quelli freddi: far girare applicazioni Java che usano molta memoria con meno DRAM fisica, senza cambiare il codice dell'applicazione.

Stato: pre-prodotto. Traguardo 2 misurato (12 dicembre 2026). Nessun codice del prodotto senza il "sì" del fondatore.

**Per riprendere il lavoro: leggi prima `docs/handoff.md`, poi `CLAUDE.md`.**

- `docs/memos/idee-stile-olix.md`: memo delle decisioni e revisione tecnica.
- `docs/handoff.md`: passaggio di consegne (dove siamo, cosa è dimostrato, prossimo passo).
- `docs/memos/prodotto-per-investitori.md`: documento per gli investitori (versione 4); le versioni precedenti hanno il suffisso `-v1`, `-v2`, `-v3`.
- `lab/`: prove di laboratorio del 10-11 dicembre (servizio cache Java, zram, cgroup). Attenzione: i dati di quelle prove sono quasi tutti zeri e la memoria di zram non era conteggiata, quindi i risparmi misurati sono ottimistici.
- `lab/exp1-pageout/`: esperimento 1, Linux comprime davvero la memoria di ZGC? Risultati in `RISULTATI.md`.
- `lab/exp2b-namenode-20/`: esperimento 2b, NameNode di HDFS 3.5.0 (traguardo 2). Report in `README.md`, dati in `risultati/`, programmi in `script/`.
- `lab/exp3-spark/`: esperimento 3, executor Spark con cache nell'heap.
