# G4, settimo giro: gstack `review` completa, tutti gli specialisti (commit 1504664a, diff da fa0a5099)

PR type: mixed (Python, documenti)

## Verdetto: PULITO. 0 CRITICO, 0 ALTO, 1 MEDIO, 1 BASSO
I rilievi di 21 e 22 sono corretti o scritti come limite, e i numeri 815, 106 e 10 sono veri. Però il limite nuovo di 10 unità per `stop_run` ha portato un difetto: **un guscio giusto può essere chiamato `WRONG`** (M1). Succede con i semi 190 e 235, che sono nei lavori di GitHub: quei due lavori finiranno in rosso. È un falso allarme e non nasconde nessun guscio sbagliato.

## Cosa ha verificato / cosa NON ha verificato
**Verificato, con comandi eseguiti (file in `/tmp/rev58/gstack`):**
- **Prova a caso vera, semi 190 e 235** (`fuzz_comb.py --variants 2`, gusci fatti da zero): exit 1 per tutti e due (M1).
- **Istante del `force` cambiato**, sul banco del generatore con gusci già fatti (`scan.py`, 6 banchi, 112 corse l'uno): 25 fermate giuste chiamate `WRONG`, in 2 banchi su 6.
- **8 banchi nuovi con `force`** su gusci già fatti (`late.py`): 4 `stop_run`, 4 `same`, 0 `WRONG`.
- **`genera_class`** (`cls.py`): i 10 messaggi di `GENERA` e altri 10 scritti da me. I guasti interni citati in 21 e 22 ora sono `PROOF_STOP`.
- **Numeri** ricontati con un programma dalle uscite degli autori: 12 casi, 815 corse, 106 `WRONG`.
- **`rocket.sv` piccolo e grande:** solo `$fwrite`, `$random`, `$signed`, `$unsigned`. Quindi "nel Verilog dei Rocket non ci sono" è vero, anche per `$time`.

**NON verificato:**
- `prova_classi.py` intero: ho letto le uscite degli autori e rilanciato solo i gusci senza errore dei due casi `before`.
- La corsa su GitHub Actions. Ho cercato fermate tardive solo nei semi 0-399, varianti 0-3, uscite forzate di 1 o 2 bit e giri di almeno 4 unità: 25 banchi provati su 35, su 157 con un `force`. Altri semi possono avere lo stesso problema.
- "Visti e letti" per tutti e quattro i motivi: nelle uscite rimaste in `/tmp/g3` ho trovato solo "costrutto che circt-verilog".
- `--fnx` con `$readmem`, `$dist_*`, `$time` e plusargs: non rifatto, vale la prova di 21 e 22.
- `genera.py` sui Rocket, `prova_pico.sh`, `rifai_g12.sh` (vietati).

## Rilievi

### M1. MEDIO: un guscio giusto è `WRONG` se il `force` dà all'uscita il valore che ha già
**Causa:** `lab/rtl-fpga/g1-g2/fuzz_comb.py`, riga 329, `int(at[1]) - int(m[1]) <= 10`; commento a riga 325 ("at the edge after it at the latest").

Il guscio si accorge del `force` quando l'uscita è diversa dal valore calcolato (`genera.py`, righe 2027-2037 e 2070). Se il valore forzato è quello che l'uscita ha già, la differenza nasce solo quando il valore calcolato cambia. Può succedere più di 10 unità dopo, perché il `force` dura due giri del banco.

**Prova** (corsa normale, poi `fin.py`):
```
s190 v1 WRONG guscio fz: output o1 written by the bench (force): ...        exit 1
s235 v1 WRONG guscio fz: l'uscita o2 e' stata scritta da fuori (...force)   exit 1
190 force dut.o1 = 1'h0 force 96  stop 111 lines before the stop equal: True | now WRONG | before the diff stop_run
235 force dut.o2 = 1'h1 force 100 stop 125 lines before the stop equal: True | now WRONG | before the diff stop_run
```
In tutti e due i casi le righe sono uguali al chip fino alla fermata, e il motivo della fermata è giusto.

**Effetto:** `comb 180:219` e `comb 220:259` in `jobs.txt` escono con 1. La riga "non ancora finita" di `RISULTATI-g3.md` non può diventare "0 difetti" con questo codice. Gli 11 banchi di `stops2.out` non lo mostrano.

**Perché non è ALTO:** è un falso allarme, non un difetto che passa.

**Correzione più piccola:** contare i 10 dalla fermata, non dal `force`. Si confrontano le righe prima di `end = max(force, fermata - 10)` e si toglie il limite `<= 10`; lo stesso `end` va passato a `explained`. È anche più severa, perché guarda pure le righe dopo il `force`. Provata su copie:
- con il solo confronto delle righe, i semi 190 e 235 tornano `stop_run`, e così tutte le 205 fermate giuste di 2 banchi di `scan.py`;
- con `classify` corretta per intero (`full.py`), i due casi `before` di `prova_classi.py` (522:2 e 554:0) danno `stop_run` senza errore, e `WRONG` con la fermata 11 unità dopo o con un altro motivo. La stessa corsa sui semi 190 e 235 è stata tagliata dal mio limite di tempo.

Conviene aggiungere a `prova_classi.py` il seme 190 o 235, variante 1: la fermata giusta deve essere `stop_run`.

### B1. BASSO: il commento di `EFFECTS` è spezzato a metà frase
**Causa:** `lab/rtl-fpga/g1-g2/genera.py`, righe 829-830. Le due righe nuove sono entrate in mezzo a una frase:
```
# ... without what only moves a value
# and without $readmem (...), plusargs, $dist_* and $time: only the comparison with random inputs
# sees those in another place
# or is made by Verilator itself (CEXPR: ...)
```
"or is made by Verilator itself" ora non si lega a niente: prima completava "what only moves a value".

**Correzione più piccola:** spostare le due righe nuove dopo quella di `CEXPR`.

## Risposte alle domande
1. **Rilievi di 21 e 22:**

| Rilievo | Stato |
|---|---|
| 21 M1, 22 n. 2: guasti interni del convertitore in `genera_stop` | corretto: ora `PROOF_STOP`, con due messaggi in `GENERA` |
| 21 B1, 22 n. 3: `$readmem`, `$dist_*`, plusargs, `$time` | scritto come limite in `RISULTATI-g4.md`, con il motivo; vero per i Rocket. Il commento nel codice è da riordinare (B1) |
| 21 B2: il motivo della fermata non era provato | corretto: `WRONG` nei due casi `before` |
| 22 n. 1: fermata tardiva dopo un `force` | corretto per il caso segnalato, ma con un difetto nuovo (M1) |

   - **Guscio giusto chiamato `WRONG`:** sì, M1.
   - **Fermata legittima chiamata `PROOF_STOP`:** nessuna trovata. Un motivo nuovo del convertitore finirebbe lì: è voluto, "to be looked at".
   - **Difetto che passa:** nessuno trovato. Le righe fra il `force` e la fermata (al massimo 10 unità) non sono confrontate, ed è scritto in testa al file.
2. **Frasi cambiate:**
   - **815 corse:** 768 (nodi) + 3 (`early`) + 1 (`stop`) + 6 (`before`, 3 l'uno) + 37 (`swap`).
   - **106 diverse:** 59 + 3 + 1 + 6 + 37, tutte `WRONG`. I gusci sono 5 e i messaggi 10.
   - **`pd-554.out`** finisce con `NOT AS EXPECTED` solo per `554:2:swap`, che non è nell'elenco `ALL`.
   - **`RISULTATI-g3.md`:** ora dice che lo scambio è nelle righe stampate e che motivo e ritardo sono nel testo. È vero.
   - **`RISULTATI-g4.md`, limite 7:** vero per le istruzioni dei Rocket.
   - **`RISULTATI-g4.md`, riga del giro 6:** "deve arrivare entro un periodo" descrive il codice, ma la regola è sbagliata (M1). Va cambiata insieme al codice.

## Liste di gstack
- **Gate edits:** nessun controllo allentato; `stop_run` e `genera_stop` sono più severi, `stop_run` troppo (M1).
- **Testing, reliability, targeted:** M1. **Maintainability:** B1.
- **Security, performance, simplification, cross-cutting:** niente di provato.
- **Non applicabili:** API, migrazioni, design, macchine a stati, SQL, LLM.
- **Edge-case audit:** fatto da me, in linea. Nessun altro agente. Non ho lanciato i comandi di gstack che scrivono registri o controllano il contratto della skill, né Codex. Ho letto `SKILL.md`, la lista di controllo e gli specialisti che riguardano il diff; non ho letto i file di `sections/` e `references/`.
- **Cartella rivista:** nessun file cambiato (`git status` vuoto).
- **Tempo:** ho superato gli 8 minuti chiesti, per rifare da zero i semi 190 e 235.
