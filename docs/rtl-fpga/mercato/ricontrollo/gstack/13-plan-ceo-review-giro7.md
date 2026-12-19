# plan-ceo-review sulle correzioni del giro 6 (giro 7, 19/12/2026)

- **Skill:** gstack `plan-ceo-review` 1.111.7.0 (`/root/.claude/skills/gstack/plan-ceo-review/SKILL.md`, non
  modificata), letta per intero con `sections/preamble.md` e `sections/review-sections.md` (1.933 righe). Istanza nuova
  e separata.
- **Modo:** HOLD SCOPE, profondità "strategia e correttezza dei numeri". Deciso dal chiamante; deciso da Claude, da
  rivedere. Le altre domande della skill (design doc, learnings, TODO, voce esterna, prossimo passo) hanno preso la
  raccomandazione: deciso da Claude, da rivedere.
- **Bersaglio:** commit 1320013 (HEAD, ramo `claude/agenti`, albero uguale al commit),
  `git diff 483ed91 1320013 -- docs/rtl-fpga/mercato docs/rtl-fpga/piano-b-uvm lab/rtl-fpga/mercato` (23 file, +541 −103).
  Domande: ogni numero toccato da FuriosaAI (da B a C1) è aggiornato e giusto in `MERCATO.md` e `RICONTROLLO.md`, anche
  quelli rimasti vecchi? Il testo dice solo quello che i dati reggono?
- **Non lanciati, per vincolo del chiamante:** `gstack-skill-start`, telemetria, `gstack-*-log`, Codex, `git fetch`,
  commit e push. Lanciati solo in sola lettura: `gstack-plan-reality rows --phase ceo`, `gstack-decision-search`
  (nessuna decisione salvata). Rete: `gh search code` (GitHub) e WebFetch di una pagina di furiosa.ai.
- Nessun file del repo cambiato tranne questo e `14-review-giro7.md`. Prove in `/tmp/g7/` (fuori dal repo): copia del
  commit in `/tmp/g7/repo` (`git archive 1320013`), uscite in `/tmp/g7/out`, prova per mutazione in `/tmp/g7/mut`.

## Esito

**PULITO: 0 CRITICO, 0 ALTO, 1 MEDIO, 2 BASSO.**

La correzione principale regge: con la regola di `MERCATO.md` §2 FuriosaAI va in C1 (resta con UVM dall'annuncio del
17/12 ed emulatore), e i numeri nuovi (18 con Verilator, 15 fuori dalla Cina, B 11, C1 83 e 82 fuori, VCS & co. 24,
7 deboli su 15, incasso 0,80-2,4 M$ e 4,8 M$, soglie 27 e 68, C1 senza emulatore 36 + 46) sono giusti: li ho rifatti
dai dati e, dove serve, a mano. La conclusione non cambia (anzi si rafforza). Resta un numero vecchio in `MERCATO.md`
§7 ("per nome lo nominano 25", oggi 24), che rende falsa la frase di `RICONTROLLO.md` §7 "aggiornato in ogni numero"
(rilievo 1), e due dettagli bassi.

## Conti rifatti

| Controllo | Come | Risultato |
|---|---|---|
| Gli 11 comandi di `MERCATO.md` §9 (tranne GitHub) | sulla copia `/tmp/g7/repo`, poi `cmp` con il repo | tutti e 12 i file (`aziende-tutte.csv`, `prove.csv`, `gruppi-per-azienda.csv`, 9 uscite) **uguali byte per byte** |
| I 12 comandi di `ricontrollo/` | sulla copia, comandi scritti in testa a ogni file | tutte e 12 le uscite **uguali** |
| Terzo modo azienda per azienda | `terzo_modo.py --per-azienda` contro `gruppi-per-azienda.csv` | 280 su 280 nello stesso gruppo |
| Senza sponsor in awk | `gruppi.awk -v SENZA_SPONSOR=1` | A 6, B 10, C1 84 (fuori 83), come `gruppi.py --senza-sponsor` e `terzo_modo.py --senza-sponsor` |
| Perché FuriosaAI è C1 | `prove.csv` righe 50-55 e 750 | uvm 1 ed emulatore 1 dall'annuncio del 17/12 (`hardware---senior-emulation-engineer`); da GitHub resta solo cocotb |
| 9 delle 89 con UVM sono in A o B (`MERCATO.md` riga 308) | awk su `gruppi-per-azienda.csv` | 9: Fractile, Tenstorrent, Enfabrica, NVIDIA, AMD, Microsoft, Axelera, Morse Micro, Western Digital. Giusto |
| VCS & co. nominati fuori dalla Cina | `uscita_gruppi.txt` riga 16 e awk sulla colonna `sim_comm` | **24** (riga 115 e R3 lo dicono; riga 309 dice 25: rilievo 1) |
| 7 deboli su 15 | elenco A+B fuori dalla Cina | 15 aziende; deboli Intel, Google, Microsoft, AMD, NVIDIA, Marvell, Western Digital = 7 |
| "175 cercate, 16 con un sì" (riga 102) | righe di `github-esito.csv` con almeno un 1 | 16 (FuriosaAI tiene cocotb): ancora giusto |
| Incasso | a mano | 18 × 44.620 = 803.160 (0,80 M$); 18 × 133.860 = 2.409.480 (2,4 M$); × 2 = 4.818.960 (4,8 M$) |
| Soglie di `RICONTROLLO.md` §4 | a mano | 82 + y < 2(15 + x) → 2x − y > 52, x ≥ 27; 82 + y < 15 + x → x − y > 67, x ≥ 68; 15/118 = 12,7%, × 99 = 12,6; 15 × 217/118 = 27,6; 82 × 217/118 = 150,8 |
| 36 + 46 = 82 | `uscita_c1_emulatore.txt` | giusto; 7 con VCS e 29 solo UVM, 34 con una fonte, 37 senza emulatore: uguali a `uscita_c1_dettagli.txt` |
| Totale di `STIMA.md` | a mano | passo 1: 11,3-17,3; passo 2: 5,7-9,7; con lettura 0,5: 17,5-27,5. Giusto |
| Tabella del giro 6 (`RICONTROLLO.md` riga 141) | `11-…`, `12-…`, `revisore-esterno.md` | 0/0/3/3, 0/0/3/4, 0/0/1/4: giusta |
| Altre prove di Verilator di FuriosaAI su GitHub | `gh search code verilator --owner furiosa-ai` | 32 risultati: 30 in `cocotbext-fcov`, 2 in `dvcon2024-functional-coverage-closure-with-python` (gli esempi della stessa libreria): nessuna prova sul RTL del chip |
| Annuncio "senior" di furiosa.ai | WebFetch di `.../hardware-senior-design-verification-engineer-4005781201` | "SystemVerilog/UVM-based methodologies", "such as cocotb", squadra "Emulation"; **Verilator non nominato** |
| Prova per mutazione citata in `RICONTROLLO.md` riga 32 | copia in `/tmp/g7/mut`, `prove.py` riga 60 ridotta a `('1',)` | oggi `gruppi.py` C1 fuori **59** e `terzo_modo.py` **82** (il testo dice 58 e 81: rilievo 2) |
| Altri file che citano i numeri vecchi | `grep` di "19 aziende", "B 12", "C1 82", "0,85", "2,5 M$" fuori da `gstack/` | solo righe che dicono "prima di R3" e `piano-b-uvm/STIMA.md` riga 13 (la stima scritta prima, giusto così) |

## Rilievi

### 1. MEDIO: `MERCATO.md` §7 dice ancora "per nome lo nominano 25"; il dato è 24, e `RICONTROLLO.md` dice "aggiornato in ogni numero"

Cosa dice:
- `MERCATO.md` righe 308-309: "fuori dalla Cina 89 aziende su 116 con fonte nominano UVM (9 di queste sono anche nei
  gruppi A e B), che in pratica gira su un simulatore a pagamento (STIMATO; per nome lo nominano 25)".
- `MERCATO.md` riga 115 (tabella di §2): "VCS, Xcelium, Questa o ModelSim per nome | 24 / 116".
- `RICONTROLLO.md` riga 127 (R3): "VCS & co. nominati 24 fuori dalla Cina"; righe 175-176: "`MERCATO.md` aggiornato in
  ogni numero".

Prova:
- `lab/rtl-fpga/mercato/calcoli/uscita_gruppi.txt` riga 16: `sim_comm;24;0;116;3`; awk sulla colonna `sim_comm` di
  `gruppi-per-azienda.csv` fuori dalla Cina: 24.
- Il 25 era il conto di prima: R3 lo toglie (FuriosaAI aveva VCS e Questa solo dagli esempi); il diff del giro 6 ha
  cambiato la riga 308 ("10 di queste" → "9") ma non la 309. L'origine del 25 è scritta in
  `docs/rtl-fpga/mercato/gstack/03-plan-ceo-review-giro2.md` riga 46 ("per nome lo nominano 25").
- Quindi `MERCATO.md` dice 24 e 25 per lo stesso numero, e la frase di `RICONTROLLO.md` sul "ogni numero" non è vera.

Perché MEDIO e non ALTO: la conclusione non cambia (è una parentesi, 1 su 116); ma è proprio il controllo che la
correzione dichiarava fatto, e il giro 6 ha segnato MEDIO lo stesso tipo di numero rimasto vecchio ("7 delle 16").

Correzione proposta (deciso da Claude, da rivedere): riga 309 "per nome lo nominano 24".

### 2. BASSO: la prova per mutazione in `RICONTROLLO.md` §1 ha i numeri di prima di R3, senza dirlo

Cosa dice: `RICONTROLLO.md` riga 32: "rotta la regola UVM in una copia di `prove.py`, `gruppi.py` scende a C1 58,
`terzo_modo.py` resta a 81". Subito dopo, righe 34-36, i risultati sono divisi in "prima della correzione R3" e
"Dopo R3"; questa frase no.

Prova: rifatta la stessa mutazione del giro 2 (`03-plan-ceo-review-giro2.md` riga 40: `prove.py` riga 60 ridotta a
`('1',)`) sui dati di oggi, in `/tmp/g7/mut`: `gruppi.py` dà `C1;59;1;60`, `terzo_modo.py` dà `C1;82;1;83`. Con i dati
di oggi "resta a 81" non è più vero (resta a 82).

Effetto: nessuno sulla conclusione; la prova dice ancora la stessa cosa (il terzo modo non si rompe). Correzione
proposta: "(prova del giro 2, prima di R3: C1 58 contro 81; rifatta con i dati di oggi: 59 contro 82)".

### 3. BASSO: il rilievo 6 del giro 6 (secondo annuncio di FuriosaAI senza indirizzo) non è corretto né scritto con il motivo

Cosa dice: `RICONTROLLO.md` righe 61-64: "gli annunci di FuriosaAI (furiosa.ai, 'Design Verification Engineer' e
'Senior Design Verification Engineer', https://furiosa.ai/career/hardware-senior-design-verification-engineer-4005781201)
nominano UVM, cocotb ed emulazione, non Verilator".

Prova:
- `grep -rn "4005782201" docs lab` fuori da `gstack/`: nessuna riga. Il secondo annuncio non ha indirizzo né citazione
  in nessun file; `ricontrollo/fonti-verificate.csv` riga 38 ha solo la pagina "senior", con UVM e cocotb ma non la
  squadra "Emulation".
- Il rilievo era in `11-plan-ceo-review-giro6.md` (rilievo 6) e `12-review-giro6.md` (rilievo 6); l'elenco "Rilievi del
  giro 6, corretti" di `RICONTROLLO.md` righe 174-181 non lo nomina. La regola del progetto (`CLAUDE.md`, "Quando un
  lavoro è finito") dice che medi e bassi "si correggono o si scrivono con il motivo".
- Quello che il testo dice è vero: oggi la pagina "senior" (WebFetch) nomina UVM, cocotb e la squadra "Emulation", non
  Verilator; il secondo annuncio l'ha letto il giro 6.

Correzione proposta: aggiungere in `fonti-verificate.csv` la riga del secondo annuncio
(`https://furiosa.ai/career/hardware-design-verification-engineer-4005782201`) e "squadra Emulation" nella riga
"senior"; oppure scrivere in §7 perché non si fa.

### Osservazioni (non sono rilievi)

1. `MERCATO.md` §10-bis (righe 416-422) riassume il ricontrollo senza dire che ha spostato FuriosaAI da B a C1. Non è
   falso ("la conclusione regge"), e il cambio è detto in "In breve" punto 1 e in §2; il giro 6 proponeva una riga anche
   qui. Una riga in più aiuterebbe chi legge solo §10-bis.
2. `dati/github-esito.csv` riga 3: la citazione nuova ha un `;` senza virgolette ("non contano; resta cocotb"), quindi la
   riga ha 11 campi. Nessun effetto: `prove.py` non legge la citazione e `terzo_modo.py` riattacca i campi in più (riga
   81); altre 8 righe del file erano già così.
3. `ricontrollo/uscita_campione.txt` stampa "C1 fuori: 81" mentre i dati ne danno 82: è voluto (stesso campione di
   allora, spiegato nel commento di `campione.py`); vedi `14-review-giro7.md`.

## Parte strategica (sezioni della skill, HOLD SCOPE)

- **0A Premessa:** la domanda resta "il lavoro veloce ha saltato qualcosa che ribalta il giudizio sul Piano B?". Il
  giro 6 ha applicato la regola sugli esempi; il mercato "solo Verilator" scende da 19 a 18 aziende. La risposta resta
  no, e si rafforza. Costo di non fare nulla sui rilievi: un numero sbagliato di 1 in una parentesi; nessuna decisione
  di Mirco cambia.
- **0B Cosa c'è già:** i programmi bastano; le correzioni sono testo (rilievi 1-2) e una riga di CSV (rilievo 3).
  Nessun codice nuovo.
- **0C Dove porta:**
  ```
  OGGI (1320013)                     CON I RILIEVI 1-3                 TRA 12 MESI
  R3 applicata, numeri rifatti  --->  25 -> 24, mutazione datata,  ---> misure sui banchi dei clienti C1
  "25" vecchio in §7                  secondo annuncio tracciato        (G, q1, licenze), §5 ultimo punto
  ```
- **0D / 0E:** nessuna scelta nuova di approccio ("No new approach decision was needed"). Modo HOLD SCOPE (deciso dal
  chiamante, da rivedere).
- **0G HOLD:** scopo minimo; nessuna aggiunta, nessun rinvio. Le tre correzioni sono parole e una riga.
- **0I:** chi corregge deve sapere che cambiare un valore di `dati/` cambia anche le uscite salvate e i numeri scritti a
  mano nei documenti: dopo ogni cambio, cercare nel testo **ogni** numero vecchio (qui il 25 è sfuggito perché la
  stessa colonna si chiama "VCS, Xcelium, Questa o ModelSim" in tabella e "simulatore a pagamento ... per nome" in §7).
- **Sezioni 1-10:** è un rapporto di numeri, senza codice di prodotto, servizi, dati utente o rilasci. Architettura,
  errori, sicurezza, casi limite d'interazione, prestazioni, osservabilità, rilascio: non si applicano, nessun rilievo.
  Qualità e prove: i programmi rifatti danno le stesse uscite (sopra). Sez. 10: reversibilità 5/5 (solo documenti).
  Sez. 11: SALTATA (niente interfaccia).
- **Mappa dei guasti (a livello di capacità):**

| Capacità | Cosa può andare storto | Salvato? | Chi lo vede |
|---|---|---|---|
| Numeri scritti a mano nei documenti | uno resta vecchio dopo un cambio dei dati | no | rilievo 1 |
| Prove descritte al passato | numeri di prima del cambio senza data | no | rilievo 2 |
| Traccia delle fonti | un annuncio citato senza indirizzo | no | rilievo 3 |
| Conti dai dati | errore di programma | sì: due o tre modi, uscite uguali | tabella "Conti rifatti" |

- **Righe di realtà:**
  - REALITY: premise-table finding 19 affermazioni controllate (18 righe della tabella "Conti rifatti" e la traccia degli annunci), 16 giuste, 3 da correggere (rilievi 1-3), unverified=0 docs/rtl-fpga/mercato/MERCATO.md:309
  - REALITY: already-done n/a `git fetch` vietato dal chiamante; HEAD locale 1320013, albero uguale al commit docs/rtl-fpga/mercato/ricontrollo/RICONTROLLO.md:174
  - REALITY: surface-check pass tutti i comandi di `MERCATO.md` §9 (11) e di `ricontrollo/` (12) girano sulla copia con uscita 0 docs/rtl-fpga/mercato/MERCATO.md:376
  - REALITY: binding-decisions pass nessuna decisione salvata (`gstack-decision-search`); la regola "esempi non contano" ora è applicata a FuriosaAI come a ByteDance e Ainekko docs/rtl-fpga/mercato/MERCATO.md:102
  - REALITY: numbers finding tutti i numeri di R3 rifatti dai dati; "25" vecchio (rilievo 1) e "58 / 81" senza data (rilievo 2) docs/rtl-fpga/mercato/MERCATO.md:309
  - REALITY: deferred-asks pass nessuna issue collegata; dei rilievi del giro 6 uno solo non è né corretto né motivato (rilievo 3) docs/rtl-fpga/mercato/ricontrollo/RICONTROLLO.md:174
  - REALITY: pr-count n/a nessuna pull request (lavoro su `claude/agenti`) docs/rtl-fpga/mercato/ricontrollo/RICONTROLLO.md:1
  - `gstack-plan-reality check` non lanciato (la riga already-done non si può fare senza fetch).

## Voce esterna

Non lanciata da questa istanza: Codex vietato dal chiamante, e la riserva della skill (agente `Plan` in background con
`TaskStop`) non è fra i miei strumenti. Il revisore esterno nuovo lo lancia il chiamante. OUTSIDE_VOICE_UNAVAILABLE.

## GSTACK REVIEW REPORT

| Review | Trigger | Why | Runs | Status | Findings |
|--------|---------|-----|------|--------|----------|
| CEO Review | `/plan-ceo-review` | Scope & strategy | 7 | CLEAR (PULITO: 0 C, 0 A, 1 M, 2 B) | mode: HOLD_SCOPE, 0 critical gaps |
| Outside Review | non lanciato (vincolo del chiamante: niente Codex; riserva nativa non disponibile) | Independent 2nd opinion | 0 | unavailable | no completed external review |
| Eng Review | `/plan-eng-review` | Architecture & tests (required) | 0 | — | — |
| Design Review | `/plan-design-review` | UI/UX gaps | 0 | — | — |
| DX Review | `/plan-devex-review` | Developer experience gaps | 0 | — | — |

- **OUTSIDE COVERAGE:** codex, plan-review, non lanciato per vincolo del chiamante; nessuna revisione esterna completata
  da questa istanza.
- **Registro:** `gstack-review-log` non lanciato (vincolo del chiamante): questa riga non è salvata (not persisted).
- **VERDICT:** CEO CLEARED (PULITO, 0 critici e 0 alti; 1 medio e 2 bassi da correggere); eng review required (il
  chiamante usa `review` sui file, `14-review-giro7.md`).

NO UNRESOLVED DECISIONS
