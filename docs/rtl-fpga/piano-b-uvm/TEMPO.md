# Perché circa 5 ore contro 17,5-27,5 stimate, parte per parte (19/12/2026)

Richiesta: Mirco, 19/12 14:39 UTC: "Spiega perché ci hai messo circa 5 ore contro le 17-27 stimate, parte per parte.
Ripassa da capo le parti fatte troppo in fretta; se manca qualcosa, rifalla." Stima: `STIMA.md` (scritta alle 07:55 UTC).

## Cosa ha verificato / cosa NON ha verificato

- **MISURATO:** gli orari dei commit (`TZ=UTC git log`), l'ora del file di Verilator usato nel ricontrollo
  (`/home/claude/strumenti/inst/bin/verilator_bin`, 07:56 UTC), il contenuto dei file di ogni parte.
- **NON misurato:** il tempo di ogni singola parte. Non ho registrato quando iniziava e finiva ciascuna; si vede solo
  quando è arrivato un commit. Le durate per parte qui sotto sono quindi "dentro quale intervallo è finita", non quanto è durata.
- Il Verilator del ricontrollo ha la data 07:56, la stima è delle 07:55 e la prima stesura del ricontrollo è stata
  committata alle 08:00: la compilazione (circa 30 minuti) è partita prima che scrivessi la stima. La stima quindi contava
  come da fare un lavoro già in corso. Non so ricostruire meglio di così l'ordine dei primi minuti.

## In breve

Le ore sono state molte meno per due ragioni, e solo la prima è buona.
1. **Lavoro in parallelo (ragione buona).** La stima contava il lavoro come se lo facesse una persona in fila: fonti lette
   una per una, 30-60 minuti per giro di revisione. Le ricerche, le prove e i revisori sono invece girati insieme: ogni
   giro di revisione è durato 6-15 minuti fra un commit e l'altro (MISURATO), contro i 30-60 stimati, e i giri sono stati
   23 (10 sul ricontrollo, 13 sul piano e sugli script).
2. **Parti fatte a metà (ragione cattiva).** Tre parti del ricontrollo erano più corte del lavoro stimato e lo dicevano
   solo nei limiti: le ricerche su GitHub e la prova slang non rifatte (1a), le prove di emulatore e FPGA dei gruppi A e B
   non rilette (1c), il gruppo D cercato poco (1d). Le ho rifatte il 19/12 pomeriggio (`mercato/ricontrollo/RICONTROLLO.md`
   §3-bis e §3-ter). Hanno trovato una correzione vera (R4: Western Digital dal gruppo A al B) e una prova sbagliata senza
   effetto (R5); la conclusione non cambia (A+B resta 18).

## Parte per parte (passo 1: ricontrollo del mercato, stima 11,3-17,3 h)

Intervallo reale del passo 1: prima stesura 08:00, giri di revisione 1-10 fino alle 09:26 (MISURATO, commit).

| # | Lavoro | Stima | Fatto la prima volta | Era troppo in fretta? | Seconda passata (19/12 pomeriggio) |
|---|---|---|---|---|---|
| 1a | Rifare i conti di MERCATO §9 | 0,3 h | 11 comandi su 15, uscite uguali byte per byte | **Sì**: saltate le 2 ricerche GitHub (circa 45 min di rete) e la prova slang (pyslang non installato) | slang rifatto con un venv nuovo: uguale; ricerche GitHub: §3-ter di RICONTROLLO |
| 1b | Terzo modo per i gruppi | 1,5-2 h | `terzo_modo.py` (123 righe) dai file grezzi; la revisione ha provato che coglie un errore che i due modi vecchi non vedono | No (limite scritto: l'abbinamento dei nomi è lo stesso) | rifatto dopo R4: uguale a Python e awk |
| 1c | Fonti a campione (A, B, C1) | 2-3 h | 15 file GitHub e la pagina degli sponsor riletti; 12 C1 a caso | **Sì**: le prove di emulatore e FPGA che separano A da B non rilette; 2 annunci del 17/12 non riletti | 11 su 11 prove di B confermate; cercato un emulatore per le 4 di A fuori dalla Cina: Western Digital ne ha uno (R4); annuncio Tenstorrent del 17/12 senza Verilator (R5, nessun effetto); annuncio Fractile confermato; 8 C1 "senza emulatore" rilette: 8 su 8 giuste |
| 1d | Gruppo D, campione | 2-3 h | 11 aziende cercate con 16 ricerche, 3 "non cercate per tempo" | **Sì** | cercate le 3 mancanti e ricercate le 10 senza dati (13 ricerche in più): dati solo per Flex Logix (annuncio del 2022, UVM e Questa); nessuna con Verilator |
| 1e | Prova UVM da zero | 1,5-2,5 h | Verilator ricompilato, prova rifatta, stessi errori; i revisori l'hanno rifatta altre 3 volte | No | non serve (l'hanno rifatta 6 volte i revisori del piano) |
| 1f | Costo in un terzo modo | 1-1,5 h | 7 numeri scritti da zero, uguali | No | — |
| 1g | Rapporto | 1 h | RICONTROLLO.md | No | sezioni 3-bis e 3-ter aggiunte |
| 1h | gstack + revisore esterno, 2-4 giri | 2-4 h | 10 giri, 6-11 minuti l'uno | No: i giri sono veloci perché i revisori girano in parallelo | nuovo giro su questa passata |

## Parte per parte (passo 2: piano, stima 5,7-9,7 h)

Intervallo reale: 09:26-12:55 (MISURATO, commit `2dbad82` ... `9261a5e`), circa 3,5 h.

| # | Lavoro | Stima | Fatto | Era troppo in fretta? |
|---|---|---|---|---|
| 2a | Letture per il piano | 0,5-1 h | lette STIMA di U8, margine, calendario | No |
| 2b | Testo nuovo di PIANO-v4 | 2-3 h | fase 5, 5b, §3, §4, §7, §9 | No: 7 giri lo hanno corretto (3 ALTI: reset della UART, segnali interni, nome VERILATOR_BIN) |
| 2c | Ore e margine con programma e secondo modo | 1-1,5 h | `margine.py` e `margine.awk`, uscite uguali | No |
| 2d | gstack + revisore esterno | 2-4 h | 13 giri, 6-15 minuti l'uno | In parte: la prova P0 (slang) è scritta nel piano ma il 19/12 mattina non l'ho rifatta (venv sparito). Rifatta ora: uguale |
| 2e | Commit e push | 0,2 h | fatti | No |

## Quanto è durata la seconda passata

Dalle 14:40 UTC (richiesta di Mirco) alla fine (orario nel risultato finale, MISURATO con `date -u`). Le ricerche su
GitHub sono la parte più lunga: 594 ricerche a 10 al minuto, più le attese quando GitHub rallenta.

## Cosa cambia per la prossima stima

La regola che ne viene, deciso da Claude, da rivedere: nelle stime dei lavori di ricerca e revisione contare i giri di
revisione a 10-15 minuti e le ricerche come lavoro in parallelo, ma scrivere per ogni parte **quanto materiale** si
legge (numero di fonti, di ricerche, di aziende), non solo le ore. Così una parte che finisce presto con meno materiale si
vede subito, invece che nei limiti del rapporto.
