Esito: PULITO. 0 / 0 / 2 / 2

("Pulito": zero critici e zero alti. Ordine dei voti: critici / alti / medi / bassi.)

# Revisore esterno, giro 9 del codice e risultati, 24/12/2026

## Risposta alle domande
**A. `RISULTATI.md` è tutto vero e provato?** No, due punti. Una riga della tabella dei due chip porta, per il Rocket, i numeri di un programma vecchio (M1). Fra i limiti manca che divisione e resto si rifiutano (M2). Le altre frasi e gli altri numeri che ho ricontato tornano.
**B. Il codice può scrivere, o i due controlli accettare, un programma sbagliato?** Non ho trovato nessun caso. I due controlli non guardano il campo `F` del documento (B1), ma i casi rieseguiti danno i risultati giusti.
**Una prova può passare senza provare quello che dice?** Non ne ho trovate. P4 ha un limite da scrivere quando si riempie la sua riga (B2).

Non trovare un caso non prova che non ci sia: vale per le forme e le quantità qui sotto.

## Che cosa ho verificato
Script miei in `/tmp/rv9b`. Generatore di chip e guasti sono miei; il confronto con l'interprete è `proofs.run_both`, del lavoro (letto). Ricerca accorciata (6 passi invece di 30).

| Prova (MISURATO) | Quanto | Risultato |
| --- | --- | --- |
| Chip a caso (`fz.py`): larghezze da 1 a 70 bit, memorie profonde da 1 a 31 anche non potenze di 2, più scritture, indirizzi fuori dalla memoria, spostamenti, confronti; tori da 1x1 a 4x4 | 432 programmi (314 con la corsia), 5 cicli, `fast_run.py` e macchina di riferimento | 0 diversi, 0 errori imprevisti |
| Il compilatore cambia il FNX-W su cui poi controlla? (impronta prima e dopo) | gli stessi 432 | mai |
| Programmi rovinati (`sp.py`): bit delle parole, parole scambiate, numeri e liste di tutto il documento, 1 o 2 guasti insieme | 3.400 su 85 programmi: 296 accettati | 287 eseguiti 4 cicli, 0 sbagliati; 9 con `F` cambiato, vedi B1 |
| PicoRV32 ricompilato, 8x8, semi 1 2 3 | 3 file del programma | uguali byte per byte a `/tmp/work13/pico`; 187 e 708 cicli, 1.256 / 2.974 istruzioni |
| Rocket di `/tmp/work15` contro `/tmp/work13` | 3 file | uguali byte per byte |
| `sources.py check`; `git status` | 71 file | tutti uguali; di nuovo ci sono solo le due cartelle di questo lavoro |
| Due test di `tests.py`, fra cui quello nuovo di `Sc` | 2 su 47 | passano |

**LETTO:** `compile_lane.py`, `verify_program.py`, `graph.py`, `emit_v5.py`, `lane_registers.py`, `search.py`, `schedule.py`, `mutations.py`, `CORSIA-v4.md`, `RISULTATI.md`, `PIANO.md`; quasi tutto `proofs.py`, `chips.py` e `fast_run.py`; le uscite in `/tmp/out`, `/tmp/p7-*`, `/tmp/m13.txt`, `/tmp/m14.jsonl`.
Tabella 1 contro le uscite: tornano i VCPL dei tre semi, le istruzioni, tutta la colonna PicoRV32 di P7 (`/tmp/p7-pico-13.txt`).

## Che cosa NON ho verificato
- P1-P9 e `tests.py` intero: non rilanciati. `schedule.cpp`, `circuits.py` nel dettaglio e `ISA-v4.md`: non riletti.
- Le righe fra @, ancora da riempire. P7 del Rocket era a 10.000 cicli su 24.000 quando ho guardato.
- I numeri presi dai giri prima (918 e 1.803 registri, 295 e 91 cicli, 122 e 147, 517 parole, 4.000 uscite): li ho solo ritrovati in parte nei rapporti, non rifatti. "Costa 3 secondi e non ne trova" sul Rocket: non controllato.
- La ricerca con le opzioni vere, tranne sul PicoRV32. Chip a caso su tori oltre 4x4.
- Dovevo usare un processo alla volta: alcuni comandi li ho lanciati a coppie, quindi per qualche decina di secondi possono esserne girati due.

## Rilievi

### M1. MEDIO. La colonna del Rocket mescola due programmi diversi
**Dove:** `RISULTATI.md`, tabella del §1, "Letture di riporto nella corsia": "7, e 8.804 volte"; e §2, riga P7: "I due programmi sono quelli della versione finale... uguali byte per byte a quelli eseguiti".
**Prova:** 7 e 8.804 vengono da `/tmp/p7-rocket-11.txt`: `"vcpl": 546, ... "carry_reads_in_the_lane": 7, ... "carry_1_in_the_lane": 8804`, un programma con 2.564 istruzioni nella corsia. La tabella dichiara 551 cicli e 3.394 istruzioni. Nel programma da 551 (`/tmp/work13/rocket`), contate con la stessa formula di `chips.py:145`, le letture di riporto nella corsia sono **6**, non 7.
Del programma da 551 non c'è ancora una corsa P7 finita: `/tmp/p7-rocket-13.txt` si ferma con `can't open file 'chips.py'`, `/tmp/out/p7-rocket.txt` è a 10.000 cicli. La riga non è un segnaposto, quindi rischia di restare così.
**Che cosa non cambia:** i bit confrontati con Verilator, i registri e la firma dipendono dal chip, non dal programma.
**Correzione:** aspettare la fine di P7 e riscrivere la riga da `/tmp/out/p7-rocket.txt`. Fino ad allora scrivere che la corsa finita è quella del programma da 546 cicli.

### M2. MEDIO. Divisione e resto si rifiutano, e fra i limiti non c'è scritto
**Dove:** `RISULTATI.md`, "Altri limiti, tutti con un rifiuto che dice il motivo": di divisione e resto non parla. "Il divisore" lì è `o8.py`, un'altra cosa.
**Prova:** un registro da 16 bit che somma `d % 10` (`/tmp/rv9b/mod10.fnx`): `compile_lane.py mod10.fnx --torus 2x2 --out ...` → `CompileError: %3 = modu: divisione e resto non supportati in v1 (LEGALIZZAZIONE.md L6, piano B scritto)`, uscita 1. Lo stesso per `divu`, `divs`, `mods`.
**Quanto pesa:** `/` e `%` sono Verilog normale. Il rifiuto è chiaro e viene dalla traduzione prima, che qui non si tocca: manca solo la frase.
**Correzione:** aggiungere ai limiti: "un chip con divisione o resto si rifiuta (viene dal compilatore v4, `LEGALIZZAZIONE.md` L6)".

### B1. BASSO. Nessuno dei due controlli guarda il numero di FPGA del documento
**Dove:** `verify_program.py` non legge mai `doc['F']`; il contratto accetta F da 1 a 8.
**Prova:** con `F` = 2 in un programma giusto, `C.check` lo accetta e `verify_program.check` dà `{}` (`f2.py`, 3 programmi su 3; 9 casi in tutto fra i guasti a caso). `fast_run.py` si ferma con `one FPGA, one Vcycle at a time`.
**Perché basso:** il compilatore scrive sempre `F` = 1, e sui 3 programmi rieseguiti nella macchina di riferimento 4 cicli su 4 sono giusti. Gli altri 6 non li ho eseguiti.
**Correzione:** in `nothing_missing`, un errore se `doc['F'] != 1`, e un guasto `F` in P3.

### B2. BASSO. Nessuna corsa di P4 copre la cartella finale tutta insieme
**Dove:** `RISULTATI.md` §3: "ora ogni risultato vale solo per la versione esatta dei file".
**Prova:** `/tmp/m13.jsonl` (720 cambi, tutti i file) ha la versione `d3be1077`, con 5 `ESCAPED` in `graph.py` ed `emit_v5.py`. `/tmp/m14.jsonl`, in corso, ha la versione `267ab5ea` e rifà solo sei file, senza `verify_program.py`, `compile_lane.py`, `fast_run.py`. La cartella viva oggi ha la versione `4b6be441`: dopo sono cambiati una riga di `verify_program.py` (`self.doc.get('Sc', 0)`), un test ed `equal_changes.txt`. Anche P1, P5, P6, P9 e P2 girano sulla copia `/tmp/final`, prima di quella riga.
**Perché basso:** la riga nuova conta solo per un `SEND` verso la corsia in un programma senza corsia, che è già un errore.
**Correzione:** rifare P4 almeno su `verify_program.py` nella versione finale, e scrivere nella riga P4 quali file vengono da quale versione.
