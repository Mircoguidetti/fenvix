# gstack `plan-ceo-review` su `docs/rtl-fpga/mercato/MERCATO.md` (giro 2)

- **Skill:** gstack `plan-ceo-review`, versione `1.111.7.0` (`~/.claude/skills/gstack/VERSION`), commit gstack `c2a5f2ad6`.
- **Modo:** HOLD SCOPE (deciso da Claude, da rivedere: il documento risponde a una domanda precisa di Mirco con 7 compiti
  fissati; il lavoro è controllarne la correttezza, non allargarlo). Profondità: solo strategia (nessun codice da progettare).
- **Data:** 18/12/2026, 17:36 UTC. Repo HEAD `b249430`, ramo `claude/agenti`; `docs/rtl-fpga/mercato/` e
  `lab/rtl-fpga/mercato/` ancora fuori da git (`git status`: `??`).
- **Letto per intero:** `plan-ceo-review/SKILL.md`, `sections/preamble.md`, `sections/checklist.md`,
  `sections/manifest.json`, `sections/review-sections.md` (in parti, comprese Step 0, Sezioni 1-11, Outside Voice,
  Required Outputs); `MERCATO.md` (325 righe), `STIMA-LAVORO.md`, i due rapporti del giro 1 (`01-plan-ceo-review.md`,
  `02-review.md`); `CLAUDE.md`; `HANDOFF.md`. Letto nelle parti che servono: `PIANO-v4.md` (aggiunta del 17/12 sul guscio,
  U5, Piano B UVM, calendario), `testbench-clienti/STIMA.md` (§1-§4) e `lab/rtl-fpga/testbench-clienti/velocita.py` con
  la sua uscita, `studi/prezzi/PREZZI.md` (§3.3, §4.2), `aziende-ai/ANALISI.md` (§1 punto 3), `n5-clock/RISULTATI-n5.md`;
  tutti i programmi di `lab/rtl-fpga/mercato/calcoli/`, i file di `dati/`, `fonti/velocita-fonti.txt`,
  `fonti/trendforce-top10-2025.txt`, `uvm/RISULTATI-UVM.md`, `uvm/esegui.sh`, `uvm/prova1.sh`, `uvm/log/`.
- **Rifatto da me** (copia del repo senza `.git` in `/tmp/rev3/repo`, uscite in `/tmp/rev3/out`): tutti i comandi di §9
  tranne GitHub e `prepara.sh`: `elenco_aziende.py`, `prove.py`, `gruppi.py` (anche `--per-azienda` e `--senza-sponsor`),
  `gruppi.awk`, `velocita.py`, `velocita.awk`, `costo.py`, `costo.awk`, `piccoli.py`, `piccoli.awk`. Tutti escono con 0 e
  **tutte le 12 uscite sono identiche byte per byte** a quelle del repo (`cmp`). Prova UVM: `prova1.sh` rilanciato in
  `/tmp/rev3/uvm` (lista dei file di `/home/claude/uvmprova2`, usata solo in lettura): UVM 1.2 con `-UVERILATOR` →
  `%Error: Exiting due to 3 error(s)`; UVM 2020.3.1 → `Exiting due to 29 error(s)`, come scritto.
- **Fonti controllate oggi:** BSG PR 797 (non verificata nel giro 1): "pod_4x4 builds under Verilator in about 55
  minutes ... (VCS: about 3 minutes)", "takes 713 s instead of 18 s", "run about 40 times as long as under VCS",
  descrizione del 26/11/2026: **corrisponde**. AWS Builder Center (19/05/2026): "those licenses typically cost 3–5× or
  more than the underlying compute": **corrisponde**. Forum Altair: "DSim Free Individual License is supported until
  September 1, 2026": **corrisponde** (il documento non dà l'indirizzo:
  https://community.altair.com/discussion/66837/). DSim 2,40 $/h: fonte in `PREZZI.md` riga 116 (deepchip ESNUG 580).
- **Non fatto, e perché:** non ho lanciato `gstack-skill-start`, telemetria, `gstack-ceo-mode-handoff`,
  `gstack-review-log`, `gstack-decision-log`, `gstack-learnings-log`, `gstack-tasks add`, scrittura di metriche o di
  TODOS.md (scrivono fuori da questo file; regola del compito). Lanciati solo aiuti che leggono: `gstack-plan-reality rows
  --phase ceo`, `gstack-decision-search` (vuoto). `github_org.py` e `github_codice.py` non lanciati (regola del compito).
  Ricerca del panorama (Aside/WebSearch): solo per controllare fonti citate, non per strategia nuova (HOLD SCOPE).
  **Revisore esterno della skill (Outside Voice): non lanciato da me** (Codex non installato; il compito vieta di lanciare
  altri agenti): lo lancia a parte un'altra istanza, come chiede `CLAUDE.md`.

## Rilievi del giro 1: corretti davvero?

| Rilievo giro 1 | Esito oggi | Prova |
|---|---|---|
| R1 ALTO (S_c con due Verilator diversi) | **Corretto** nel senso chiesto: `costo.py` e `costo.awk` usano S × G / q1 con G = 20,6 (lr10, letto da `parendi_tab3.csv`) e G = 2,296 (sensibilità); In breve 3, §6, N3 riscritti. Resta un errore nuovo nella stessa formula: **N2 qui sotto** | `uscita_costo.txt` righe "G lr10 = 20.600", 20 righe di S_c; uguale in awk |
| R2 MEDIO ("le uniche 19", "al massimo") | Corretto: "almeno 19" (riga 33), "anche prendendole tutte" (riga 51) | MERCATO.md righe 33, 51 |
| R3 MEDIO (date) | Corretto nel testo (righe 17-18). Resto minore: le 114 righe con data `n` (file del 17/12) non hanno "il giorno di lettura" scritto; è implicito (lavoro del 17/12). Non lo conto come rilievo | `awk -F';' 'NR>1 && $6=="n"' dati/prove.csv` → 114 righe, tutte `revisione-17-12` |
| R4 MEDIO (N6 superato) | Corretto: N6 cita N5 provato su 4 chip, non su FPGA | MERCATO.md N6; `RISULTATI-n5.md` righe 12-33 |
| R5 MEDIO (incasso senza programma) | Corretto: `piccoli.py` e `piccoli.awk`, stesse cifre (847.780; 2.543.340; 5.086.680; 5,84-7,19) | `uscita_piccoli.txt`, `uscita_piccoli_awk.txt` |
| R6 BASSO (98 righe, 67 aziende) | Corretto | §2: "98 righe ... 67 con classe P, A, F o N"; `prove.csv`: 67 aziende `revisione-17-12` |
| R7 BASSO (UVM → simulatore a pagamento) | Corretto: "STIMATO; per nome lo nominano 25"; 10 delle 89 in A e B (controllato: Fractile, Morse Micro, Western Digital, Tenstorrent, FuriosaAI, Enfabrica, NVIDIA, AMD, Microsoft, Axelera) | MERCATO.md righe 243-244; `gruppi-per-azienda.csv` |
| R8 BASSO (citazione GEM) | **Corretto solo in MERCATO.md**; `fonti/velocita-fonti.txt` riga 2 dice ancora "unstable and crashed" (il giro 1 chiedeva tutti e due i file): **N6 qui sotto** | `grep -n crashed fonti/velocita-fonti.txt` → riga 2 |
| R9 BASSO (etichette) | Corretto: 2.202-2.711 MISURATO nel repo, 377 s STIMATO; 21,6-50,4 STIMATO | MERCATO.md righe 158-159, 200 |
| 02 M1 (D senza dati) | Corretto: D1 156 / D2 6; D 48,4% fuori, 90,5% in Cina | `uscita_gruppi.txt` |
| 02 M2 (conti a mano) | Corretto (= R5) | `piccoli.py` |
| 02 M3 (B ha l'emulatore) | Corretto: "emulatore o prototipi FPGA"; NVIDIA e Tachyum "solo prototipi FPGA" | `gruppi-per-azienda.csv`: `Nvidia;...;0;1;B`, `Tachyum;...;0;1;B` |
| 02 B1 (conteggi) | Corretto: 594 ricerche, 17 aziende, "7 righe / 6", MaxLinear "senza data" | `github-controllo.md` riga 5; conteggi rifatti (594, 6 aziende in 7 righe, 56 annunci, 16 GitHub, 175 aziende cercate) |
| 02 B2 (Antmicro) | Corretto in MERCATO.md e RISULTATI-UVM.md | RISULTATI-UVM.md riga 24 |
| 02 B3 (log UVM) | Corretto: log rigenerati con `esegui.sh` (percorsi assoluti, conteggi); `obj_12c..g` dichiarati scritti a mano | `log/obj_12b.txt` riga 1 `1 uscita 1 secondi 0`; RISULTATI-UVM.md "Diagnosi" |
| 02 B4 (`prove.py` senza file) | Corretto: `sys.exit(f'ERRORE: manca dati/{f}')` | `prove.py` righe 68-69 |
| 02 B5 (Snyder/ESSENT) | Corretto: tutte e due come q1 a 1 thread, dichiarato STIMATO | `costo.py` docstring; MERCATO.md righe 144-145 |
| 02 B6 (ByteDance, Lightelligence) | Corretto: tolte da `github-esito.csv`; ora D1 in Cina (C1 Cina 1, D1 Cina 57) | `grep -i "bytedance\|lightelligence" dati/github-esito.csv` → nulla |

## Rilievi nuovi per voto

| Voto | Numero | Rilievi |
|---|---|---|
| CRITICO | 0 | |
| ALTO | 1 | N1 |
| MEDIO | 1 | N2 |
| BASSO | 4 | N3, N4, N5, N6 |

### N1 — ALTO — "Il piano non raggiunge il gruppo C" e "strada nuova": il piano ha già questa strada come Piano B

- **Dove:** In breve 3, righe 44-47 ("con il piano com'è scritto non potrà farlo per banchi UVM come quello di OpenTitan
  nemmeno dopo la fase 5 ... il piano fa compilare il banco del cliente proprio da Verilator così com'è"); In breve 4,
  righe 52-54 ("La soluzione concreta è portare il nostro guscio dentro il simulatore a pagamento del cliente"); §7
  riga 270 ("il gruppo C, che oggi il piano non raggiunge"); §7 punto 1, righe 273-274 ("**strada nuova**, da decidere
  con Mirco: **cambia il piano della fase 5**"); N2 della tabella (riga 255); stessa frase in `uvm/RISULTATI-UVM.md` riga 105.
- **Prova:** `docs/rtl-fpga/PIANO-v4.md` righe 498-500: "**Piano B (UVM):** se Verilator non regge i banchi UVM (G0, U0
  o U5), la stessa strada con il simulatore commerciale del cliente (VCS, Xcelium, Questa): il nostro lavoro non cambia,
  ma le licenze in un servizio cloud sono NON VERIFICATE e ogni passo che costa si chiede prima a Mirco". Presente dal
  commit `f06a5ee` del 17/12/2026 (`git log -S"Piano B (UVM)" -- docs/rtl-fpga/PIANO-v4.md`). Anche
  `testbench-clienti/STIMA.md` riga 200 (U8: "Simulatore commerciale (VCS, Xcelium, Questa) accanto al motore su AWS |
  da verificare"). In MERCATO.md la parola "Piano B" non c'è (`grep -n -i "piano b" MERCATO.md` → nulla).
  `CLAUDE.md`, "Vincoli": "Prima di proporre un'idea, controllare che non sia già nei memo".
- **Perché è ALTO:** è la risposta principale a Mirco sul gruppo più grande (82 aziende). Il documento gli dice che il
  piano non arriva al gruppo C e gli chiede una decisione nuova che cambia la fase 5; in realtà il piano ha già quella
  strada, approvata con il resto della fase 5, e la condizione che la fa scattare ("se Verilator non regge i banchi
  UVM") è proprio quella che la prova di §5 misura. La decisione da chiedere è un'altra e più piccola.
- **Correzione proposta:** riscrivere In breve 3-4, §7 (riga 270 e punto 1), N2 (riga 255) e RISULTATI-UVM.md riga 105: "il piano
  ha già il Piano B UVM (`PIANO-v4.md` righe 498-500: guscio con il simulatore a pagamento del cliente); la prova su
  OpenTitan è il primo dato che lo fa scattare: propongo di anticiparlo prima della fase 5 (decisione per Mirco)".
  Restano vere e utili le parti nuove: la prova a 0 € e il fatto che il Piano B dipende da licenze non verificate.

### N2 — MEDIO — S_c = S × G / q1 moltiplica per G anche il banco UVM, che non va più veloce con i thread

- **Dove:** §6 righe 205-207 (formula; "G ... 20,6 su lr10, coerente con S"), tabella righe 214-218, righe 221-222
  ("S_c 9-13,5"), In breve 3 riga 48 ("andremmo 9-13,5 volte il simulatore a pagamento"), N3; `calcoli/costo.py`
  (`sc = s * g / q`) e `costo.awk` (`sc = SU[i]*GG[g]/Q[k]`).
- **Prova:**
  - S con UVM (1,4-2,1) viene da `lab/rtl-fpga/testbench-clienti/velocita.py`: S = (T_VER + b) / (T_NOI + b + rt), con
    il banco b **dentro** il tempo di Verilator ("Velocita' relativa = tempo con Verilator / tempo con noi, con lo stesso
    banco"; b = 26,97 µs al 20%, 107,87 µs al 50%). G = 20,6 invece è il rapporto **del solo chip** (Parendi tab. 3).
  - Quindi S × G / q1 dà al commerciale un tempo per ciclo di (T_VER + b) × G / q1 = T_VER × G / q1 + b × G / q1: il banco
    UVM nel simulatore a pagamento costerebbe G / q1 = 20,6 / 3,2 = 6,4 volte quello che costa in Verilator. Il documento
    non lo dice e non ha una fonte per questo.
  - Controesempio con i numeri, stesso modello di `velocita.py` e stessa formula del valore di `costo.py`, con il banco
    che costa uguale nei due simulatori (la stessa ipotesi che STIMA.md usa fra Verilator e noi): programma
    `/tmp/rev3/sc_banco.py` (fuori dal repo), uscita:
    ```
    G 20.6 q1 3.2 banco 50% rt 10: S 1.40  S_c doc 9.01 (max 201.74)  S_c con banco 5.22 (max 98.66)
    G 20.6 q1 3.2 banco 20% rt 0: S 2.14  S_c doc 13.52 (max 324.06)  S_c con banco 11.46 (max 268.23)
    G 20.6 q1 24.259 banco 50% rt 10: S 1.40  S_c doc 1.19 (max -10.62)  S_c con banco 1.30 (max -7.70)
    G 2.296 q1 3.2 banco 50% rt 10: S 1.40  S_c doc 1.00 (max -15.63)  S_c con banco 1.20 (max -10.21)
    G 2.296 q1 3.2 banco 20% rt 0: S 2.14  S_c doc 1.51 (max -2.00)  S_c con banco 1.66 (max 2.12)
    ```
  - Il numero di testa "9-13,5" diventa **5,2-11,5** (prezzo massimo 98,66-268,23 $/h invece di 201,74-324,06); nei casi
    sfavorevoli l'errore va nell'altro verso (G 2,30: 1,20-1,66 invece di 1,00-1,51).
- **Perché MEDIO e non ALTO:** la conclusione resta ("se il chip scala come lr10, il cliente C ci guadagna molto"; "se
  scala poco è circa in pari"); cambiano i numeri di testa fino a 1,7 volte.
- **Correzione proposta:** in `costo.py` e `costo.awk` calcolare il tempo del commerciale come chip + banco
  (T_VER × G / q1 + b, con b dalle due quote di STIMA.md) e scrivere l'ipotesi sul banco nel simulatore a pagamento
  (STIMATO; non ci sono fonti); aggiornare tabella §6, In breve 3, N3 e L*.

### N3 — BASSO — "I due riferimenti pubblici stanno sotto L*": falso a prezzo 0 con i numeri del documento

- **Dove:** §6 righe 226-229.
- **Prova:** `uscita_costo.txt`, G 20,6 e GEM media: `Lstar_P0` = 1,67 (S 1,4) e 1,08 (S 2,1). DSim 2,40 $/h è **sopra**
  tutti e due. È sotto solo al prezzo medio (`Lstar_P23` 4,22 e 2,78). La frase cita "prezzo 0 e 23" insieme e conclude
  "stanno sotto".
- **Correzione proposta:** "al prezzo medio (L* 2,78-4,22 $/h) i due riferimenti stanno sotto e il cliente perde; a
  prezzo 0 il riferimento DSim (2,40) supera L* (1,08-1,67)". Da rifare comunque dopo N2.

### N4 — BASSO — "La nostra S è misurata": S non è misurata

- **Dove:** §4 riga 152 ("La nostra S è misurata proprio contro quel Verilator di lr10").
- **Prova:** lo stesso documento chiama S = 3 "traguardo", 1,94-2,32 "stima della fase 2" (riga 41) e 1,4-2,1 "STIMA.md"
  (STIMATO); `velocita.py` di STIMA: "T_NOI = 1/27,8 kHz: obiettivo del motore su lr10 (STIMATO, traguardo del piano)".
- **Correzione proposta:** "La nostra S è definita (non misurata) contro quel Verilator di lr10".

### N5 — BASSO — Rimando sbagliato a `PIANO-v4.md` §5

- **Dove:** riga 11 ("fine prevista 12/03/2027, `PIANO-v4.md` §5").
- **Prova:** `grep -n "^## " PIANO-v4.md`: §4 "Calendario" (riga 85), §5 "Organizzazione del lavoro" (riga 120); la data
  12/03/2027 è alla riga 16 (§1) e nella tabella della riga 102 (§4).
- **Correzione proposta:** "§1 e §4".

### N6 — BASSO — Citazione di GEM ancora sbagliata in `fonti/velocita-fonti.txt` (resto di R8)

- **Dove:** `lab/rtl-fpga/mercato/fonti/velocita-fonti.txt` riga 2 ("unstable and crashed").
- **Prova:** il giro 1 (R8, frase del PDF di GEM: "multi-threaded version is unstable and crashes during some
  simulations") chiedeva la correzione "in tutti e due i file"; `grep -n crashed fonti/velocita-fonti.txt` → riga 2.
- **Correzione proposta:** citare la frase esatta.

### Osservazioni che non sono rilievi (senza prova di errore)

- La "prova a 0 € possibile subito" di §7 punto 1 (guscio compilato da Verilator con un banco SystemVerilog piccolo)
  in parte esiste già: N5 T10 ha misurato "15 forme di banco SystemVerilog e 5 forme di banco C++" su un guscio di prova
  (`RISULTATI-n5.md`). Non è lo stesso guscio della fase 5, quindi non lo conto come errore; conviene citarlo.
- Il forum Altair (DSim gratis fino al 1/9/2026) è citato senza indirizzo; la frase è vera (controllata oggi).
- `piccoli.awk` legge lo stesso `gruppi-per-azienda.csv` di `piccoli.py`: per conti di una moltiplicazione basta.

## Verdetto

**NON PULITO**: 0 CRITICO, 1 ALTO (N1), 1 MEDIO (N2), 4 BASSO (N3-N6). Tutti i rilievi del giro 1 (01 e 02) sono
corretti, tranne il resto di R8 in `fonti/velocita-fonti.txt` (N6). Conteggi, velocità, costi e conti piccoli si rifanno
identici nei due modi; le fonti controllate oggi (BSG, AWS, Altair) dicono quello che il documento scrive. Il punto da
correggere prima di chiudere è N1: il documento presenta come mancanza del piano e come strada nuova una cosa che il
piano ha già (Piano B UVM, `PIANO-v4.md` righe 498-500).

---

## Uscite della skill (forma breve)

### Audit del sistema (prima dello Step 0)

- `git log`: ultimi commit N5 (più clock, 18/12); nessuno stash; i file del mercato non sono in git. Nessun TODOS.md;
  nessun design doc di `/office-hours`; il prerequisito `/office-hours` non è offerto (nessun utente presente).
- `gstack-decision-search --scope branch --recent 50`: vuoto. Regole da `CLAUDE.md` (verifica, etichette, conti in due
  modi, "controllare che non sia già nei memo").
- **Retrospettiva:** secondo giro di fila con un errore nel passaggio da S a S_c (giro 1: ancora dei thread; giro 2: il
  banco moltiplicato per G). Schema che si ripete: ogni rapporto di velocità va scritto come tempo per ciclo di chip e
  di banco separati, non come prodotto di rapporti presi da design e scenari diversi. Secondo schema: il documento non
  ha riletto il piano che critica (N1).
- Interfaccia: nessuna (Sezione 11 saltata).

### Step 0

- **0A Premessa.** Il problema vero di Mirco: sapere se il mercato giustifica il prodotto e dove spingere. Il documento
  risponde direttamente. Il costo di non farlo: vendere in fase 6 a un mercato non contato. Premessa sbagliata trovata:
  "il piano non raggiunge C" (N1).
- **0B Codice che c'è già.** Riusa `PREZZI.md` (formula), `STIMA.md` (S con banco), dati del 17/12, Parendi. **Non
  riusa** il Piano B UVM di `PIANO-v4.md` (N1) né la prova del guscio di N5 T10 (osservazione).
- **0C Stato ideale a 12 mesi.**
  ```
  OGGI                              QUESTO DOCUMENTO                         IDEALE A 12 MESI
  169 aziende IA, Verilator in  --> 280 aziende, gruppi A-D con fonti,  --> pilot nel gruppo C con il guscio nel
  2 annunci, nessun conto          costo per gruppo, prova UVM fallita,     loro simulatore (Piano B attivato),
                                   Piano B UVM non visto (N1)               S_c misurato chip+banco, D fuori Cina < 20%
  ```
- **0D Alternative.** Nessuna scelta di approccio da fare (lavoro di verifica): "No new approach decision was needed".
- **0E Modo.** Mode: HOLD SCOPE; approved decisions: none. Il documento ha 7 compiti fissati da Mirco; HOLD li controlla
  uno per uno, dove EXPANSION proporrebbe mercati nuovi che il compito non chiede. (Deciso da Claude, da rivedere;
  `gstack-ceo-mode-handoff` non lanciato perché scrive nei registri.)
- **0F, 0H:** non applicabili in HOLD SCOPE. **0G HOLD:** 1 documento, 10 programmi piccoli, nessun servizio: ok.
  Minimo per l'obiettivo: correggere N1 (testo) e N2 (programma + testo); N3-N6 sono testo.
- **0I Interrogazione nel tempo (per chi corregge):** ora 1: N1 (rileggere `PIANO-v4.md` righe 443-505, riscrivere
  In breve 3-4, §7, N2, RISULTATI-UVM); ore 2-3: N2 in `costo.py` e `costo.awk` (chip + banco), rifare tabella §6 e L*;
  ore 4+: N3-N6, nuovo giro. Umano circa mezza giornata; CC + gstack circa 1 ora.

### Sezioni della revisione

1. **Architettura (del ragionamento).** Catena: censimento → prove → gruppi → costo per gruppo → giudizio. Punti deboli:
   passaggio velocità → costo per C (N2) e giudizio sul piano (N1). 2 rilievi.
   ```
   aziende-tutte.csv ─┐
   emulatore-*.csv ───┼─> prove.py ─> prove.csv ─> gruppi.py / gruppi.awk ─> A, B, C1, C2, D1, D2
   annunci, github, ──┘                                                       │
   sponsor                                                                     v
   velocita-*.csv ─> velocita.py/.awk ─> q1 ─┐                                 giudizio §7 ──> [N1: Piano B di
   parendi_tab3.csv ─> G ────────────────────┼─> costo.py/.awk ─> S_c ─> §6 ──┘          PIANO-v4 non letto]
   STIMA.md (S con banco dentro) ────────────┘   [N2: banco × G/q1]
   ```
2. **Mappa errori e rimedi (per capacità):** 7 percorsi, 2 lacune (N1, N2). Registro sotto.
3. **Sicurezza.** Repo pubblico (`CLAUDE.md`, 15/12): nei file solo fonti pubbliche; nessun segreto; nessun contatto
   con aziende; ricerche di oggi senza nomi del progetto. Nessun problema.
4. **Flusso dei dati e casi limite.** Azienda senza fonti → D1 (gestito); nome sconosciuto o file mancante → `prove.py`
   si ferma (gestito, B4 corretto); sponsor → `--senza-sponsor` (gestito); data `n` → dichiarata (gestito); banco UVM
   nel commerciale → moltiplicato per G/q1 senza dirlo (N2, non gestito). 5 casi, 1 non gestito.
5. **Qualità.** Programmi corti, regole scritte in testa; 1 rilievo (N2, formula).
6. **Prove.** Ogni conto ha un secondo modo con uscita identica (rifatto oggi). Lacuna: tutti e due i modi di `costo`
   usano lo stesso S × G / q1, quindi il secondo modo non può trovare N2. Prova "da QA ostile" fatta: separare chip e
   banco (`/tmp/rev3/sc_banco.py`) cambia i numeri di testa.
7. **Prestazioni.** Non applicabile (programmi da secondi). Nessun problema.
8. **Osservabilità.** Ogni prova ha fonte, tipo e data o "senza data"/`n`. Nessuna lacuna nuova.
9. **Rilascio.** Documento per Mirco. Rischio: che In breve 3-4 porti Mirco a decidere una "strada nuova" che è già
   nel piano (N1). 1 rischio.
10. **Traiettoria.** Reversibilità 5/5 (testo e conti rifacibili). Debito: formula di S_c (N2), fonti (N6). 2 voci.
11. **Design e UX:** SKIPPED (no UI scope).

### Righe di realtà

| premessa | affermazione | ricevuta | esito |
|---|---|---|---|
| gruppi | A 7, B 12, C1 82, C2 17, D1 156, D2 6 | `lab/rtl-fpga/mercato/calcoli/uscita_gruppi.txt:2-7` | verificato (rifatto) |
| velocità | GEM q1 media 3,200; V8/V1 2,296 | `lab/rtl-fpga/mercato/calcoli/uscita_velocita.txt:2,5` | verificato (rifatto) |
| G lr10 | 20,6 = 9,27 / 0,45 | `lab/rtl-fpga/dati/parendi_tab3.csv` (riga lr10) | verificato |
| S con UVM | banco dentro il tempo di Verilator | `lab/rtl-fpga/testbench-clienti/velocita.py:3` | verificato; incoerente con S × G / q1 (N2) |
| piano e gruppo C | "il piano non raggiunge C" | `docs/rtl-fpga/PIANO-v4.md:498` | falso: Piano B UVM (N1) |
| prova UVM | 29 / 26 / 3 / 33 errori | `lab/rtl-fpga/mercato/uvm/log/obj_12b.txt:2` | verificato (rifatto 3 e 29) |
| incasso | 847.780 / 2.543.340 / 5.086.680 $ | `lab/rtl-fpga/mercato/calcoli/uscita_piccoli.txt:2-3` | verificato (rifatto) |
| fonti nuove | BSG, AWS 3-5×, Altair DSim | `lab/rtl-fpga/mercato/fonti/velocita-fonti.txt:5` | verificate oggi sul web |

unverified=0.

```
REALITY: premise-table finding 8 premesse controllate, 1 falsa (N1: il piano ha già il Piano B UVM), 1 incoerente (N2), unverified=0 docs/rtl-fpga/PIANO-v4.md:498
REALITY: already-done finding il Piano B UVM (guscio nel simulatore a pagamento) è già nel piano dal commit f06a5ee del 17/12 docs/rtl-fpga/PIANO-v4.md:498
REALITY: surface-check pass i comandi di §9 esistono e girano con uscite identiche (rifatti in /tmp/rev3) docs/rtl-fpga/mercato/MERCATO.md:303
REALITY: binding-decisions finding nessuna decisione gstack registrata; regola CLAUDE.md "controllare che non sia già nei memo" non rispettata (N1) CLAUDE.md:63
REALITY: numbers finding tutti i numeri rifatti dai dati; S_c moltiplica il banco per G/q1 (N2); L* a prezzo 0 (N3) lab/rtl-fpga/mercato/calcoli/costo.py:57
REALITY: deferred-asks pass i 7 compiti di Mirco sono tutti trattati (§1-§7); CORE-V-VERIF dichiarato non fatto docs/rtl-fpga/mercato/MERCATO.md:29
REALITY: pr-count pass nessuna PR prevista (aprirla chiede il sì di Mirco); nessun .gstack/ship-policy.json CLAUDE.md:38
```
PLAN_REALITY: non lanciato `gstack-plan-reality check` (scrive solo a terminale, ma il file non è ancora salvato al
momento del controllo); 7/7 righe presenti, unverified=0.

### NOT in scope

- Mercati nuovi o prodotti diversi (HOLD SCOPE).
- Rifare la ricerca GitHub e `prepara.sh` (regola del compito; prova UVM rifatta su due casi con i file già scaricati).
- CORE-V-VERIF (dichiarato non fatto dal documento; resta in §8).

### Cosa c'è già

`studi/prezzi/PREZZI.md` (formula, riusata), `testbench-clienti/STIMA.md` (S con banco, riusato ma combinato male: N2),
`aziende-ai-revisione/dati/` (riusati), `aziende-ai/ANALISI.md` (riusato), `n5-clock/RISULTATI-n5.md` (riusato in N6
del documento), **`PIANO-v4.md` Piano B UVM (non riusato: N1)**.

### Distanza dallo stato ideale

Il documento porta il conteggio da "nessun dato" a "almeno 19 + 82 + 17 con fonti" e dà il primo dato misurato su UVM in
Verilator. Mancano: il collegamento al Piano B già scritto (N1) e S_c con il banco separato (N2); il numero che decide
resta la misura contro un simulatore a pagamento (§7 punto 3, sì di Mirco).

### Registro errori e rimedi (per capacità)

| Capacità | Cosa può andare storto | Rimedio oggi | Chi lo vede | Chi deve verificare |
|---|---|---|---|---|
| censimento | nomi doppi | normalizzatore + alias; `prove.py` si ferma | errore esplicito | ok |
| prove | file mancante | `sys.exit` | errore esplicito | ok |
| prove | fonte senza data | scritto "senza data"/`n` | file | ok |
| gruppi | fonti deboli | `--senza-sponsor` | uscita a parte | ok |
| velocità | fonti in contraddizione | dichiarato (§4) | testo | ok |
| costo C | banco UVM moltiplicato per G/q1 | nessuno | **numeri di testa sbagliati ← LACUNA (N2)** | chi corregge `costo.py` |
| giudizio | piano letto in parte | nessuno | **decisione sbagliata chiesta a Mirco ← LACUNA (N1)** | chi corregge MERCATO §7 |

### Registro dei modi di guasto

```
  CAPACITÀ  | GUASTO                         | RIMEDIO? | PROVA? | CHI LO VEDE        | REGISTRATO?
  ----------|--------------------------------|----------|--------|--------------------|------------
  giudizio  | Piano B del piano non visto    | N        | N      | nessuno (silenzio) | N   ← CRITICAL GAP (skill) = N1
  costo C   | banco × G/q1                   | N        | N      | nessuno (silenzio) | N   ← CRITICAL GAP (skill) = N2
  prove     | file mancante                  | S        | S      | errore             | S
  gruppi    | fonte di altro reparto         | S (nota) | S      | testo §2           | S
  UVM       | banco non compila              | S        | S      | log                | S
```
5 righe, 2 lacune critiche per la scala della skill (N1, N2); nella scala di `CLAUDE.md` N1 è ALTO e N2 MEDIO (la
conclusione di N2 non cambia).

### Decisioni di espansione

HOLD SCOPE: 0 proposte, 0 accettate, 0 rinviate.

### Diagrammi

Prodotti: architettura del ragionamento (Sezione 1), stato ideale (0C), modi di guasto. Macchina a stati, rilascio,
ritorno indietro: non applicabili. Diagrammi vecchi nei file toccati: nessuno (MERCATO.md non ha diagrammi).

### Compiti

- [ ] **T1 (P1, umano: ~1h / CC: ~10min)** — testo — collegare il giudizio al Piano B UVM (N1)
  - File: `MERCATO.md` (righe 44-55, 270-278, N2), `uvm/RISULTATI-UVM.md` riga 105.
  - Verifica: `grep -n -i "piano b" MERCATO.md` trova il rimando a `PIANO-v4.md` righe 498-500; nessuna frase "strada nuova".
- [ ] **T2 (P2, umano: ~2h / CC: ~20min)** — costo — S_c con chip e banco separati (N2), poi L* (N3)
  - File: `calcoli/costo.py`, `calcoli/costo.awk`, `MERCATO.md` §6, In breve 3, N3.
  - Verifica: le due uscite uguali; per G 20,6, q1 3,2, banco 50%, rt 10 µs: S_c 5,22 (con banco uguale nei due simulatori).
- [ ] **T3 (P3, umano: ~15min / CC: ~5min)** — testo — N4, N5, N6.
  - Verifica: rilettura di MERCATO.md righe 11, 152 e `fonti/velocita-fonti.txt` riga 2.

### Riepilogo

```
  +====================================================================+
  |            MEGA PLAN REVIEW — COMPLETION SUMMARY                   |
  +====================================================================+
  | Mode selected        | HOLD SCOPE                                  |
  | System Audit         | conti rifatti identici; file non in git     |
  | Step 0               | HOLD; nessuna decisione di approccio        |
  | Section 1  (Arch)    | 2 issues (N1, N2)                           |
  | Section 2  (Errors)  | 7 percorsi, 2 GAPS                          |
  | Section 3  (Security)| 0 issues, 0 High                            |
  | Section 4  (Data/UX) | 5 casi, 1 non gestito                       |
  | Section 5  (Quality) | 1 issue (N2)                                |
  | Section 6  (Tests)   | diagramma fatto, 1 gap                      |
  | Section 7  (Perf)    | 0 issues                                    |
  | Section 8  (Observ)  | 0 gaps                                      |
  | Section 9  (Deploy)  | 1 rischio                                   |
  | Section 10 (Future)  | Reversibility: 5/5, debt items: 2           |
  | Section 11 (Design)  | SKIPPED (no UI scope)                       |
  +--------------------------------------------------------------------+
  | NOT in scope         | written (3 items)                           |
  | What already exists  | written                                     |
  | Dream state delta    | written                                     |
  | Error/rescue registry| 7 rows, 2 GAPS                              |
  | Failure modes        | 5 total, 2 CRITICAL GAPS (N1, N2)           |
  | TODOS.md updates     | 0 (TODOS.md non scritto, regola del compito)|
  | Scope proposals      | 0 proposed, 0 accepted                      |
  | CEO plan             | skipped by mode                             |
  | Outside voice        | non lanciato da questa istanza (a parte)    |
  | Lake Score           | N/A                                         |
  | Diagrams produced    | 3 (architettura, stato ideale, guasti)      |
  | Stale diagrams found | 0                                           |
  | Unresolved decisions | 1 (sotto)                                   |
  | Reality rows         | 7/7 rows, 0 unverified                      |
  +====================================================================+
```

### Decisioni prese da Claude (da rivedere)

- Modo HOLD SCOPE; profondità solo strategia; prerequisito `/office-hours` non offerto (nessun utente presente).
- Voto ALTO a N1 (risposta principale a Mirco e decisione chiesta sbagliata) e MEDIO a N2 (conclusione invariata).
- Nessuna domanda fatta: i rilievi sono correzioni di fatti, non scelte di prodotto.

### Decisioni aperte

- N1: se anticipare il Piano B UVM prima della fase 5 è una decisione di Mirco (cambia l'ordine del piano e può
  chiedere licenze: punti 1 e 3 di "Autorizzazione" in `CLAUDE.md`).

## GSTACK REVIEW REPORT

| Review | Trigger | Why | Runs | Status | Findings |
|--------|---------|-----|------|--------|----------|
| CEO Review | `/plan-ceo-review` | Scope & strategy | 2 | ISSUES OPEN (non registrato nel registro di gstack) | mode: HOLD_SCOPE; giro 2: 0 CRITICO, 1 ALTO, 1 MEDIO, 4 BASSO |
| Outside Review | non lanciato da questa istanza | Independent 2nd opinion | 0 | a parte | lo lancia un'altra istanza (regola del compito e di `CLAUDE.md`) |
| Eng Review | `/plan-eng-review` | Architecture & tests | 0 | — | — |
| Design Review | `/plan-design-review` | UI/UX gaps | 0 | — | — |

- **VERDICT:** NON PULITO (1 ALTO: N1).

**UNRESOLVED DECISIONS:**
- N1: anticipare il Piano B UVM (decisione di Mirco).
