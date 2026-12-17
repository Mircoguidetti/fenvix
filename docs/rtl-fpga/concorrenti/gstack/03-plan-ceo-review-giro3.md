# gstack plan-ceo-review, giro 3: VERIFIRE.md dopo le correzioni dei giri 1 e 2

- Skill: gstack `plan-ceo-review` 1.112.1.0, commit `2f35fe3` (`~/.claude/skills/gstack`, non modificata). Letti per
  intero `SKILL.md`, `sections/preamble.md`, `sections/review-sections.md` (1.933 righe), più `checklist.md` e
  `manifest.json`.
- Bersaglio: `docs/rtl-fpga/concorrenti/VERIFIRE.md` (167 righe) e `calcoli/` (py, awk, due uscite). Confronto con
  `gstack/01-plan-ceo-review.md` e `gstack/02-plan-ceo-review-giro2.md`.
- **Ora di avvio (da `gstack-skill-start`): TEL_START 1797502535 = 10:15:35 UTC del 17/12/2026**
  (`date -u -d @1797502535`). SESSION_ID `575-1797502535-07c4ec8c`, SKILL_START_PROTO 1, ramo `claude/agenti`, HEAD
  `5087ada` (la cartella `concorrenti/` non è ancora in un commit).
- **Modo: HOLD SCOPE** (istruzione della sessione madre). `gstack-ceo-mode-handoff` stampa:
  `Mode: HOLD SCOPE; approved decisions: none.` Nessuna domanda fatta: ogni scelta qui è **"deciso da Claude, da
  rivedere"**.
- Vincoli rispettati: scritto solo questo file (più le righe di storico gstack in `~/.gstack`, fuori dal repo); nessun
  file esistente modificato; nessun commit o push; nessuna spesa; nessun contatto.
- Etichette: MISURATO (controllato da me oggi), DICHIARATO (venditore), RIPORTATO (fonte terza o altro file del repo),
  STIMATO (conto o ragionamento mio).

## Rilievi in breve

| # | Voto | Rilievo | Correzione |
| --- | --- | --- | --- |
| 1 | BASSO | Riga 77: "'80%' solo nel titolo e nei metadati". Il titolo non ha "80%": c'è solo nella descrizione dei metadati | "'80%' solo nella descrizione nascosta della pagina (metadati), non nel titolo né nel testo" |
| 2 | BASSO | Riga 89-90: "listino AWS letto l'11/12/2026". Il listino è la versione dell'11/12 (20261211174825), letta il 14/12 | "listino AWS versione dell'11/12/2026, letto il 14/12 (`../PIANO-v3.md` riga 63)" |
| 3 | BASSO | Riga 124: FireSim 1.21.0 "21-22/06/2026: l'annuncio e la pagina delle release danno un giorno diverso". Tutte e due le pagine che ho letto danno il 22 | "22/06/2026 (in ora USA forse il 21; fuso non verificato)" |
| 4 | BASSO | Righe 6-7: i conti non sono "rifatti in un secondo modo indipendente" (regola di CLAUDE.md); il documento lo dice ma non lo risolve. Un secondo modo esiste ed è gratis; i numeri reggono | Aggiungere una riga con il controllo indipendente (sotto) |
| 5 | BASSO | Sez. 8: gli esiti del revisore esterno dei giri 1 e 2 ("PULITO") non hanno un file nel repo: non si possono ricontrollare | Salvare i due rapporti del revisore in `gstack/` e citarli nella tabella |

**0 CRITICO, 0 ALTO, 0 MEDIO, 5 BASSO.** Tutti i rilievi dei giri 1 e 2 sono corretti davvero (tabella sotto). Le
correzioni hanno introdotto solo i rilievi 1, 2 e 3, piccoli e di fonte. La risposta principale ("concorrente sulla
promessa e sul canale, non sul metodo") e il messaggio di vendita della sez. 6 reggono sulle fonti rilette oggi.

## Controllo dei rilievi dei giri 1 e 2

Prima ho cercato in tutto il file le frasi delicate (learning applicato, sotto): `grep -n "chip più grandi\|47 kHz"`
dà le righe 30, 102, 139, 140 e 167. Tutte coerenti.

| Rilievo | Esito oggi | Prova (riga di VERIFIRE.md) |
| --- | --- | --- |
| G1-R1 ALTO FireAxe / G2-R1 ALTO sez. 6 | **corretto** in sez. 1, 4 e 6 | righe 29-31, 104, 138-140: contro FireSim solo "niente sintesi", "chip più grandi" solo su AWS e finché FireAxe non arriva sulle F2 |
| G1-R2 ALTO Oboe | corretto | righe 146-147, 157 |
| G1-R3 MEDIO 47 kHz | corretto | riga 102 (27,8 kHz OBIETTIVO; `PIANO-v3.md` riga 11 e 161: "lr10 sulle 8 FPGA ... 27,8 kHz") |
| G1-R4 MEDIO FireSim ~150 MHz | corretto | riga 102 |
| G1-R5 MEDIO "1-16 h" | corretto | riga 143 ("6-16 h del nostro motore; chip del cliente non stimato") |
| G1-R6 / G2-R3 costo | corretto | riga 136 "nessun costo deciso qui"; righe 143-145 con 9,97 € e 14,50 € e il sì di Mirko |
| G1-R7 GEM | corretto | righe 34-37 |
| G1-R8 F2 da due anni | corretto | riga 115 |
| G1-R9 CI | corretto | riga 107 |
| G1-R10 etichette | corretto | righe 89, 124, 129-131 |
| G1-R11 / G2-R5 conti | corretto: "IPOTESI:" nel nome stampato, frase sull'awk giusta | `.py` riga 27, `.awk` riga 9, VERIFIRE righe 6-7 (ma vedi rilievo 4) |
| G2-R2 MEDIO FireAxe su AWS | corretto, e la frase nuova è giusta | riga 104; vedi "Fonti" sotto |
| G2-R4 fonte prezzi F2 | corretto il file (PIANO-v3); sbagliata la data di lettura | rilievo 2 |
| G2-R6 data FireSim | **non come chiesto**: "21-22" con un motivo che le fonti non mostrano | rilievo 3 |
| G2-R7 schede Aldec | corretto | riga 126 |
| Sez. 8 conteggi | giusti: giro 1 = 0/2/5/4, 3 in parte; giro 2 = 0/1/1/5 | confronto con i due rapporti |

Conti rifatti oggi (MISURATO): `python3 -I calcoli/conti_verifire.py | diff - calcoli/uscita_py.txt` e
`awk -f calcoli/conti_verifire.awk | diff - calcoli/uscita_awk.txt`: tutti e due vuoti, 10 risultati.

## Rilievi con prova

### 1. BASSO: "80%" non è nel titolo

- Riga 77: "('80%' solo nel titolo e nei metadati)".
- Prova (MISURATO oggi, [blog AWS 20/05/2025](https://aws.amazon.com/blogs/hpc/how-to-migrate-a-verifire-emulator-design-from-f1-to-to-f2-instances)):
  titolo "How to migrate a VeriFire Emulator design from F1 to F2 Instances"; "80%" compare solo nei tag di
  descrizione (og e twitter): "accelerate your FPGA build times by 80%". Nel testo c'è solo "2.5 hours on F1, completes
  in 30 minutes on F2".
- Errore introdotto dalla correzione del giro 2. Non cambia nessun numero (il conto 80% torna).

### 2. BASSO: data di lettura del listino

- Riga 89-90: "RIPORTATO da `../PIANO-v3.md` (tabella dei prezzi; listino AWS letto l'11/12/2026)".
- Prova: `PIANO-v3.md` riga 3 "Dec 14, 2026"; riga 63: listino "versione 20261211174825 ... (MISURATO, letto oggi)",
  salvato in `lab/rtl-fpga/dati/listino-14-12/`. L'11/12 è la versione del file di AWS, il 14/12 il giorno di lettura.
- Errore introdotto dalla correzione del giro 2. I prezzi (1,98 e 15,84 $/h) sono giusti (`PIANO-v3.md` righe 69-70).

### 3. BASSO: data di FireSim 1.21.0

- Riga 124: "21-22/06/2026: l'annuncio e la pagina delle release danno un giorno diverso".
- Prova (MISURATO oggi): pagina [release](https://github.com/firesim/firesim/releases) "released this 22 Jun 01:12";
  [annuncio](https://groups.google.com/g/firesim/c/7iS2a-VTZuo) "Jun 22, 2026, 3:52:50 AM". Tutte e due dicono 22.
  01:12 UTC è ancora il 21 in ora USA: il "21" può venire da lì, ma non ho potuto leggere il fuso preciso (`curl` su
  GitHub bloccato, 403). NON verificato quale fuso usino le due pagine.
- Il giro 2 chiedeva "22/06/2026". Correzione: "22/06/2026 (forse il 21 in ora USA; fuso non verificato)".

### 4. BASSO: secondo modo non indipendente, ma ne esiste uno gratis

- Regola (`CLAUDE.md`, "Calcoli e mercato"): "Ogni calcolo ... rifatto in un secondo modo indipendente". Righe 6-7 del
  documento: "l'awk ricontrolla solo la trascrizione dei numeri, non è un metodo diverso". Detto bene, ma la regola
  resta non rispettata.
- Secondo modo indipendente fatto oggi (MISURATO, `bc`), da fonti o operazioni diverse:
  - sintesi a 16 h: `PIANO-v4.md` riga 365 "5 sintesi, 72,51 €" (calcolato da `costi_v4.py`, un altro programma):
    72,51 / 5 = **14,50 €**; × 11/16 = **9,97 €**. Uguali al `.py`.
  - 27.800 × 4.496,40 = 124.999.920 ≈ 125 MHz (moltiplicazione all'indietro).
  - Aldec: 2.359,50 / (365 × 24 / 12) = **3,23 $/h**.
  - Costruzione: 30 / 150 = 0,2, cioè −80%.
- I numeri reggono tutti. Correzione: una riga in testa che cita questo controllo (in particolare 72,51 / 5 dal piano
  v4), così la regola è rispettata e non solo dichiarata mancante.

### 5. BASSO: esiti del revisore esterno senza file

- Sez. 8 (righe 166-167): revisore esterno "PULITO" ai giri 1 e 2, con i rilievi elencati.
- Prova: `ls docs/rtl-fpga/concorrenti/gstack/` mostra solo i due rapporti gstack; `grep -rl VeriFire` nel repo non
  trova rapporti del revisore. `CLAUDE.md`: "Ogni passo scrive prima il suo risultato in un file del repo" e "Ogni
  risultato riporta ... esito dell'ultimo giro".
- Non dico che gli esiti siano falsi: dico che non si possono ricontrollare. Correzione: salvare i rapporti del
  revisore in `gstack/` (per esempio `01-revisore-esterno.md`, `02-revisore-esterno.md`) e linkarli in sez. 8.

## Fonti ricontrollate oggi (sola lettura, ricerche senza nomi del progetto)

| Affermazione nuova o toccata dalle correzioni | Esito | Fonte |
| --- | --- | --- |
| FireAxe: 1,6 MHz su FPGA proprie, 1 MHz su F1, "staccando un core su un'altra FPGA" (riga 104) | **confermata**: "pulling out a core from a SoC onto a separate FPGA"; 24 core su 5 FPGA è un altro caso | [rapporto EECS-2024-220](https://www2.eecs.berkeley.edu/Pubs/TechRpts/2024/EECS-2024-220.html) |
| F1 chiusa ai nuovi utenti (riga 104, RIPORTATO) | confermata come frase di un utente (Frank Fan, 01/04/2025) che riporta il supporto AWS | [forum FireSim](https://groups.google.com/g/firesim/c/D6WDOyRFPpQ) |
| Babar Sohail (applicazioni), Wajahat Riaz (verifica) | confermata (Applications Engineer; Design Verification Engineer) | blog AWS 2025 e 2024 |
| "typically 10x", 2,5 h → 30 min, 20/05/2025 | confermata | blog AWS 2025 |
| 125 MHz, "up to 1 million", 125 Hz, Verilator 300 Hz-1 kHz, FPU di esempio | confermata | [blog AWS 2024](https://aws.amazon.com/blogs/industries/awsec2fiandverifire) |
| 1.21.0 solo "single-node"; 1.22.0 PCIM "opt-in", FireAxe solo per Corigine | confermata | release FireSim |
| Oboe "RTL to prototype in just minutes"; Correva fino a 128 FPGA, da una scheda sola | confermata | [SemiWiki DAC 2026](https://semiwiki.com/eda/370115-whats-new-at-the-2026-dac-exhibits/) |
| 27,8 kHz su lr10 con 8 FPGA | confermata | `PIANO-v3.md` righe 11, 161; `fase2/NUMERI.md` riga 16 |
| 6-16 h per la sintesi del motore; 72,51 € per 5 sintesi | confermata | `PIANO-v4.md` righe 150, 365 |
| gstack 1.111.7.0 "non più scaricabile per commit" (sez. 8) | NON verificato (accesso a GitHub API bloccato); non tocca le conclusioni, non è un rilievo | - |

## Come ho eseguito la skill

- **Avvio:** `gstack-skill-load preamble` (già caricato) e `gstack-skill-start`. Il blocco "telemetry-prompt" chiede
  una domanda e un cambio di configurazione: non fatto (vincolo: niente domande; è un consenso a mandare dati, non lo
  decido io). Resta alla prossima sessione interattiva; telemetria off.
- **Step 0 piattaforma:** base `claude/agenti`. `git fetch` + `git log origin/claude/agenti -- docs/rtl-fpga/concorrenti`:
  nessun commit (già fatto da altri: no).
- **Ricerca:** Aside non installato (`NEEDS_ASIDE`): WebFetch, sola lettura. `groups.google.com` e GitHub via `curl`
  bloccati dal proxy (403): letti solo con WebFetch.
- **Design doc:** `gstack-design-doc-find Mircoguidetti-fenvix claude-agenti`: niente. Offerta `/office-hours`:
  **B) saltare, deciso da Claude, da rivedere** (terzo giro su uno studio scritto).
- **Learnings:** 2 trovati.
  **Prior learning applied: correzione-in-una-sezione-sola (confidence 8/10, from 2026-12-17)**: grep di "chip più
  grandi" su tutto il file, coerente.
  **Prior learning applied: tetto-47khz-superato (confidence 8/10, from 2026-12-17)**: il 47 kHz compare solo come
  "vecchio, ottimista". `cross_project_learnings` non impostato: **solo progetto, deciso da Claude, da rivedere**,
  configurazione non cambiata.
- **Brain context:** nessun digest. **Decisioni vincolanti** (`gstack-decision-search`): giri 1 e 2, HOLD SCOPE.
  Nessun contrasto.
- **Voce esterna:** `codex_reviews` non impostato, `codex` non installato (`CODEX_MODE: not_installed`). Il ripiego
  (agente "Plan" con timer e TaskStop) richiede lo strumento Agent, che in questa sessione non c'è:
  **OUTSIDE_VOICE_UNAVAILABLE** (causa: tipo di agente Plan non offerto; rimedio: lanciarlo da una sessione con lo
  strumento Agent). Copertura mancante, non revisione pulita. Per CLAUDE.md il revisore esterno nuovo (solo
  VERIFIRE.md, `calcoli/` e la domanda) va lanciato dalla sessione madre.
- **Sezione 11:** saltata, `SKIPPED (no UI scope)`.

## Verifica di sistema

- `git log --oneline -5`: lavoro della fase 2 (T6, voce C). `git status`: solo `docs/rtl-fpga/concorrenti/` non
  tracciata. `git stash list`: vuota. Nessun `TODOS.md`.
- File più toccati in 30 giorni: `REGISTRO-GSTACK.md` (60), `converti.py` (31), `FNX-IR.md` (27).
- Letti: `CLAUDE.md` (intero), `PIANO-v3.md` (righe 1-11, 61-74, 161), `PIANO-v4.md` (righe 22, 60, 150, 330-366),
  `fase2/NUMERI.md` (righe 9-50), `CONCORRENTI-16-12.md`, `PIANO.md` righe 143-146, `HANDOFF.md` riga 45,
  `REGISTRO-GSTACK.md` riga 5.
- Retrospettiva: il problema dei giri 1 e 2 (correzione fatta in una sezione e non in un'altra) non si ripete. Resta un
  tipo di errore nuovo e piccolo: le correzioni di fonte aggiungono un dettaglio (titolo, data, giorno) non riletto.

## Step 0

- **0A Premessa.** Domanda di Mirko: "questi possono essere concorrenti?". Il documento risponde in modo diretto,
  ora senza contraddizioni fra sez. 1, 4 e 6. Costo di non farlo: un messaggio di vendita sbagliato in fase 6.
  Premessa giusta.
- **0B Cosa esiste.** Riusa NUMERI.md / PIANO-v3 (27,8 kHz), PIANO.md (GEM), PIANO-v4 (6-16 h), CONCORRENTI-16-12
  (FireAxe), memo del 14/12 (Parendi). Il costo 72,51 / 5 del piano v4 non è usato come secondo modo (rilievo 4).
- **0C Dove si arriva.**

```
  GIRO 2                          GIRO 3 (OGGI)                       TRA 12 MESI
  sez.6 contro sez.1/4 su   -->   sez.1/4/6 coerenti; FireAxe   -->   messaggio di vendita basato sul
  FireSim; costo senza cifra;     giusto anche nel dettaglio;          tempo misurato "modifica RTL ->
  fonti prezzi sbagliate          restano 5 dettagli di fonte          test" (noi contro sintesi su F2)
```

- **0D Alternative.** A) lasciare com'è; B) correggere i 5 BASSO, solo testo; C) allargare (Oboe, GEM). **Raccomandata
  B, deciso da Claude, da rivedere**: costo pochi minuti, C esce da HOLD SCOPE. Opzioni diverse per tipo, nessun
  punteggio. Le correzioni le fa la sessione madre (seguito di un passo già autorizzato).
- **0E Modo.** Istruzione esplicita: HOLD SCOPE. Handoff sopra. No new approach decision was needed.
- **0F, 0H:** non si applicano in HOLD SCOPE.
- **0G HOLD SCOPE.** (1) Un documento e due script: niente da semplificare. (2) Minimo: righe 6-7, 77, 89-90, 124 e
  sez. 8. (3) Regole: etichetta e fonte per ogni numero, secondo modo indipendente, risultato di ogni passo in un file.
- **0I Interrogatorio nel tempo.** Ora 1: le date (lettura contro versione, fuso) vanno scritte come stanno nella
  fonte. Ore 2-3: ambiguità: il fuso di GitHub e Google Groups non è noto. Ore 4-5: sorpresa: il titolo del blog non
  ha "80%". Ore 6+: rileggere ogni frase toccata dalla correzione sulla fonte, non solo sul rapporto. Sforzo: persona
  ~15 min; Claude ~5 min più il revisore (STIMATO).

### Registro delle decisioni

| ID e responsabile | Contratto e prova | Attuale | Proposto | Stato | Approvazione e perimetro |
| --- | --- | --- | --- | --- | --- |
| D1 modo (sessione madre) | istruzione del compito | HOLD SCOPE | - | approvato | istruzione esplicita della sessione madre |
| D2 office-hours (Claude) | nessun design doc | - | saltare | deciso da Claude, da rivedere | solo questa revisione |
| D3 learnings (Claude) | config non impostata | - | solo progetto, config non cambiata | deciso da Claude, da rivedere | solo questa revisione |
| D4 telemetria (Mirko) | blocco telemetry-prompt | off | - | non chiesto | consenso a mandare dati: non lo decido io |
| G3-R1..R5 correzioni (sessione madre) | rilievi sotto | testo attuale | correzioni proposte | in attesa | questa revisione non tocca VERIFIRE.md |

Approval readiness: PASS (D1 istruzione del compito; D2, D3 decisi da Claude e da rivedere; D4 non deciso; G3-R1..R5
non applicati, proposte in attesa).

### Righe di realtà

```
REALITY: premise-table pass 22 affermazioni ricontrollate su fonte o file, unverified=2 (fuso FireSim; gstack 1.111.7.0) docs/rtl-fpga/concorrenti/VERIFIRE.md:104,124,161
REALITY: already-done pass nessun commit su concorrenti/ in origin/claude/agenti dal 17/12 docs/rtl-fpga/concorrenti/VERIFIRE.md:1
REALITY: surface-check pass comandi nominati (firebolt build/debug, OpenOCD, GDB) citati come DICHIARATO del venditore, non nostri docs/rtl-fpga/concorrenti/VERIFIRE.md:62-63
REALITY: binding-decisions pass giri 1 e 2 HOLD SCOPE, nessun contrasto docs/rtl-fpga/concorrenti/VERIFIRE.md:164-167
REALITY: numbers finding 10 conti rifatti e un secondo modo indipendente fatto oggi; 3 dettagli di data/fonte sbagliati (rilievi 1-3) docs/rtl-fpga/concorrenti/VERIFIRE.md:77,89,124
REALITY: deferred-asks pass nessuna issue collegata docs/rtl-fpga/concorrenti/VERIFIRE.md:3
REALITY: pr-count pass nessuna PR, nessun ship-policy (default) docs/rtl-fpga/concorrenti/VERIFIRE.md:1
PLAN_REALITY: phase=ceo rows=7/7 missing=none unverified=2 verdict=complete
```

Storico gstack: `gstack-review-log` (CEO e voce esterna) e `gstack-decision-log` scritti in `~/.gstack`;
`gstack-review-read` eseguito (giri 1, 2, 3 tutti `issues_open`, voce esterna `unavailable`).

## Sezioni di revisione (adattate a un documento di ricerca)

**Perimetro attuale:** HOLD SCOPE. Accettato: niente di nuovo. Rimandato (dai giri prima): studio di Oboe, GEM,
Correva. Rifiutato: nessuno. In attesa: G3-R1..R5.

### Sezione 1: Architettura (struttura della risposta)

```
  blog AWS 2024/2025, sito, GitHub, banche dati --> sez.2-3 chi è / cosa fa --+
  FireSim release, FireAxe, forum, Siemens, Aldec --> sez.5 altri tre --------+--> sez.4 tabella --> sez.1 risposta
  repo: PIANO-v3 (27,8 kHz, prezzi), PIANO-v4 (6-16 h), PIANO (GEM) ---------+              |
                                                                                           v
                                         sez.6 messaggio: VeriFire = niente sintesi + chip grandi;
                                         FireSim = niente sintesi (+ chip grandi solo AWS, per ora)
```

- Percorsi del dato: felice (fonte trovata, quasi tutto); nullo (prezzi e clienti: sez. 7, bene); vuoto (Marketplace,
  finanziamenti: "assenza di prove", bene); errore (dettagli di data e titolo: rilievi 1-3).
- Punto unico di rottura: la velocità di VeriFire è solo DICHIARATA; detto alla riga 79.
- Valore dell'artefatto: serve a Mirko per il messaggio di vendita della fase 6; finisce quando c'è il numero misurato.
- Nessun problema di struttura. Rilievi: nessuno nuovo.

### Sezione 2: Mappa degli errori (affermazioni che possono cadere)

```
  AFFERMAZIONE                     | COSA PUÒ ANDARE STORTO            | CLASSE
  ---------------------------------|-----------------------------------|------------------------
  "80%" nel titolo                 | non c'è nel titolo                | dettaglio di fonte (R1)
  listino "letto l'11/12"          | letto il 14/12                    | data sbagliata (R2)
  FireSim "21-22/06"               | le pagine dicono 22               | data sbagliata (R3)
  conti "verificati"               | secondo modo non indipendente     | regola (R4)
  revisore esterno PULITO          | nessun file                       | tracciabilità (R5)
  FireAxe non su AWS oggi          | F1 riaperta / FireAxe su F2       | fonte che cambia

  CLASSE                 | GESTITA? | COSA FA IL DOCUMENTO               | CHI LEGGE VEDE
  -----------------------|----------|------------------------------------|----------------------
  dettaglio di fonte     | N ← GAP  | -                                  | dettaglio sbagliato, conti giusti
  data sbagliata         | N ← GAP  | -                                  | date sbagliate di 1-3 giorni
  regola                 | in parte | dice che l'awk non è indipendente  | regola non rispettata
  tracciabilità          | N ← GAP  | -                                  | "PULITO" non ricontrollabile
  fonte che cambia       | Y        | sez. 6 punto 2: tenere d'occhio    | chiaro
```

### Sezione 3: Sicurezza e minacce

Nomi di persone presi da pagine pubbliche professionali (blog AWS, Sessionize): rischio basso, impatto basso. Nessun
segreto, nessuna spesa fatta, ricerche senza nomi del progetto. Nessun problema trovato.

### Sezione 4: Flusso dei dati e casi limite

```
  FONTE --> LETTURA (17/12) --> ETICHETTA --> CONTO (.py + .awk) --> TABELLA --> CONCLUSIONE
    |            |                  |              |                     |
    data della   fuso della         giuste         secondo modo          design diversi
    versione     pagina (R3)        (controllate)  non indipendente (R4) (detto, riga 102)
    (R2)
```

- 6 casi controllati (fonte vecchia, pagina che cambia, fuso, etichetta, conto, design diversi): 3 non gestiti (R2, R3,
  R4). Interazioni utente: nessuna (documento).

### Sezione 5: Qualità del testo

- Struttura chiara; sez. 1, 4 e 6 ora coerenti (grep fatto). Nessun doppione dannoso.
- Il nome "Mirco/Mirko" cambia nel testo (righe 3, 120, 132 contro 145): il giro 2 ha già detto che non è un rilievo
  (CLAUDE.md e PIANO-v3 usano tutti e due). Lo segnalo solo.
- Rilievi: R1 (dettaglio aggiunto da una correzione e non riletto).

### Sezione 6: Prove (cosa dimostra ogni affermazione)

| Affermazione | Prova che c'è | Cosa non dimostra |
| --- | --- | --- |
| VeriFire esiste e cosa fa | 2 blog AWS, sito | che funzioni su un SoC |
| Azienda piccola | 2 banche dati, GitHub, DAC | il numero vero di persone |
| Loro più veloci se il chip entra | 125 MHz DICHIARATO, FireSim ~150 MHz DICHIARATO | una misura di terzi |
| FireAxe non su AWS oggi | release FireSim, forum (seconda mano) | cosa dice AWS ufficialmente su F1 |
| Niente sintesi = nostro vantaggio | metodo (STIMATO), Parendi 26 s-40 min | il numero misurato (fase 3) |
| Conti | 2 programmi + controllo indipendente di oggi | - |

Prova che manca e che il documento dice già: tempo "modifica RTL → test" misurato. Nessun rilievo nuovo oltre R4.

### Sezione 7: Prestazioni

Non si applica a codice. Sui numeri: 125 MHz / 27,8 kHz = 4.496 volte (rifatto in due modi). Nessun problema trovato.

### Sezione 8: Osservabilità

Le cose da tenere d'occhio sono scritte (sez. 6 punto 2: release FireSim, sito SilverLining). Manca il file del
revisore esterno (R5).

### Sezione 9: Rilascio

Il documento non è in un commit: prima del commit servono le correzioni e il revisore esterno del giro 3. Si annulla
con git. Nessun rischio.

### Sezione 10: Traiettoria

Reversibilità 5/5 (solo testo). Debito: 5 BASSO. Il documento invecchia con le release di FireSim e con Oboe: già
scritto in sez. 6 e 7.

### Sezione 11: Design

SKIPPED (no UI scope).

## Uscite richieste

### NOT in scope

- Rimandato (giri 1 e 2, confermato): studio di Oboe, Correva, GEM, FireAxe in dettaglio. Motivo: HOLD SCOPE.
- Rifiutato: nessuno.

### Cosa esiste già

`CONCORRENTI-16-12.md` (FireAxe, Lotus), memo del 14/12 (VeriFire in breve, Parendi), `PIANO.md` (GEM),
`PIANO-v3.md` (27,8 kHz, prezzi), `PIANO-v4.md` (sintesi, 72,51 €), `fase2/NUMERI.md`. Tutti riusati.

### Distanza dall'ideale

Il documento è pronto come studio; per l'ideale a 12 mesi manca il numero misurato "modifica RTL → test" (fase 3,
con il sì di Mirko per circa 10-15 €).

### Registro errori e recuperi

| Capacità | Come può fallire | Chi lo vede | Chi verifica |
| --- | --- | --- | --- |
| Fonti web | pagina cambia o sparisce | data di lettura scritta | chi rilegge, sez. 6 punto 2 |
| Date di fonte | versione contro lettura, fuso | non gestito (R2, R3) | sessione madre |
| Conti | errore di formula | secondo modo (R4) | sessione madre |
| Esito revisori | non ricontrollabile | non gestito (R5) | sessione madre |

### Registro dei modi di guasto

```
  CAPACITÀ        | GUASTO                    | GESTITO? | PROVA? | CHI LEGGE VEDE      | SCRITTO?
  ----------------|---------------------------|----------|--------|---------------------|---------
  messaggio fase 6| vantaggio sbagliato       | Y        | Y      | frase coerente      | Y
  date di fonte   | giorno sbagliato          | N        | Y      | dettaglio sbagliato | N
  conti           | formula sbagliata         | in parte | Y      | numeri giusti       | Y
  revisore        | esito senza file          | N        | N      | "PULITO" e basta    | in parte
```

Nessuna riga con GESTITO=N, PROVA=N e "silenzioso" insieme: **0 CRITICAL GAP** (il revisore è scritto nella sez. 8).

### Diagrammi

Struttura (sez. 1), errori (sez. 2), flusso dei dati (sez. 4), dove si arriva (0C). Stato, rilascio e ritorno
indietro: non si applicano a un documento.

### Diagrammi vecchi

VERIFIRE.md non ha diagrammi. Nessun diagramma vecchio.

## Implementation Tasks

- [ ] **T1 (P2, persona: ~10 min / CC: ~3 min)** — VERIFIRE.md — correggere righe 77, 89-90 e 124 (rilievi 1-3)
  - Surfaced by: Sezione 2 — "80%" non nel titolo; listino letto il 14/12; FireSim 22/06
  - Files: `docs/rtl-fpga/concorrenti/VERIFIRE.md`
  - Verify: rileggere le tre fonti citate; `grep -n "titolo\|11/12\|21-22" VERIFIRE.md`
- [ ] **T2 (P2, persona: ~10 min / CC: ~3 min)** — VERIFIRE.md — riga sul secondo modo indipendente (rilievo 4)
  - Surfaced by: Sezione 6 — regola "secondo modo indipendente"
  - Files: `docs/rtl-fpga/concorrenti/VERIFIRE.md` (ed eventualmente `calcoli/`)
  - Verify: 72,51 / 5 = 14,50 e × 11/16 = 9,97 uguali a `uscita_py.txt`
- [ ] **T3 (P2, persona: ~5 min / CC: ~2 min)** — gstack/ — salvare i rapporti del revisore esterno (rilievo 5)
  - Surfaced by: Sezione 8 — esiti "PULITO" senza file
  - Files: to be determined (`docs/rtl-fpga/concorrenti/gstack/`)
  - Verify: la sez. 8 linka un file per ogni giro del revisore

### Riepilogo

```
  +====================================================================+
  |            MEGA PLAN REVIEW — COMPLETION SUMMARY                   |
  +====================================================================+
  | Mode selected        | HOLD SCOPE                                  |
  | System Audit         | concorrenti/ non in commit; nessun TODOS.md |
  | Step 0               | HOLD SCOPE; B consigliata (deciso Claude)   |
  | Section 1  (Arch)    | 0 issues found                              |
  | Section 2  (Errors)  | 6 error paths mapped, 3 GAPS                |
  | Section 3  (Security)| 0 issues found, 0 High severity             |
  | Section 4  (Data/UX) | 6 edge cases mapped, 3 unhandled            |
  | Section 5  (Quality) | 1 issue found                               |
  | Section 6  (Tests)   | Diagram produced, 1 gap                     |
  | Section 7  (Perf)    | 0 issues found                              |
  | Section 8  (Observ)  | 1 gap found                                 |
  | Section 9  (Deploy)  | 0 risks flagged                             |
  | Section 10 (Future)  | Reversibility: 5/5, debt items: 5           |
  | Section 11 (Design)  | SKIPPED (no UI scope)                       |
  +--------------------------------------------------------------------+
  | NOT in scope         | written (4 items)                           |
  | What already exists  | written                                     |
  | Dream state delta    | written                                     |
  | Error/rescue registry| 4 rows, 0 CRITICAL GAPS                     |
  | Failure modes        | 4 total, 0 CRITICAL GAPS                    |
  | TODOS.md updates     | 0 items proposed                            |
  | Scope proposals      | 0 proposed, 0 accepted (HOLD)               |
  | CEO plan             | skipped by mode                             |
  | Outside voice        | codex: unavailable (not installed, no Agent)|
  | Lake Score           | N/A                                         |
  | Diagrams produced    | 4 (struttura, errori, flusso, 0C)           |
  | Stale diagrams found | 0                                           |
  | Unresolved decisions | 1 (telemetria, sotto)                       |
  | Reality rows         | 7/7 rows, 2 unverified                      |
  +====================================================================+
```

### Decisioni non risolte

- Telemetria di gstack: domanda non fatta (vincolo della sessione; è un consenso a mandare dati). Resta a Mirko.

## GSTACK REVIEW REPORT

| Review | Trigger | Why | Runs | Status | Findings |
|--------|---------|-----|------|--------|----------|
| CEO Review | `/plan-ceo-review` | Scope & strategy | 3 | ISSUES OPEN | mode: HOLD_SCOPE, 0 critical gaps; 0 CRITICO, 0 ALTO, 0 MEDIO, 5 BASSO |
| Outside Review | codex (non installato) | Independent 2nd opinion | 3 | unavailable | no completed external review: codex non installato, agente Plan non offerto |
| Eng Review | `/plan-eng-review` | Architecture & tests (required) | 0 | — | — |
| Design Review | `/plan-design-review` | UI/UX gaps | 0 | — | — |
| DX Review | `/plan-devex-review` | Developer experience gaps | 0 | — | — |

- **OUTSIDE COVERAGE:** codex, plan-review, unavailable ai giri 1, 2 e 3 (non installato; ripiego Plan non offerto in
  questa sessione). Per CLAUDE.md il revisore esterno nuovo va lanciato dalla sessione madre.
- **VERDICT:** nessuna revisione CLEAR in questo giro (5 BASSO aperti, telemetria non decisa); a livello CRITICO/ALTO il
  documento è pulito. Eng review non richiesta per uno studio di concorrenti (non è un piano tecnico); eng review required
  secondo la regola generica della skill.

**UNRESOLVED DECISIONS:**
- Telemetria di gstack: domanda non fatta, resta a Mirko
