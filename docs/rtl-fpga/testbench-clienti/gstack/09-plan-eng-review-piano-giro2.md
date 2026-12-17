# 09. gstack `plan-eng-review`, giro 2, sulle aggiunte a PIANO-v4 (comando "corri da solo", cocotb, UVM) — 17/12/2026

Bersaglio nominato (eccezione 2 dello scope gate): il diff `cc057aa^..cf90f19` sul ramo `claude/agenti`, cioè le
aggiunte a `docs/rtl-fpga/PIANO-v4.md` dopo le correzioni del giro 1 (fase 3 righe 370-395; fase 5 righe 433-462;
fase 5b righe 464-487). Giro 1: `08-plan-eng-review-piano.md` (R1-R11) più un revisore esterno (1 medio: costi di C6
fuori dai conti; 3 bassi: 0-4 h FPGA della 5b, calendario affermato senza conto, posto delle ore cocotb nel calendario).
Contesto letto per intero: `CLAUDE.md`, `PIANO-v4.md` (601 righe), `STIMA.md` (285 righe), `contratti/ISA.md` (185
righe), `08-plan-eng-review-piano.md`, `lab/rtl-fpga/piano-v4/costi_v4.py`, `costi_v4_awk.sh`,
`risultato_calendario.txt`; in parte: `fase2/NUMERI.md` (righe 18-50), `fase2/PROGETTO-fase2.md` (righe 215-233),
`PIANO-v3.md` r. 159-163, `lab/rtl-fpga/fase2/motore/modello_rif.py` e `test/test_guasti.py` (righe sugli ingressi),
`lab/rtl-fpga/testbench-clienti/velocita.py` e `risultato_velocita.txt`.
Skill: `plan-eng-review` v1.0.0 (gstack 1.111.7.0; aggiornamento 1.112.1.0 disponibile e **non** fatto, come chiesto),
letta per intero: `SKILL.md`, `sections/preamble.md`, `sections/review-sections.md` (righe 1-1788),
`sections/checklist.md`, `sections/manifest.json`. Modo non interattivo: a ogni domanda ho preso la raccomandazione,
segnata **"deciso da Claude, da rivedere"**. Prove solo in `/tmp/pe09/` (`conti.py`, `risultato_conti.txt`, più una
riga `awk` con gli stessi risultati). Nessun file del repo toccato tranne questo rapporto; le correzioni **non** sono
applicate al piano.

## Cosa ha verificato / cosa NON ha verificato

- **Verificato con prove (comandi e risultati nel testo):**
  - somme rifatte in due modi (`/tmp/pe09/conti.py` e `awk`): fase 5 52-87 h, 42-67 h senza C6; fase 5b 26-43 h
    (uguale a STIMA:192); 4 h di f2.6xlarge = 8,90 €; 1-2 sintesi a 16 h = 14,50-29,00 €; C6 su f2.6xlarge
    11,13-22,25 €; tutte giuste;
  - `costi_v4.py` e `costi_v4_awk.sh` rieseguiti: uscite uguali ai file `risultato_costi_v4*.txt` (`diff` vuoto); la
    sezione 7 non cambia con il diff (giusto, perché il diff dice "0 € in più");
  - `velocita.py` rieseguito: uscita uguale a `risultato_velocita.txt`; ogni velocità del diff esiste lì (2,9-3,0 con
    2,89 arrotondato a N = 100 e banco 200 µs; 1,25-2,3; 1,4-2,1; 2,35-2,84); tutti i conti sono su lr10
    (`velocita.py` r. 1 e 8);
  - lo stato di ogni rilievo del giro 1 (tabella sotto) e dei 4 del revisore esterno;
  - ISA v1 contro le parti 1 e 2 (ISA.md r. 54-57, 133-136, 140-142, 154-157); la regola "ingresso non scritto è un
    errore" è nel modello (`modello_rif.py` r. 321-323) e ha un guasto che la prova (`test_guasti.py` r. 55);
  - SoC grande = lr10 su 8 FPGA (PIANO-v4 r. 39, 69; PIANO-v3 r. 161); f2.6xlarge = 1 FPGA (PIANO-v4 r. 186,
    `costi_v4.py` "quota C misura su 1 FPGA f2.6xlarge"); prezzi del listino (`prezzi_price_list_api.csv`:
    f2.6xlarge 1,98 $/h, f2.48xlarge 15,84 $/h);
  - margini del calendario da `risultato_calendario.txt` (F5.2 finisce al 59, F5.3 parte al 72,5; F3.1 → F3.4 0,5 g).
- **NON verificato:** se lo scambio sovrapposto (ISA v2) lascia tornare al ciclo k; se la parola del segnale può viaggiare
  con il DMA dello scambio (la CL non è scritta: `contratti/` non ha `CL.md`); quante delle 40 h di f2.6xlarge e delle
  5 h di f2.48xlarge della prova finale sono libere (il piano non le divide fra i lavori). Sono domande aperte, non
  errori provati.

## Preambolo e avvio

- `gstack-skill-start`: `SKILL_START_PROTO: 1`, `UPGRADE_AVAILABLE 1.111.7.0 1.112.1.0` (**non fatto**), `BRANCH:
  claude/agenti`, `SESSION_KIND: interactive` (trattato come non interattivo per ordine del chiamante), `TELEMETRY:
  off`, `LEARNINGS: 0`, `GSTACK_PLAN_MODE: inactive`, `SESSION_ID: 409-1797511261-3faf296d`, `TEL_START: 1797511261`.
- Blocchi di istruzioni: upgrade-flow (**non fatto**); telemetry-prompt (**non chiesto e non cambiato**: configurazione
  persistente, vietata dal chiamante).
- Brain: "brain unreachable; no cache available". Aside: non installato; nessuna ricerca web serviva (il bersaglio si
  controlla contro file del repo).
- Design doc check: "No design doc found", "No CEO plan found". Offerta di `/office-hours`: saltata (B, deciso da
  Claude, da rivedere: il bersaglio è un diff già approvato da Mirco).
- Learnings: `cross_project_learnings` non impostato; **non cambiato** (configurazione persistente). Ricerca: 0 voci.
- Retrospettiva: `git log -- docs/rtl-fpga/PIANO-v4.md`: 7 commit, nessun revert. `git fetch origin claude/agenti`:
  nessun commit nuovo oltre `cf90f19`; HEAD = `cf90f19`, nessuna modifica locale al piano. Nessun `TODOS.md`.
- Decisioni vincolanti (`gstack-decision-search`): una sola, CEO review HOLD SCOPE su STIMA; nessun contrasto.
- Compiti di prima (`gstack-tasks prior`): `PRIOR_TASKS: none`.

## Stato dei rilievi del giro 1

| Rilievo giro 1 | Correzione in `cf90f19` | Esito |
| --- | --- | --- |
| R1 ALTO comando nel core impossibile su 8 FPGA | parte 1 nel runtime host (fase 4), parte 2 nel core solo per 1 FPGA (r. 377-389) | corretto; restano G2-R2 (velocità) e G2-R5 (parola "scambi tenuti fermi") |
| R2 MEDIO padrone di ISA e modello C++ | r. 387: il cambio lo fa il padrone dell'ISA | **a metà**: r. 389 fa ancora cambiare il modello C++ alla fase 3 (G2-R4) |
| R3 MEDIO ISA v2 | r. 390 e r. 461-462 | corretto |
| R4 MEDIO totale 5b | 26-43 h, riga FPGA fuori (r. 479-480) | corretto |
| R5 MEDIO soldi fuori dalla sezione 7 | C6 "dentro le 40 h di f2.6xlarge, 0 €" (r. 448); piano B "fuori dalla riserva" (r. 395) | **a metà**: C6 è prezzata su una macchina da 1 FPGA ma prova il SoC grande (G2-R1); il piano B esce dalla definizione di riserva (G2-R8) |
| R6 MEDIO 5b fuori dal meccanismo | sì di Mirco, thread suo, più clock (r. 469-471) | **a metà**: lista dei thread, tabella 3 e sezione 9 senza 5b (G2-R7) |
| R7 BASSO 33,5 g | "26 g del piano più 7,5 g di un memo" (r. 456) | corretto (PROGETTO-fase2 r. 229-231) |
| R8 MEDIO ordine dei passi | r. 451-453 | corretto l'ordine; la frase sul margine è contraddetta dal piano stesso (G2-R3) |
| R9 BASSO frase del perché, C/DPI | r. 372-375 | corretto |
| R10 BASSO piano B senza scenario | "nel test lungo senza banco" (r. 393) | etichetta corretta; il numero è attribuito alla parte sbagliata (G2-R2) |
| R11 BASSO prove senza casi | r. 388 | **a metà**: manca il caso "segnale su un'altra FPGA" chiesto dal giro 1 (G2-R6) |
| Revisore esterno: costi di C6 fuori dai conti (medio) | C6 a 0 € dentro le 40 h | vedi G2-R1 |
| Revisore esterno: 0-4 h FPGA della 5b (basso) | "fino a 4 h di f2.6xlarge = 0-8,90 €, da chiedere" | conto giusto; stessa questione di macchina di G2-R1 |
| Revisore esterno: calendario affermato senza conto (basso) | "Al ritmo del piano ... stanno nel margine (STIMATO)" | ancora senza programma, e il conto con il rapporto del piano dice il contrario (G2-R3) |
| Revisore esterno: posto delle ore cocotb (basso) | ordine scritto (r. 451-453) | corretto |

## Step 0. Scope Challenge

### A. Valutazione

- **Cosa esiste già:** STIMA §2-§5, `velocita.py`, `costi_v4.py`, `calendario.py`; `modello_rif.py` (regola degli
  ingressi, r. 321-323) e il guasto che la prova (`test_guasti.py` r. 55); `libmotore.so` e `motore.cpp` (fase 2).
- **Cambi minimi:** tutte le correzioni sotto sono testo del piano, più una riga in `costi_v4.py` (+ awk) se si sceglie
  di contare le ore nuove.
- **Complessità:** 1 file cambiato nel diff, 0 classi o servizi nuovi (il piano propone il guscio e il giro nel
  runtime): sotto la soglia (8 file / 2 servizi). B saltato.
- **Search check:** nessuno schema nuovo da cercare in rete; "Search unavailable" non serve.
- **TODOS:** nessun `TODOS.md`. **Distribuzione:** nessun artefatto.

**Tabella delle premesse:**

| Premessa | Affermazione nel diff | Ricevuta | Esito |
| --- | --- | --- | --- |
| P1 | su 8 FPGA il giro sta nel runtime host | ISA.md:56-57, 135, 141-142 | vero |
| P2 | "con gli scambi e gli ingressi tenuti fermi" | ISA.md:133-135 (ogni casella scritta una volta per Vcycle, valori nuovi) | **falso alla lettera** per gli scambi (G2-R5) |
| P3 | ogni 100 cicli il 3× su lr10 resta 2,9-3,0× | `risultato_velocita.txt` N=100 | vero solo senza viaggio in più per ciclo (G2-R2) |
| P4 | piano B: perdere la parte 2 dà 2,35-2,84× | velocita.py: conti solo su lr10, dove la parte 2 non esiste | **attribuito male** (G2-R2) |
| P5 | la fase 3 non tocca il modello della fase 2 (r. 387) | r. 389: la parte 2 cambia "il modello C++"; r. 246, 256; `fase2/modello/motore.cpp` | **contraddetto** (G2-R4) |
| P6 | C6: 5-10 h di f2.6xlarge, prove sul SoC grande, 0 € | r. 39, 69, 424; PIANO-v3:161; r. 186 | **impossibile**: SoC grande su 8 FPGA (G2-R1) |
| P7 | 42-67 h nel margine della fase 5 "al ritmo del piano" | r. 455-456; PROGETTO-fase2:231; `risultato_calendario.txt` | **falso** con il rapporto del piano (G2-R3) |
| P8 | fase 5 52-87 h, 5b 26-43 h, 8,90 €, 14,50-29 € | `conti.py` + awk | vero |
| P9 | 2 su 19, 15 su 19, U0-U5, piani B 5b | STIMA:77-78, 188-191, 203-211 | vero |
| P10 | piano B fase 3 "fuori dalla riserva" | r. 519 "somma delle voci a pagamento"; `costi_v4.py` r. 37-42 | contraddice la sezione 7 (G2-R8) |
| P11 | parte 2 "passa nelle 30 sintesi già in piano" | r. 358; F3.1 prima di F3.4 | vero |

`unverified=0`.

REALITY: premise-table finding 11 premesse, 7 false o in contrasto (P2-P7, P10), unverified=0 docs/rtl-fpga/PIANO-v4.md:448
REALITY: already-done pass git fetch origin claude/agenti: nessun commit dopo cf90f19; HEAD = cf90f19 docs/rtl-fpga/PIANO-v4.md:370
REALITY: surface-check pass nessun comando o flag nuovo; file citati esistono (velocita.py, PROGETTO-fase2.md, modello_rif.py, motore.cpp) lab/rtl-fpga/testbench-clienti/velocita.py:1
REALITY: binding-decisions pass una decisione (CEO HOLD SCOPE su STIMA), rispettata; sì di Mirco del 17/12 riportato docs/rtl-fpga/PIANO-v4.md:370
REALITY: numbers finding somme giuste; C6 prezzata su f2.6xlarge per prove su 8 FPGA; margine della fase 5 contraddetto dal rapporto del piano docs/rtl-fpga/PIANO-v4.md:453
REALITY: deferred-asks pass nessuna issue collegata; gli 11 rilievi del giro 1 e i 4 del revisore esterno hanno tutti una risposta nel diff (6 a metà, vedi tabella) docs/rtl-fpga/PIANO-v4.md:377
REALITY: pr-count pass nessuna PR: commit diretti sul ramo claude/agenti docs/rtl-fpga/PIANO-v4.md:1

### B. Selettori di complessità

Saltato: 1 file, 0 servizi nuovi.

### C. Rilievi dello Step 0

Nessun rilievo di ambito. Risultato: **scope accepted as-is**.

## 1. Architettura

`[CRITICAL] (confidence: 8/10) docs/rtl-fpga/PIANO-v4.md:448 — G2-R1`
`[INFORMATIONAL] (confidence: 8/10) docs/rtl-fpga/PIANO-v4.md:373-374, 392-393 — G2-R2`
`[INFORMATIONAL] (confidence: 9/10) docs/rtl-fpga/PIANO-v4.md:387, 389 — G2-R4`
`[INFORMATIONAL] (confidence: 8/10) docs/rtl-fpga/PIANO-v4.md:380-381 — G2-R5`
`[INFORMATIONAL] (confidence: 8/10) docs/rtl-fpga/PIANO-v4.md:399-406, 117 — G2-R7`

**Due forme (design-twice).** Il giro 1 ha già confrontato le due forme (comando nel core contro giro nel runtime host)
e il diff ha preso la raccomandazione (forma 2 per F > 1, forma 1 solo per F = 1). Una terza forma, da segnare: per
la parte 1 non serve cambiare l'ISA, perché l'host può riscrivere gli stessi ingressi a ogni Vcycle (ISA.md:141-142 resta
com'è); il cambio della regola serve solo alla parte 2 (core che va da solo) o per risparmiare la scrittura degli
ingressi. Non è un errore: la riga r. 387 resta valida, ma può essere legata solo alla parte 2. Bandiere rosse: (5)
proprietà divisa sul modello C++ (G2-R4); (8) lista tenuta a mano: il lavoro della parte 1 è scritto nella fase 3 ma
appartiene alla tabella della fase 4 (G2-R7). Le altre 6 non si applicano a un testo di piano.

Dispositions: G2-R1, R2, R4, R5, R7 accettati (D1, D2, D4, D5, D7), deciso da Claude, da rivedere; correzioni **non
applicate** (divieto di toccare il piano).

## 2. Qualità (fedeltà a STIMA, somme, euro, coerenza)

`[INFORMATIONAL] (confidence: 8/10) docs/rtl-fpga/PIANO-v4.md:453 — G2-R3`
`[INFORMATIONAL] (confidence: 8/10) docs/rtl-fpga/PIANO-v4.md:395 — G2-R8`
`[INFORMATIONAL] (confidence: 8/10) docs/rtl-fpga/testbench-clienti/STIMA.md:141-143, 164, 175-176, 222 — G2-R9`

Somme ed euro: tutte giuste (sopra). Codice condiviso: nessuna estrazione nuova da proporre.

Dispositions: G2-R3, R8, R9 accettati (D3, D8, D9), deciso da Claude, da rivedere.

## 3. Test

Framework: nessuna sezione `## Testing` in CLAUDE.md; prove Python in `lab/rtl-fpga/fase2/motore/test/`. Il bersaglio è
un piano: le prove sono proposte.

```
PERCORSI PROPOSTI                                         FLUSSI DEL CLIENTE
[+] Parte 1: giro nel runtime host (fase 4)               [+] Banco cocotb sul guscio
  ├── [★★★ PROPOSTO] N cicli = N Vcycle uno alla volta      ├── [★★ PROPOSTO] K2: attese di fronte/tempo/ReadOnly
  ├── [★★ PROPOSTO] fermata al ciclo giusto                 ├── [★★ PROPOSTO] C6: banco che aspetta → giro
  ├── [★★ PROPOSTO] segnale che non cambia mai              └── [GAP] C6 sul SoC grande: su quale macchina (G2-R1)
  ├── [★★ PROPOSTO] N = 0, N = 1, cambio al primo ciclo   [+] Banco UVM sul guscio (5b)
  ├── [★★★ PROPOSTO] non regressione, giro spento           ├── [★★ PROPOSTO] U5: stesso esito e copertura
  ├── [GAP] segnale letto dal padrone, non da una copia     └── [GAP] backdoor U3 / force-release (piano B scritto)
  └── [GAP] segnale largo più parole / più core
[+] Regola ISA (ingressi tenuti)
  └── [GAP] fuori dal giro "ingresso non scritto" resta errore (guasto test_guasti.py:55)
[+] Parte 2: core (1 FPGA): [★★ PROPOSTO] "stesse prove su 1 FPGA"
COPERTURA (proposta): 9/13 percorsi con prova scritta nel piano | GAP: 4 (0 E2E browser, 0 eval)
```

`[INFORMATIONAL] (confidence: 8/10) docs/rtl-fpga/PIANO-v4.md:387-388 — G2-R6`

Regola di regressione: la regola nuova degli ingressi indebolisce un controllo stretto dell'ISA ("mai un risultato
sbagliato in silenzio", ISA.md:58-59) che oggi ha un guasto di prova; il comportamento da proteggere è "fuori dal giro,
un ingresso non scritto è ancora un errore" (parte di G2-R6).

Artefatto del Test Plan: `/root/.gstack/projects/Mircoguidetti-fenvix/root-claude-agenti-eng-review-test-plan-20261217-124623.md`.

Dispositions: G2-R6 accettato (D6), deciso da Claude, da rivedere.

## 4. Prestazioni

Nessun rilievo oltre a G2-R2 (la velocità della parte 1 su lr10). Scala: un Vcycle di lr10 = 35,97 µs
(`velocita.py`), viaggio 2-10 µs (STIMATO).

## Rilievi (voto, prova, correzione)

Scala del CLAUDE.md. Ogni rilievo ha la prova.

**G2-R1 — ALTO. C6 prova il SoC grande su una macchina con 1 FPGA: lo "0 € in più" e il ripiego "11-22 €" sono
prezzati sulla macchina sbagliata.**
- Prova. PIANO-v4:448: "C6: ... prove sul SoC grande | 10-20 h | le 5-10 h di f2.6xlarge stanno dentro le 40 h già
  previste per la prova finale ... 0 € in più ... (se non bastano, 11-22 € in più)". Il SoC grande è lr10 sulle 8 FPGA:
  r. 39 ("SoC Rocket grande di riferimento (lr10)"), r. 69 ("la prova è sul SoC grande sulle 8 FPGA"), PIANO-v3:161
  ("lr10 sulle 8 FPGA"). La f2.6xlarge ha 1 FPGA (r. 186; `costi_v4.py`: "quota C misura su 1 FPGA f2.6xlarge"); le 8
  FPGA sono la f2.48xlarge, di cui la fase 5 ha solo 5 h (r. 424, `costi_v4.py` r. 25). Conto (`/tmp/pe09/conti.py`,
  rifatto in `awk`): 5-10 h di f2.48xlarge = 89,01-178,03 €; la fase 5 passerebbe da 178,03 € a 267,04-356,05 €, sopra
  il suo tetto di 293,74 € nel caso alto. Lo stesso errore è in STIMA §3, riga C6 (STIMA:164), da cui il piano lo
  prende. La riga della 5b (r. 480, "fino a 4 h di f2.6xlarge = 0-8,90 €") ha lo stesso dubbio: se le prove sono su
  lr10 (la velocità 1,4-2,1× della 5b è su lr10), 4 h di f2.48xlarge = 71,21 €.
- Correzione: dividere C6 in (a) prove del guscio con il giro su 1 FPGA (PicoRV32, Rocket piccolo) dentro le 40 h di
  f2.6xlarge, e (b) prove sul SoC grande dentro le 5 h di f2.48xlarge della prova finale, deciso da Claude, da rivedere;
  se non bastano, "X h di f2.48xlarge a 17,80 €/h", da chiedere a Mirco e da mettere in `costi_v4.py` e
  `costi_v4_awk.sh`. Nella 5b scrivere su quale macchina e quale chip girano le 0-4 h. Segnare in STIMA:164 che il
  prezzo di C6 è superato.

**G2-R2 — MEDIO. Su lr10 esiste solo la parte 1, e il piano le dà due velocità diverse.**
- Prova. PIANO-v4:382-383: la parte 2 è "solo per 1 FPGA"; quindi su lr10 (8 FPGA) il giro è sempre la parte 1.
  PIANO-v4:373-374: "il 3× su lr10 resta 2,9-3,0×, ma solo se fra due interventi il motore va avanti senza Python e
  senza fermarsi". PIANO-v4:392-393: "se la parte 2 non entra nel core ... resta solo la parte 1: ... 2,35-2,84× nel
  test lungo senza banco". `velocita.py` r. 1 e 8: tutti i conti sono su lr10; la riga 2,84/2,35 è "il runtime in C fa
  N=1 viaggi", cioè un viaggio in più per ciclo (107,87 / (35,97 + 2) = 2,84; / (35,97 + 10) = 2,35, conto rifatto).
  Quindi il piano dice insieme che su lr10 la sola parte 1 dà 2,9-3,0× (r. 373) e 2,35-2,84× (r. 393). Il piano B
  della parte 2 non ha un numero suo: per 1 FPGA `velocita.py` non ha conti.
- Correzione: (a) nella frase di r. 372-375: "su lr10 il giro è nel runtime host: resta 2,9-3,0× se la lettura del
  segnale e gli ingressi viaggiano con lo scambio che l'host fa già a ogni Vcycle (NON VERIFICATO, si sa con la CL);
  se servono un viaggio in più per ciclo, 2,35-2,84× (STIMATO, `velocita.py`)"; (b) nel piano B della parte 2: "su 1
  FPGA un viaggio host-FPGA per ciclo; nessun numero (velocità solo su lr10)".

**G2-R3 — MEDIO. "Al ritmo del piano le 42-67 h stanno nel margine della fase 5" è contraddetto dal rapporto che il
piano scrive due righe sotto.**
- Prova. PIANO-v4:453 e 455-456: i giorni del piano "contano con un altro ritmo (fase 2: 26 g del piano più 7,5 g di un
  memo per circa 66 h)", cioè 33,5 / 66 = 0,508 g del piano per ora. Con questo rapporto 42-67 h = 21,3-34,0 g del
  piano (`/tmp/pe09/conti.py`, rifatto con `awk`). Il margine fra la fine di F5.2 (g 59) e l'inizio di F5.3 (g 72,5) è
  13,5 g (`risultato_calendario.txt`), e F5.3 è sul cammino critico (stesso file, riga `cammino_critico`): G1-K2, messi
  "prima della prova finale" nello stesso thread (r. 452), sposterebbero la fine di 7,8-20,5 g. Con il ritmo vero della
  fase 2 (66 h in "circa 3-4 giorni di calendario", PROGETTO-fase2:231) le 42-67 h sono 1,9-4,1 giorni e stanno nel
  margine. Lo stesso vale per le altre ore nuove: parte 2 (6-10 h = 3,0-5,1 g del piano) dentro F3.1, che ha 0,5 g di
  margine prima di F3.4 (cammino critico); regola ISA (2-3 h) nella fase 2, tutta sul cammino critico. Il CLAUDE.md
  chiede ogni calcolo in un programma salvato e rifatto in un secondo modo: questa frase non ne ha.
- Correzione: scrivere il conto con i due ritmi (rapporto del piano e ritmo misurato in fase 2), in un programma
  salvato in `lab/rtl-fpga/piano-v4/` con il secondo modo, e dire quale vale; se vale il rapporto del piano, dire che
  "il calendario non cambia" è la decisione di Mirco (ordine dei passi) e che le ore nuove stanno su lavori del cammino
  critico, con i giorni che sposterebbero.

**G2-R4 — MEDIO. La parte 2 fa cambiare il modello C++ della fase 2 alla fase 3, contro la riga sopra.**
- Prova. PIANO-v4:389: "Parte 2: contatore e confronto nel core RTL e nel modello C++ ... dentro il 'Core in RTL provato
  con Verilator'" (lavoro della fase 3, r. 355). PIANO-v4:387: "chi fa la fase 3 non tocca l'ISA né il modello della
  fase 2". Il modello C++ è della fase 2 (r. 246, 256; `lab/rtl-fpga/fase2/modello/motore.cpp`); r. 124-126: "Ogni fase
  scrive solo nelle sue cartelle". La correzione R2 del giro 1 è applicata alla riga dell'ISA ma non a questa.
- Correzione: "la parte nel modello C++ la fa il padrone (fase 2 finché è aperta, poi il lavoro dello scambio
  sovrapposto), su richiesta della fase 3, con un'opzione spenta per difetto come in r. 296-297; la fase 3 scrive solo
  il core RTL e le sue prove".

**G2-R5 — BASSO. "Con gli scambi e gli ingressi tenuti fermi" letto alla lettera rompe la simulazione.**
- Prova. PIANO-v4:380-381: "un giro di N Vcycle con gli scambi e gli ingressi tenuti fermi". ISA.md:133-135: "Ogni
  casella si scrive esattamente una volta per Vcycle ... L'host consegna tutti i valori fra due Vcycle": gli scambi
  portano lo stato fra le FPGA e cambiano a ogni Vcycle; tenerli fermi dà un risultato sbagliato. La prova "N cicli
  uguali a N Vcycle chiamati uno alla volta" (r. 388) lo prenderebbe, quindi non è silenzioso.
- Correzione: "con gli scambi consegnati a ogni Vcycle come oggi e gli ingressi tenuti fermi".

**G2-R6 — BASSO. Le prove del giro non hanno tre casi: segnale dal padrone, segnale di più parole, regola stretta fuori
dal giro.**
- Prova. PIANO-v4:388 elenca i casi; manca "segnale su un'altra FPGA", che il giro 1 chiedeva (08, R11). ISA.md:154-157:
  un registro usato in più FPGA ha un padrone e delle copie, e "prima dello scambio una copia vale ancora R_k": se il
  runtime legge il segnale da una copia, si ferma un ciclo dopo senza errore. ISA.md:146: un valore largo w occupa
  ⌈w/16⌉ parole, anche su core diversi (r. 149). La regola nuova (r. 387) indebolisce "un ingresso non scritto è un
  errore" (ISA.md:142), oggi nel modello (`modello_rif.py` r. 321-323) e provata da un guasto (`test_guasti.py` r. 55,
  "ingressi non scritti accettati").
- Correzione: aggiungere a r. 387-388: "segnale letto dal posto padrone, prova con il segnale su un'altra FPGA; segnale
  di più parole; fuori dal giro un ingresso non scritto resta un errore (il guasto di `test_guasti.py` resta preso)".
  Nessuna ora in più (stanno nelle 2-3 h e 6-10 h).

**G2-R7 — BASSO. I lavori nuovi non sono nelle tabelle delle fasi che li fanno.**
- Prova. La parte 1 è "dentro il runtime host della fase 4" (r. 388), ma la tabella della fase 4 (r. 399-406) non la
  nomina; la regola ISA la fa la fase 2 (r. 387), ma la tabella della fase 2 (r. 249-258) non la nomina; la 5b ha "un
  thread suo" (r. 470) ma la lista dei thread (r. 117: "fase 0, 1, 2, 3a, 3, 4, 5, 6"), la tabella 3 (r. 51-72) e la
  sezione 9 (r. 540-557) non la nominano (`grep -n "5b"`: solo r. 436, 464, 471). Sezione 5: "Ogni thread lavora solo
  sulla sua fase" (r. 117): il thread della fase 4 cerca il suo lavoro nella sua sezione. È la correzione R6 del giro 1
  applicata a metà.
- Correzione: una riga di rimando nella tabella della fase 4 ("parte 1 del giro 'corri da solo', 6-10 h, vedi fase
  3") e nella fase 2 ("regola ISA degli ingressi tenuti, 2-3 h, su richiesta della fase 3"); 5b nella lista dei thread,
  una riga in tabella 3 (aspetta fine fase 4, guscio della fase 5, più clock) e una voce nella sezione 9 (sì alla 5b e
  alla stima dei più clock).

**G2-R8 — BASSO. Il piano B della fase 3 è "fuori dalla riserva", ma la sezione 7 dice che la riserva è la somma delle
voci a pagamento delle catene.**
- Prova. PIANO-v4:395: "1-2 sintesi sue, 14,50-29 € ... come voce di catena da chiedere a Mirco, fuori dalla riserva".
  PIANO-v4:519: "Riserva per le catene (somma delle voci a pagamento, supporto AWS compreso)"; `costi_v4.py` r. 37-42
  non ha questa voce. Con la voce: 2 sintesi × 16 h di m7i.4xlarge = 29,00 €, riserva 965,12 €, tetto 3.847,16 €
  (`/tmp/pe09`, conto in Python). In alternativa sta nel tetto della fase 3 (713,80 − 441,67 = 272,13 € di margine).
- Correzione: aggiungere "fase3 piano B comando 2 sintesi x 16 h" a `costi_v4.py` e `costi_v4_awk.sh` e aggiornare
  r. 20 e 519-521; oppure scrivere "si paga dal tetto della fase 3 (272,13 € di margine), con il sì di Mirco".

**G2-R9 — BASSO. STIMA dice ancora il contrario del piano su comando e C6, e il piano la cita come base.**
- Prova. Il piano dice "Base: STIMA.md §2" (r. 370-371) e "§3" (r. 433). STIMA:141-143: il comando "è un requisito
  nuovo da scrivere nel progetto del core RTL prima della fase 3 (piccolo: un contatore e un confronto)"; STIMA:164:
  C6 "il comando entra nel core già dal progetto della fase 3 ... 11-22 €"; STIMA:175-176: piano B "+4-6 h nel
  runtime"; STIMA:222, 224: comando nel core, C6 11-22 €. Il piano ora dice runtime host per F > 1, 6-10 h, C6 0 €.
  Chi legge la base trova numeri e strada diversi, senza un rimando.
- Correzione: una nota in cima a STIMA ("Cosa ha verificato") che §2 r. 141-143, §3 C6 e piano B, §5 righe del comando e
  di C6 sono superati da PIANO-v4 (`cf90f19`, revisione 08), oppure nel piano una riga "dove il piano cambia STIMA".

**Note che non sono rilievi:**
- Per la parte 1 il cambio dell'ISA non è obbligatorio: l'host può riscrivere gli stessi ingressi (vedi Architettura).
- "Vale solo per chip con un clock" (r. 437-438) e "2 su 19" (r. 438): giusti (STIMA:21, 78).
- 5b piano B "dopo la fase 6" contro STIMA §4 "dopo la fase 4": già discusso al giro 1, nessun errore nuovo.

## NOT in scope

- Riscrivere il calendario: Mirco ha deciso che non cambia; qui si chiede solo che il conto sia scritto (G2-R3).
- Dividere le 40 h di f2.6xlarge e le 5 h di f2.48xlarge della prova finale fra DPI, riscv-tests e C6: lavoro della fase 5.
- Stimare il ritorno al ciclo k con l'ISA v2: dichiarato "da stimare con l'ISA v2" (r. 390), giusto così.

## What already exists

- `velocita.py`, `costi_v4.py`, `calendario.py` con i secondi modi: riusati per i conti, non rifatti.
- `modello_rif.py` r. 321-323 e `test_guasti.py` r. 55: la regola degli ingressi e la sua prova, da tenere fuori dal giro.
- Regola dei contratti (r. 124-129) ed eccezione dello scambio sovrapposto (r. 294-302): il modello da usare per G2-R4.

## Diagrammi

```
lr10 (8 FPGA), parte 1, a ogni Vcycle del giro:
FPGA x8 --fine Vcycle--> host: legge caselle XSEND (già oggi, dentro i 35,97 µs)
                         host: legge la parola del segnale dal PADRONE   <-- con lo scambio? (G2-R2: 3,0× o 2,35-2,84×)
                         host: consegna XSEND (valori NUOVI, G2-R5)
                         host: ingressi tenuti (regola nuova, solo nel giro; fuori resta errore, G2-R6)
                         segnale cambiato o k = N --> torna al banco
1 FPGA, parte 2: il core conta e confronta; l'host non entra fino alla fermata
```

## Failure modes

| Percorso nuovo | Guasto realistico | Prova o gestione nel piano | Visibile? |
| --- | --- | --- | --- |
| parte 1, segnale letto da una copia | fermata un ciclo dopo | nessuna (G2-R6) | **silenzioso** |
| parte 1, scambi tenuti fermi (lettura alla lettera) | stato sbagliato | prova "N cicli = N Vcycle" | visibile |
| regola degli ingressi tenuti sempre attiva | ingresso dimenticato dall'host usato vecchio | nessuna (G2-R6) | **silenzioso** |
| C6 sul SoC grande | ore di f2.48xlarge non previste | nessuna (G2-R1) | visibile (costo), non silenzioso |
| ISA v2 | fermata a k+1 | r. 390 (tornare a k o dirlo) | visibile se fatto |

Gap critici: 2 (segnale da una copia; regola degli ingressi fuori dal giro), coperti dalla correzione di G2-R6.

## Worktree parallelization strategy

Sequential implementation, no parallelization opportunity (un solo file di piano, più `costi_v4.py` se si sceglie G2-R1b/R8).

## Implementation Tasks

Earlier lists: `PRIOR_TASKS: none` (la lista T1-T10 del giro 1 è nel rapporto 08 ed è stata applicata in `cf90f19`,
in parte: vedi la tabella dello stato).

- [ ] **T1 (P1, human: ~1h / CC: ~15min)** — PIANO-v4 fase 5 e 5b — C6 diviso fra 1 FPGA (f2.6xlarge) e SoC grande (f2.48xlarge); macchina della 5b; nota in STIMA:164
  - Surfaced by: Architettura — G2-R1
  - Files: `docs/rtl-fpga/PIANO-v4.md:448, 480`; se servono ore nuove `lab/rtl-fpga/piano-v4/costi_v4.py`, `costi_v4_awk.sh`
  - Verify: `python3 /tmp/pe09/conti.py`; le due uscite di `costi_v4*` uguali
- [ ] **T2 (P2, human: ~20min / CC: ~5min)** — PIANO-v4 fase 3 — velocità della parte 1 su lr10 con la condizione; piano B della parte 2 senza numero di lr10
  - Surfaced by: Architettura — G2-R2
  - Files: `docs/rtl-fpga/PIANO-v4.md:372-375, 392-393`
  - Verify: `risultato_velocita.txt`
- [ ] **T3 (P2, human: ~1h / CC: ~15min)** — calendario — conto delle ore nuove con i due ritmi, in un programma salvato con secondo modo
  - Surfaced by: Qualità — G2-R3
  - Files: `docs/rtl-fpga/PIANO-v4.md:453`, `lab/rtl-fpga/piano-v4/` (programma nuovo)
  - Verify: le due uscite uguali; margini da `risultato_calendario.txt`
- [ ] **T4 (P2, human: ~10min / CC: ~2min)** — PIANO-v4 fase 3 — modello C++ al padrone
  - Surfaced by: Architettura — G2-R4
  - Files: `docs/rtl-fpga/PIANO-v4.md:389`
  - Verify: confronto con r. 124-126, 294-302
- [ ] **T5 (P3, human: ~5min / CC: ~1min)** — PIANO-v4 fase 3 — "scambi consegnati a ogni Vcycle"
  - Surfaced by: Architettura — G2-R5
  - Files: `docs/rtl-fpga/PIANO-v4.md:380-381`
  - Verify: ISA.md:133-135
- [ ] **T6 (P3, human: ~10min / CC: ~2min)** — PIANO-v4 fase 3 — tre casi di prova
  - Surfaced by: Test — G2-R6
  - Files: `docs/rtl-fpga/PIANO-v4.md:387-388`
  - Verify: ISA.md:142, 146, 154-157; `test_guasti.py:55`
- [ ] **T7 (P3, human: ~20min / CC: ~5min)** — PIANO-v4 fasi 2, 4, 5b, sezioni 3, 5, 9 — righe di rimando
  - Surfaced by: Architettura — G2-R7
  - Files: `docs/rtl-fpga/PIANO-v4.md`
  - Verify: `grep -n "5b\|corri da solo" docs/rtl-fpga/PIANO-v4.md`
- [ ] **T8 (P3, human: ~20min / CC: ~5min)** — costi — piano B della fase 3 nella riserva o nel tetto della fase 3
  - Surfaced by: Qualità — G2-R8
  - Files: `docs/rtl-fpga/PIANO-v4.md:395, 519-521`, `costi_v4.py`, `costi_v4_awk.sh`
  - Verify: le due uscite uguali (riserva 965,12 €, tetto 3.847,16 € se dentro)
- [ ] **T9 (P3, human: ~10min / CC: ~2min)** — STIMA — nota "superato da PIANO-v4" sulle righe del comando e di C6
  - Surfaced by: Qualità — G2-R9
  - Files: `docs/rtl-fpga/testbench-clienti/STIMA.md`
  - Verify: rilettura STIMA:141-143, 164, 175-176, 222-224

Stima degli sforzi: lavoro di testo e di calcolo, rapporto umano/CC circa 4-6×. JSONL per `/autoplan`: non scritto
(scriverebbe in `.gstack/tmp` nel repo; il chiamante vieta file nel repo oltre al rapporto) — **not persisted**.

## Outside Voice

Preflight: `codex_reviews` non impostato (non disabilitato), `codex` non installato → `CODEX_MODE: not_installed`.
Native fallback: richiede il tipo di agente Plan, TaskStop e i compiti in sottofondo; **questa sessione non offre lo
strumento Agent**. "Outside voice unavailable: codex not_installed; Plan agent type not offered. Fix: install Codex or
run where the Agent tool is offered. Continuing to planning decisions and Approval readiness. (OUTSIDE_VOICE_UNAVAILABLE)"
Registrato con `gstack-review-log` come `unavailable`. **Per la regola del CLAUDE.md il revisore esterno (un'altra
istanza di Claude con solo i file e la domanda) va lanciato dal chiamante:** questo rapporto non lo sostituisce.

## TODOS.md

Nessun `TODOS.md` nel repo; nessun TODO proposto (tutte le correzioni sono testo del piano e dei conti: T1-T9).

## Decision ledger

Modo non interattivo: ogni domanda preparata con la raccomandazione e decisa così, **"deciso da Claude, da rivedere"**.
Per ogni D: A) correggere come scritto nel rilievo; B) lasciare il testo; raccomandazione A perché il rilievo ha la
prova. Griglia: una riga per decisione (scelta indipendente), valore attuale = testo di `cf90f19`.

| ID | Rilievo | Plan baseline | Scelta | Accepted scope |
| --- | --- | --- | --- | --- |
| D1 | G2-R1 ALTO | C6 su f2.6xlarge, 0 € | A (deciso da Claude, da rivedere) | correzione G2-R1, da applicare dal chiamante |
| D2 | G2-R2 MEDIO | 2,9-3,0 e 2,35-2,84 per la stessa parte 1 | A | correzione G2-R2 |
| D3 | G2-R3 MEDIO | margine affermato senza conto | A | correzione G2-R3 |
| D4 | G2-R4 MEDIO | fase 3 cambia il modello C++ | A | correzione G2-R4 |
| D5 | G2-R5 BASSO | scambi "tenuti fermi" | A | correzione G2-R5 |
| D6 | G2-R6 BASSO | tre casi di prova mancanti | A | correzione G2-R6 |
| D7 | G2-R7 BASSO | lavori fuori dalle tabelle delle fasi | A | correzione G2-R7 |
| D8 | G2-R8 BASSO | piano B fuori dalla riserva | A | correzione G2-R8 |
| D9 | G2-R9 BASSO | STIMA non aggiornata | A | correzione G2-R9 |

Approval readiness: PASS (D1-D9, risposte: decisioni automatiche autorizzate dal chiamante, "deciso da Claude, da
rivedere"; nessuna correzione applicata in questo passo).

## Unresolved decisions

Nessuna di questa revisione (tutte decise da Claude, da rivedere). Restano 14 decisioni aperte della CEO review di
STIMA (registro gstack), non di questo bersaglio.

## Completion summary

- Step 0: Scope Challenge — scope accepted as-is
- Reality rows: 7/7 applicable rows emitted (`PLAN_REALITY` sotto), 0 unverified premises
- Architecture Review: 5 issues found (G2-R1 ALTO; G2-R2, R4 MEDI; G2-R5, R7 BASSI)
- Code Quality Review: 3 issues found (G2-R3 MEDIO; G2-R8, R9 BASSI)
- Test Review: diagram produced, 4 gaps identified (1 rilievo, G2-R6 BASSO)
- Performance Review: 0 issues found
- NOT in scope: written
- What already exists: written
- TODOS.md updates: 0 items proposed to user
- Failure modes: 2 critical gaps flagged (coperti da G2-R6)
- Unresolved decisions: 0 in this review
- Outside voice: codex, unavailable (not installed; Plan agent type not offered) — revisore esterno da lanciare dal chiamante
- Parallelization: 1 lane, 0 parallel / 1 sequential
- Lake Score: N/A (nessuna risposta con punteggio di completezza)

**In breve: 0 CRITICI, 1 ALTO (G2-R1), 3 MEDI (G2-R2, R3, R4), 5 BASSI (G2-R5, R6, R7, R8, R9). Esito: NON PULITO
(1 alto).** Del giro 1: R1, R3, R4, R7, R9 corretti bene; R2, R5, R6, R8, R10, R11 corretti a metà (i resti sono G2-R1,
R2, R3, R4, R6, R7, R8). Somme ed euro giusti; ISA rispettata dalla parte 1, salvo la parola "scambi tenuti fermi";
regola dei contratti rotta solo dalla riga del modello C++ (G2-R4); costi della fase 5 nella sezione 7 giusti se C6 sta
davvero in ore già previste, ma C6 sul SoC grande usa una macchina da 1 FPGA (G2-R1); piani B presenti in tutte e tre
le aggiunte, con il numero del piano B della fase 3 attribuito alla parte sbagliata (G2-R2).

`gstack-plan-reality check --phase eng` su questo file: `PLAN_REALITY: phase=eng rows=7/7 missing=none unverified=0 verdict=complete`. Review log scritto (`plan-eng-review` issues_open, 9 issues, 2 critical gaps; `codex-plan-review` unavailable), commit `cf90f19`.

## GSTACK REVIEW REPORT

| Review | Trigger | Why | Runs | Status | Findings |
|--------|---------|-----|------|--------|----------|
| CEO Review | `/plan-ceo-review` | Scope & strategy | 1 | issues_open (su STIMA, non su questo diff) | mode: HOLD_SCOPE, 0 critical gaps |
| Outside Review | codex via `/plan-eng-review` | Independent 2nd opinion | 3 | unavailable | codex not_installed; Plan agent type not offered |
| Eng Review | `/plan-eng-review` | Architecture & tests (required) | 2 | ISSUES OPEN | 9 issues, 2 critical gaps |
| Design Review | `/plan-design-review` | UI/UX gaps | 0 | — | — |
| DX Review | `/plan-devex-review` | Developer experience gaps | 0 | — | — |

- **OUTSIDE COVERAGE:** codex, plan-review, unavailable (not installed; Plan agent type not offered); nessun reperto.
  Il revisore esterno del CLAUDE.md va lanciato dal chiamante.
- **VERDICT:** nessuna revisione CLEAR; eng review required (1 ALTO, 3 MEDI, 5 BASSI da correggere e far rileggere).

**UNRESOLVED DECISIONS:**
- nessuna di questa revisione (D1-D9 decise da Claude, da rivedere)
- + 14 unresolved from prior reviews
