# Codice e risultati, giro 3: revisore esterno nuovo (23/12/2026)

**Esito: PULITO. 0 critici, 0 alti, 0 medi, 2 bassi.** Sul commit 89a16e48. Altra istanza di Claude, solo file e domanda, senza leggere `gstack/`. Riassunto del suo rapporto: voti e prove sono i suoi; la colonna "Dopo" è di chi ha corretto. Nessun errore trovato nell'RTL.

| | Rilievo e prova | Dopo |
| --- | --- | --- |
| B1 | `fnxs_accendi` dice "tutte accese" anche se una FPGA non era ferma (azzera la memoria mentre la usa), o con `a` o `n` sbagliati | l'host controlla prima di toccare qualcosa e dà -1; dirette 39 e 19, quattro guasti apposta |
| B2 | tre protezioni giuste che nessuna prova controlla: le FPGA che un programma nuovo non usa, `RRESP` sbagliato con dati credibili, le code dei crediti dell'host piene | dirette 40, 43 e 41; sei guasti apposta (due in comune con `08` B2) |

**Verificato da lui:** 172 corse sul banco reso più cattivo (36 vicino al giro di `pos`) e 20 su quello originale, 185 programmi v4 nuovi con tempi peggiori, 0 sbagliati; somme, durate, area e righe di codice dei risultati contro i file.
**NON verificato da lui:** shell vera, clock, Yosys, `prove.py` intero, citazioni delle specifiche.
