# 02. gstack review (full, --all-specialists) della stima cocotb/UVM corretta dopo il giro 1 — 17/12/2026

- Skill: gstack `review` 1.111.7.0 (commit c2a5f2a; aggiornamento 1.112.1.0 disponibile e **non** fatto, come chiesto),
  "full review" con `--all-specialists`, letta per intero (`SKILL.md`, `sections/preamble.md`, `full-workflow.md`,
  `review-army.md`, `edge-case-audit.md`, `checklist.md`). Modo non interattivo: a ogni domanda ho preso la
  raccomandazione, segnata **"deciso da Claude, da rivedere"**. Due eccezioni, perché sono configurazioni persistenti
  o invii di dati fuori dalla macchina: telemetria **non** attivata (resta `off`), `cross_project_learnings` **non**
  cambiato. Sono domande per Mirco.
- Bersaglio: commit `d96d7ef` sul ramo `claude/agenti` (base `dd28282`), 12 file, 873 righe:
  `docs/rtl-fpga/testbench-clienti/STIMA.md`, `gstack/01-plan-ceo-review-stima.md`, e in
  `lab/rtl-fpga/testbench-clienti/` i dati (`aziende.csv`, `progetti.csv`), i programmi (`mappa.py`, `mappa.awk`,
  `velocita.py`, `velocita.awk`) e le uscite `risultato_*.txt`.
- Contesto letto: `CLAUDE.md`, `PIANO-v4.md` (fase 5, §6), `PIANO.md` §8, `HANDOFF.md` §2, `fase2/NUMERI.md`,
  `fase2/PROGETTO-fase2.md`, `contratti/FNX-IR.md` §1, `fase2/modello/veloce.py`, `fase2/modello/motore.cpp`,
  `docs/memos/rtl-fpga-verifica-14-12.md`, `REGISTRO-GSTACK.md`.
- Prove solo in `/tmp/rv/` (`ore.py`, `sub.py`, `alg.py`, file CSV di prova). Nessun file del repo toccato tranne questo
  rapporto. Fonti web aperte con WebFetch (nessun nome del progetto nelle richieste).

## Avvio e passi della skill

- `gstack-skill-start`: `SKILL_START_PROTO: 1`, `UPGRADE_AVAILABLE 1.111.7.0 1.112.1.0` (non fatto), `BRANCH:
  claude/agenti`, `REPO_MODE: collaborative`, `TELEMETRY: off`, `LEARNINGS: 0`, `SESSION_ID: 530-1797507091-561ce8b2`.
- `gstack-review-log --start review` e `--start edge-case-audit`: fatti. `gstack-contributor-mode detect`: `off`
  (nessuna PR aperta).
- `gstack-review-precision select --all-specialists`: `REVIEW_MODE: multi-agent`, `DIFF_LINES: 873`,
  "Dispatching 10 specialists: security, data-migration, api-contract, design, performance, state-machines, testing,
  maintainability, simplification, cross-cutting." Non ho lo strumento per lanciare agenti: **ho fatto io ogni
  specialista, uno dopo l'altro** (sotto).
- `gstack-gate-diff dd28282`: `GATE_SUMMARY: listed=0 eligible=0 inspected=0 unread=0` (nessun test, CI o golden
  toccato). Gate edits: none: il diff non ha file di test, CI o configurazione.
- `gstack-banned-terms`: none (nessuna lista nel repo). Learnings: 0. Statistiche specialisti: 0 revisioni.
- Voce esterna (Step 4.8): `CODEX_MODE: not_installed`: nessuna voce esterna disponibile; l'audit dei casi limite l'ho
  fatto io (sotto).
- Scope (Step 1.5): nessun file di piano per questo lavoro; la richiesta di Mirco (thread "Capire quanto costa
  supportare UVM e cocotb") è coperta: costo cocotb, costo UVM, mappa. Nessun file fuori dalle due cartelle (`git diff
  dd28282 d96d7ef --stat` fuori da quelle cartelle: vuoto).

## Cosa ha verificato / cosa NON ha verificato

- **Verificato con prove:**
  - i 4 programmi rieseguiti danno esattamente le uscite salvate: `python3 mappa.py | diff - risultato_mappa.txt`,
    `awk -f mappa.awk aziende.csv | diff - risultato_mappa_awk.txt`, `python3 velocita.py | diff -
    risultato_velocita.txt`, `awk -f velocita.awk | diff - risultato_velocita_awk.txt`: tutti vuoti; le coppie py/awk
    sono uguali fra loro (Python 3.13.18, mawk 1.3.4);
  - somme delle ore (`/tmp/rv/ore.py`): guscio G0-G4 33-52, cocotb 42-67, UVM sopra cocotb U0+U3+U4+U5 26-43, UVM da
    solo 59-95: **tutte giuste**. Giorni = ore/8 arrotondate alla mezza giornata più vicina (5,25→5; 8,375→8,5;
    3,25→3; 5,375→5,5; 7,375→7,5; 11,875→12): coerenti. C6: 100,14 € / 45 h = 2,2253 €/h; 5-10 h = 11,13-22,25 €:
    giusto;
  - le percentuali della tabella §1 (16/19 = 84,2%, 2/19 = 10,5%, 17/19 = 89,5%, 6/19 = 31,6%, 1/19 = 5,3%, 5/19 =
    26,3%, 14/19 = 73,7%): giuste;
  - fonti aperte: coreblocks PR 1110 ("5,116 total", 36.167 cicli, cxxsim "0,886 total", "about 1s overhead on running
    cocotb"); cocotb #3579 (17 s e 580 s, stesso autore del primo messaggio); cocotb 2.0 note di rilascio (Verilator
    minimo 5.036; `GpiClock` "higher performance due to less handshaking"); pagina cocotb 1.9.2 (Verilator 5.022);
    semiengineering (Harry Foster, 9 maggio 2019, studio 2018, "mid- to upper-70 percent range"); Lars Asplund (27% e
    11%, anno non scritto); DVCon van der Schoot e Yehia (80/20 → 5×; tab. I 60-491× contro "Pure Simulation");
    Antmicro (UVM 2017 si elabora, esempio con `+define+UVM_NO_DPI`, Verilator "latest" da sorgente);
  - 4 annunci riaperti: Fractile (UVM solo gradito, cocotb, Verilator, "Python (or another object oriented language e.g
    C++)", niente emulazione), Cerebras (UVM, DPI, emulazione; niente C/C++ scritto), Groq (UVM, emulazione), MatX (UVM,
    C/C++, "emulation and prototyping ... is a plus"): codifica del CSV **coerente** su tutti e 4. Tenstorrent: il link
    oggi apre un indice di posizioni, non l'annuncio (non più verificabile);
  - codice: `veloce.py:156-210` (`scrivi_ingressi`, `vcycle` con uscite, registri e memorie per nome, nomi risolti in
    Python), `motore.cpp:610-652` (interfaccia C per core e registro, `fnxm_stato` legge tutto lo stato, nessuna
    funzione che scrive le memorie): le frasi di STIMA §3 (G2, G3) sono giuste. `FNX-IR.md:19,27` (un solo clock,
    niente X e Z): giusto. `PIANO-v4.md:390-404` (fase 5 di 21,5 g, catena B-E, D +21 g e 100,14 €): giusto.
    `PIANO.md:155-158` (§8, "Non copre ... UVM"): giusto.
- **NON verificato:** gli altri 14 annunci (non riaperti); il rapporto Wilson 2024 (solo figure); la versione
  precedente di STIMA e del CSV (non era in un commit: le cifre "prima" del rapporto 01 non si possono rifare); la
  velocità dei simulatori commerciali.

## Specialisti (fatti da me in sequenza, nessun agente)

| Specialista | Esito |
| --- | --- |
| security | NO FINDINGS: nessun segreto, nessuna rete, programmi che leggono solo un CSV locale |
| data-migration | NO FINDINGS: nessuno schema o dato migrato |
| api-contract | NO FINDINGS: nessuna interfaccia pubblica; il formato di uscita è confrontato con `diff` |
| design | NO FINDINGS: nessuna interfaccia grafica |
| performance | NO FINDINGS: programmi da 19 righe e 30 conti |
| state-machines | NO FINDINGS: nessuno stato |
| testing | rilievi 9 e 10 (casi limite, indipendenza del secondo modo) |
| maintainability (consiglio) | rilievo 8 (docstring sbagliata) |
| simplification (consiglio) | NO FINDINGS: due programmi minimi per modo |
| cross-cutting | rilievi 1-7, 11, 12 (coerenza fra riassunto, tabelle, §5, regole del CLAUDE.md, fonti) |

EDGE-CASE AUDIT (inline): riga vuota in fondo al CSV, file con sola intestazione, fine riga CRLF, quote `s` non
tonde, rapporto senza banco: risultati nel rilievo 9. CRLF: uscite uguali a quelle salvate (nessun problema).

## Controllo dei rilievi del rapporto 01

| Rilievo 01 | Giusto? (prova) | Corretto in STIMA? |
| --- | --- | --- |
| R1 modello UVM | sì: con banco = s/(1−s)·T_VER oggi `velocita.py` dà 2,14/2,08/1,85 e 1,50/1,48/1,40, gli stessi 2,08/1,85 e 1,48/1,40 del rapporto | sì |
| R2 confronto con i simulatori commerciali | sì (1/19 Verilator, 5/19 simulatori commerciali, rifatto) | **a metà**: detto per Verilator, non per l'emulazione (rilievo 1) |
| R3 PIANO-v4 e voce D | sì (`CLAUDE.md:18` nomina PIANO-v3; `PIANO-v4.md:3` lo sostituisce; voce D a 402-403) | sì |
| R4 il test lungo non ha bisogno di UVM | sì (memo verifica:154-155) | sì |
| R5 ore UVM | non rifacibile (versione vecchia non in un commit); la struttura nuova somma giusto | sì |
| R6 guscio come strada A | proposta, non errore | sì |
| R7 piano B per G3 | sì (`motore.cpp`: c'è la lettura dello stato, non la scrittura delle memorie) | sì |
| R8 più clock | sì (`FNX-IR.md:19`) | **a metà**: il prerequisito è scritto solo per UVM (rilievo 2) |
| R9 etichetta dei 114 µs | sì (PR 1110: "5,116 total"); sensibilità 50 µs → 1,84/1,79/1,65 rifatta, uguale | sì |
| R10 nomi in C++ | sì (`motore.cpp:644-649`) | sì (G2) |
| R11 regola "nomina" | sì (Fractile: "Candidates with a UVM or a strong software background are encouraged to apply", riaperto) | sì (uvm=1, 17/19) |
| R12 viaggio e t_x | sì (`NUMERI.md:32`) | sì |
| R13 testi | sì | sì |
| R14 piani B | proposta | sì |

Nota: il rapporto 01 (R2, R4, lista "non trovati") conta l'emulazione 11/19 = 57,9%; il CSV del commit dà 14/19.
STIMA:220 dice che il revisore esterno ha corretto "tre righe di `aziende.csv`", senza dire quali (rilievo 12).

## Rilievi (voto, prova)

1. **ALTO — la regola del CLAUDE.md "ogni numero fuori dalla riga si butta" non è applicata alla mappa
   (STIMA:8-10, 14-16, 67-76; `aziende.csv`).** La riga di STIMA:8-9 dice che il cliente è chi "usa Verilator e non
   compra emulatori"; poi il titolo "UVM domina: 16 su 19" si calcola su un campione dove 14 su 19 nominano emulazione o
   prototipi su FPGA e 2 non sono startup. Il rapporto 01 (R2) lo aveva chiesto; la correzione ha messo la nota solo
   per Verilator (STIMA:35-39). Prova (`python3 -I /tmp/rv/sub.py .../aziende.csv`, rifatto con `awk -F';' 'NR>1 &&
   $9==0 ...'`, uguali):
   - con emulazione nominata (14): UVM metodo principale **14 su 14**, C/C++ 1 su 14, Verilator 0;
   - senza emulazione nominata (5: Tenstorrent, d-Matrix, Fractile, Axelera, Codasip): UVM metodo principale **2 su 5
     (40%)**, cocotb 1 su 5, nessun metodo 2 su 5, **C/C++ 5 su 5** (4 su 5 se Fractile, che nomina C++ solo come
     alternativa a Python, conta 0), Verilator 1 su 5.
   Limiti, da scrivere: 5 aziende sono pochissime; "nomina emulazione nell'annuncio" non vuol dire "compra un
   emulatore" (MatX: "is a plus"). Ma il segno va contro il titolo: chi somiglia di più al nostro cliente nomina C/C++
   più di UVM, e questo sostiene la strada C/DPI della fase 5. Non è un motivo per chiudere UVM.
   **Correzione:** aggiungere a `mappa.py` e `mappa.awk` il conteggio per sottoinsieme (con e senza emulazione) e
   scriverlo in §1 e nel punto 1 di "In breve": "UVM domina fra chi nomina emulazione (14 su 14); fra i 5 che non la
   nominano, 2 UVM e 5 C/C++ (campione minimo)".

2. **MEDIO — il prerequisito "un solo clock" vale anche per cocotb, non solo per UVM (STIMA:19-20, 179, 206-208).**
   Il limite è del motore (FNX-IR §1, `FNX-IR.md:19`), quindi del chip del cliente, qualunque sia il banco. STIMA lo
   scrive solo al punto 3 (UVM) e in U6, e §5 mette cocotb in fase 5 e i più clock "prima della fase 5b": così cocotb in
   fase 5 vale solo per chip a un clock, senza che sia scritto. Il rapporto 01 (R8) chiedeva "prerequisito di tutta la
   mappa (cocotb e UVM)". **Correzione:** al punto 2 e nella riga cocotb di §5: "solo chip a un clock finché non c'è
   U6".

3. **MEDIO — la proposta "cocotb dentro la fase 5 (+5-8,5 giorni)" lascia fuori C6 (STIMA:146-147, 207, 212).** C6 (10-20
   h) è nella stessa fase 5 (tabella §5, riga "cocotb su FPGA, fase 5"). Conto (`/tmp/rv/ore.py`): 42-67 h + 10-20 h =
   **52-87 h = 6,5-11 giorni**. **Correzione:** "+6,5-11 giorni (5-8,5 sul modello C++, 1,5-2,5 su FPGA)", o dire che
   C6 sta già nei 7 g di "DPI, prova finale" di PIANO-v4:397, con il motivo.

4. **MEDIO — costo di C6: "ogni prova passa da una sintesi", ma le sintesi non sono contate (STIMA:147, 205, 207).** In
   PIANO-v4 una sintesi della VU47P dura 6-16 h (`PIANO-v4.md:150`) e gira su m7i.4xlarge, non sulla f2.6xlarge: 5
   sintesi = 72,51 € (`PIANO-v4.md:366`), cioè 14,50 € l'una. C6 conta solo 5-10 h di f2.6xlarge = 11-22 €. Con 1-2
   sintesi il costo sale di 14,50-29 € (STIMATO, a 11 h l'una come il piano) e il calendario di 6-32 h di macchina.
   C'è anche una contraddizione: la riga §5 "comando a blocchi, progetto del core prima della fase 3, 0 €" fa pensare che
   il comando entri nelle sintesi della fase 3. **Correzione:** scegliere una delle due: (a) il comando entra nel core
   già in fase 3 (allora C6 non ha sintesi sue e lo si scrive), (b) C6 ha 1-2 sintesi sue: 11-22 € + 14,50-29 €.

5. **MEDIO — il riassunto della velocità di cocotb non copre la tabella (STIMA:21-22 contro 102-104).** "A ogni ciclo il
   3× scende a 1,3-1,5× con cocotb" prende solo i banchi 114 e 200 µs, e senza la colonna 10 µs; per UVM invece il
   riassunto prende tutte le colonne (1,4-2,1 = 1,40-2,14). Dalla tabella (`risultato_velocita.txt:7,11,15`), a ogni
   ciclo cocotb va da **1,25** (200 µs, viaggio 10 µs) a **2,28** (20 µs, viaggio 0). Controesempio: la riga "banco 20
   µs" (2,28 / 2,21 / 1,94) è fuori dall'intervallo del riassunto. **Correzione:** "1,3-2,3× (1,4-1,5× con il banco di
   coreblocks)".

6. **BASSO — rimando sbagliato: "memo di verifica §5.3" (STIMA:29, 235).** Il memo non ha una §5.3 (`grep -n "^#"`:
   §5, §5bis, §6); la citazione "heavily uses DPI calls" è a `rtl-fpga-verifica-14-12.md:154-155`, nella §5bis, e
   "sez. 5.3" è la sezione dell'articolo Parendi. **Correzione:** "memo di verifica §5bis (Parendi sez. 5.3)".

7. **BASSO — i 1,2·10^8 cicli dei 4,7 µs sono un'ipotesi, non solo un conto (STIMA:117-120; `velocita.py:10-11`).**
   In #3579 "say 10 seconds of simulated time at 12MHz" è detto per la prova con Icarus del primo messaggio; il commento
   con 17 s e 580 s (stesso autore, probabilmente lo stesso contatore) non dice quanti cicli. Il dato riportato è solo
   il rapporto 580/17 = 34×. **Correzione:** "ipotesi: stessa durata della prova Icarus (la discussione non lo dice)".
   Lo scenario è già segnato pessimista: non cambia le conclusioni.

8. **BASSO — "rapporto 3 esatto" non è vero (`velocita.py:4`; STIMA:55 contro 96).** 27.800 / 9.270 = 2,99892
   (`python3 -c "print(27800/9270)"`); 1/27,8 kHz = 35,97 µs, T_VER/3 = 35,96 µs. Si vede 3,00 solo per
   l'arrotondamento. STIMA usa 35,96 (riga 55, da NUMERI) e 35,97 (riga 96) per lo stesso ciclo. **Correzione:**
   "rapporto 2,999 (3 arrotondato)" e un solo numero.

9. **BASSO — casi limite dei programmi (`mappa.awk:4`, `mappa.py:13`, `velocita.awk:20`).** Prove in `/tmp/rv/`:
   - riga vuota in fondo al CSV: `mappa.py` dice 19 aziende, `mappa.awk` **20** ("UVM nominato: 17 su 20 = 85.0%" e una
     riga "metodo principale : 1 su 20"); il `diff` fra i due modi lo prende, ma l'awk da solo sbaglia in silenzio;
   - solo intestazione: Python `ZeroDivisionError`, awk stampa "0 su 0 = -nan%";
   - `velocita.awk` stampa la quota con `%d` (tronca): s = 0,29 → "28%" contro "29%" di Python (`0.29*100` =
     28,999...). Oggi s = 0,2 e 0,5: nessun effetto sui risultati salvati.
   **Correzione:** in awk `NF == 0 { next }` e `%.0f`; in tutti e due fermarsi con un messaggio se n = 0.

10. **BASSO — il secondo modo della velocità è la stessa formula riscritta (`velocita.awk:3-4` contro `velocita.py:22-23`).**
    1/(1/f + (b+rt)/(n·10^6)) con f = 1/T dà (n·T_noi + b + rt)/n: il rapporto è identico a `rel()`; su una griglia di
    480 casi la differenza massima è 8,9·10^-16 (`python3 /tmp/rv/alg.py`). Controlla aritmetica e costanti (scritte da
    capo: 563/120, 4116/36167), non il modello (banco in serie al chip, stesso costo del banco nei due sistemi). La quota
    UVM invece parte davvero da un'altra frase (frequenza totale = 9.270·(1−s)). Per la mappa i due modi leggono la stessa
    codifica: il controllo indipendente della codifica sono gli annunci (4 riaperti qui, coerenti).
    **Correzione:** scrivere in STIMA:44-45 "secondo modo: stessa formula, scritta da capo; controlla i conti, non il
    modello".

11. **BASSO — due frasi che si possono leggere male (STIMA:133, 182-183).** "cocotb supporta Verilator da 5.036 in su"
    vale per cocotb 2.0 (note di rilascio); la pagina 1.9.2 citata in Fonti dice 5.022. "Gli emulatori arrivano a
    60-491×" è contro la simulazione pura (DVCon tab. I, "Pure Simulation Time"), non contro Verilator MT: non è
    paragonabile al nostro 3×. **Correzione:** "(cocotb 2.0)" e "contro un simulatore, tab. I".

12. **BASSO — le tre righe di `aziende.csv` corrette dopo il giro 1 non sono dette (STIMA:220; rapporto 01, R2 e R4).**
    Il rapporto 01 conta l'emulazione 11 su 19 (57,9%), il CSV del commit 14 su 19 (73,7%). La differenza (+3) torna con
    "tre righe corrette", ma quali righe e perché non è scritto, e la versione vecchia non è in un commit. Le 3 righe con
    emulazione=1 che ho riaperto (Cerebras, Groq, MatX) sono giuste. **Correzione:** una riga in STIMA (Revisione) con
    le tre aziende e il campo cambiato.

Rilievi cercati e non trovati (con prova): errori nei 4 programmi (`diff` vuoti); somme delle ore e giorni (`ore.py`);
euro di C6 per le ore di f2.6xlarge; percentuali; interfaccia del motore (G2, G3) contro `motore.cpp` e `veloce.py`;
FNX-IR §1; PIANO-v4 fase 5 e PIANO §8; citazioni coreblocks, cocotb 2.0, semiengineering, Asplund, DVCon (80/20),
Antmicro; codifica di Fractile, Cerebras, Groq, MatX; voti e conteggi della sezione Revisione (4 alti, 5 medi, 5 bassi
= R1-R14 del rapporto 01).

## Riepilogo

Pre-Landing Review: 12 issues (0 critical, 12 informational). Nella scala del progetto: 0 CRITICI, 1 ALTO, 4 MEDI, 7
BASSI. Gate edits: none: il diff non tocca test, CI o golden (`GATE_SUMMARY: listed=0`). Precision gate non richiesto
(0 CRITICAL). Esito: **NON PULITO** (1 ALTO). I conti tornano tutti; i problemi sono di coerenza (riassunto contro
tabelle e §5), due correzioni del giro 1 fatte a metà (R2, R8) e il costo di C6.
