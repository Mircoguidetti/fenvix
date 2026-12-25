# G4, quinto giro: gstack `review` completa, tutti gli specialisti (commit d7b3bbf4, diff da 22069f0a)

PR type: mixed (Python, script, documenti)

## Verdetto: PULITO. 0 CRITICO, 0 ALTO, 2 MEDIO, 4 BASSO
**Le correzioni del giro 4 reggono e il risultato di G4 non cambia.** Tolta la classe `race`, non ho trovato un guscio sbagliato nascosto in `unstable`, `order` o `same`. I due MEDI sono in due classi della prova a caso che il diff non ha toccato (`stop_run` e `genera_stop`), chieste dalla domanda 2. Nessuna corsa già fatta che ho guardato ne è toccata.

## Cosa ha verificato / cosa NON ha verificato
**Verificato, con comandi eseguiti da me (file in `/tmp/rev56/gstack`):**
- **Passo `classi`:** `rifai_g12.sh CARTELLA classi` su una copia del codice. Finito: `classi: uscita 0, atteso passa, come atteso: si`, `esito: 0`, stessi numeri degli autori (771 errori, 62 corse diverse, tutte `WRONG`). Ha preso 1.205 secondi, non 5 minuti: intanto facevo girare altre prove.
- **Le 62 corse:** rilanciati i 771 errori dai programmi degli autori: 51 + 7 + 1 + 1 + 1 + 1 = 62 corse diverse, tutte con uscita 0 (nessuna si ferma da sola).
- **Errori miei nei gusci già fatti** (`mut/mut.py`): 13 prove con 6 tipi di errore, classificate con le stesse regole di `fuzz_comb.py`.
- **Errore messo nel FNX-IR del chip**, poi `fuzz_comb.py` sui semi 193 e 194.
- **Gusci giusti (già fatti dagli autori):** 5 banchi di semi dove prima usciva `race` o `WRONG` (203, 323, 552, 337), rifatti con i banchi di adesso: 4 `same`, 1 `unstable`, nessun `WRONG`.
- **`genera.py`:** `prova_fnx.sh` (exit 0, 7 `ok`), 9 chip piccoli con stampe o chiamate, 6 rapporti rotti.
- **Rocket:** `grande.txt` e `piccolo.txt` uguali alle uscite delle corse. Per la frase su `mem_r_bits_id` ho riconfrontato i file di cicli fatti dal revisore del giro 4, non ho rifatto quelle corse.

**NON verificato:** i 440 semi su GitHub Actions; `rifai_g12.sh` intero, `prova_pico.sh` e `genera.py` sui Rocket (vietati); i gusci Rocket rieseguiti; un simulatore diverso da Verilator.

## Rilievi

### M1. MEDIO: `stop_run` nasconde un guscio che si ferma senza motivo, e i valori sbagliati prima di una fermata giusta
**File:** `lab/rtl-fpga/g1-g2/fuzz_comb.py`, righe 342-343. Basta un'uscita diversa da 0 e un messaggio `guscio fz: `. Nessuno guarda se nel banco c'è un `force`, né confronta le righe stampate prima. `stop_run` non è fra i difetti, quindi non fa fallire la prova.

**Prova** (`mut.py`):
```
193:0:errstop     -> stop_run  force=False  righe: chip 202, guscio 35    (il guscio si ferma al nono fronte)
193:0:misconnect  -> stop_run  force=False  righe: chip 202, guscio 0     (un'uscita collegata al contrario)
554:0:wrongbefore -> stop_run  force=True   15 righe su 15 sbagliate prima della fermata
522:2:wrongbefore -> stop_run  force=True   45 righe su 45 sbagliate prima della fermata
```
**Perché non è ALTO:**
- Un `force` c'è in circa un banco su 10: un valore sbagliato si vede negli altri banchi.
- Una fermata falsa ha un messaggio, non un valore sbagliato, e resta contata nel riassunto.
- Le 13 righe `stop_run` che ho trovato nei riassunti degli autori hanno tutte un `force` nel banco.
- Un guscio che muore senza messaggio (`abort`) esce `WRONG_BUILD`: giusto.

**Correzione più piccola:** `stop_run` solo se il banco ha `force dut` e se gli istanti prima dell'ultimo sono uguali (`instants`); se no `WRONG`. La seconda condizione è provata sui 2 casi con `force` (`pre.py`): vera con il guscio giusto, falsa con quello sbagliato. Poi aggiungere un errore così a `prova_classi.py`.

### M2. MEDIO: `genera_stop` nasconde un errore del convertitore trovato dal controllo di `genera.py`, e un errore di programma
**File:** `fuzz_comb.py`, righe 335-336. L'espressione di `PROOF_STOP` non riconosce due messaggi con cui `genera.py` dice "ho trovato valori diversi":
- "confronto con Verilator a ingressi a caso: … danno valori diversi" (`genera.py` 2177);
- "output … in Verilator at the end of time 0, … in the engine" (`genera.py` 1038; provato solo il testo, `rx.py`).

**Prova:** in una copia ho scambiato operazioni nel FNX-IR (`xor` con `or`, e simili):
```
genera_stop 8
s193 v0 genera_stop genera.py: confronto con Verilator a ingressi a caso: il chip in Verilator e il suo FNX-IR danno valori diversi …
```
Qui l'uscita è 1 solo perché nessun caso è `same`. In un gruppo di 40 semi con altri casi `same`, un errore raro del convertitore non fa fallire la prova (`fuzz_env.py`, `main`: `genera_stop` non è fra i difetti).

**Seconda prova, capitata per caso:** nella mia prima copia mancava `isa.csv`. Il messaggio `genera.py: compilatore del motore: FileNotFoundError…` è uscito `genera_stop 4`, non `GENERA_ERROR`. `fuzz_env.py` (riga 450) ha già il controllo per questo caso, `fuzz_comb.py` no.

**Perché non è ALTO:** in questi casi il guscio non viene scritto, quindi nessuno riceve valori sbagliati. I 4 `genera_stop` nelle corse `fz*` degli autori sono rifiuti giusti del convertitore.

**Correzione più piccola:** aggiungere `valori diversi|at the end of time 0` all'espressione di `PROOF_STOP`, e usare per `GENERA_ERROR` la stessa espressione di `fuzz_env.py`.

### B1. BASSO: `prova_classi.py` non prova tutto quello che dice il titolo della sua riga
**File:** `prova_classi.py`; RISULTATI-g3.md, riga "Le classi della prova a caso non nascondono un guscio sbagliato".
- Chiama solo `explained`, cioè `order` e `unstable`. Per `stop_run` e `genera_stop` la frase è falsa (M1, M2).
- Tutte e 62 le corse hanno istanti diversi (`ord.py`: `instants differ` 62 su 62). Se da `explained` (riga 311) si toglie il confronto dell'ultimo valore, che è il difetto del giro 3, `prova_classi.py` passa lo stesso.

**Correzione:** scrivere "le classi `order` e `unstable`", e aggiungere un errore che scambia due righe `change` nello stesso istante.

### B2. BASSO: il passo `classi` non è nelle prove di GitHub Actions
**File:** `lab/rtl-fpga/g1-g2/github/jobs.txt`, riga 4: `suite cone cone-rotto comb-rotto tristate tristate-no`. `grep classi` in `github/` non trova niente. RISULTATI-g4.md, giro 4, dice "`prova_classi.py` nelle prove automatiche": è vero per `rifai_g12.sh`, non per GitHub.
**Correzione:** aggiungere `suite classi`.

### B3. BASSO: `$c(...)` usato come valore passa in silenzio con `--fnx`
**File:** `genera.py`, `EFFECTS` (riga 828): c'è `CSTMTUSER`, manca `CEXPRUSER`. RISULTATI-g4.md, limite 7, dice che conta quello che "chiama C".
**Prova:** `if ($c32("hook()") == 0) q <= 0;` dà `genera.py` con uscita 0; nell'albero di Verilator il nodo è `CEXPRUSER`. Gli altri provati fermano: `$printtimescale`, `$strobe`, `$monitor`, `$system`, `$fwrite`, `final`, DPI.
**Correzione:** aggiungere `CEXPRUSER`.

### B4. BASSO: un'imprecisione segnalata nel giro 4 è rimasta
**File:** `docs/rtl-fpga/g3-g4/CONSEGNA.md`, riga 29: "In fondo a `RISULTATI-g3.md`". In fondo a quel file c'è la tabella delle revisioni; i comandi sono nella tabella delle prove. L'aveva scritto il revisore esterno (`gstack/18`, risposta 6), e la riga del giro 4 non la nomina.
**Correzione:** "nella tabella delle prove di `RISULTATI-g3.md` e in fondo a `RISULTATI-g4.md`".

## Risposte alle domande
1. **Rilievi di 17 e 18:**

| Rilievo | Stato |
|---|---|
| `race` non scatta mai, e corretta a metà nasconde (17 M1-M2, 18 n. 1-2) | corretto: la classe non c'è più, e l'errore "registri con `=`" esce `WRONG` in 3 gusci su 3 |
| `$printtimescale` (17 B1, 18 n. 4) | corretto: `PRINTTIMESCALE x1`, si ferma |
| `cover` con un'azione (17 B1) | scritto come limite, ed è vero: 0 stampe senza opzioni, 1 con `--coverage-user` (1 anche con `--coverage`, che il testo non nomina) |
| `prova_classi.py` fuori dalle prove automatiche (17 B2) | corretto in `rifai_g12.sh` e in G3; manca GitHub (B2) |
| frase su `mem_r_bits_id` (18 n. 3) | corretta |
| `--rapporto` con traceback (18 n. 5) | corretto: file che manca, non JSON, non UTF-8, cartella e lista danno un messaggio. Solo un rapporto con i tipi sbagliati (`{"scartate": 3, "avvisi": 4}`), che il convertitore non scrive, dà ancora `TypeError` |
| "in fondo a `RISULTATI-g3.md`" (18, risposta 6) | non corretto (B4) |

   Non ho trovato difetti nuovi portati dalle correzioni.
2. **Classi:**
   - **`unstable` e `order`:** nessun guscio con valori sbagliati nascosto. Uscite in ritardo di un delta danno `same` o `order` in 3 gusci su 4: stesse righe in ogni istante, cioè il limite 2. Nel quarto (seme 22) il guscio si ferma, e la classe è `stop_run` (M1).
   - **`same`:** con i registri ritardati con `<= #0` esce `same`, e le righe sono identiche a quelle del chip.
   - **`discard`:** dipende solo dal chip; nessun caso nei riassunti degli autori che ho letto.
   - **`stop_run` e `genera_stop`:** sì, M1 e M2.
3. **`prova_classi.py`:** i numeri sono veri: 256 × 3 + 3 = 771 errori, 5 gusci (il 193 è usato due volte), 62 corse diverse, tutte `WRONG`. Il traceback di `pc-554.out` è della versione vecchia. Il titolo della riga dice più di quello che prova (B1).
4. **Passo `classi`:** contato giusto (17 chiamate a `passo`, `N=17`). Quando fallisce si vede: con la mia copia incompleta ha dato `classi: uscita 1, atteso passa, come atteso: no` e il comando è uscito con 1. `genera.py`: le due modifiche funzionano; resta B3.
5. **Frasi cambiate:** vere, con le precisazioni di B1, B2 e B4. Su `mem_r_valid` e `mem_r_bits_id`: fermando il primo cambiano 23.816 righe, fermando il secondo 20, fermando `mem_b_valid` o `mem_b_bits_id` nessuna. "Fino a 15 minuti" è coerente con il limite 5.

## Liste di gstack
- **Gate edits:** `explained` è più severo (una classe in meno). Un guscio giusto con una corsa vera può uscire `WRONG`: è scritto, e nei 5 banchi rifatti non è successo.
- **Testing, reliability, cross-cutting:** M1, M2, B1. **Maintainability:** B2, B4. **Targeted (gate):** M1, M2.
- **Security, performance, simplification:** niente di provato.
- **Non applicabili:** API, migrazioni, design, macchine a stati, SQL, LLM.
- **Edge-case audit:** fatto da me, in linea. Nessun altro agente, nessuna modifica al codice. Non ho lanciato i comandi di gstack che scrivono registri o controllano il contratto della skill, né Codex.
