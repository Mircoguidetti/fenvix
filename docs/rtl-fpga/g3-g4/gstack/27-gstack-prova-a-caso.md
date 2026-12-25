PR type: docs-only (una riga di tabella, limiti 4 e 7 di `docs/rtl-fpga/g3-g4/RISULTATI-g3.md`)

# Verdetto: PULITO (0 CRITICO, 0 ALTO, 1 MEDIO, 1 BASSO)
Pre-Landing Review: 2 issues (0 critical, 2 informational). Gate edits: none (nessun test, soglia o CI nel diff).

## Cosa ha verificato
- **Conteggi**, rifatti in due modi (righe finali delle 11 parti `comb`, e righe `sSEED vVAR` una per una): semi 180-619, 440 chip, 1.760 banchi. `same` 1.253, `unstable` 97, `order` 31, `stop_run` 143, `genera_stop` 228 + `PROOF_STOP` 8 = 236. Nessun `WRONG`, `WRONG_BUILD`, `GENERA_ERROR` o `discard`.
- **Commit della corsa**: i log scaricano `fa0a5099`.
- **59 chip rifiutati**, tutti con 4 banchi su 4: 54 per un costrutto (42 "costrutto che circt-verilog", 11 "operazione sconosciuta llhd.*", 1 "resta llhd.process"), 3 con "the wrapper cannot do both" (241, 300, 339: limite 4 giusto), 431 senza registri, 410.
- **`PROOF_STOP`**: solo i semi 410 e 431. Le loro due parti escono con 1, le altre nove con 0.
- **143 `stop_run`**: il testo è sempre quello di un'uscita scritta dal banco.
- **Dopo `fa0a5099`**: in `genera.py` ci sono solo 2 righe di commento. In `fuzz_comb.py` sono cambiate solo la descrizione, `genera_class` e `classify`. I moduli del progetto usati da `genera.py` che ho controllato (`cone`, `programma`, `directives`, `confronto_casuale`, `compila`, `compila_fpga`, `converti` e altri) sono uguali.
- **Regola finale `genera_class`** riapplicata ai messaggi dei log: i 57 `genera_stop` restano `genera_stop`, i 2 `PROOF_STOP` restano `PROOF_STOP`.
- **Semi 460-499 rifatti**: 160 banchi, 0 `WRONG`, stessa classe della corsa GitHub uno per uno. I file sono successivi all'ultima modifica di `fuzz_comb.py`.
- **Seme 410**, rifatto con `genera.py` di adesso (1 variante): stesso `PROOF_STOP`. `o2` vale `ffff` in tutti e due, con 1 cambio nel chip e 0 nel guscio. È una somma di 16 bit: `r3[15:0] + w1[19:4]`.

## Cosa NON ha verificato
- Le righe complete dei banchi `unstable` e `order` fuori da 460-499: i log danno solo la prima riga diversa. Nei 10 casi di 460-499 le righe sono le stesse.
- Che una persona abbia davvero guardato i semi 410 e 431 ("guardati"): nei dati non c'è una traccia. I messaggi sono coerenti con quello che il testo dice.
- Le altre righe della tabella e gli altri limiti: fuori dal diff.

## Rilievi
**1. MEDIO (10/10), riga 21: "128 con le stesse righe in altro ordine (97 `unstable`, 31 `order`, limite 2)" è falso per almeno 2 banchi.** Il guscio stampa una riga all'istante 0 che il chip non stampa:
- `s231 v3 unstable chip: 5 edge f 00 00 wrapper: 0 change f 00 00`
- `s586 v1 unstable chip: 3 change 00000000000000001 1 wrapper: 0 change 00000000000000001 0`

Fino a quel punto le righe sono uguali. Poi il chip è già all'istante 5 (o 3) e il guscio è ancora a 0: è una riga in più, non un altro ordine. È il limite 3 (numero di cambi al tempo 0), non il 2. `unstable` infatti vuol dire "il chip da solo dà proprio le righe del guscio con un'altra opzione di Verilator", non "stesse righe". Non è un guscio sbagliato: lo 0 `WRONG` resta vero.
*Correzione minima:* "128 con righe diverse che non sono un errore: 31 `order` (stesse righe in altro ordine, limite 2) e 97 `unstable` (il chip da solo dà proprio le righe del guscio con un'altra opzione di Verilator: limite 2, e limite 3 in almeno 2, semi 231 e 586, dove il guscio ha una riga in più al tempo 0)".

**2. BASSO (8/10), limite 7 (e "1 fermata inutile" nella riga 21): il seme 410 non è un esempio di quel limite, e "inutile" è troppo.**
- Il limite 7 parla della stessa logica scritta in due modi su due uscite. Nel chip 410 nessun'altra uscita ha la logica di `o2` (`fuzz_comb.Chip(410).text`).
- Il chip da solo, con gli ingressi a 0, dà sempre 1 cambio di `o2`: provato senza opzioni e con `-fno-dfg`, `-fno-gate`, `--public-flat-rw`, `-O0`. Il guscio ne dà 0, un numero che il chip non ha dato con nessuna di queste. È proprio il caso in cui il limite 3 dice che `genera.py` si ferma: un banco che conta i cambi al tempo 0 vedrebbe la differenza.

*Correzione minima:* spostare la frase nel limite 3 e scrivere "fermata prudente: il valore è giusto, cambia solo il numero di cambi al tempo 0 (il chip ne dà uno con tutte le opzioni provate, il guscio zero)". Nella riga 21: "1 fermata prudente (seme 410, limite 3)".

## Passate degli specialisti (fatte tutte da me, senza altri agenti)
- Testing, reliability e cross-cutting: i due rilievi sopra.
- Maintainability e simplification: nessun rilievo.
- Not applicable (PR type: docs-only): security, performance, data-migration, api-contract, state-machines, SQL, race conditions, LLM, shell, frontend.
- Saltati per ordine del compito: telemetria, registrazione del risultato, correzioni, altri agenti e revisore esterno (cartella `/tmp/rev60/ext`, a parte).
