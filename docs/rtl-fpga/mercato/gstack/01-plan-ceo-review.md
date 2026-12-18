# gstack `plan-ceo-review` su `docs/rtl-fpga/mercato/MERCATO.md` (giro 1)

- **Skill:** gstack `plan-ceo-review`, versione `1.111.7.0` (`~/.claude/skills/gstack/VERSION`), commit gstack `c2a5f2ad6`.
- **Modo:** HOLD SCOPE (deciso da Claude, da rivedere: il documento risponde a una domanda precisa di Mirco con 7 compiti
  dati; il lavoro è verificarne la correttezza, non allargarlo). Profondità: solo strategia (nessun codice da progettare).
- **Data:** 18/12/2026, 17:21 UTC. Repo HEAD `b249430`, ramo `claude/agenti`; `docs/rtl-fpga/mercato/` e
  `lab/rtl-fpga/mercato/` non ancora in git (`git status`: `??`).
- **Letto per intero:** `plan-ceo-review/SKILL.md`, `sections/preamble.md`, `sections/review-sections.md` (1.934 righe,
  in tre parti), `sections/checklist.md`; `MERCATO.md` (290 righe); `CLAUDE.md`. Letto nelle parti che servono:
  `PIANO-v4.md`, `aziende-ai/ANALISI.md`, `aziende-ai-revisione/REVISIONE.md` e `dati/emulatore-*.csv`,
  `testbench-clienti/STIMA.md` §2, `studi/prezzi/PREZZI.md` §3.3, §4, §5, §8, `n5-clock/RISULTATI-n5.md`; tutti i programmi
  di `lab/rtl-fpga/mercato/calcoli/`, i file di `dati/`, `fonti/velocita-fonti.txt`, `uvm/RISULTATI-UVM.md` e `uvm/log/`.
- **Rifatto da me:** tutti i comandi di §9 tranne la ricerca GitHub e la prova UVM, con uscita in `/tmp/rev1/`:
  `elenco_aziende.py`, `prove.py`, `gruppi.py`, `gruppi.awk`, `velocita.py`, `velocita.awk`, `costo.py`, `costo.awk`.
  **Tutte le uscite sono uguali byte per byte** ai file del repo (`diff` senza differenze). Conteggi degli errori UVM
  dai log: 29, 26, 3, 33 (`%Error: Exiting due to N error(s)`), esempio Antmicro `UVM_ERROR : 0`, come scritto.
- **Controlli a campione sulle fonti:** GEM DAC 2025 (PDF NVIDIA: colonne della tabella II e frasi sui 64,76× e
  38,85×), Parendi (arXiv 2403.04714, tab. 3 riga lr10), pagina degli sponsor di Verilator, annuncio Morse Micro
  (blackbird), README di Tachyum `fma-rtl/tb`, Axelera `tools.hw.eda`, FuriosaAI `cocotbext-fcov` (da
  raw.githubusercontent.com). Tutti confermano quello che dice il repo, tranne il rilievo R8 (citazione).
- **Non fatto, e perché:** non ho lanciato `gstack-skill-start`, la telemetria, `gstack-review-log`,
  `gstack-decision-log`, `gstack-learnings-log`, `gstack-tasks add`, `gstack-ceo-mode-handoff`, la scrittura di metriche o
  di TODOS.md, né `git fetch` (scrivono fuori da questo file o nel `.git`; regola del compito). Ho lanciato solo aiuti che
  leggono: `gstack-plan-reality rows`, `gstack-decision-search` (vuoto), `gstack-learnings-search` (vuoto),
  `gstack-review-read`, `gstack-config get codex_reviews` (`enabled`). La ricerca GitHub completa (circa 1 ora) non l'ho
  rifatta (regola del compito). `gh api` sui repo delle aziende è stato rifiutato in questa sessione (HTTP 403, accesso
  non abilitato); due tentativi su github.com via WebFetch fermati dal limite del servizio; ho usato
  raw.githubusercontent.com. Ricerca di Aside: non lanciata (`aside` non installato); ricerca del panorama con WebSearch:
  non fatta (la domanda è di verifica, non di strategia nuova). Revisore esterno della skill: **non disponibile**
  (Codex non installato; il ripiego nativo della skill chiede lo strumento Agent con tipo `Plan` e TaskStop, che questa
  istanza non ha). Per `CLAUDE.md` il revisore esterno indipendente va lanciato dalla sessione principale.

## Rilievi per voto

| Voto | Numero | Rilievi |
|---|---|---|
| CRITICO | 0 | |
| ALTO | 1 | R1 |
| MEDIO | 4 | R2, R3, R4, R5 |
| BASSO | 4 | R6, R7, R8, R9 |

### R1 — ALTO — S_c = S / q mette insieme due Verilator diversi: la conclusione "con GEM il gruppo C perde" non è provata

- **Dove:** §6 riga 190 ("il confronto giusto ... S_c = S / (commerciale / Verilator multithread)"), righe 196-197 e
  202-203 ("Con i numeri di GEM il gruppo C non ci guadagna nemmeno a prezzo 0"), In breve punto 3 righe 45-46 ("Con GEM
  il cliente C perde"), N3 riga 230; `calcoli/costo.py` (`sc = s / q`) e `costo.awk`.
- **Prova:**
  - S per il banco UVM (1,4-2,1) è misurato contro il **miglior Verilator multithread su lr10**: 107,87 µs a ciclo,
    cioè 9,27 kHz a **28 thread** (`testbench-clienti/STIMA.md` righe 117-121; `studi/prezzi/PREZZI.md` righe 207-209;
    Parendi tab. 3, letta oggi: "lr10 0.45 9.27 28 20.6").
  - q = commerciale a 1 core / Verilator a **8 thread** su altri design (GEM). Da `calcoli/uscita_velocita.txt`:
    "GEM Verilator8/Verilator1;13;1.568;2.296;4.160". Su lr10 Verilator migliore / Verilator 1 thread = 9,27/0,45 = **20,6**.
    Il miglior Verilator di S va quindi 5-13 volte più del Verilator 8 thread di q, se lo si misura contro 1 thread.
  - Controesempio con i numeri (comando eseguito, stessa formula di `costo.py`, w = 0,25, L = 0), ancorando tutte e due
    le fonti a Verilator a 1 thread, che GEM e Parendi riportano tutti e due:
    `S_c = S × 20,6 / 3,200` → S 1,4: **S_c 9,01, prezzo massimo 201,74 $/h**; S 2,1: **S_c 13,52, 324,06 $/h**.
    Il documento, con l'ancora a 8 thread, dà S_c 0,97 e 1,46, prezzo massimo −16,56 e −3,39 $/h.
  - Nessuna delle due ancore è "quella giusta" (design diversi), ma il documento ne sceglie una sola, la più sfavorevole,
    e la chiama "il confronto giusto". Il caso "GEM → C perde" non regge: con gli stessi numeri di GEM e un'altra ancora
    altrettanto difendibile, C guadagna molto. Lo stesso vale per la stima ESSENT (0,124), convertita con il V8/V1 di GEM.
- **Correzione proposta:** in `costo.py` e `costo.awk` calcolare S_c con tutte e due le ancore (8 thread come oggi;
  1 thread × rapporto MT/1 thread di Parendi su lr10), e mostrare l'intervallo. Riscrivere In breve 3, §6 e N3: "con GEM
  il risultato va da −16,56 a +201,74 $/h (S 1,4) secondo come si confrontano i thread: non decide". Resta vera e più
  forte la conclusione già scritta: serve una misura nostra contro un simulatore commerciale sullo stesso design (§7
  punto 2, §8).

### R2 — MEDIO — "Sono le uniche 19" e "al massimo 0,85 M$" contraddicono "A e B sono un minimo"

- **Dove:** In breve 1 righe 33-34 ("Sono le uniche 19 che oggi hanno il problema"), In breve 4 riga 49 ("al massimo
  0,85 M$ l'anno se le prendessimo tutte").
- **Prova:** riga 122 dello stesso documento: "i gruppi A e B sono un **minimo**, non una stima"; riga 238: "sono un
  minimo (il 48% fuori dalla Cina è senza dati)". Da `calcoli/uscita_gruppi.txt`: `peso_D_fuori;105/217;48.4%`,
  `peso_D_totale;160/280;57.1%`. Con 160 aziende senza dati, "le uniche" e "al massimo" sono falsi per costruzione. È la
  frase che risponde direttamente a Mirco.
- **Correzione proposta:** "almeno 19 (un minimo: 160 su 280 senza dati)"; "0,85 M$ l'anno con le 19 trovate, a 1
  macchina ciascuna".

### R3 — MEDIO — "Con indirizzo, data e citazione" non è vero per 34 aziende su 126; il compito chiede la data per ogni sì/no

- **Dove:** "Cosa ha verificato", righe 16-17.
- **Prova (comandi eseguiti su `dati/prove.csv`):**
  - `awk -F';' 'NR>1{t++; if($6=="n"||$6=="") nd++} END{print t, nd}'` → `772 114`: 114 righe su 772 hanno data `n`
    (tutte dai file del 17/12); altre 90 dicono "copia senza data".
  - Aziende senza nemmeno una fonte con un anno nella data (sponsor esclusi): **34 su 126** (fra queste Fractile,
    Western Digital, Etched, Groq, Meta, Amazon AWS).
- **Correzione proposta:** scrivere "per 92 di loro con data; per 34 la fonte non ha data (annunci copiati, file del
  17/12)" e dichiararlo fra le cose NON verificate. Dove il file del 17/12 ha la data in un'altra colonna, riportarla.

### R4 — MEDIO — N6 è superato dal lavoro N5 dello stesso giorno

- **Dove:** N6, riga 233 ("Oggi il motore regge chip con un clock solo; per più clock serve altro lavoro (U6)").
- **Prova:** `git log`: `b249430 2026-12-18 15:30:46 +0000 N5 T11 giro 1 ...`, `88e5282 ... N5 T6: chip a 3 clock e
  FIFO pubblico a 2 clock contro Verilator, 108 corse, 0 fermate`, prima della richiesta di Mirco (15:51 UTC, riga 3).
  `docs/rtl-fpga/n5-clock/RISULTATI-n5.md` righe 12-17: "contro Verilator ... su 4 chip: `due.v`, `tre.v`, `cg2.fir`
  (nostri), `dpretet/async_fifo` (pubblico ...)". Restano non provati: FPGA e AWS, chip dei clienti, il guscio della
  fase 5 (stesso file, righe 27-33).
- **Correzione proposta:** "Più clock: la v1 (N5) è provata contro Verilator su 4 chip, non ancora su FPGA né su chip dei
  clienti (`n5-clock/RISULTATI-n5.md`)". Come motivo per non passare vale solo se N5 non arriva alla fase 6.

### R5 — MEDIO — Il conto dell'incasso (0,85 / 2,5 / 5 M$) non è fatto da un programma né rifatto in un secondo modo

- **Dove:** In breve 4 riga 49; §7 righe 238-240.
- **Prova:** `grep -rn "44620\|44.620\|133860\|133.860\|incasso" calcoli/` non trova nulla (l'unico "0.85" è L* di
  ESSENT). `CLAUDE.md`, "Calcoli e mercato": "Ogni calcolo: scritto cosa si conta, fatto da un programma salvato con i
  dati, rifatto in un secondo modo indipendente". I numeri sono giusti: `python3 -c "print(19*44620, 38*133860,
  19*133860)"` → `847780 5086680 2543340`.
- **Correzione proposta:** aggiungere il conto a `costo.py` e a `costo.awk` (o in un programma a parte) e citare
  l'uscita.

### R6 — BASSO — Tabella di §2: le righe del 17/12 lette sono 98 (67 aziende con classe), non 92 e 61

- **Dove:** riga 73.
- **Prova:** `emulatore-13.csv` 13 righe, `-usa-canada` 43, `-resto-del-mondo` 42 = 98; classi: A 42, P 9, F 2, N 14,
  X 31 → 67 non X; `prove.csv` ha 67 aziende con tipo `revisione-17-12`. I 92 e 61 di `REVISIONE.md` riga 30 sono
  "senza le big tech"; `prove.py` le legge anche loro (alias `googletpu`, `metamtiainfra` ...).
- **Correzione proposta:** "98 righe (le 92 di REVISIONE più 6 grandi aziende) | 67 con classe P/A/F/N".

### R7 — BASSO — "89 ... verificano con UVM su simulatori a pagamento": il simulatore a pagamento lo nominano in 23

- **Dove:** §7 riga 218.
- **Prova:** su `dati/gruppi-per-azienda.csv`, fuori dalla Cina con uvm = 1: C1 79, B 7, A 3 (89); con uvm = 1 e
  sim_comm = 1: **23**. 10 delle 89 sono in A o B (usano anche Verilator). §3 stesso dice che UVM → simulatore a
  pagamento è STIMATO.
- **Correzione proposta:** "89 su 116 nominano UVM (23 anche un simulatore a pagamento per nome; per le altre è STIMATO)".

### R8 — BASSO — Citazione di GEM non esatta

- **Dove:** riga 143, "unstable and crashed".
- **Prova:** GEM, DAC 2025, PDF https://d1qx31qr3h6wln.cloudfront.net/publications/GEM.pdf: "multi-threaded version is
  unstable and crashes during some simulations" e "We run the commercial tool with default single core". Anche
  `fonti/velocita-fonti.txt` riporta "crashed".
- **Correzione proposta:** citare la frase esatta in tutti e due i file.

### R9 — BASSO — Numeri senza etichetta

- **Dove:** riga 148 (2.202-2.711 s e "circa 377 s"; in ANALISI 377 s è STIMATO, come lo scrive N5 alla riga 232), riga
  186 (21,6-50,4 volte).
- **Prova:** le righe citate non hanno nessuna delle quattro etichette; il compito dice "ogni numero con etichetta".
- **Correzione proposta:** aggiungere RIPORTATO (da ANALISI) e, per 377 s, STIMATO.

### Osservazioni che non sono rilievi (senza prova di errore)

- `gruppi.awk` è un secondo modo per i gruppi, ma legge lo stesso `prove.csv`: le regole di conversione dei file del
  17/12 in `prove.py` (per esempio "verilator 'n' → 0 se la classe non è X") non hanno un secondo modo. Non ho trovato
  errori in quelle regole.
- §10 e §11 sono "da completare": normale per un documento ancora in revisione.

## Verdetto

**NON PULITO**: 0 CRITICO, 1 ALTO (R1), 4 MEDIO, 4 BASSO. I conteggi (gruppi, velocità, costi) sono riproducibili e
uguali nei due modi; le fonti controllate a campione dicono quello che il repo scrive. Il punto da correggere prima di
chiudere è R1: la frase "con GEM il gruppo C perde" (In breve 3, §6, N3) dipende da una scelta del confronto fra thread
che il documento non dichiara, e un'altra scelta altrettanto difendibile la ribalta.

---

## Uscite della skill (forma breve)

### Audit del sistema (prima dello Step 0)

- `git log`: ultimi commit tutti N5 (più clock) del 18/12; nessuno stash; i file del mercato non sono ancora in git.
  Nessun TODOS.md; nessun design doc di `/office-hours` (il controllo usa `gstack-design-doc-find`; il prerequisito
  `/office-hours` non è offerto: nessun utente presente, sessione senza interazione).
- Ricerche nelle decisioni e negli insegnamenti di gstack: vuote. `CLAUDE.md` è la fonte delle regole (verifica,
  etichette, conti in due modi, revisore esterno).
- Retrospettiva: lo stesso tipo di errore di R1 (confronto contro "il miglior Verilator" con definizioni diverse) era già
  stato trovato e corretto in PREZZI.md (giro 1, R1 sulle soglie 5,55 / 8,62 valide solo a prezzo 0, `PREZZI.md` riga
  374): **schema che si ripete**: ogni conto che usa S deve dire contro quale Verilator, quanti thread, su quale design.
- Interfaccia: nessuna (Sezione 11 saltata).

### Step 0

- **0A Premessa.** Il problema vero di Mirco è decidere se il mercato giustifica il prodotto e dove spingere. Il
  documento risponde direttamente (numero di aziende, gruppi, motivi per non passare, soluzione). Costo del non fare:
  vendere in fase 6 a un mercato non contato. La premessa "solo chi usa Verilator ha il problema" è dichiarata come
  definizione dei gruppi (decisa da Claude, da rivedere): corretta per il prodotto di oggi.
- **0B Codice che c'è già.** Riusa bene: formula e ingressi di `PREZZI.md` (`valore.py`), stime S di `STIMA.md`, dati
  del 17/12, script della prova UVM. Nuovo solo il necessario.
- **0C Stato ideale a 12 mesi.**
  ```
  OGGI                            QUESTO DOCUMENTO                       IDEALE A 12 MESI
  169 aziende IA, Verilator   --> 280 aziende, gruppi A-D con fonti, --> clienti pilota del gruppo C su UVM,
  in 2 annunci, nessun conto      conto per gruppo, prova UVM, 4 vie     S_c misurato contro un commerciale,
                                                                          D fuori Cina sotto il 20%
  ```
  Il documento va verso l'ideale; R1 è proprio il numero che manca per il gruppo C.
- **0D Alternative.** Nessuna scelta di approccio da fare (lavoro di verifica): "No new approach decision was needed".
- **0E Modo.** Mode: HOLD SCOPE; approved decisions: none. Il documento ha 7 compiti fissati da Mirco; HOLD li
  controlla uno per uno, dove EXPANSION proporrebbe mercati nuovi che il compito non chiede. (Deciso da Claude, da
  rivedere; `gstack-ceo-mode-handoff` non lanciato perché scrive nei registri.)
- **0F, 0G (espansione), 0H:** non applicabili in HOLD SCOPE. **0G HOLD:** controllo di complessità: 1 documento e 9
  programmi piccoli, nessun servizio: ok. Minimo per l'obiettivo: correggere R1-R5; R6-R9 sono testo.
- **0I Interrogazione nel tempo (per chi corregge):** ora 1: decidere le due ancore di R1 e aggiungerle a `costo.py` e
  `costo.awk`; ore 2-3: rifare In breve 3, §6, N3 con l'intervallo; ore 4-5: conto dell'incasso nei programmi (R5),
  date (R3), N6 (R4); ora 6+: testi (R2, R6-R9), nuovo giro di revisione. Umano circa 1 giorno; CC + gstack circa 1 ora.

### Sezioni della revisione

1. **Architettura (del ragionamento).** Catena: censimento → prove → gruppi → costo per gruppo → giudizio. Punto debole
   unico: il passaggio velocità → costo per il gruppo C (R1). 1 rilievo.
   ```
   aziende-tutte.csv ─┐
   emulatore-*.csv ───┼─> prove.py ─> prove.csv ─> gruppi.py / gruppi.awk ─> gruppi A,B,C1,C2,D
   annunci, github, ──┘                                                        │
   sponsor                                                                      v
   velocita-*.csv ─> velocita.py/.awk ─> q ──┐                  costo.py/.awk (S, q, L, w) ─> §6, §7
   STIMA.md (S) ─────────────────────────────┴──> [R1: S e q contro Verilator diversi] ──┘
   ```
2. **Mappa errori e rimedi (per capacità).** Vedi il registro sotto: 6 percorsi, 2 lacune (R1, R3).
3. **Sicurezza.** Nessun segreto nei file letti; ricerche senza nomi del progetto; nessun contatto. Il repo è pubblico
   (`CLAUDE.md`, 15/12): i file contengono solo fonti pubbliche. Nessun problema.
4. **Flusso dei dati e casi limite.** Percorso vuoto: azienda senza fonti → D1 (gestito). Fonte con data `n` → passa
   senza segnalazione (R3). Nome non in elenco → `prove.py` si ferma (gestito). Sponsor → contato, con prova di
   sensibilità `--senza-sponsor` (gestito). 4 casi, 1 non gestito.
5. **Qualità.** Programmi corti e leggibili; le regole di conversione sono scritte in testa a `prove.py`. 1 rilievo
   (R5: conto fuori dai programmi).
6. **Prove.** Ogni conto ha un secondo modo con uscita identica (rifatto oggi). Lacune: R1 (l'ancora non è provata in
   nessuno dei due modi, perché tutti e due usano S/q), R5. Prova "da QA ostile": cambiare l'ancora dei thread (fatto,
   ribalta il risultato).
7. **Prestazioni.** Non applicabile (programmi da secondi; GitHub circa 1 ora, dichiarato). Nessun problema.
8. **Osservabilità.** Ogni riga di `prove.csv` ha fonte e tipo; manca la data in 114 righe (R3). 1 lacuna.
9. **Rilascio.** Documento per Mirco; nessun rilascio di codice. Rischio: che il punto 3 di In breve (gruppo C perde
   con GEM) guidi una decisione prima della correzione di R1. 1 rischio.
10. **Traiettoria.** Reversibilità 5/5 (testo e conti rifacibili). Debito: conto dell'incasso fuori dai programmi (R5),
    N6 superato (R4). 2 voci.
11. **Design e UX:** SKIPPED (no UI scope).

### Righe di realtà

| premessa | affermazione | ricevuta | esito |
|---|---|---|---|
| gruppi | A 7, B 12, C1 84, C2 17, D1 154, D2 6 | `lab/rtl-fpga/mercato/calcoli/uscita_gruppi.txt:2-7` | verificato (rifatto) |
| velocità GEM | commerciale/V8 media 1,443 | `lab/rtl-fpga/mercato/calcoli/uscita_velocita.txt:4` | verificato (PDF) |
| S del banco UVM | contro Verilator MT a 28 thread | `docs/rtl-fpga/testbench-clienti/STIMA.md:117-130` | verificato; incoerente con q (R1) |
| prova UVM | 29 / 26 / 3 errori | `lab/rtl-fpga/mercato/uvm/RISULTATI-UVM.md:59-63` | verificato (log) |
| date delle fonti | "con data" per 126 | `docs/rtl-fpga/mercato/MERCATO.md:16-17` | falso per 34 (R3) |
| un clock solo | N6 | `docs/rtl-fpga/n5-clock/RISULTATI-n5.md:12-17` | superato (R4) |

unverified=0.

```
REALITY: premise-table finding 6 premesse controllate, 2 false o superate (R3, R4), unverified=0 docs/rtl-fpga/mercato/MERCATO.md:16
REALITY: already-done finding il lavoro N5 sui più clock è già fatto e N6 non lo sa (commit b249430) docs/rtl-fpga/n5-clock/RISULTATI-n5.md:12
REALITY: surface-check pass i comandi di §9 esistono e girano con uscite identiche (rifatti in /tmp/rev1) docs/rtl-fpga/mercato/MERCATO.md:272
REALITY: binding-decisions pass nessuna decisione registrata (gstack-decision-search vuoto); CLAUDE.md rispettato tranne R5 CLAUDE.md:50
REALITY: numbers finding tutti i numeri rifatti dai dati; S_c con ancora incoerente (R1); incasso senza programma (R5) lab/rtl-fpga/mercato/calcoli/costo.py:40
REALITY: deferred-asks pass i 7 compiti di Mirco sono tutti trattati (§1-§7); CORE-V-VERIF dichiarato non fatto docs/rtl-fpga/mercato/MERCATO.md:27
REALITY: pr-count pass nessuna PR prevista (aprirla richiede il sì di Mirco); nessun .gstack/ship-policy.json, quindi un ramo solo CLAUDE.md:38
```
PLAN_REALITY: phase=ceo rows=7/7 missing=none unverified=0 verdict=complete (`gstack-plan-reality check --phase ceo` su questo file).

### NOT in scope

- Mercati nuovi o prodotti diversi (HOLD SCOPE; nessuna proposta di espansione).
- Rifare la ricerca GitHub completa e la prova UVM da zero (regola del compito; controllate a campione e sui log).
- CORE-V-VERIF (dichiarato non fatto dal documento; resta in §8).

### Cosa c'è già

`studi/prezzi/PREZZI.md` (formula del valore, riusata), `testbench-clienti/STIMA.md` (S con banco, riusato),
`aziende-ai-revisione/dati/` (riusati), `aziende-ai/ANALISI.md` (emulatori, compilazione, riusati),
`n5-clock/RISULTATI-n5.md` (**non** riusato: R4).

### Distanza dallo stato ideale

Il documento porta il conteggio da "nessun dato" a "almeno 19 + 84 + 17 con fonti". Manca il numero che decide il gruppo
C (velocità commerciale contro la nostra, sullo stesso design e con gli stessi thread): R1 lo rende più urgente, non
meno.

### Registro errori e rimedi (per capacità)

| Capacità | Cosa può andare storto | Rimedio oggi | Chi lo vede | Chi deve verificare |
|---|---|---|---|---|
| censimento | nomi doppi | normalizzatore + alias, `prove.py` si ferma | errore esplicito | ok |
| prove | fonte senza data | nessuno | **nessuno ← LACUNA (R3)** | chi corregge MERCATO |
| gruppi | fonti deboli (sponsor) | `--senza-sponsor` | uscita a parte | ok |
| velocità | fonti in contraddizione | dichiarato (§4) | testo | ok |
| costo C | ancora dei thread diversa fra S e q | nessuno | **conclusione sbagliata ← LACUNA (R1)** | chi corregge costo.py |
| incasso | conto a mano | nessuno | testo | chi corregge (R5) |

### Registro dei modi di guasto

```
  CAPACITÀ  | GUASTO                    | RIMEDIO? | PROVA? | CHI LO VEDE       | REGISTRATO?
  ----------|---------------------------|----------|--------|-------------------|------------
  costo C   | S/q con Verilator diversi | N        | N      | nessuno (silenzio)| N   ← CRITICAL GAP (skill) = R1
  prove     | data mancante             | N        | N      | nessuno           | in parte (valore 'n')
  incasso   | conto non riproducibile   | N        | N      | testo             | N
  gruppi    | fonte di altro reparto    | S (nota) | S      | testo §2          | S
  UVM       | banco non compila         | S        | S      | log               | S
```
5 righe, 1 lacuna critica per la skill (R1; voto ALTO secondo la scala di `CLAUDE.md`, perché il documento dichiara già
che il risultato C "dipende da un numero che non abbiamo").

### Decisioni di espansione

HOLD SCOPE: 0 proposte, 0 accettate, 0 rinviate.

### Diagrammi

Prodotti: architettura del ragionamento (Sezione 1), stato ideale (0C), modi di guasto. Macchina a stati, rilascio,
ritorno indietro: non applicabili (nessun codice in produzione). Diagrammi vecchi nei file toccati: nessuno
(MERCATO.md non ha diagrammi).

### Compiti

- [ ] **T1 (P1, umano: ~3h / CC: ~20min)** — costo — S_c con due ancore dei thread
  - Da: R1. File: `lab/rtl-fpga/mercato/calcoli/costo.py`, `costo.awk`, `MERCATO.md` (In breve 3, §6, N3).
  - Verifica: le due uscite uguali; per S 1,4 e ancora a 1 thread prezzo massimo 201,74 $/h (w 0,25, L 0).
- [ ] **T2 (P2, umano: ~1h / CC: ~10min)** — testo — "almeno 19", "con le 19 trovate" (R2), N6 da RISULTATI-n5 (R4).
  - Verifica: rilettura delle righe 33-34, 49, 233.
- [ ] **T3 (P2, umano: ~2h / CC: ~15min)** — dati — date mancanti dichiarate o riempite (R3).
  - Verifica: il comando di R3 dà il numero scritto nel documento.
- [ ] **T4 (P2, umano: ~1h / CC: ~10min)** — conto dell'incasso in un programma e in awk (R5).
  - Verifica: 847.780, 2.543.340, 5.086.680 nelle due uscite.
- [ ] **T5 (P3, umano: ~30min / CC: ~5min)** — testo — R6, R7, R8, R9.
  - Verifica: rilettura delle righe 73, 143, 148, 186, 218.

### Riepilogo

```
  +====================================================================+
  |            MEGA PLAN REVIEW — COMPLETION SUMMARY                   |
  +====================================================================+
  | Mode selected        | HOLD SCOPE                                  |
  | System Audit         | conti riproducibili; file non in git; N5 fatto |
  | Step 0               | HOLD; nessuna decisione di approccio        |
  | Section 1  (Arch)    | 1 issue (R1)                                |
  | Section 2  (Errors)  | 6 percorsi, 2 GAPS                          |
  | Section 3  (Security)| 0 issues, 0 High                            |
  | Section 4  (Data/UX) | 4 casi, 1 non gestito                       |
  | Section 5  (Quality) | 1 issue (R5)                                |
  | Section 6  (Tests)   | diagramma fatto, 2 gaps                     |
  | Section 7  (Perf)    | 0 issues                                    |
  | Section 8  (Observ)  | 1 gap (R3)                                  |
  | Section 9  (Deploy)  | 1 rischio                                   |
  | Section 10 (Future)  | Reversibility: 5/5, debt items: 2           |
  | Section 11 (Design)  | SKIPPED (no UI scope)                       |
  +--------------------------------------------------------------------+
  | NOT in scope         | written (3 items)                           |
  | What already exists  | written                                     |
  | Dream state delta    | written                                     |
  | Error/rescue registry| 6 rows, 2 GAPS                              |
  | Failure modes        | 5 total, 1 CRITICAL GAP (= R1)              |
  | TODOS.md updates     | 0 (TODOS.md non scritto, regola del compito)|
  | Scope proposals      | 0 proposed, 0 accepted                      |
  | CEO plan             | skipped by mode                             |
  | Outside voice        | codex: not_installed; native: unavailable   |
  | Lake Score           | N/A                                         |
  | Diagrams produced    | 3 (architettura, stato ideale, guasti)      |
  | Stale diagrams found | 0                                           |
  | Unresolved decisions | 1 (listed below)                            |
  | Reality rows         | 7/7 rows (PLAN_REALITY complete), 0 unverified |
  +====================================================================+
```

### Decisioni prese da Claude (da rivedere)

- Modo HOLD SCOPE; profondità solo strategia; prerequisito `/office-hours` non offerto (nessun utente presente).
- Nessuna domanda fatta: i rilievi sono correzioni di fatti, non scelte di prodotto.

### Decisioni aperte

- R1: quale ancora dei thread usare per S_c (o mostrare l'intervallo). Raccomandazione: mostrare l'intervallo e
  lasciare la decisione alla misura contro un simulatore commerciale (§7 punto 2, che chiede il sì di Mirco).

## GSTACK REVIEW REPORT

| Review | Trigger | Why | Runs | Status | Findings |
|--------|---------|-----|------|--------|----------|
| CEO Review | `/plan-ceo-review` | Scope & strategy | 1 | ISSUES OPEN (not persisted nel registro di gstack) | mode: HOLD_SCOPE, 1 critical gap (R1); 0 CRITICO, 1 ALTO, 4 MEDIO, 4 BASSO |
| Outside Review | codex (not installed); native Plan fallback unavailable | Independent 2nd opinion | 0 | unavailable | no completed external review: Codex non installato, strumento Agent/Plan e TaskStop non disponibili in questa istanza |
| Eng Review | `/plan-eng-review` | Architecture & tests (required) | 0 | — | — |
| Design Review | `/plan-design-review` | UI/UX gaps | 0 | — | — |
| DX Review | `/plan-devex-review` | Developer experience gaps | 0 | — | — |

- **OUTSIDE COVERAGE:** codex, plan-review, unavailable (non installato); ripiego nativo unavailable (Agent tipo Plan e
  TaskStop non offerti). Per `CLAUDE.md` la sessione principale lancia un revisore esterno indipendente.
- **VERDICT:** nessuna revisione CLEAR. NON PULITO (1 ALTO). eng review required (per la skill; per `CLAUDE.md` questo
  documento passa da `plan-ceo-review` più revisore esterno).

**UNRESOLVED DECISIONS:**
- R1: ancora dei thread per S_c nel gruppo C (intervallo o misura contro un simulatore commerciale)
