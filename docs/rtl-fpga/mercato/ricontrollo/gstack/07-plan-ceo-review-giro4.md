# plan-ceo-review sul ricontrollo del mercato (giro 4, 19/12/2026)

- **Skill:** gstack `plan-ceo-review` 1.111.7.0 (`/root/.claude/skills/gstack/plan-ceo-review/SKILL.md`, non
  modificata), letta per intero con `sections/preamble.md`, `sections/review-sections.md` (1.933 righe) e
  `sections/checklist.md`. Istanza nuova e separata.
- **Modo:** HOLD SCOPE, profondità "solo strategia e correttezza dei numeri". Deciso dal chiamante; deciso da Claude, da
  rivedere. Le altre domande della skill (design doc, learnings, TODO, prossimo passo) hanno preso la raccomandazione:
  deciso da Claude, da rivedere.
- **Bersaglio:** le correzioni del giro 3 (commit ffc61c0, HEAD, ramo `claude/agenti`, albero pulito):
  `git diff 54a2e4d ffc61c0 -- docs/rtl-fpga/mercato lab/rtl-fpga/mercato`, cioè
  `docs/rtl-fpga/mercato/ricontrollo/RICONTROLLO.md` e `MERCATO.md` §10-bis. Domanda: il testo corretto dice solo quello
  che i dati reggono?
- **Non lanciati, per vincolo del chiamante:** `gstack-skill-start`, telemetria, `gstack-*-log`, Codex, `git fetch`,
  commit e push. Lanciato solo `gstack-plan-reality rows --phase ceo` (sola lettura). Niente rete.
- Nessun file del repo cambiato tranne questo. Uscite dei conti rifatti in `/tmp/g4/` (fuori dal repo).

## Esito

**PULITO: 0 CRITICO, 0 ALTO, 1 MEDIO, 3 BASSO.**

Tutti i numeri nuovi o cambiati escono uguali dai dati (rifatti in due modi, più un terzo conto a mano). Nessun gruppo,
nessuna soglia e la conclusione non cambiano. Restano frasi che dicono un po' più dei dati: una vecchia in `MERCATO.md`
§10-bis (la stessa che il giro 3 ha corretto solo in `RICONTROLLO.md`) e tre piccole in `RICONTROLLO.md`, due delle quali
sono correzioni del giro 3 fatte a metà.

## Conti rifatti (da `lab/rtl-fpga/mercato`, Python 3.13.18, mawk 1.3.4)

| Comando | Risultato |
|---|---|
| `python3 -I ricontrollo/c1_dettagli.py` | uscita 0; uguale a `uscita_c1_dettagli.txt` (36; 7 e 29; 34 con una fonte, 2 con più fonti: EdgeCortix, Quadric; 37) |
| `awk -F';' -f ricontrollo/c1_dettagli.awk dati/gruppi-per-azienda.csv dati/prove.csv` | uscita 0; uguale a `uscita_c1_dettagli_awk.txt` |
| `awk -F';' -f ricontrollo/conta_d1_github.awk dati/gruppi-per-azienda.csv dati/github-org.csv dati/github-org-2.csv dati/github-codice.csv dati/github-codice-2.csv` | uscita 0; uguale a `uscita_conta_d1_github_awk.txt` (70; 7) |
| `python3 -I ricontrollo/conta_d1_github.py` | uscita 0; uguale a `uscita_conta_d1_github.txt` (70; 7, stessi nomi) |
| Terzo conto a mano (Python, fonti divise su `\|` e ripulite, non solo su `" \| "`) | 36 aziende, 34 con una fonte, 2 con due; nessuna delle 36 senza fonte |
| Tipo delle 34 fonti uniche (`dati/prove.csv`) | tutte indirizzi di annunci di lavoro (builtin, greenhouse, lever, wellfound, pagine "careers"/"jobs"); 26 con `tipo_fonte` "annuncio", 10 dalla revisione del 17/12 |
| `16 / 118 × 99` | 13,42: "13,4" giusto |
| Colonne dei dati (`gruppi-per-azienda.csv`, `aziende-tutte.csv`, `censimento-nuovo.csv`) | nessuna colonna di grandezza (dipendenti, fatturato): "nessun dato sulla grandezza nel repo" giusto; ci sono 96 link "fondi:" in `prove.csv`, ma sono link, non numeri |

## Correzioni del giro 3: giuste?

| Rilievo del giro 3 (fonte) | Correzione in ffc61c0 | Controllo | Verdetto |
|---|---|---|---|
| `MERCATO.md` §10-bis "al massimo 36 non nominano un emulatore" (05 B1, 06 M1) | "36 ... né un emulatore né prototipi FPGA: è un massimo di quelle che non ne usano uno, per esempio Arm usa Palladium" | 36 senza nessuno dei due (dati); Arm fra le 36 | giusta |
| "In breve": fonti di A e B rilette (esterno M1) | "le prove 'Verilator sì' di A e B ... (le prove di emulatore e FPGA che separano A da B non le ho rilette)" | `fonti-verificate.csv`: per A e B solo righe "verilator" (più la citazione UVM di Morse Micro) | giusta in `RICONTROLLO.md`; **non portata in `MERCATO.md` §10-bis** (rilievo 1) |
| 13,5 → 13,4 (05 B2, 06 B2, esterno B1) | "13,4" | 16/118×99 = 13,42 | giusta |
| "più grande" senza etichetta (06 B3) | "STIMATO ...; nessun dato sulla grandezza nel repo" | colonne dei dati controllate | giusta |
| "4 pagine che potevano cambiare un gruppo" (06 B4) | "più GreenWave", "tutte e 4" | il "4 pagine che potevano cambiare" è rimasto | **a metà** (rilievo 3) |
| 7/29, 34/36, 70 senza secondo modo (06 B5, esterno B2) | `c1_dettagli.py`/`.awk`, `conta_d1_github.awk` | rifatti: uguali | giusta |
| riga "cosa vendiamo e a chi" mancante (esterno B3) | aggiunta, "la stessa di `MERCATO.md`" | confrontata con `MERCATO.md` righe 8-14 | aggiunta, ma non è la stessa (rilievo 4) |
| 37 in `RICONTROLLO.md` §5 (06 M1, collegato) | "senza un emulatore nominato, FPGA ammessa, sono 37: Olix nomina solo FPGA" | Olix: emulatore 0, fpga 1 | giusta; la frase dopo sbaglia il limite (rilievo 2) |
| Tabella §7, riga del giro 3 | "PULITO 0/0/0/2, 0/0/1/4, 0/0/1/3" | `05-...` 0/0/0/2; `06-...` riga 168 "C 0 / A 0 / M 1 / B 4"; `revisore-esterno.md` riga 29 "0, 0, 1, 3" | giusta |

## Rilievi

### 1. MEDIO: `MERCATO.md` §10-bis dice ancora "fonti di A, B ... rilette"

Cosa dice: `MERCATO.md` righe 414-415: "conti rifatti (i gruppi in tre modi), fonti di A, B e di un campione di C1
rilette".

Prova:
- `RICONTROLLO.md` righe 17-18, corrette al giro 3: "le prove 'Verilator sì' di A e B ... (le prove di emulatore e FPGA
  che separano A da B non le ho rilette)".
- `lab/rtl-fpga/mercato/ricontrollo/fonti-verificate.csv`: per le 19 aziende di A e B ci sono solo righe del gruppo
  "verilator" (più la citazione UVM di Morse Micro); nessuna prova di emulatore o FPGA riletta.
- È la stessa frase che il revisore esterno del giro 3 ha segnato MEDIO (`revisore-esterno.md` riga 32) e che è stata
  corretta solo in `RICONTROLLO.md`. Il diff del giro 3 tocca la frase dopo (§10-bis righe 415-417) ma non questa.

Effetto: chi legge solo `MERCATO.md` crede che anche le prove che separano A da B siano state rilette. Nessun numero né
gruppo cambia. Correzione: "le prove 'Verilator sì' di A e B e un campione di C1 rilette (non quelle di emulatore e FPGA)".

### 2. BASSO: "quante non ne usano uno è al massimo 36" vale per "né emulatore né FPGA", non per l'emulatore

Cosa dice: `RICONTROLLO.md` righe 97-99: "senza un emulatore nominato, FPGA ammessa, sono 37: Olix nomina solo FPGA).
Quante non **nominano** un emulatore è un numero esatto; quante non ne **usano** uno è al massimo 36".

Prova: la frase parla di "un emulatore", quindi "uno" è un emulatore. Le C1 fuori dalla Cina che non nominano un
emulatore sono 37 (`uscita_c1_dettagli.txt` riga 3); Olix (emulatore 0, fpga 1 in `gruppi-per-azienda.csv`) può non
usarne uno. Il massimo di quelle che non usano un emulatore è quindi 37; 36 è il massimo di quelle che non usano né un
emulatore né prototipi FPGA. Anche l'elenco del giro 3 (riga 143) ripete "'al massimo' vale per chi non ne usa uno".
`MERCATO.md` §10-bis invece è giusto: lì "uno" segue "né un emulatore né prototipi FPGA".

Effetto: un limite sbagliato di 1; nessun gruppo cambia. Correzione: "quante non usano né l'uno né l'altro è al massimo
36 (quante non usano un emulatore, al massimo 37)".

### 3. BASSO: "le 4 pagine che potevano cambiare un gruppo" è rimasto 4 (sono 3)

Cosa dice: `RICONTROLLO.md` righe 60-62: "Ho letto le 4 pagine che potevano cambiare un gruppo o la riga di A (Velaura e
Celero ...; Morse Micro, in A), più GreenWave (...): tutte e 4 nominano UVM".

Prova: le pagine che potevano cambiare un gruppo o la riga di A sono 3 (Velaura e Celero hanno sim_comm 0, Morse Micro è
in A; GreenWave Radios ha sim_comm 1, `gruppi-per-azienda.csv`). Ora la frase conta "4" + GreenWave e poi dice "tutte e
4". L'elenco del giro 3 (riga 145) dice "'4 pagine ...' (erano 3, più GreenWave)" come corretto, ma il "4" è ancora lì.

Effetto: solo parole. Correzione (quella proposta dal giro 3): "Ho letto 4 pagine: le 3 che potevano cambiare un gruppo o
la riga di A (...), più GreenWave (...): tutte e 4 nominano UVM".

### 4. BASSO: la riga "cosa vendiamo e a chi" dice "la stessa di `MERCATO.md`", ma non lo è

Cosa dice: `RICONTROLLO.md` righe 8-11: "(riga di riferimento, la stessa di `MERCATO.md`) ... oggi per i test scritti per
Verilator, dopo la fase 5 anche per UVM".

Prova: `MERCATO.md` righe 8-14: "dopo la fase 5 anche UVM e cocotb; si vende solo a prodotto finito (fase 6, ...)", più
"8 FPGA, 15,84 $/h". La riga del ricontrollo toglie cocotb e "si vende solo a prodotto finito".

Effetto: nessun numero cambia (i numeri del ricontrollo stanno dentro tutte e due le righe). Correzione: "riassunta da
`MERCATO.md`" al posto di "la stessa", oppure copiare la riga intera.

### Osservazioni (non sono rilievi)

- "per 34 delle 36 la fonte è un solo annuncio di lavoro": `c1_dettagli.py` conta gli indirizzi, non il tipo. Ho
  controllato a mano: i 34 indirizzi sono tutti annunci di lavoro (Kalray si vede solo da `tipo_fonte` "annuncio",
  l'indirizzo `kalrayinc.com/?p=40787` non lo dice). La frase regge.
- "7 nominano anche VCS, Xcelium o Questa": `sim_comm` conta anche ModelSim; nessuna delle 7 nomina solo ModelSim
  (ModelSim compare solo per Lightmatter e Cornami, che non sono fra le 36).
- La tabella di §7 avrà bisogno della riga del giro 4 (lavoro del chiamante, non un errore).

## Parte strategica (sezioni della skill, HOLD SCOPE, solo strategia)

- **0A Premessa:** il problema resta "il lavoro veloce ha saltato qualcosa che ribalta il giudizio sul Piano B?". Dopo
  quattro giri la risposta è stabile: no. I rilievi di questo giro sono di parole, non di numeri.
- **0B Cosa c'è già:** il giro 3 ha aggiunto due awk e un Python piccoli che leggono i file già nel repo: è il secondo modo
  che `CLAUDE.md` chiede, nessun doppione inutile.
- **0C Dove porta:**
  ```
  OGGI (MERCATO.md)             QUESTO RICONTROLLO                 TRA 12 MESI
  gruppi su fonti pubbliche --> numeri confermati 4 volte,     --> misure sui banchi dei clienti C1
  D1 = 99 fuori dalla Cina      ogni numero con 2 modi;            (G, q1, licenze), §5 ultimo punto
                                D1 e banchi C1 ancora ignoti
  ```
- **0D / 0E:** nessuna scelta di approccio; modo HOLD SCOPE (deciso dal chiamante, da rivedere). Nessuna nuova decisione
  di approccio è servita.
- **0G HOLD:** scopo minimo; nessuna aggiunta proposta. Le quattro correzioni sono quattro frasi, dentro lo scopo.
- **0I:** chi riprende deve sapere che le soglie (25 e 66 delle 99 D1) reggono la conclusione e che il tasso vero delle
  D1 e quante C1 hanno banchi che non girano su Verilator non sono misurati.
- **Sezioni 1-10:** è un rapporto di numeri, senza codice di prodotto, servizi, dati utente o rilasci. Architettura,
  sicurezza, prestazioni, osservabilità, rilascio: nessun rilievo (non si applicano). Errori dei programmi e prove: vedi
  `08-review-giro4.md`. Sez. 10: reversibilità 5/5 (solo documenti). Sez. 11: SALTATA (niente interfaccia).
- **Mappa dei guasti (a livello di capacità):**

| Capacità | Cosa può andare storto | Salvato? | Chi lo vede |
|---|---|---|---|
| Numeri delle 36/37 C1 | errore in un programma | sì: Python e awk, uguali | `diff` delle uscite |
| Conteggio D1 su GitHub (70 = 63 + 7) | errore in un programma | sì: Python e awk, uguali | `diff` delle uscite |
| Riassunto in `MERCATO.md` | frase non allineata a `RICONTROLLO.md` | no | rilievo 1 |
| Limiti ("al massimo") | limite attaccato al numero sbagliato | no | rilievo 2 |
| Elenco "corretti in questa versione" | correzione dichiarata ma fatta a metà | no | rilievo 3 |

- **Righe di realtà:**
  - REALITY: premise-table finding 24 affermazioni controllate (tabelle sopra), 20 giuste, 4 da correggere (rilievi 1-4), unverified=0 docs/rtl-fpga/mercato/MERCATO.md:414
  - REALITY: already-done n/a `git fetch` vietato dal chiamante; HEAD locale ffc61c0 contiene le correzioni docs/rtl-fpga/mercato/ricontrollo/RICONTROLLO.md:142
  - REALITY: surface-check pass i tre comandi del ricontrollo girano con uscita 0 e danno i file salvati lab/rtl-fpga/mercato/ricontrollo/c1_dettagli.awk:2
  - REALITY: binding-decisions pass regole di `CLAUDE.md` (secondo modo, etichette, riga "cosa vendiamo") applicate; la riga c'è ma non è uguale (rilievo 4) docs/rtl-fpga/mercato/ricontrollo/RICONTROLLO.md:8
  - REALITY: numbers pass ogni numero nuovo rifatto dai dati e uguale (36, 45, 37, 34, 2, 7, 29, 70, 63, 13,4) docs/rtl-fpga/mercato/ricontrollo/RICONTROLLO.md:96
  - REALITY: deferred-asks pass nessuna issue collegata; dei rilievi del giro 3 due sono corretti a metà (rilievi 1 e 3) docs/rtl-fpga/mercato/ricontrollo/RICONTROLLO.md:142
  - REALITY: pr-count n/a nessuna pull request (lavoro su `claude/agenti`) docs/rtl-fpga/mercato/ricontrollo/RICONTROLLO.md:1
  - `gstack-plan-reality check` non lanciato (la riga already-done non si può fare senza fetch).

## Voce esterna

Non lanciata da questa istanza: Codex vietato dal chiamante, e la riserva della skill (agente `Plan` in background con
`TaskStop`) non è fra i miei strumenti. Il revisore esterno nuovo lo lancia il chiamante. OUTSIDE_VOICE_UNAVAILABLE.

## GSTACK REVIEW REPORT

| Review | Trigger | Why | Runs | Status | Findings |
|--------|---------|-----|------|--------|----------|
| CEO Review | `/plan-ceo-review` | Scope & strategy | 4 | CLEAR (PULITO: 0 C, 0 A, 1 M, 3 B) | mode: HOLD_SCOPE, 0 critical gaps |
| Outside Review | non lanciato (vincolo del chiamante: niente Codex; riserva nativa non disponibile) | Independent 2nd opinion | 0 | unavailable | no completed external review |
| Eng Review | `/plan-eng-review` | Architecture & tests (required) | 0 | — | — |
| Design Review | `/plan-design-review` | UI/UX gaps | 0 | — | — |
| DX Review | `/plan-devex-review` | Developer experience gaps | 0 | — | — |

- **OUTSIDE COVERAGE:** codex, plan-review, non lanciato per vincolo del chiamante; nessuna revisione esterna completata
  da questa istanza.
- **Registro:** `gstack-review-log` non lanciato (vincolo del chiamante): questa riga non è salvata (not persisted).
- **VERDICT:** CEO CLEARED (PULITO, 0 critici e 0 alti); eng review required (il chiamante usa `review` sui programmi,
  `08-review-giro4.md`).

NO UNRESOLVED DECISIONS
