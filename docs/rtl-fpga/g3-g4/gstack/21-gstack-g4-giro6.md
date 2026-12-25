# G4, sesto giro: gstack `review` completa, tutti gli specialisti (commit fa0a5099, diff da d7b3bbf4)

PR type: mixed (Python, elenco dei lavori GitHub, documenti)

## Verdetto: PULITO. 0 CRITICO, 0 ALTO, 1 MEDIO, 2 BASSO
Le correzioni del giro 5 reggono. `stop_run` è chiusa, e non ho trovato un guscio sbagliato che passi. `genera_stop` è chiusa a metà: accetta ancora i guasti interni del convertitore (M1). In quel caso il guscio non viene scritto, quindi nessuno riceve valori sbagliati.

## Cosa ha verificato / cosa NON ha verificato
**Verificato, con comandi eseguiti da me (file in `/tmp/rev57/gstack/w`):**
- **`prova_classi.py`, 4 errori su 12 rilanciati** sui gusci già fatti: `193:0:swap` 4 `WRONG`, `522:1:swap` 22, `554:1:swap` 11, `193:0:stop` 1. Stessi numeri degli autori.
- **`prova_classi.py` si accorge se si toglie una protezione?** Ho tolto una condizione alla volta da una copia di `fuzz_comb.py`:
  - senza il confronto dell'ultimo valore: `{'order': 4}`, `NOT AS EXPECTED` (giusto);
  - senza il confronto delle righe prima del `force`: `{'stop_run': 1}`, `NOT AS EXPECTED` (giusto);
  - senza il controllo del motivo della fermata: passa lo stesso (B2).
- **Gusci giusti con un `force`:** banco cambiato in modo che il `force` ci sia sempre, su gusci già fatti dagli autori (`/tmp/g3/fz`). 8 banchi finiti (semi 15, 18, 22, 24, 31, 193, 203, 250), tutti `stop_run`, nessun `WRONG`. Altri 3 semi saltati perché il chip è cambiato; poi la corsa è stata tagliata dal limite di tempo.
- **`prova_fnx.sh`:** exit 0, 7 `ok`, 26 secondi. In più 12 chip piccoli con `--fnx` (B1).
- **Sorgenti di Verilator v5.054:** estratti da `V3AstNodeStmt.h`, `V3AstNodeExpr.h` e `V3AstNodeOther.h` i tipi con `isOutputter()` vero o `isPure()` falso, e confrontati con `EFFECTS`.
- **Seme 241** rifatto con il codice di adesso: `genera_stop`, "the wrapper cannot do both".

**NON verificato:**
- Gli altri 8 errori di `prova_classi.py`: ho solo letto le uscite degli autori. La somma torna.
- La prova intera da zero e la corsa su GitHub Actions.
- "1 su 240": ho rifatto solo il seme 241, non gli altri 239.
- Un crash vero di CIRCT: per M1 ho provato i testi dei messaggi, non un crash.
- `genera.py` sui Rocket, `prova_pico.sh` e `rifai_g12.sh` intero (vietati).

## Rilievi

### M1. MEDIO: `genera_stop` accetta ancora i guasti interni del convertitore
**File:** `lab/rtl-fpga/g1-g2/fuzz_comb.py`, riga 316. Accetta qualsiasi messaggio che comincia con `convertitore o FNX-IR: ErroreConversione: `. Il commento (righe 309-311) dice "a construct that the converter names", ma il convertitore usa la stessa eccezione anche per i propri guasti:
- un programma di CIRCT che esce con un errore, crash compreso (`fase1/fnxir/converti.py`, riga 42);
- "errore interno" (riga 386), "simboli interni … ancora usati dopo la pulizia" (riga 1557), "valore … senza definizione nel modulo" (riga 1819);
- "ha cambiato le righe del file" (`g1-g2/programma.py`, riga 80).

**Prova** (`cls.py`, `genera_class(1, messaggio)`):
```
genera_stop | circt-opt è fallito (-11): / Stack dump: ...
genera_stop | circt-verilog è fallito (134): / assertion failed
genera_stop | Q5: controllo senza l'albero di Verilator (errore interno)
genera_stop | simboli interni o percorsi ancora usati dopo la pulizia: [] (S8l)
genera_stop | valore %12 senza definizione nel modulo
genera_stop | G1: togliere full_case/parallel_case ha cambiato le righe del file
```
**Effetto:** `genera_stop` non è fra i difetti (`fuzz_env.py`, riga 513). In un gruppo con altri casi `same`, la prova esce con 0. La frase del giro 5 in `RISULTATI-g4.md` ("accettano solo i motivi scritti in un elenco, tutto il resto è un difetto da guardare") qui non è vera.

**Perché non è ALTO:** il guscio non viene scritto. I `genera_stop` che ho trovato nei riassunti degli autori (semi 16 e 27) sono rifiuti giusti.

**Correzione più piccola:** in `genera_class`, dopo il confronto con `known`, dare `PROOF_STOP` se il messaggio contiene `errore interno`, `è fallito (` con un codice negativo o da 128 in su, `senza definizione nel modulo`, `dopo la pulizia` o `ha cambiato le righe`. Aggiungere due di questi messaggi a `GENERA` in `prova_classi.py`.

### B1. BASSO: `$readmemh`, `$value$plusargs` e `$test$plusargs` passano in silenzio con `--fnx`
**File:** `genera.py`, righe 828-833; `RISULTATI-g4.md`, limite 7, dove ora c'è scritto che conta quello che "legge un file". `$readmemh` legge un file, e in Verilator 5.054 `READMEM` ha `isOutputter()` vero e `isPure()` falso. Il commento dice che resta fuori solo "what only moves a value": non è vero per `READMEM`, né per `VALUEPLUSARGS`, che legge la riga di comando.

**Prova** (`eff.sh`, `eff2.sh`; FNX-IR del chip senza l'istruzione, con `--rapporto` e `--senza-confronto`):
```
readmemh     exit 0    (initial $readmemh)
readmem_edge exit 0    ($readmemh al fronte)
valueplus    exit 0
testplus     exit 0    (if ($test$plusargs("BUG")) q <= 0;)
random, urandom_range, c32, fgetc    exit 1, come previsto
sscanf, time exit 0    (non leggono file)
```
**Perché è BASSO:** senza `--senza-confronto` i due che ho provato si fermano (`readmemh`: "danno valori diversi"; `testplus`: il confronto muore). In `rocket.sv` dei due Rocket queste istruzioni non ci sono.

**Correzione più piccola:** aggiungere `READMEM`, `VALUEPLUSARGS` e `TESTPLUSARGS`. In alternativa scrivere nel commento e nel limite 7 che questi tre restano fuori, e perché.

### B2. BASSO: `prova_classi.py` non prova il controllo del motivo della fermata
**File:** `prova_classi.py`, righe 30 e 62-65; `fuzz_comb.py`, riga 325 (`said`). La fermata senza motivo è messa solo nel seme 193, banco 0, che non ha un `force`: lì basta la mancanza della riga `force` a dare `WRONG`.

**Prova:** tolto `said` dalla riga 327:
```
554:0:before:fnx_n_354: without a defect stop_run; runs with a defect {'WRONG': 1}
193:0:stop: without a defect same; runs with a defect {'WRONG': 1}
every run that differs is WRONG
```
Il codice di adesso è giusto. Manca solo la prova che protegge quella condizione.

**Correzione più piccola:** in `prova_classi.py`, dare a `classify` il testo di un banco con `force` con il messaggio cambiato in "guscio fz: no reason", e chiedere `WRONG`.

## Risposte alle domande
1. **Rilievi di 19 e 20:**

| Rilievo | Stato |
|---|---|
| `stop_run` (19 M1, 20 n. 2) | corretto: servono la riga `force`, il motivo giusto e le righe uguali prima del `force` |
| `genera_stop` (19 M2, 20 n. 1) | corretto per i messaggi segnalati; restano i guasti interni del convertitore (M1) |
| titolo e scambio di righe in `prova_classi.py` (19 B1) | corretto: senza il confronto dell'ultimo valore la prova ora fallisce |
| `classi` su GitHub (19 B2, 20 n. 3) | corretto: `suite classi` in `jobs.txt`; nessun lavoro perso, solo spostati |
| `$c32` come valore (19 B3) | corretto: si ferma |
| dove sono i comandi (19 B4, 20 n. 4) | corretto |

   Non ho trovato difetti nuovi portati dalle correzioni.
2. **Classi:**
   - **`stop_run`:** le righe dall'istante del `force` alla fermata non sono confrontate. È scritto in testa al file. Il `force` c'è in circa un banco su 10, quindi restano gli altri banchi dello stesso chip.
   - **`genera_stop`:** M1. Nasconde un difetto degli strumenti, non un guscio sbagliato.
   - **`same`, `order`, `unstable`:** letti nel codice e provati solo con lo scambio di righe: nessun caso nascosto. `same` chiede righe identiche.
   - **`discard`:** dipende solo dal chip.
   - **Guscio giusto chiamato `WRONG` con un `force`:** non è successo in 8 banchi su 8. I messaggi di `genera.py` per un `force` su un'uscita calcolata, a registro o costante (righe 2025-2033 e 2068-2071) sono tutti riconosciuti.
3. **`prova_classi.py`:** i numeri tornano. 771 + 1 + 2 + 37 = 811 corse; 62 + 1 + 2 + 37 = 102 diverse, tutte `WRONG`; 5 gusci (193, 334, 522, 22, 554). Le 37 corse dello scambio cambiano le righe stampate, non il guscio: lo dice la testa del file, la riga di G3 no. Manca la condizione di B2.
4. **`EFFECTS`:** i 13 tipi nuovi esistono tutti in Verilator 5.054 e la prova passa. Il commento è vero sulla provenienza, non su quello che resta fuori (B1).
5. **Frasi cambiate:** vere quella sui comandi, quella sul seme 241 (non rifatto "su 240") e la riga delle 811 corse. Da correggere "legge un file" (B1) e "tutto il resto è un difetto" (M1). La frase su `--coverage` non l'ho rifatta: segue la prova scritta in 19.

## Liste di gstack
- **Gate edits:** le due classi sono più severe di prima; nessun controllo allentato.
- **Testing, reliability, cross-cutting:** M1, B2. **Maintainability:** B1 (commento). **Targeted (gate):** M1.
- **Security, performance, simplification:** niente di provato.
- **Non applicabili:** API, migrazioni, design, macchine a stati, SQL, LLM.
- **Edge-case audit:** fatto da me, in linea. Nessun altro agente. Non ho lanciato i comandi di gstack che scrivono registri o controllano il contratto della skill, né Codex.
- **Cartella rivista:** nessun file del repo cambiato (`git status` vuoto). Le mie prove possono aver scritto in `lab/rtl-fpga/g1-g2/__pycache__`, che git ignora.
