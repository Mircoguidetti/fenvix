# plan-ceo-review sul ricontrollo del mercato (giro 5, 19/12/2026)

- **Skill:** gstack `plan-ceo-review` 1.111.7.0 (`/root/.claude/skills/gstack/plan-ceo-review/SKILL.md`, non
  modificata), letta per intero con `sections/preamble.md`, `sections/review-sections.md` (1.933 righe) e
  `sections/checklist.md`. Istanza nuova e separata.
- **Modo:** HOLD SCOPE, profondità "solo strategia e correttezza dei numeri". Deciso dal chiamante; deciso da Claude, da
  rivedere. Le altre domande della skill (design doc, learnings, TODO, voce esterna, prossimo passo) hanno preso la
  raccomandazione: deciso da Claude, da rivedere.
- **Bersaglio:** le correzioni del giro 4 (commit bcdaa54, HEAD, ramo `claude/agenti`, albero pulito):
  `git diff ffc61c0 bcdaa54 -- docs/rtl-fpga/mercato lab/rtl-fpga/mercato`, cioè
  `docs/rtl-fpga/mercato/ricontrollo/RICONTROLLO.md` e `MERCATO.md` §10-bis. Domande: il testo corretto dice solo quello
  che i dati reggono? Le correzioni del giro 4 (elenco in fondo a `RICONTROLLO.md` §7) sono giuste?
- **Non lanciati, per vincolo del chiamante:** `gstack-skill-start`, telemetria, `gstack-*-log`, Codex, `git fetch`,
  commit e push. Lanciato solo `gstack-plan-reality rows --phase ceo` (sola lettura). Rete: un solo tentativo, la pagina
  del 17/12 di Velaura (rilievo 1), rifiutato dalla rete della sessione.
- Nessun file del repo cambiato tranne questo. Prove in `/tmp/g5/` (fuori dal repo).

## Esito

**PULITO: 0 CRITICO, 0 ALTO, 0 MEDIO, 2 BASSO.**

Le cinque correzioni del giro 4 sono nel testo e i numeri tornano con i dati (36, 37, Olix, 3 pagine + GreenWave, riga
"cosa vendiamo"). Nessun gruppo, nessuna soglia e la conclusione non cambiano. Restano due imprecisioni di parole, tutte e
due nelle correzioni del giro 4: la nota su Velaura in §7 contraddice §3, e §7 dice che la lista dell'awk è ordinata
"con `sort`", ma il programma non usa `sort`.

## Correzioni del giro 4: giuste?

| Rilievo del giro 4 (fonte) | Correzione in bcdaa54 | Controllo | Verdetto |
|---|---|---|---|
| `MERCATO.md` §10-bis "fonti di A, B ... rilette" (07 M1, esterno M1) | riga 414: "prove di Verilator di A e B e un campione di C1 rilette" | `fonti-verificate.csv`: per A e B solo righe "verilator" (più la citazione UVM di Morse Micro) | giusta (osservazione 1) |
| "4 pagine che potevano cambiare un gruppo" (07 B3, esterno B1) | §3 riga 60: "Ho letto le 3 pagine ... più GreenWave ...: tutte e 4" | Velaura e Celero sim_comm 0, Morse Micro in A, GreenWave sim_comm 1 (`gruppi-per-azienda.csv`) | il conto è giusto, ma la nota aggiunta in §7 su Velaura lo contraddice (rilievo 1) |
| "al massimo 36 non usano un emulatore" (07 B2) | §5 righe 98-99: "né un emulatore né prototipi FPGA è al massimo 36 (al massimo 37 senza emulatore)" | `c1_dettagli.py` e `.awk` rifatti: 36 e 37; Olix emulatore 0, fpga 1 | giusta |
| riga "cosa vendiamo e a chi" non uguale (07 B4) | righe 8-11: "in breve; quella intera, con il calendario, è in `MERCATO.md`", con cocotb e "solo a prodotto finito" | confrontata con `MERCATO.md` righe 8-14: stesso testo, senza "8 FPGA, 15,84 $/h" e calendario, come dichiarato | giusta |
| ordine della lista in `c1_dettagli.awk` (08 B1) | `c1_dettagli.awk` righe 11-13: ordinamento per inserzione | rifatto, uguale; prova con dati cambiati: uguale a Python (vedi `10-review-giro5.md`) | codice giusto; la descrizione in §7 è sbagliata (rilievo 2) |
| Tabella §7, riga del giro 4 | "PULITO 0/0/1/3, 0/0/0/1, 0/0/1/1" | `07-...` "1 MEDIO, 3 BASSO"; `08-...` "C 0 / A 0 / M 0 / B 1"; `revisore-esterno.md` giro 4 "0, 0, 1, 1" | giusta |

## Conti rifatti (da `lab/rtl-fpga/mercato`, Python 3, mawk 1.3.4 20240123)

| Comando | Risultato |
|---|---|
| `python3 -I ricontrollo/c1_dettagli.py` | uscita 0; uguale a `uscita_c1_dettagli.txt` (36; 7 e 29; 34 e 2: EdgeCortix, Quadric; 37) |
| `awk -F';' -f ricontrollo/c1_dettagli.awk dati/gruppi-per-azienda.csv dati/prove.csv` | uscita 0; uguale a `uscita_c1_dettagli_awk.txt` |
| Righe di Velaura, Celero, Morse Micro, GreenWave Radios, Olix in `gruppi-per-azienda.csv` e `prove.csv` | come nella tabella sopra; Velaura ha 2 fonti con uvm 1: l'annuncio riletto (`d8dc2cc7`) e la riga del 17/12 (`8cb2f568`) |
| Citazione della riga del 17/12 di Velaura (`docs/rtl-fpga/aziende-ai-revisione/dati/emulatore-usa-canada.csv` riga 11) | uvm "si", ma la citazione è "Set up, own, and maintain emulation flows ... on Palladium, Veloce, and/or Zebu.": non nomina UVM |

## Rilievi

### 1. BASSO: la nota del giro 4 su Velaura contraddice §3

Cosa dice:
- `RICONTROLLO.md` righe 60-62 (§3): "Ho letto le 3 pagine che potevano cambiare un gruppo o la riga di A (Velaura e
  Celero, senza altri strumenti di C1; Morse Micro, in A), più GreenWave".
- `RICONTROLLO.md` righe 150-151 (§7): "(3; inoltre Velaura ha un'altra prova UVM del 17/12, quindi la sua pagina da sola
  non poteva cambiare il gruppo)".

Prova:
- Se la pagina di Velaura da sola non poteva cambiare il gruppo (§7), allora le pagine che potevano cambiare un gruppo o
  la riga di A sono 2 (Celero, Morse Micro), non 3 come dice §3 con Velaura dentro. I due punti non possono essere veri
  insieme.
- In più, la "prova UVM del 17/12" di Velaura è un "si" del file del 17/12 (`prove.csv` riga 136, da
  `emulatore-usa-canada.csv` riga 11) la cui citazione non nomina UVM (parla solo di emulatori). `terzo_modo.py` controlla
  la parola nella citazione solo per gli annunci nuovi e GitHub, non per il file del 17/12. Quindi quella prova non è
  confermata dal testo salvato; se il "si" del 17/12 fosse sbagliato, la pagina riletta di Velaura poteva davvero
  cambiare il gruppo, e §3 avrebbe ragione. Se la pagina `8cb2f568` nomini UVM non lo so: ho provato a scaricarla
  (`jobs.lever.co` e l'API ufficiale `api.lever.co`: tutte e due rifiutate dalla rete di questa sessione, HTTP 403) e ho
  cercato una copia nel repo (`grep -r 8cb2f568`: solo `prove.csv` e `emulatore-usa-canada.csv`, nessuna copia della
  pagina).

Effetto: solo parole; Velaura resta C1 in tutti i casi (la pagina riletta nomina UVM, `fonti-verificate.csv`).
Correzione: in §7, "(3; Velaura ha anche un 'si' UVM nel file del 17/12, ma la sua citazione non nomina UVM)", oppure in
§3 contare 2 pagine più Velaura e GreenWave; in tutti e due i casi lo stesso numero nei due punti.

### 2. BASSO: §7 dice "ora ordinata con `sort`", ma `c1_dettagli.awk` non usa `sort`

Cosa dice: `RICONTROLLO.md` riga 153: "ordine della lista in `c1_dettagli.awk` (ora ordinata con `sort`)".

Prova: `lab/rtl-fpga/mercato/ricontrollo/c1_dettagli.awk` riga 11: "# lista ordinata (il for-in di awk non fissa
l'ordine): ordinamento per inserzione, senza programmi esterni"; riga 12 fa lo scambio a mano (`while (k > 1 && v[k-1] >
v[k])`). Nessun `sort` nel file né nel comando d'uso (riga 2). Il `| sort` è la correzione del giro 1 su
`c1_emulatore.awk` (§7 riga 133), non questa.

Effetto: solo parole; chi rifà il conto con il comando scritto ottiene la lista ordinata lo stesso. Correzione: "ora
ordinata dentro l'awk".

### Osservazioni (non sono rilievi)

1. `MERCATO.md` riga 414 dice "prove di Verilator di A e B ... rilette"; `RICONTROLLO.md` §3 (righe 53-54) precisa che 2
   prove del 17/12 (Fractile, Tenstorrent) non sono rilette, ma le due aziende hanno un'altra prova confermata. Per
   azienda la frase regge; il dettaglio è nel file a cui §10-bis rimanda.
2. Il "si" UVM senza la parola nella citazione non è solo di Velaura: nei 3 file del 17/12 ci sono 35 coppie
   azienda-strumento così, 33 delle quali su UVM (conto mio, Python su `docs/rtl-fpga/aziende-ai-revisione/dati/*.csv`,
   parola cercata senza badare a maiuscole; uscita non salvata nel repo). Il campione di 12 C1 (§3) ne copre alcune (Upscale
   AI, Snowcap, Efficient, EnCharge, NextSilicon, Rebellions, Unconventional AI) e le trova tutte con UVM nella pagina;
   per questo non lo segno come rilievo. Il titolo "I 10 '1' senza la parola" vale per annunci nuovi e GitHub, non per il
   file del 17/12: se si vuole, una frase in §3 lo può dire.

## Parte strategica (sezioni della skill, HOLD SCOPE, solo strategia)

- **0A Premessa:** il problema resta "il lavoro veloce ha saltato qualcosa che ribalta il giudizio sul Piano B?". Dopo
  cinque giri la risposta è stabile: no. I rilievi di questo giro sono di parole, dentro le correzioni del giro prima.
- **0B Cosa c'è già:** il giro 4 non aggiunge programmi; cambia 3 righe di `c1_dettagli.awk` e 5 frasi. Nessun doppione.
- **0C Dove porta:**
  ```
  OGGI (MERCATO.md)             QUESTO RICONTROLLO                 TRA 12 MESI
  gruppi su fonti pubbliche --> numeri confermati 5 volte,     --> misure sui banchi dei clienti C1
  D1 = 99 fuori dalla Cina      ogni numero con 2 modi;            (G, q1, licenze), §5 ultimo punto
                                D1 e banchi C1 ancora ignoti
  ```
- **0D / 0E:** nessuna scelta di approccio; modo HOLD SCOPE (deciso dal chiamante, da rivedere). Nessuna nuova decisione
  di approccio è servita.
- **0G HOLD:** scopo minimo; nessuna aggiunta proposta. Le due correzioni sono due frasi, dentro lo scopo.
- **0I:** chi riprende deve sapere che le soglie (25 e 66 delle 99 D1) reggono la conclusione e che il tasso vero delle
  D1 e quante C1 hanno banchi che non girano su Verilator non sono misurati.
- **Sezioni 1-10:** è un rapporto di numeri, senza codice di prodotto, servizi, dati utente o rilasci. Architettura,
  sicurezza, prestazioni, osservabilità, rilascio: nessun rilievo (non si applicano). Programmi: vedi
  `10-review-giro5.md`. Sez. 10: reversibilità 5/5 (solo documenti). Sez. 11: SALTATA (niente interfaccia).
- **Mappa dei guasti (a livello di capacità):**

| Capacità | Cosa può andare storto | Salvato? | Chi lo vede |
|---|---|---|---|
| Numeri delle 36/37 C1 | errore in un programma | sì: Python e awk, uguali | `diff` delle uscite |
| Ordine della lista nell'awk | dipende dal programma awk | sì: ordinato nell'awk, provato con dati cambiati | `10-review-giro5.md` |
| Elenco "corretti in questa versione" | correzione descritta in modo diverso dal codice o dal testo | no | rilievi 1 e 2 |

- **Righe di realtà:**
  - REALITY: premise-table finding 12 affermazioni controllate (tabelle sopra), 10 giuste, 2 da correggere (rilievi 1-2), unverified=1 (pagina `8cb2f568` di Velaura: download rifiutato, nessuna copia nel repo) docs/rtl-fpga/mercato/ricontrollo/RICONTROLLO.md:150
  - REALITY: already-done n/a `git fetch` vietato dal chiamante; HEAD locale bcdaa54 contiene le correzioni docs/rtl-fpga/mercato/ricontrollo/RICONTROLLO.md:149
  - REALITY: surface-check pass i due comandi di `c1_dettagli` girano con uscita 0 e danno i file salvati lab/rtl-fpga/mercato/ricontrollo/c1_dettagli.awk:2
  - REALITY: binding-decisions pass regole di `CLAUDE.md` (secondo modo, etichette, riga "cosa vendiamo") applicate docs/rtl-fpga/mercato/ricontrollo/RICONTROLLO.md:8
  - REALITY: numbers pass 36, 37, 34, 2, 7, 29 rifatti dai dati e uguali docs/rtl-fpga/mercato/ricontrollo/RICONTROLLO.md:98
  - REALITY: deferred-asks pass nessuna issue collegata; dei rilievi del giro 4 tutti sono nel testo, due descritti in modo impreciso (rilievi 1-2) docs/rtl-fpga/mercato/ricontrollo/RICONTROLLO.md:149
  - REALITY: pr-count n/a nessuna pull request (lavoro su `claude/agenti`) docs/rtl-fpga/mercato/ricontrollo/RICONTROLLO.md:1
  - `gstack-plan-reality check` non lanciato (la riga already-done non si può fare senza fetch).

## Voce esterna

Non lanciata da questa istanza: Codex vietato dal chiamante, e la riserva della skill (agente `Plan` in background con
`TaskStop`) non è fra i miei strumenti. Il revisore esterno nuovo lo lancia il chiamante. OUTSIDE_VOICE_UNAVAILABLE.

## GSTACK REVIEW REPORT

| Review | Trigger | Why | Runs | Status | Findings |
|--------|---------|-----|------|--------|----------|
| CEO Review | `/plan-ceo-review` | Scope & strategy | 5 | CLEAR (PULITO: 0 C, 0 A, 0 M, 2 B) | mode: HOLD_SCOPE, 0 critical gaps |
| Outside Review | non lanciato (vincolo del chiamante: niente Codex; riserva nativa non disponibile) | Independent 2nd opinion | 0 | unavailable | no completed external review |
| Eng Review | `/plan-eng-review` | Architecture & tests (required) | 0 | — | — |
| Design Review | `/plan-design-review` | UI/UX gaps | 0 | — | — |
| DX Review | `/plan-devex-review` | Developer experience gaps | 0 | — | — |

- **OUTSIDE COVERAGE:** codex, plan-review, non lanciato per vincolo del chiamante; nessuna revisione esterna completata
  da questa istanza.
- **Registro:** `gstack-review-log` non lanciato (vincolo del chiamante): questa riga non è salvata (not persisted).
- **VERDICT:** CEO CLEARED (PULITO, 0 critici e 0 alti); eng review required (il chiamante usa `review` sui programmi,
  `10-review-giro5.md`).

NO UNRESOLVED DECISIONS
