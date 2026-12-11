# fenvix-java

Una JVM che separa i dati caldi da quelli freddi: far girare applicazioni Java che usano molta memoria con meno DRAM fisica, senza cambiare il codice dell'applicazione.

Stato: pre-prodotto. Nessun codice del prodotto finché la revisione esterna non è chiusa; il revisore attende le misure.

- `docs/memos/idee-stile-olix.md`: memo delle decisioni e revisione tecnica.
- `docs/memos/prodotto-per-investitori.md`: documento per gli investitori (versione 3); le versioni precedenti hanno il suffisso `-v1`, `-v2`.
- `lab/`: prove di laboratorio del 10-11 dicembre (servizio cache Java, zram, cgroup). Attenzione: i dati di quelle prove sono quasi tutti zeri e la memoria di zram non era conteggiata, quindi i risparmi misurati sono ottimistici.
- `lab/exp1-pageout/`: esperimento 1, Linux comprime davvero la memoria di ZGC? Risultati in `RISULTATI.md`.
