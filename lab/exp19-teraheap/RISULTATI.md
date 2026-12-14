# Prova 19 — risultati (in corso)

## Cosa ha verificato / cosa NON ha verificato
- Verificato: passo 1 (sotto). NON ancora: Spark modificata, misure, calcoli.
- Lo stato si legge qui; il piano è in `PIANO.md`.

## Passo 1 — test di TeraHeap con la JVM compilata con gcc 13 (14/12/2026)
Script: `passo1_test.sh` (opzioni come `teraheap/tests/run.sh`, `run_tests`; H2 da 16 GiB + 32 MiB in
`/home/user/lab-th/h2/`; allocatore ricompilato con `MAX_PARTITIONS = 32`). Dati: `risultati/passo1/`.
- Giro 1 (`riepilogo_giro1.tsv`): 16 test su 17 finiscono con codice 0. `ClassInstance` esce con
  `OutOfMemoryError: GC overhead limit exceeded` perché lo script gli dava 1 GB di H1 invece dei 2 GB degli autori
  (`tests/run.sh:254-255`); nel giro 1 anche `Array`, `MultiList`, `List_Large` avevano 2 GB invece di 1 GB (errore di
  copiatura, corretto nello script).
- `ClassInstance` rifatto con 2 GB (`riepilogo_classinstance.tsv`): codice 0.
- Uso dell'H2 (picco di `Rss` della mappatura del file H2 in `smaps`, campionato ogni 50 ms): > 0 in 10 test su 17,
  fino a 10.264.432 kB (`MultiHashMap`). I 7 test con 0 durano 0,1-0,2 s (troppo brevi per il campionamento) o
  `ClassInstance`, che non sposta oggetti in H2: non provano né smentiscono l'uso dell'H2.
- I test controllano solo che il programma finisca senza errori (codice d'uscita), come fa `tests/run.sh`; non
  controllano i valori. Il controllo dei valori è nel passo 2 (stesso risultato di PageRank in A, A' e C).
**Esito:** la JVM compilata con gcc 13 passa i test degli autori e scrive davvero nell'H2. Si va al passo 2.
