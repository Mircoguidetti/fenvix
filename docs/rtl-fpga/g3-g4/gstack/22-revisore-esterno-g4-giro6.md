# G4, revisore esterno, giro 6 (commit fa0a5099, diff da d7b3bbf4)

## Verdetto: PULITO. 0 CRITICO, 0 ALTO, 0 MEDIO, 3 BASSO
I due MEDI del giro 5 sono corretti nella sostanza. Non ho trovato un guscio sbagliato che passa in modo plausibile, né un guscio giusto chiamato `WRONG` per colpa di un `force`.

## Cosa ha verificato / cosa NON ha verificato
**Verificato, con comandi eseguiti (file in `/tmp/rev57/ext`):**
- **Gusci giusti in banchi con `force`** (`many.py`, solo gusci già fatti dagli autori, banchi nuovi): 17 banchi su 6 semi (193, 522, 554, 334, 22, 15), 17 `stop_run`, 0 `WRONG`. Ho chiesto 13 semi: 4 saltati (17, 19, 20, 21: il guscio pronto era di un chip diverso), 3 non arrivati (18, 23, 24) perché la corsa è stata tagliata dal mio limite di 500 secondi.
- **Quando si ferma il guscio giusto:** in tutti i 17 nell'istante del `force` (12) o entro 9 unità di tempo, al fronte dopo (5).
- **`prova_classi.py`**, 3 difetti rilanciati su una copia: `193:0:swap` 4 `WRONG`, `193:0:stop` 1, `522:2:before` 1, exit 0. Stessi numeri degli autori.
- **I numeri 811, 102 e 5**, contati dalle uscite degli autori: 768 + 3 + 1 + 2 + 37 (4+22+11) = 811 corse; 59 + 3 + 1 + 2 + 37 = 102 `WRONG`; semi 193, 334, 522, 22, 554.
- **`prova_fnx.sh`:** exit 0. Più 15 istruzioni mie con `--fnx` (`eff.sh`).
- **`EFFECTS`** confrontato con le classi di `V3AstNode*.h` 5.054 (`ast.py`).
- **Seme 241**, un banco: `genera_stop` con il messaggio citato in RISULTATI-g3.md.
- **`jobs.txt`:** stesse righe di prima in altro ordine, più `suite classi`; `run.sh` e `rifai_g12.sh` hanno quel passo.

**NON verificato:**
- le altre 9 righe di `prova_classi.py` (lette dalle uscite, non rilanciate) e una sua corsa intera da zero;
- la corsa su GitHub Actions;
- il numero "1 su 240": ho rifatto solo il seme 241;
- `genera.py` sui Rocket, `prova_pico.sh`, `rifai_g12.sh` intero (vietati);
- `cover` con `--coverage`: mi baso sul giro 5.

## Rilievi

### 1. BASSO: `stop_run` non guarda niente dopo il `force`, nemmeno quanto tardi arriva la fermata
**Causa:** `lab/rtl-fpga/g1-g2/fuzz_comb.py`, righe 324-328: confronta solo gli istanti prima di `m[1]` e non legge l'istante della fermata.

**Prova** (`late.py`): righe vere del seme 522, banco 2 (`force` a 110). Ho modificato il testo, non il guscio: ultimo valore sbagliato in tutte le righe fino a 500, e fermata spostata a 505.
```
147 wrong lines after the force; class stop_run
115 change 7b bad | chip: 115 change 7b 12b32733e803dfc5
```
**Perché BASSO:** serve un guscio che sbaglia solo dopo un `force` e poi si ferma lo stesso con il messaggio giusto. Se non si ferma, le righe si confrontano tutte. La testa del file dice già "before the force".

**Correzione minima:** accettare `stop_run` solo se la fermata (`[N] %Fatal`) arriva entro 10 unità dal `force`, cioè un periodo di clock. I 17 gusci giusti provati ci stanno. Oppure scriverlo come limite.

### 2. BASSO: `genera_stop` accetta anche gli errori interni del convertitore
**Causa:** `fuzz_comb.py`, riga 316: accetta qualunque `ErroreConversione`. Il commento (righe 309-310) dice "a construct that the converter names", ma `fase1/fnxir/converti.py` usa la stessa eccezione per i suoi controlli interni (righe 386, 1557, 2283).

**Prova** (`genera_class` chiamata con quei testi):
```
genera_stop  ErroreConversione: numero di uscite diverso dalle porte
genera_stop  ErroreConversione: Q5: controllo senza l'albero di Verilator (errore interno)
genera_stop  ErroreConversione: simboli interni o percorsi ancora usati dopo la pulizia: ['x'] (S8l)
```
**Perché BASSO:** il guscio non viene scritto. Nei riassunti degli autori che ho letto non c'è nessun caso così: i `genera_stop` visti nominano un costrutto.

**Correzione minima:** mandare questi tre testi in `PROOF_STOP` (`errore interno|ancora usati dopo la pulizia|diverso dalle porte|diverso dagli argomenti`), con una riga in `GENERA` di `prova_classi.py`.

### 3. BASSO: "legge un file o un numero a caso" non è vero per `$readmemh` e `$dist_*`
**Causa:** `genera.py`, `EFFECTS` (righe 830-833), e RISULTATI-g4.md, limite 7.
- `READMEM` manca. La sua classe base ha `isOutputter()` true e `isPure()` false (`V3AstNodeStmt.h`, `AstNodeReadWriteMem`, riga 177). Il commento esclude solo "what only moves a value", ma `$readmemh` legge un file.
- `$dist_uniform` e `$dist_normal` mancano: le loro classi non dichiarano `isPure()` false, quindi il criterio scelto non le prende.

**Prova** (`--fnx` di un chip senza queste istruzioni, `--senza-confronto` come in `prova_g4.sh`):
```
readmem_edge: exit 0     dist ($dist_uniform): exit 0     distn ($dist_normal): exit 0
random: exit 1, RAND x1     fgetc: exit 1, FGETC x1     c32: exit 1, CEXPRUSER x1
```
Passano in silenzio anche `$value$plusargs`, `$test$plusargs` e `$time`, che la frase non nomina.

**Perché BASSO:** senza `--senza-confronto` il confronto a ingressi a caso ferma `$readmemh` al fronte, `$dist_*` e `$time` ("danno valori diversi", provato). Nel Verilog dei Rocket (`chip_sync.sv`) non ci sono `$readmem`, `$dist_*` né `plusargs`: G4 non cambia.

**Correzione minima:** aggiungere `READMEM` solo dentro un `always` con un fronte (in un `initial` è normale) e i nodi `DIST*`; oppure scrivere nella frase e nel commento che `$readmem` e `$dist_*` non sono contati.

## Risposte alle domande
1. **Rilievi di 19 e 20:**

| Rilievo | Stato |
|---|---|
| `stop_run` senza motivo, o con righe sbagliate prima (19 M1, 20 n. 2) | corretto; resta il dopo (rilievo 1) |
| `genera_stop` con un errore trovato dai controlli o un errore di Python (19 M2, 20 n. 1) | corretto; restano gli errori interni del convertitore (rilievo 2) |
| `prova_classi.py` prova meno del titolo (19 B1) | corretto: `stop`, `before`, `swap` e i messaggi |
| `classi` non su GitHub (19 B2, 20 n. 3) | corretto |
| `$c` come valore (19 B3) | corretto: `CEXPRUSER x1`, si ferma |
| "In fondo a `RISULTATI-g3.md`" (19 B4, 20 n. 4) | corretto |

   Nessun difetto nuovo portato dalle correzioni.
2. **Classi.** `same` chiede righe identiche; `discard` dipende solo dal chip; in `order` e `unstable` non ho trovato un modo di nascondere un errore, leggendo il codice e con gli `swap` rilanciati. Per `stop_run` e `genera_stop`: rilievi 1 e 2. Guscio giusto chiamato `WRONG` con un `force`: 0 su 17.
3. **`prova_classi.py`:** sì, prova quello che dice, e i numeri sono veri. Due precisazioni: `swap` cambia le righe stampate e non il guscio (le prime righe del file lo dicono, la riga di RISULTATI-g3.md no), e gli 8 messaggi sono testi scritti a mano, non corse di `genera.py`.
4. **`EFFECTS`:** il commento è vero per i 13 nomi aggiunti, tranne `RANDRNG`, che nelle classi ha solo `isPredictOptimizable()` false (contarlo è giusto lo stesso). Non è completo per `READMEM` (rilievo 3).
5. **Frasi cambiate:** vere quelle controllate, tranne "legge un file o un numero a caso" (rilievo 3). "Ne mancavano 13, nessuna nei Rocket": sono 13, e nel Verilog dei Rocket `$random` c'è solo nella macro `RANDOM` di firtool, usata per i valori iniziali a caso, che si accendono con altre macro (`RANDOMIZE_*`).
