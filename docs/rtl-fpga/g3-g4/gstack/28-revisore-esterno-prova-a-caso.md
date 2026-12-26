**Verdetto: PULITO** (0 CRITICO, 0 ALTO, 0 MEDIO, 1 BASSO provato)

## Cosa ha verificato
Conteggio rifatto da zero dai log, con un mio programma (`/tmp/rev60/ext/count.py`):
- **Totali:** 11 parti `comb`, 1.760 banchi, 440 chip. `same` 1.253, `unstable` 97, `order` 31 (insieme 128), `stop_run` 143, `genera_stop` 228 + `PROOF_STOP` 8 = 236 banchi di 59 chip (tutti e 4 i banchi di ognuno). `WRONG`, `WRONG_BUILD`, `GENERA_ERROR` e `discard`: 0. La somma torna.
- **Commit:** nei log c'è `fa0a5099`.
- **I 143 fermati:** hanno tutti un messaggio del guscio sul `force`.
- **I 59 chip rifiutati:** 54 per un costrutto (42 "costrutto che circt-verilog", 10 `llhd.prb`, 1 `llhd.process`, 1 "resta llhd.process"), 3 per la costante al tempo 0 (semi 241, 300, 339), 1 senza registri (431), 1 "form not proven" (410).
- **Uscita con 1:** solo le due parti che contengono 410 e 431 finiscono con "exit code 1".
- **Classi con la regola finale:** `genera_class` di adesso, applicata ai messaggi dei log, lascia i 57 chip in `genera_stop` e i 2 in `PROOF_STOP`.
- **Codice dopo `fa0a5099`:** in `lab/rtl-fpga/g1-g2` sono cambiati solo `genera.py` (due righe di commento), `fuzz_comb.py` (testo iniziale, `genera_class`, `classify`) e `prova_classi.py`.
- **Semi 460-499:** 40 semi, 160 banchi, 0 `WRONG`, stessa classe del log di GitHub in tutti e 160. La corsa è partita dopo l'ultima modifica di `fuzz_comb.py` (07:39:45 contro 07:39:20).
- **Seme 410, `genera.py` rifatto:** esce con 1 e "constant o2 ffff changes 1 / constant o2 ffff changes 0 ... (form not proven)". Quindi stesso valore, un cambio nel chip e zero nel guscio. `o2` è `r3[15:0] + w1[19:4]`, con `w1 = ~r3`: è una somma di 16 bit.
- **Seme 431:** le uscite sono solo ingressi (`o0 = i1`, `o1 = i0`); il messaggio è "nessun registro".

## Cosa NON ha verificato
- Gusci e banchi non rifatti: per i semi fuori da 460-499 mi baso sulle classi scritte nei log.
- "Stesse righe in altro ordine", per i 97 `unstable`: ho ricostruito il solo chip con le opzioni di Verilator per 68 casi, poi il tempo è finito.
  - 60 casi: stesse righe in altro ordine.
  - 2 casi: no (rilievo sotto).
  - 6 casi (201 v2, 210 v1, 361 v1, 450 v0, 452 v3, 540 v3): su questa macchina non ho riottenuto lo scambio scritto nel log. Per 450 v0 e 452 v3 è stata provata una sola opzione. Causa non trovata, quindi non è un rilievo.
  - 29 casi non ricostruiti. Per questi e per i 6 sopra, la prima riga diversa nel log ha lo stesso istante e gli stessi valori; cambia solo `edge`/`change`.

## Rilievi
**1. BASSO: 2 dei 97 `unstable` non hanno "le stesse righe in altro ordine", hanno una riga in più al tempo 0.**
- Nei log:
  - `s231 v3 unstable chip: 5 edge f 00 00 wrapper: 0 change f 00 00`
  - `s586 v1 unstable chip: 3 change 00000000000000001 1 wrapper: 0 change 00000000000000001 0`
- Prova eseguita, con il chip da solo: con `-fno-dfg` dà la riga del guscio, e l'unica differenza dal chip normale è quella riga aggiunta all'inizio (`diff`: `0a1 > 0 change f 00 00` e `0a1 > 0 change 00000000000000001 0`).
- È il numero di cambi al tempo 0 (limite 3), non l'ordine (limite 2). Lo "0 gusci sbagliati" resta vero: il chip da solo dà le stesse righe con un'altra opzione.
- **Correzione minima:** al posto di "128 con le stesse righe in altro ordine (97 `unstable`, 31 `order`, limite 2)" scrivere "128 con righe diverse che non sono un errore (97 `unstable`, 31 `order`): altro ordine (limite 2), e in almeno 2 (231 v3, 586 v1) una riga in più al tempo 0, che il chip dà con `-fno-dfg` (limite 3)".

Le modifiche ai limiti 4 e 7 sono giuste. Repo non toccato.
