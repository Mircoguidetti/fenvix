# Compressione per oggetti rimisurata sui byte freddi senza doppioni

Data: 12 dicembre 2026. Segue la parte B (`B-lista-riferimenti-uscenti.md`): la misura vecchia contava due volte 39,2 MB di nomi condivisi.

**Cosa vendiamo e a chi:** meno RAM per le applicazioni Java con heap grandi (qui la NameNode di HDFS), ad aziende che pagano i server.

## Risposta breve

**Senza doppioni la compressione per oggetti libera il 19,32% della RSS. Con la lista dei riferimenti uscenti si arriva al 19,16%, e togliendo il remembered set dalle pagine fredde al 19,80%. Mancano 10,4 MB per il 20%, cioè lo 0,2% della RSS.** [misurato + calcolo, due modi]

- La mia stima della parte B (19,36% e 19,20%) era giusta a 0,04 punti.
- I doppioni quasi non pesavano nei byte compressi: 56,11 MB senza contro 56,16 MB con. Pesavano nei byte freddi contati, che erano 39,2 MB di troppo.

## Cosa ho misurato

Gli stessi byte freddi veri della copia della memoria rifatta nella parte B, senza doppioni:
- ogni oggetto compare una volta sola, in ordine di indirizzo (`script/dedup_bin.py`);
- in tutto 15.400.800 oggetti e **1.030.140.856 byte**, uguali al conteggio indipendente di `names_shared.py`.

Programma di compressione: lo stesso di prima (`lab/exp2b-namenode-20/script/objcomp.py`), senza modifiche, con le stesse 4 varianti. Libreria: zstandard 0.26.0 (zstd 1.6.0).

**Controllo:** sulla copia nuova ho rifatto anche la misura vecchia, con i doppioni (`cold.bin`). Rapporto **19,042**, contro 19,043 della misura dell'11-12 dicembre. Il metodo dà lo stesso risultato.

Ogni blocco è stato decompresso e confrontato byte per byte con l'originale. Tutti identici: 3.760 su 3.760 (K=4096) e 15.040 su 15.040 (K=1024).

## Risultati (caso Yahoo, configurazione D6, RSS 5.261,8 MB, soglia 1.052,4 MB)

| Variante | Rapporto (vecchio → nuovo) | Byte compressi | Liberati | Con lista (8,4 MB) | + remembered set [stima] |
|---|---|---|---|---|---|
| **K=4096, livello 19** | 19,04 → **18,36** | 56,1 MB | **19,32%** | **19,16%** (−44,2 MB) | **19,80%** (−10,4 MB) |
| K=4096, livello 3 | 15,18 → 14,61 | 70,5 MB | 19,04% | 18,88% | 19,52% |
| K=1024, livello 19 | 16,35 → 15,79 | 65,2 MB | 19,14% | 18,98% | 19,63% |
| K=1024, livello 3 | 13,37 → 12,90 | 79,9 MB | 18,86% | 18,70% | 19,34% |

Formula: la stessa di `calc_obj.py`. I byte rimasti in RAM sono la somma di due parti, moltiplicate per la spesa di zram misurata (+1,7%):
- i byte compressi dei file;
- le cartelle compresse con zstd 64 KB.

Liberati = byte freddi − byte rimasti in RAM.

Due modi di calcolo con lo stesso risultato: `script/calc_obj_dedup.py` e `script/calc_obj_dedup.awk.sh` (awk).

## Confronto con il disco

Con il disco il caso Yahoo resta sopra la soglia: 20,41% con la lista (+21,3 MB, parte B).

## Come arrivare al 20% con la compressione

Mancano 10,4 MB (0,2% della RSS), contando già la lista e il remembered set tolto. Leve, con quello che si sa:
1. **Dizionario di zstd** per i nomi, addestrato sui nomi stessi. Su zstd normale il dizionario portava 4,79 → 5,81 [misurato, `lab/exp2b-namenode-20/risultati/S8_snapshot/cold.bin.compress.json`, seconda metà delle pagine da 4 KB]. Sulla compressione per oggetti: non misurato.
2. **Misto:** le pagine fredde meno lette su disco, le altre compresse. Con il disco si arriva al 20,41%: basta mandare su disco una parte piccola. Non misurato.
3. **Lista dei riferimenti più piccola o assente** (la strada alternativa della parte B): fino a +8,4 MB. Da verificare nel codice.
4. **Il remembered set (+0,6 punti) è una stima dal codice**: va confermato.

## File

- `script/dedup_bin.py`, `script/calc_obj_dedup.py`, `script/calc_obj_dedup.awk.sh`
- `risultati/oc_dedup_K*_L*.json` (4 varianti senza doppioni), `risultati/oc_old_K4096_L19.json` (controllo con doppioni)
- `risultati/calc_obj_dedup.txt`, `risultati/calc_obj_dedup_awk.txt`
