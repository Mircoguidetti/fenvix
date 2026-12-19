# plan-ceo-review sul ricontrollo del mercato (giro 2, 19/12/2026)

- **Skill:** gstack `plan-ceo-review` 1.111.7.0 (`/root/.claude/skills/gstack/plan-ceo-review/SKILL.md`), letta per
  intero con `sections/preamble.md` e `sections/review-sections.md` (1.933 righe). Istanza nuova e separata.
- **Modo:** HOLD SCOPE, profondità "solo strategia e correttezza dei numeri". Deciso dal chiamante; deciso da Claude, da
  rivedere. Le domande della skill (modo, design doc, learnings, TODO) hanno preso la raccomandazione: deciso da
  Claude, da rivedere.
- **Bersaglio:** `docs/rtl-fpga/mercato/ricontrollo/RICONTROLLO.md` dopo le correzioni del giro 1 (commit 8304d44;
  HEAD a247835, ramo `claude/agenti`), e le parti di `MERCATO.md` e `lab/rtl-fpga/mercato/ricontrollo/` toccate dallo
  stesso commit.
- **Non lanciati, per vincolo del chiamante:** `gstack-skill-start`, telemetria, `gstack-*-log`, Codex, `git fetch`,
  commit e push. Lanciati solo strumenti di lettura: `gstack-plan-reality rows --phase ceo`, `gstack-decision-search
  --scope branch --recent 50` (uscita vuota).
- Nessun file del repo modificato tranne questo. Le prove su copie sono in `/tmp/g2w/` (fuori dal repo).

## Esito

**PULITO: 0 CRITICO, 0 ALTO, 2 MEDIO, 3 BASSO.**

Tutti i numeri escono uguali (rifatti da me, sotto). Le correzioni del giro 1 sono giuste, tranne due punti: una
correzione nuova dice più di quello che i dati reggono (rilievo 1: il "28,5%" del campione D1) e due correzioni di
`RICONTROLLO.md` non sono passate nel riassunto aggiunto in `MERCATO.md` §10-bis (rilievo 2). La conclusione del
ricontrollo ("il ricontrollo non ribalta `MERCATO.md`; C1 resta più grande di A+B") regge: C1 / (A+B) scende sotto 1
solo se almeno 66 delle 99 D1 fuori dalla Cina usano Verilator (conto sotto).

## Conti rifatti (da `lab/rtl-fpga/mercato`, uscite in `/tmp`, `diff` con i file salvati)

| Comando | Risultato |
|---|---|
| `python3 -I ricontrollo/terzo_modo.py` | uguale a `uscita_terzo_modo.txt` (A 7, B 12, C1 82, C2 17, D1 156, D2 6; fuori 4/12/81/15/99/6; 10 "1" senza la parola) |
| `python3 -I ricontrollo/terzo_modo.py --senza-sponsor` | uguale a `uscita_terzo_modo_senza_sponsor.txt` (A 6, B 11, C1 83, C2 18) |
| `python3 -I ricontrollo/estrapola.py` | uguale a `uscita_estrapola.txt` (29,4; 149,0; soglia 25 su 99; tasso 13,6%) |
| `awk -F';' -f ricontrollo/estrapola.awk dati/gruppi-per-azienda.csv` | uguale a `uscita_estrapola_awk.txt` |
| `python3 -I ricontrollo/costo_terzo.py` | uguale a `uscita_costo_terzo.txt` (46.84, 5.55, 2.203, 1.58, 2.43, 5.22, 11.46) |
| `python3 -I ricontrollo/intervalli.py` e la riga awk del suo commento | uguale a `uscita_intervalli.txt`; awk: `73.5 28.5` |
| `python3 -I ricontrollo/campione.py` | uguale a `uscita_campione.txt` (12 C1, 15 D1) |
| `awk -F';' -f ricontrollo/c1_emulatore.awk dati/gruppi-per-azienda.csv \| sort` | uguale a `uscita_c1_emulatore.txt` (Cina 1; fuori 45 con, 36 senza) |
| Gli 11 comandi di `MERCATO.md` §9, in una copia dell'albero (`/tmp/g2w/f`) | `diff -r` di `dati/` e `calcoli/` con il repo: vuoto |
| I 7 numeri del costo nei file del repo (`grep -F`) | 46.84, 5.55, 1.58, 2.43, 5.22, 11.46 in `calcoli/uscita_costo.txt` (e `_awk`); 2.203 in `calcoli/uscita_piccoli.txt` riga 8 (e `_awk`) |
| Prova per mutazione del giro 1, rifatta: nella copia, regola UVM di `prove.py` riga 60 ridotta a `('1',)` | `gruppi.py`: C1 fuori **58**, C2 30; `terzo_modo.py`: C1 **81**, C2 15. Come scritto in §1 |
| Riassunti UVM `ricontrollo/uvm-log/` contro `uvm/log/` (tolti i percorsi, righe ordinate) | uguali tranne la riga "secondi" (1 s di differenza); "Exiting due to 29 / 26 / 3 error(s)"; Antmicro `UVM_ERROR : 0` |
| `git ls-remote --tags https://github.com/verilator/verilator.git` | ultima `v5.054`: "è l'ultima versione" giusto |
| Dati di §5 (python su `dati/gruppi-per-azienda.csv`) | 36 C1 fuori senza emulatore né FPGA; tutte uvm 1; 7 con sim_comm 1 (DeepX, EdgeCortix, Delos Data, Niobium, SiPearl, Novatek, Renesas): giusto; Arm è fra le 36 |
| "Gli altri 5 non cambiano gruppo" (§3) | Delos, OXMIQ, Niobium, Neurophos hanno sim_comm 1 (restano C1 anche con uvm 0); AMD è B per il file GitHub: giusto |
| `dati/github-esito.csv` | 15 righe con verilator 1; Morse Micro `verilator n, cocotb 1`: "15 file" giusto |
| `ricontrollo/campione-d1.csv` | 11 cercate, 16 ricerche (2+2+2+2+2+1+2+1+1+0+1), 1 trovata, 3 non cercate, Cadence esclusa: giusto |

## Fonti lette a campione (WebFetch, 19/12/2026)

- **PlanV**, https://dvcon-proceedings.org/wp-content/uploads/DVConEU_2025_paper_107.pdf, tab. II: "uvm_test_1 Pass
  Pass", "uvm_test_2 Fail N/A", "uvm_test_cvv Pass Fail"; "All three testbenches were first validated in QuestaSim".
  Come §3 e §5.
- **Morse Micro**, https://jobs.blackbird.vc/companies/morse-micro/jobs/80993533-senior-verification-engineer:
  "across SV simulation, Verilator CASIM, assertions"; "System Verilog, UVM or Formal". Come §3.
- **Neuchips**, https://freehire.me/jobs/design-verification-dv-engineer-chuang-xin-zhi-hui-gu-fen-you-xian-gong-si-2ixjjuib:
  Hsinchu (Taiwan), 6/11/2026, "Familiarity with SystemVerilog and UVM"; Verilator non nominato. Come §4.
- **Arm**, comunicato Cadence del 5/4/2021,
  https://www.businesswire.com/news/home/20210405005185/en/Cadence-Unveils-Next-Generation-Palladium-Z2-and-Protium-X2-Systems-to-Dramatically-Accelerate-PreSilicon-Hardware-Debug-and-Software-Validation:
  Tran Nguyen di Arm, "With the new Cadence Palladium Z2 system, we have seen up to 50% improvement in performance".
  Conferma quello che §5 scrive come RIPORTATO (ora letto da me).

## Correzioni del giro 1: giuste e complete?

| Rilievo del giro 1 | Correzione | Verdetto |
|---|---|---|
| "36, primo bersaglio" oltre i dati | §5: "È un massimo", Arm | giusta in `RICONTROLLO.md`; **non passata** in `MERCATO.md` §10-bis (rilievo 2) |
| "i banchi UVM per VCS non girano" troppo generale | §5 divide "reggono" / "non reggono"; PlanV 2 su 3 | giusta (PlanV riletto) |
| 13 → 10 citazioni | `terzo_modo.py` riattacca i campi in più | giusta (uscita: 10) |
| abbinamento dei nomi non indipendente | scritto in §1 e nel programma | giusta |
| 16 → 15 file GitHub | §3 | giusta |
| costo senza programma | `costo_terzo.py`, 7 numeri | giusta; resta "9 numeri" nell'intestazione del programma (rilievo 5) |
| campione D1 non salvato e senza intervalli | `campione-d1.csv`, `intervalli.py` | file giusto; **l'intervallo D1 è sbagliato** (rilievo 1) |
| estrapolazione che non cambia i rapporti | soglia 25 su 99 | numero giusto; frase logica da sistemare (rilievo 3) |
| riassunti UVM solo in `/tmp` | `ricontrollo/uvm-log/` | giusta |
| ordine di `c1_emulatore.awk` | `\| sort` nel commento d'uso | giusta |
| "tre modi" troppo largo | §1 dice cosa ha tre modi | giusta in `RICONTROLLO.md`; **non passata** in `MERCATO.md` §10-bis (rilievo 2) |
| "Tempo reale" mancante | `piano-b-uvm/STIMA.md` §"Tempo reale" | presente (righe 32-38) |

Nota: il giro 1 (rilievo 6) chiamava "caso peggiore" il caso in cui ogni D1 senza Verilator va in C1 (soglia 50). Per
il Piano B il caso peggiore è l'altro (nessuna D1 in C1, soglia 25). Il documento ha scelto quello giusto, il più
prudente.

## Rilievi

### 1. MEDIO: "Con 0 su 11, la quota di D1 con Verilator è al massimo 28,5%" conta come "no" 10 aziende senza dati

Cosa dice: `RICONTROLLO.md` riga 68, "per le altre 10 nessun annuncio leggibile. Con 0 su 11, la quota di D1 con
Verilator è al massimo 28,5% (95%, una coda)"; righe 75-76, "e il campione dice al massimo 28,5%. Il caso è possibile
ma lontano dai dati". `intervalli.py` riga 6 fa il conto con n = 11.

Prova:
- `ricontrollo/campione-d1.csv`: delle 11 cercate, 10 hanno esito "nessun dato", "nessun annuncio di verifica RTL
  trovato" o "nessun dato sugli strumenti RTL". Solo Neuchips ha una pagina che dice quali strumenti usa. Una ricerca
  che non trova pagine non osserva "non usa Verilator" (`MERCATO.md` riga 37: "'non nominato' non vuol dire 'non
  usato'").
- Conto (python e awk): con 1 osservazione utile e 0 Verilator il limite alto al 95% è **97,5%**
  (`1 - 0.025^(1/1)`), non 28,5% (che vale solo se tutte e 11 fossero osservazioni). Il campione quindi non dà nessun
  limite utile.
- Nella stessa correzione è sparita la riserva della versione 6835746 (riga 64): "Limite: chi ha una fonte pubblica
  è di solito più grande; i tassi in D1 possono essere diversi." Così "lontano dai dati" poggia sul 13,6% delle
  aziende con fonte, trasferito alle D1 senza dirlo, e su un 28,5% che non regge. Inoltre 25 su 99 = 25,3%, già
  sotto 28,5%: anche preso per buono, il 28,5% non rende il caso "lontano".

Effetto: la conclusione resta (C1 > A+B finché meno di 66 delle 99 D1 usano Verilator: `81/(16+x) < 1` solo per
x ≥ 66). Cambia solo la forza della frase sulla soglia 2.
Correzione proposta: "Con 1 sola azienda su 11 con dati, il campione non dà un limite sulla quota di D1 con Verilator";
rimettere la riserva sui tassi delle D1; in `intervalli.py` togliere o rinominare la riga D1; "lontano dai dati" →
"sopra il tasso di oggi (13,6%) fra le aziende con una fonte, che però possono essere diverse dalle D1".

### 2. MEDIO: `MERCATO.md` §10-bis ripete due affermazioni corrette in `RICONTROLLO.md`

Cosa dice: `MERCATO.md` righe 413-416 (aggiunte nel commit 8304d44): "conti rifatti in tre modi" e "numeri nuovi (36
aziende C1 senza emulatore fuori dalla Cina)".

Prova:
- "36 aziende C1 senza emulatore": Arm è fra le 36 (python su `dati/gruppi-per-azienda.csv`, sopra) e usa Palladium
  Z2 (comunicato Cadence del 5/4/2021, citazione sopra). `RICONTROLLO.md` §5 riga 86-88 dice giustamente "non
  nominano" e "È un **massimo**"; il riassunto in `MERCATO.md` no. È la stessa affermazione del rilievo 1 (MEDIO) del
  giro 1.
- "conti rifatti in tre modi": `RICONTROLLO.md` §1 dice che hanno tre modi solo i gruppi e 7 numeri del costo;
  velocità e conti piccoli ne hanno due. È il rilievo 4 del giro 1.
- (minore) "fonti ... di un campione di C1 e D1 rilette": le D1 non hanno fonti da rileggere, sono state cercate di
  nuovo.

Effetto: chi legge solo `MERCATO.md` (il documento principale per Mirco) trova il numero senza il suo limite.
Correzione proposta: "gruppi e 7 numeri del costo rifatti in tre modi, il resto in due"; "36 aziende C1 che non
nominano un emulatore (è un massimo: Arm ne usa uno)"; "campione di D1 cercato di nuovo".

### 3. BASSO: la soglia "solo se almeno 25 ... e nessuna D1 è C1" mette una condizione che non è necessaria

`RICONTROLLO.md` righe 74-75 (e la stampa di `estrapola.py` e `estrapola.awk`). Il rapporto è `(81 + y) / (16 + x)`,
con x le D1 con Verilator e y le D1 che vanno in C1: scende sotto 2 quando x > 24,5 + y/2. Controesempio: x = 30,
y = 2 dà 83 / 46 = **1,80** (python e awk), sotto 2 anche se due D1 sono C1. La frase giusta: "serve che almeno 25
delle 99 D1 usino Verilator (25 se nessuna D1 è C1, di più se qualcuna lo è)". Il numero 25 è giusto (81/41 = 1,976;
81/40 = 2,025).

### 4. BASSO: "per tutte e 36 la fonte è un solo annuncio di lavoro": sono 34 su 36

`RICONTROLLO.md` riga 87. Comando: per le 36, fonti in `dati/prove.csv` divise sul `|`, tolte quelle "fondi:".
Risultato: 2 aziende con due fonti, Quadric (due annunci: builtin.com 7359388 e jobs.uncorkcapital.com 19287241) ed
EdgeCortix (annuncio builtin.com 8069223 e comunicato Cadence del 2021). La frase viene dal rapporto del giro 1, che
diceva lo stesso. Il senso non cambia (resta un massimo). Correzione: "per 34 delle 36 la fonte è un solo annuncio di
lavoro, per le altre 2 due fonti".

### 5. BASSO: `costo_terzo.py` dice "9 numeri" e ne stampa 7

`sed -n 2p ricontrollo/costo_terzo.py`: "terzo modo, scritto da zero, per 9 numeri del conto del costo";
`python3 -I ricontrollo/costo_terzo.py | wc -l`: 7. `RICONTROLLO.md` §1 e `revisore-esterno.md` ("9 → 7 numeri")
dicono 7. Correzione: "7 numeri" nell'intestazione.

### Osservazioni (non sono rilievi)

- §3 mette GreenWave fra le pagine che "potevano cambiare un gruppo": GreenWave Radios ha anche sim_comm 1, quindi
  resta C1 comunque. Rileggerla non fa danno.
- `MERCATO.md` §2 tabella riga 117 dice ancora "34 / 116" per i prototipi FPGA, ma la nota sotto (righe 121-123) dice
  "almeno 35": va bene così.

## Parte strategica (sezioni della skill, HOLD SCOPE, solo strategia)

- **0A Premessa:** il problema vero è "il lavoro veloce ha saltato qualcosa che ribalta il giudizio sul Piano B?". Il
  ricontrollo risponde in modo diretto. Non farlo vorrebbe dire decidere il Piano B UVM su un lavoro non riletto.
- **0B Cosa c'è già:** usa `calcoli/`, `uvm/` e aggiunge solo programmi piccoli che partono dai file grezzi: giusto.
- **0C Dove porta:**
  ```
  OGGI (MERCATO.md)            QUESTO RICONTROLLO               TRA 12 MESI
  gruppi su fonti pubbliche -> numeri confermati, D1 ancora  -> misure sui banchi dei clienti C1
  D1 = 99 fuori dalla Cina     quasi tutto ignoto                (G, q1, licenze): §5 ultimo punto
  ```
- **0D / 0E:** nessuna scelta di approccio; modo HOLD SCOPE (deciso dal chiamante, da rivedere). Nessuna nuova
  decisione di approccio è servita.
- **0G HOLD:** scopo minimo e giusto; nessuna aggiunta proposta. Le correzioni dei rilievi 1-5 sono dentro lo scopo
  (frasi e un'intestazione).
- **0I:** chi riprende deve sapere che il gruppo D1 resta quasi tutto ignoto (1 dato su 11 nel campione) e che il 36 è
  un massimo.
- **Sezioni 1-10:** è un rapporto di numeri, senza codice di prodotto, servizi, dati utente o rilasci. Architettura,
  sicurezza, prestazioni, osservabilità, rilascio: nessun rilievo (non si applicano). Errori dei programmi: `terzo_modo.py`
  si ferma con `assert`/messaggio su nomi doppi o mancanti, nessun errore muto trovato. Prove (sez. 6): ogni conto
  nuovo ha il secondo modo, rifatto da me (sopra). Sez. 10: reversibilità 5/5 (solo documenti). Sez. 11: SALTATA
  (niente interfaccia).
- **Mappa dei guasti (a livello di capacità):**

| Capacità | Cosa può andare storto | Salvato? | Chi lo vede |
|---|---|---|---|
| Gruppi A-D | errore in `prove.py` | sì: terzo modo dai file grezzi (mutazione rifatta: 58 contro 81) | `diff` |
| Campione D1 | "nessun dato" contato come "no" | no | rilievo 1 |
| Riassunto in `MERCATO.md` | correzioni non riportate | no | rilievo 2 |
| C1 senza emulatore | "0" da annunci | sì, scritto come massimo in §5 | testo |
| Prova UVM | ambiente diverso | sì, log nel repo e confrontati | `ricontrollo/uvm-log/` |

- **Righe di realtà:**
  - REALITY: premise-table finding 24 affermazioni controllate, 19 giuste, 5 da correggere (rilievi 1-5), unverified=0 docs/rtl-fpga/mercato/ricontrollo/RICONTROLLO.md:68
  - REALITY: already-done n/a `git fetch` vietato dal chiamante; HEAD locale a247835 contiene 8304d44 docs/rtl-fpga/mercato/ricontrollo/RICONTROLLO.md:1
  - REALITY: surface-check pass i 9 comandi del ricontrollo e gli 11 di §9 girano con uscita 0 e danno i file del repo lab/rtl-fpga/mercato/ricontrollo/intervalli.py:4
  - REALITY: binding-decisions pass `gstack-decision-search` vuoto; regole di `CLAUDE.md` (secondo modo, etichette) rispettate tranne il rilievo 1 docs/rtl-fpga/mercato/ricontrollo/RICONTROLLO.md:74
  - REALITY: numbers finding ogni numero rifatto dai dati e uguale; il 28,5% è un conto giusto su un'ipotesi sbagliata lab/rtl-fpga/mercato/ricontrollo/intervalli.py:6
  - REALITY: deferred-asks pass nessuna issue collegata; STIMA.md 1c (campione dei "no") ora scritto come limite in §5 docs/rtl-fpga/mercato/ricontrollo/RICONTROLLO.md:87
  - REALITY: pr-count n/a nessuna pull request (lavoro su `claude/agenti`) docs/rtl-fpga/mercato/ricontrollo/RICONTROLLO.md:1
  - `gstack-plan-reality check` non lanciato (la riga already-done non si può fare senza fetch).

## Voce esterna

Non lanciata da questa istanza: Codex vietato dal chiamante, e la riserva della skill (agente `Plan` in background con
`TaskStop`) non è fra i miei strumenti. Il revisore esterno nuovo lo lancia il chiamante (regola di `CLAUDE.md`).
OUTSIDE_VOICE_UNAVAILABLE.

## GSTACK REVIEW REPORT

| Review | Trigger | Why | Runs | Status | Findings |
|--------|---------|-----|------|--------|----------|
| CEO Review | `/plan-ceo-review` | Scope & strategy | 2 | CLEAR (PULITO: 0 C, 0 A, 2 M, 3 B) | mode: HOLD_SCOPE, 0 critical gaps |
| Outside Review | non lanciato (vincolo del chiamante: niente Codex; riserva nativa non disponibile) | Independent 2nd opinion | 0 | unavailable | no completed external review |
| Eng Review | `/plan-eng-review` | Architecture & tests (required) | 0 | — | — |
| Design Review | `/plan-design-review` | UI/UX gaps | 0 | — | — |
| DX Review | `/plan-devex-review` | Developer experience gaps | 0 | — | — |

- **OUTSIDE COVERAGE:** codex, plan-review, non lanciato per vincolo del chiamante; nessuna revisione esterna
  completata da questa istanza.
- **Registro:** `gstack-review-log` non lanciato (vincolo del chiamante): questa riga non è salvata (not persisted).
- **VERDICT:** CEO CLEARED (PULITO, 0 critici e 0 alti); eng review required (il chiamante usa `review` sui programmi).

NO UNRESOLVED DECISIONS
