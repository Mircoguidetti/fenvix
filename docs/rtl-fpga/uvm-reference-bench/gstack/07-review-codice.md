# gstack `review` sul codice del banco UVM di riferimento (24/12/2026)

**Verdetto: NON PULITO. 1 CRITICO, 2 ALTO, 3 MEDIO, 2 BASSO.**
Il banco in sé è buono: sul chip giusto non ha dato falsi errori con il programma vero, vede tutti e sei i guasti, e il programma è giusto
per 6, 22 e 97 core. I problemi gravi sono in `run_all.sh` (si ferma a metà; e se arrivasse in fondo direbbe "tutto bene" anche con tutte
le corse fallite) e nel controllo del traffico, che sul 5×5 non gira mai ma viene stampato come acceso.

Oggetto: `lab/rtl-fpga/uvm-reference-bench/` e `.github/workflows/uvm-reference-bench.yml`, commit `a05b9a82` più le modifiche non ancora
salvate (`run_all.sh` sha256 `f54f2c10984c`, `bench_cfg.svh` `181f87d4d6cb`, `bench_test.svh` `26b2c4585f9a`).

## Cosa ha verificato / cosa NON ha verificato
- **Verificato, con corse mie** (Verilator 5.054, copie in `/tmp/rev-code-gs`): 3×3 e 5×5 con il codice di oggi, ricostruiti con contatori in
  più, e i programmi già pronti (stesso codice, prima dell'ultima modifica); semi 1-5; ritardi della memoria da 0-20 a 0-800 cicli; fermate da 10 a 90%; 1, 2, 3 e 5 giri; guasto 3.
- **Verificato, nei log già presenti in `/home/claude/w/b`:** guasti 0-6 con 1, 2, 4 e 8 agenti sul 3×3.
- **Verificato, con un secondo programma indipendente:** `traffic.S` interpretato istruzione per istruzione in Python con 1, 2, 6, 22, 63, 64,
  65, 96, 97 e 126 core.
- **Verificato, nei log pubblici di GitHub** (corsa 51575572273): lr10 con 1, 8 e 22 agenti dà PASS; nessuna riga di Verilog nei log.
- **NON verificato:** quante finestre di traffico si chiudono su lr10 (il banco non lo stampa); quanto aspetta il canale A dentro lr10; una
  corsa intera di `run_all.sh` dopo le correzioni; corse di ore.

## Problemi

### 1. CRITICO. `run_all.sh` scrive "ALL CHECKS AS EXPECTED" anche se tutte le corse del chip giusto falliscono
`run_all.sh` r. 31 e 32. Confidenza 10/10.
```
31: [ "$(grep -hc '^PASS' "$R/3x3-good.txt")" = 16 ] && [ "$(grep -c '^PASS' "$R/5x5-good.txt")" = 9 ]
32: ! grep -hE '^PASS' ... | grep -vq 'warnings 0 '
```
Con `set -e`, bash **non** si ferma se fallisce la prima parte di `A && B`, né se fallisce un comando con `!` davanti. Quindi il 3×3 e gli
avvisi non sono controllati per niente.

**Prova.** Le righe 30-35 copiate da `run_all.sh`, con file finti: 16 corse 3×3 su 16 FAIL, 9 corse 5×5 con un avviso ciascuna:
```
$ bash tail.sh; echo "exit $?"
ALL CHECKS AS EXPECTED
exit 0
```
**Correzione:** due righe separate per i due conteggi, e un `if` per gli avvisi:
`if grep ... | grep -vq 'warnings 0 '; then echo "silence window too tight"; exit 1; fi`. Provata sugli stessi file: si ferma con exit 1.

### 2. ALTO. `run_all.sh` si ferma sempre alla tabella delle porte, prima di qualsiasi corsa
`run_all.sh` r. 19: `compare_ports.py "$W/3x3" "$W/lr10"`. `compare_ports.py` r. 31 cerca `DIR/DigitalTop.sv`, ma `prepare.sh` lo mette in
`DIR/src/` (e l'originale in `DIR/DigitalTop.before.sv`). Confidenza 10/10.

**Prova.** La corsa vera di oggi, `/home/claude/w/all/run_all.log`, si è fermata lì dopo le tre costruzioni:
`FileNotFoundError: ... '/home/claude/w/all/3x3/DigitalTop.sv'`. In `results/` resta solo un `ports-3x3-lr10.md` vuoto.

Passare `DIR/src` non basta: lì ci sono già le uscite `tileK_tl`, che sono 6 contro 97. Provato: exit 1, 91 porte "DIFFERENT".

**Correzione:** in `compare_ports.py` leggere `DIR/DigitalTop.before.sv` e `DIR/src/TilePRCIDomain.sv`. Provato con questi due file:
exit 0, 0 porte usate dal banco diverse, 6 e 97 core.

### 3. ALTO. Sul 5×5 il controllo 5 (traffico) non gira mai, ma la corsa dice PASS e "traffic on"
`bench_cfg.svh` r. 9 (`window = 50000`), `slave_agent.svh` r. 48-57, `scoreboard.svh` r. 110. Confidenza 10/10.

La prima finestra parte alla prima richiesta (ciclo 27) e si chiude al ciclo 50.027. Le corse 5×5 a 1 giro finiscono prima, e il controllo si
spegne quando arrivano i risultati.

**Prova.** Contatore delle finestre controllate, aggiunto in una copia del banco; 24 agenti (23 fra memoria e core hanno il controllo):

| Corsa | Fine (ciclo) | Finestre controllate per agente | Esito |
| --- | --- | --- | --- |
| 5×5, 1 giro, seme 1 | 47.615 | **0 per tutti e 23** | PASS, "traffic on" |
| 5×5, 1 giro, seme 2 | 50.095 | **0 per tutti e 23** | PASS, "traffic on" |
| 5×5, 1 giro, seme 3 | 47.924 | **0 per tutti e 23** | PASS, "traffic on" |
| 5×5, 3 giri, seme 1 | 127.704 | 2 | PASS |
| 3×3, 1 giro, seme 1 | 58.267 | 1 | PASS |

Contraddice la regola scritta nel banco stesso (`scoreboard.svh` r. 105: "a check that was on and never ran is an error") e la prova 2 del
piano. È nato con il passaggio della finestra da 20.000 a 50.000. **Limite del danno:** un core che non chiede mai niente si vede comunque
(restituzioni a zero, risultato che manca); quello che manca è il controllo "in ogni finestra".

**Correzione:** contare le finestre controllate, stamparle nella riga `[CHECKS]` e dare errore se un agente acceso ne ha zero. Per il 5×5 usare 3
giri (circa 128.000 cicli). Per lr10 (circa 111.500 cicli, finestra 100.000) guardare lo stesso contatore.

### 4. MEDIO. Falso errore di coerenza quando un core perde il blocco mentre la sua richiesta aspetta
`scoreboard.svh` r. 49-50. Confidenza 9/10. La regola "è un errore dichiarare un permesso più alto di quello noto" non vale sul canale A.
Un core con una copia in lettura chiede di scrivere (`Acquire BtoT`); la richiesta è in coda (`TLBuffer_14`); intanto risponde a un `Probe` e
perde la copia; poi parte la vecchia richiesta. È lecito, e la L2 del chip lo prevede: `MSHR.sv` r. 972, con `request_param == 2`, controlla se il
core ha ancora la copia (`meta_hit & (|(meta_clients & req_clientBit))`) e altrimenti risponde come a `NtoT`.

**Prova.** Chip 3×3 giusto, con la sola coda del canale A più lenta (attesa fissa per i `BtoT`, lecita in TileLink) e un programma che prima di
ogni somma atomica legge il blocco (i risultati attesi non cambiano), 5 giri:

| Attesa | Seme | Risultati | Esito del banco |
| --- | --- | --- | --- |
| 0 | 1 | giusti | 0 errori |
| 100 cicli | 1 | giusti | **1 COHERENCE** |
| 300 cicli | 1 | giusti | **14 COHERENCE** |
| 300 cicli | 2 | giusti | **2 COHERENCE** |

Esempio: `core 3, cycle 51499: asks for 80001080 as READ, but had at most NONE`.

**Perché non è ALTO:** con il programma e i chip veri non succede. Misurato su 3×3 e 5×5: 0 `BtoT` nelle corse di `traffic.S` e 0 cicli di attesa
naturale sul canale A. Vuol dire anche che oggi questo ramo non controlla niente.
**Correzione:** togliere il controllo su `ASK` (r. 49-50) e la frase nel piano §3.2. Quello su `GIVE` resta: sul canale C l'ordine è garantito.

### 5. MEDIO. `run_all.sh` conta come "guasto visto" qualsiasi FAIL, anche un programma che non parte
`run_all.sh` r. 34 cerca solo `^FAIL | agents 8 .*+FAULT=[1-6]`. Confidenza 10/10.

**Prova.** `run.sh` con una cartella senza simulatore:
`FAIL | agents 8 | seed 1 | +FAULT=2 | no end | errors ? fatal ? warnings ? | |  | exit 127`; il `grep` di r. 34 lo conta (1).
Il piano (§4.3) chiede errori UVM, e dice quale controllo deve vedere ogni guasto. Oggi i controlli giusti li vedono (tabella sotto), ma se uno si
rompesse lo script non se ne accorgerebbe.

**Correzione:** per ogni guasto chiedere il nome dell'errore nella riga: 1 `TIMEOUT`, 2 `COHERENCE`, 3 `DATA`, 4 `RESULT`, 5 `TRAFFIC`, 6 `PROTOCOL`.

### 6. MEDIO. La riga dei guasti 2 e 5 dice "applied 0 times" anche quando il guasto c'è
`faults.py` r. 38 e 66: i guasti 2 e 5 non aumentano `hits`; `tb.sv` r. 75 e `run.sh` r. 15 stampano il numero nei risultati. Confidenza 10/10.

**Prova.** `3x3f/logs/t6_1_8_1__FAULT_2...log`: `FAULT 2 applied 0 times` con 50 errori COHERENCE. `FAULT_5`: `applied 0 times` con 8 errori.
Con 1 e 2 agenti il guasto 2 dà PASS e "applied 0 times": chi legge crede che il guasto non sia stato messo, invece non è stato visto.

**Correzione:** contare anche questi due (guasto 2: ogni risposta `NtoB` cambiata; guasto 5: 1 se il reset è tenuto), oppure stampare
"not counted".

### 7. BASSO. "Longest silence" non conta il silenzio che ha fatto scattare l'errore
`slave_agent.svh` r. 44 e 54: dopo l'errore `watching` va a 0 e il silenzio non si misura più. **Prova:** 5×5 giusto, `+MEM_LAT=800 +STALL=50`,
finestra di serie: 3 errori `TRAFFIC` ("core 19: no request from cycle 100027 to 150027", 50.000 cicli) ma
`[QUIET] longest silence: ... cores 48102 ... use at least 96204`. Il consiglio è troppo basso: serve più di 100.000.
I 3 falsi errori in sé sono il limite già scritto nel piano (la finestra va scelta per quei ritardi). **Correzione:** nel ramo dell'errore aggiornare
`longest_quiet` con `bif.cycle - last_req`.

### 8. BASSO. Codice che non serve
**Prova** (`grep` su `uvm/` e `*.py`):
- `tl_req.answer` (`slave_agent.svh` r. 10 e 118) si riempie e nessuno lo legge;
- `TILE_W` (`tile_port.py` r. 31) non è usato;
- gli `input` di `clocking cb` (`bench_ifs.sv` r. 15) non sono usati: il driver legge da `mon`;
- `d_denied` e `d_corrupt` in `clocking mon` (r. 22) non sono letti.

**Correzione:** toglierli.

## Le cinque domande
1. **PASS sbagliato?** Sì per il traffico sul 5×5 (n. 3). Se il chip non finisce no: `run.sh` chiede exit 0, 0 errori, 0 fatal e "test finished".
   Guasti con il 3×3 (log presenti, seme 1):

| Guasto | 1 agente | 2 | 4 | 8 |
| --- | --- | --- | --- | --- |
| nessuno | PASS | PASS | PASS | PASS |
| 1 risposta persa | TIMEOUT, TRAFFIC | uguale | uguale | uguale |
| 2 permesso di scrivere | non visto | non visto | COHERENCE | COHERENCE |
| 3 bit nella L2 | non visto | RESULT | RESULT | DATA, RESULT |
| 4 risultato | non visto | RESULT | RESULT | RESULT |
| 5 core fermo | TIMEOUT, TRAFFIC | uguale | uguale | uguale |
| 6 misura sbagliata | non visto | non visto | PROTOCOL | PROTOCOL |

2. **Falsi errori?** Uno nella regola (n. 4), non raggiunto oggi. Nessuno con i ritardi del piano. Cercati e non trovati: ordine nello stesso ciclo
   (domande prima delle risposte), numeri di richiesta riusati, scritture in memoria confrontate in ritardo, fine del test.
3. **Script onesti?** `run.sh` sì. `expose_tiles.py` sì. `compare_ports.py` conta giusto, ma cerca il file sbagliato (n. 2). `run_all.sh` no (n. 1, 2, 5).
   **Il workflow non pubblica Verilog:** nei tre log 0 righe con `assign`, `always @` o `endmodule`.
4. **Programma giusto?** Sì. In 22 corse simulate (10 numeri di core, 2 ordini di esecuzione, 1 e 9 giri) risultati uguali al modello, 0 accessi
   a blocchi privati di altri; 300, 60 e 15 blocchi per core con 6, 22 e 97 core.
5. **Codice in più?** Poco (n. 8).

lr10 su GitHub, seme 1: 1 agente fine al ciclo 111.737, 8 agenti 111.318, 22 agenti PASS; silenzio più lungo con 8 agenti 42.787 (finestra 100.000).

## Passate degli specialisti (fatte da me, una dopo l'altra)
Questa versione della skill ha un solo file in `specialists/` (`cross-cutting.md`): l'ho seguito per intero. Le altre passate chieste da
`--all-specialists` non hanno una lista nella skill, quindi le ho fatte sulle domande del compito.

| Passata | Trovato |
| --- | --- |
| cross-cutting: danni che non si annullano | niente: nessun dato perso, nessuna spesa, nessun Verilog nel log o nel repo |
| cross-cutting: guasti in silenzio, integrazione | n. 1, 2, 3, 5 |
| protocollo e coerenza | n. 4 |
| prove (test) | n. 3, 5, 6 |
| programma di traffico | niente |
| sicurezza del workflow | niente: solo lettura (`contents: read`), righe di errore tagliate a 160 caratteri |
| manutenzione | n. 7, 8 |

## Skill: cosa ho seguito e cosa ho saltato
- **Seguito:** passi 1, 3, 4 (revisione cross-cutting), 5 in sola lettura, 5.8 come rapporto, `gate-integrity.md`.
- **Saltato, manca qui:** programmi `gstack-*` (avvio, `gstack-gate-diff`, `gstack-review-precision gate`, registro, telemetria), `codex`,
  `AskUserQuestion`. Il filtro di precisione l'ho fatto a mano: ogni problema ha riga, prova e corsa.
- **Saltato, per compito:** altri agenti (passate fatte da me); correzioni (passo 5); `greptile-triage.md` (non c'è una pull request).
- **Voce esterna (`edge-case-audit.md`):** non fatta qui, Codex non è installato. Non è coperta da questo rapporto: serve il revisore esterno.

`Pre-Landing Review: 8 issues (3 critical, 5 informational)`. Gate edits: finestra `+WINDOW` alzata da 20.000 a 50.000 (RH-15): il motivo è misurato e
giusto (silenzio di 20.394 cicli sul 5×5, rimisurato), ma spegne il controllo sul 5×5: resta aperto con il n. 3.

Per rifare le prove: `/tmp/rev-code-gs` (`hold.py`, `run.sh`, `tail.sh`, `emu/emu.py`, `logs/`).
