# gstack plan-ceo-review, giro 4: VERIFIRE.md dopo le correzioni del giro 3

- Avvio: **17/12/2026 10:21:36 UTC**. Skill: `plan-ceo-review` di gstack 1.112.1.0 (`~/.claude/skills/gstack`, non
  modificata), letti per intero SKILL.md, `sections/preamble.md`, `sections/review-sections.md` (1.933 righe).
- Modalità: **HOLD SCOPE** (decisa dalla richiesta). Profondità: solo strategia e fatti (è uno studio, non codice).
- Oggetto: `docs/rtl-fpga/concorrenti/VERIFIRE.md` (commit `88125b6`, albero pulito), `calcoli/`, e le correzioni fatte
  dopo `gstack/03-plan-ceo-review-giro3.md` e dopo il revisore esterno del giro 3 (`gstack/revisore-esterno.md`).
- Vincoli rispettati: nessun file esistente modificato, niente commit o push, nessuna domanda (le scelte sono
  "deciso da Claude, da rivedere"), 0 € spesi, nessun contatto con clienti. La domanda sulla telemetria della skill non
  ha avuto risposta (vincolo del compito): resta in sospeso alla prossima esecuzione.

## Risultato in breve

**0 CRITICO, 0 ALTO, 0 MEDIO, 4 BASSO.** Tutte le 10 correzioni del giro 3 (5 di gstack, 5 del revisore) sono giuste
sulla fonte; nessuna cambia un numero o una conclusione. La risposta del documento ("concorrente sulla promessa e sul
canale, non sul metodo"; vantaggio nostro = niente sintesi a ogni modifica) regge. I 4 BASSO sono dettagli di fonte o di
metodo, due introdotti o lasciati dalle correzioni.

| # | Voto | Rilievo (con prova) | Correzione proposta |
| --- | --- | --- | --- |
| 1 | BASSO | `calcoli/conti_verifire.py` riga 9 cita ancora `"accelerated by 80%"` come frase del blog AWS 2025. Il giro 3 (R1) ha corretto VERIFIRE.md riga 79 ("80%" solo nei metadati), ma non il commento del .py. Prova: pagina letta oggi, H1 "How to migrate a VeriFire Emulator design from F1 to F2 Instances"; "80%" solo nella descrizione dei metadati, come "accelerate your FPGA build times by 80%"; nel testo solo "A build, which would take 2.5 hours on F1, completes in 30 minutes on F2". È lo stesso tipo di errore della lezione `correzione-in-una-sezione-sola` | Commento: `# DICHIARATO, blog AWS 20/05/2025: costruzione 2,5 h su F1, 30 min su F2 ("80%" solo nei metadati della pagina)` |
| 2 | BASSO | VERIFIRE.md riga 75: "il blog non dice esplicitamente che i 125 MHz siano misurati su quella [FPU]". La correzione del giro 3 (revisore R2) va un po' troppo in là: nella parte sull'esempio FPU il blog scrive che il valore di riferimento è calcolato dal VeriFire Engine sulla FPGA "(and running at 125 MHz)", senza tornare all'host. Prova: frase che inizia "This result is compared against a reference value that has been computed" (blog AWS 06/11/2024). Il blog non dà una frequenza separata della FPU | "nell'esempio FPU il blog dice che il VeriFire Engine sulla FPGA gira a 125 MHz; la frequenza della FPU stessa non è data; un SoC grande andrebbe più piano (STIMATO)" |
| 3 | BASSO | Sez. 3 (riga 67-68: "non un emulatore ... e non un simulatore") e riga 108 (debug) non dicono un fatto pubblico: "The simulation framework underpinning VeriFire is built upon Verilator"; i test falliti sulla FPGA si rigiocano in quella simulazione. Prova: stesso blog 2024. Lo stesso blog dà anche il conto "1 s di FPGA = 125 milioni di cicli = 125.000 s (circa 1,5 giorni) in Verilator", cioè Verilator a 1 kHz: conferma la lettura "Verilator" di riga 77. Non cambia le conclusioni, anzi le rafforza: senza sintesi, il cliente VeriFire torna alla velocità di Verilator, che è proprio quella che vogliamo battere | Aggiungere in sez. 3: "La simulazione di VeriFire (per rigiocare i test falliti) è basata su Verilator (DICHIARATO); senza sintesi si torna alla velocità di Verilator (1,5 giorni per 125 milioni di cicli nel loro esempio, cioè circa 1 kHz)". In riga 77 citare il conto dei 1,5 giorni come conferma |
| 4 | BASSO | VERIFIRE.md righe 8-9 chiamano "secondo modo vero" anche "Aldec 2.359,50 × 12 / 8.760 = 3,23 $/h". È la stessa formula del .py (`ore_mese = 730.0  # 8.760 h / 12`) e dell'awk (`2359.5*12/8760`): non è un secondo modo. Anche 72,51 € viene da `lab/rtl-fpga/piano-v4/costi_v4.py` con gli stessi prezzi e lo stesso cambio (righe 5 e 18): programma diverso, stessi dati. Gli altri due controlli (72,51/5 e il prodotto 27.800 × 4.496,40) sono veri controlli all'indietro. I numeri tornano tutti (rifatti oggi: 14,502; 9,970; 124.999.920; 3,2322) | "Secondo modo: dal piano v4 (altro programma, stessi prezzi) 72,51 € / 5 = 14,50 € e × 11/16 = 9,97 €; all'indietro 27.800 Hz × 4.496,40 ≈ 125 milioni. Aldec: stessa formula, solo trascrizione" |

Nessuno dei quattro tocca risposta, numeri di confronto o messaggio di vendita.

## Controllo delle correzioni del giro 3

| Correzione | Esito | Prova |
| --- | --- | --- |
| G3-R1 "80%" solo nei metadati (riga 79) | **giusta** in VERIFIRE.md; non riportata nel .py (rilievo 1) | pagina AWS 2025 letta oggi: "80%" solo in meta e Twitter description |
| G3-R2 listino "versione dell'11/12, letto il 14/12" (righe 91-92) | giusta | `PIANO-v3.md` sez. "Prezzi": "versione 20261211174825 ... letto oggi" (piano del 14/12); f2.6xlarge 1,98, f2.48xlarge 15,84 $/h |
| G3-R3 FireSim 1.21.0 "22/06/2026" (riga 126) | giusta | annuncio sul gruppo FireSim: 22 giugno 2026; pagina release: "22 Jun"; 1.22.0 "15 Oct" |
| G3-R4 secondo modo dei conti (righe 7-9) | giusta nei numeri, etichetta troppo larga per Aldec (rilievo 4) | `PIANO-v4.md` riga 365-366: sintesi a 16 h, "5 sintesi, 72,51 €" |
| G3-R5 rapporti del revisore salvati | fatta come **riassunto** (`revisore-esterno.md`, "Riassunto fedele"); la sez. 8 dice "verdetti", che è esatto. I rapporti interi non ci sono: non ricontrollabili parola per parola. Non è un rilievo: è dichiarato | file `gstack/revisore-esterno.md` |
| Rev-G3-1 frase 300 Hz-1 kHz (riga 77) | giusta; il conto "1,5 giorni" del blog conferma la lettura Verilator (rilievo 3) | blog 2024 |
| Rev-G3-2 FPU e 125 MHz (riga 75) | in parte (rilievo 2) | blog 2024, frase "(and running at 125 MHz)" |
| Rev-G3-3 commento del .py ("indipendente") | giusta (docstring righe 1-2 dice "controlla la trascrizione") | `conti_verifire.py` righe 1-2 |
| Rev-G3-4 elenco GitHub 9 fork (riga 51) | giusta | GitHub SilverLining-EDA oggi: 9 repository, tutti fork; aws-fpga 15/10, cva6/opensbi/linux 14/10/2026; "no public members" |
| Rev-G3-5 nome Mirco/Mirko | tenuto "Mirco": `CLAUDE.md` usa "Mirko" nel titolo e "Mirco" nelle voci datate; il proprietario del repo GitHub è "Mircoguidetti". Non è un rilievo | `CLAUDE.md`, `git log` (URL del remote) |

Altre affermazioni ricontrollate oggi, tutte giuste: PR 1894 FireSim "uses an experimental platform config
BaseF2PCIMConfig" (unita il 14/10/2026); FireAxe non è nelle release F2; blog 2024: test in "C or C++", modo attivo e
passivo, data 06/11/2024; blog 2025: "typically 10x simulation speed up", "1000's of jobs", 20/05/2025; `PIANO.md`
righe 44-46 e 151 (47 kHz e "sono ottimisti"); `PIANO-v3.md` riga 11 e `fase2/NUMERI.md` riga 16 (27,8 kHz).

Fatto nuovo (non un errore del documento): la release FireSim 1.22.0 aggiunge il supporto QSFP per schede Corigine
MimicTurbo GT "to enable FireAxe": FireAxe si allarga su FPGA proprie, non sulle F2. La frase di riga 126 ("FireAxe sulle
F2 non compare in nessuna delle due") resta giusta; la sez. 6 punto 2 ("tenere d'occhio le release di FireSim") copre già
il rischio.

---

## Passi della skill

### Audit di sistema
- `git log`: ultimo commit `88125b6` contiene VERIFIRE.md e i giri 1-3; albero pulito, nessuno stash, ramo
  `claude/agenti`. `origin/claude/agenti` aggiornato (fetch fatto), nessun commit nuovo su `concorrenti/`.
- Nessun TODOS.md nel repo. Nessun design doc (`gstack-design-doc-find`: "No design doc found"); offerta di
  `/office-hours` saltata: sessione lanciata da un'altra sessione per un compito preciso, niente domande (deciso da
  Claude, da rivedere).
- Retrospettiva: terzo giro di fila con errori nati dalle correzioni (giro 2: sez. 6; giro 3: dettagli di data; giro 4:
  .py non allineato e correzione FPU troppo larga). Lezioni applicate:
  **Prior learning applied: correzione-in-una-sezione-sola (confidence 8/10, from 2026-12-17)** → rilievo 1 (grep di
  "80%" su tutta la cartella).
  **Prior learning applied: correzioni-fonte-dettagli-non-riletti (confidence 7/10, from 2026-12-17)** → rilievo 2
  (riletta la frase sulla fonte, non solo sul rapporto del revisore).
  **Prior learning applied: tetto-47khz-superato (confidence 8/10, from 2026-12-17)** → riga 104 usa 27,8 kHz come
  obiettivo e 47 kHz solo come vecchio tetto: ok.
- UI: nessuna (DESIGN_SCOPE no). Gusto (Taste Calibration): solo nei modi di espansione, saltato.
- Ricerca: Aside non installato (`NEEDS_ASIDE`), usato WebSearch. Ricerche (senza nomi del progetto): "SilverLining EDA
  VeriFire 2026", "FPGA accelerated RTL simulation cloud service CI landscape 2026". Nessuna novità su SilverLining dopo
  il giro 3 (escono solo i due blog AWS già citati; `blogs/industries/25875-2/` è lo stesso blog del 2024 con un altro
  indirizzo).
  - Livello 1 (metodo noto): prototipazione FPGA con sintesi (FireSim, VeriFire, Aldec) ed emulatori (Veloce).
  - Livello 2 (ricerca): nessun nuovo concorrente sulle F2; FireAxe cresce su schede proprie (1.22.0).
  - Livello 3 (primi principi): il punto debole comune resta la sintesi a ogni modifica; la via senza sintesi di
    VeriFire è Verilator (rilievo 3), quindi il nostro spazio è proprio lì.
- Contesto "brain": vuoto. Decisioni precedenti (`gstack-decision-search`): giri 1-3 HOLD SCOPE, nessun contrasto.

### Registro delle decisioni

| ID e responsabile | Contratto e prova | Attuale | Proposto | Stato | Approvazione e ambito |
| --- | --- | --- | --- | --- | --- |
| MODE (skill) | richiesta: "modalità HOLD SCOPE" | HOLD SCOPE | - | approvato | istruzione del compito, solo questa revisione |
| G4-R1 (sessione madre) | .py riga 9 vs pagina AWS | commento "accelerated by 80%" | commento come in tabella | in attesa | deciso da Claude, da rivedere: correggere (solo testo, gratis, si annulla) |
| G4-R2 (sessione madre) | VERIFIRE riga 75 vs blog 2024 | "non dice esplicitamente" | frase in tabella | in attesa | come sopra |
| G4-R3 (sessione madre) | sez. 3 e riga 77-108 vs blog 2024 | manca "basata su Verilator" | una frase in sez. 3 | in attesa | come sopra |
| G4-R4 (sessione madre) | righe 8-9 vs .py/.awk | Aldec come "secondo modo vero" | frase in tabella | in attesa | come sopra |

Approval readiness: PASS (MODE: istruzione del compito; G4-R1..R4: raccomandazione "correggere", deciso da Claude, da
rivedere, nessuna rientra nei casi 1-5 di "Autorizzazione" di CLAUDE.md; questa revisione non tocca i file).

### 0A. Premessa
Problema vero: sapere se SilverLining/VeriFire cambia il piano. Il documento risponde in modo diretto (non per un
indicatore di comodo) e dice cosa cambia (messaggio di vendita della fase 6, due cose da tenere d'occhio). Costo del non
fare niente sui 4 BASSO: piccolo; il rischio è solo che il .py e la riga 75 restino imprecisi per chi li rilegge.

### 0B. Cosa esiste già (riuso)
Il documento riusa `PIANO.md`, `PIANO-v3.md` (prezzi), `PIANO-v4.md` (ore di sintesi, 72,51 €), `fase2/NUMERI.md`
(27,8 kHz), `CONCORRENTI-16-12.md` (FireSim, Lotus), memo del 14/12 (Parendi), `lab/rtl-fpga/piano-v4/costi_v4.py`.
Nessun pezzo rifatto da zero senza motivo.

### Righe di realtà

REALITY: premise-table pass 24 affermazioni ricontrollate su fonte o file oggi, unverified=1 (gstack 1.111.7.0 "non più scaricabile per commit": accesso all'API GitHub non provato) docs/rtl-fpga/concorrenti/VERIFIRE.md:75,77,79,91,126,163
REALITY: already-done pass nessun commit nuovo su concorrenti/ in origin/claude/agenti dopo 88125b6 docs/rtl-fpga/concorrenti/VERIFIRE.md:1
REALITY: surface-check pass comandi firebolt build/debug, OpenOCD, GDB citati come DICHIARATO del venditore, non comandi nostri docs/rtl-fpga/concorrenti/VERIFIRE.md:64-65
REALITY: binding-decisions pass giri 1-3 HOLD SCOPE, nessun contrasto docs/rtl-fpga/concorrenti/VERIFIRE.md:168-170
REALITY: numbers finding 10 conti rifatti a mano oggi, tutti uguali; l'etichetta "secondo modo vero" vale per 2 controlli su 3 (rilievo 4) docs/rtl-fpga/concorrenti/VERIFIRE.md:8-9
REALITY: deferred-asks pass nessuna issue collegata docs/rtl-fpga/concorrenti/VERIFIRE.md:3
REALITY: pr-count pass nessuna PR, nessun ship-policy (una PR per onda, default) docs/rtl-fpga/concorrenti/VERIFIRE.md:1
PLAN_REALITY: phase=ceo rows=7/7 missing=none unverified=1 verdict=complete

### 0C. Stato ideale
```
  OGGI                              QUESTO DOCUMENTO                    TRA 12 MESI
  "VeriFire è un concorrente?"  --> sì sulla promessa e sul canale, --> confronto misurato "modifica RTL ->
  (domanda di Mirco)                no sul metodo; vantaggio da         test finito" noi contro sintesi su F2,
                                    dimostrare con un numero            usato nella vendita (fase 6)
```
Il documento va nella direzione giusta: dice quale numero serve e quanto costa misurarlo.

### 0D. Alternative
A) lasciare com'è; B) correggere i 4 BASSO, solo testo; C) allargare (studiare Oboe, GEM). **Raccomandata B** (deciso da
Claude, da rivedere): copre tutti i rilievi con il diff più piccolo; C è fuori da HOLD SCOPE. Le opzioni sono di tipo
diverso: nessun punteggio di completezza.

### 0E. Modo
Mode: HOLD SCOPE; approved decisions: none. Scelta esplicita nel compito: il documento è uno studio già scritto da
rileggere; HOLD tiene fermo il perimetro e cerca errori, mentre SELECTIVE proporrebbe aggiunte (Oboe, GEM) che il
compito non chiede. No new approach decision was needed (oltre a 0D sopra).

### 0G. Analisi HOLD SCOPE
1. Complessità: 1 documento + 2 programmi di conto; sotto le soglie (8 file, 2 servizi).
2. Cambi minimi: 2 frasi in VERIFIRE.md (righe 75 e 8-9), 1 frase nuova in sez. 3, 1 commento nel .py.
3. Invarianti: etichette MISURATO/DICHIARATO/RIPORTATO/STIMATO e "conti rifatti in un secondo modo" (CLAUDE.md): i
   rilievi 1 e 4 servono a rispettarli.

### 0I. Interrogazione nel tempo (per chi corregge)
```
  ORA 1:    leggere questo rapporto e la tabella dei rilievi
  ORA 2-3:  ambiguità: dove mettere la frase su Verilator (sez. 3, sotto "Quindi, STIMATO")
  ORA 4-5:  sorpresa: il .py va rieseguito? No, cambia solo un commento: le uscite restano uguali
  ORA 6+:   grep di ogni frase toccata su tutta la cartella (documento, .py, .awk) e rilettura sulla fonte
```
Sforzo: persona ~15 min; Claude ~5 min più il revisore esterno (STIMATO).

## Sezioni di revisione

Ambito attuale: HOLD SCOPE; righe G4-R1..R4 in attesa (raccomandazione "correggere", deciso da Claude, da rivedere);
nessuna aggiunta accettata, rinviata o respinta.

### Sezione 1: Architettura (del ragionamento)
```
  fonti pubbliche (AWS x2, sito, GitHub, banche dati, FireSim, Siemens, Aldec)
        |                                   repo: PIANO*, NUMERI, CONCORRENTI, memo
        v                                          |
  fatti con etichetta (sez. 2-3, 5) ------------> confronto (sez. 4) --> risposta (sez. 1)
        |                                          |                        |
  calcoli/ (.py + .awk + controllo all'indietro) --+                        v
                                                               cosa cambia per il piano (sez. 6)
```
Punto singolo di rottura: tutto il "metodo diverso" poggia su un solo blog del 2024 (rischio già scritto in sez. 7).
Rilievo: 3 (manca il pezzo Verilator nella descrizione del metodo). Ripristino: solo testo, si annulla con git.

### Sezione 2: Mappa errori e rimedi (a livello di capacità)
```
  CAPACITÀ                 | COSA PUÒ ANDARE STORTO               | CLASSE
  -------------------------|--------------------------------------|-------------------------
  citazione delle fonti    | frase non presente o fuori contesto  | FonteSbagliata (R1, R2)
  descrizione del metodo   | fatto pubblico mancante              | FattoMancante (R3)
  conti                    | secondo modo dichiarato ma uguale    | VerificaSovrastimata (R4)
  numeri dei venditori     | non misurati da terzi                | NonVerificabile (dichiarato)

  CLASSE               | GESTITO? | RIMEDIO                                   | CHI LEGGE VEDE
  ---------------------|----------|-------------------------------------------|-------------------
  FonteSbagliata       | S        | rilettura sulla fonte a ogni giro         | frase corretta
  FattoMancante        | S        | correzione proposta (R3)                  | metodo completo
  VerificaSovrastimata | S        | etichetta giusta (R4)                     | metodo onesto
  NonVerificabile      | S        | sez. 7 e etichette DICHIARATO             | limiti espliciti
```
Nessun buco silenzioso.

### Sezione 3: Sicurezza
Nomi di persone presi da pagine professionali pubbliche (bio AWS, Sessionize): probabilità bassa, impatto basso. Nessun
segreto, nessun dato non pubblico nelle ricerche. Nessun rilievo.

### Sezione 4: Flussi di dati e casi limite
```
  FONTE -> LETTURA -> ETICHETTA -> CONTO -> DOCUMENTO
    |        |          |          |
    |        |          |          +-- stessa formula in due programmi (R4)
    |        |          +-- frase del revisore applicata più larga della fonte (R2)
    |        +-- copia vecchia della pagina (WebFetch usa copie salvate: date di lettura nelle note)
    +-- pagina cambiata dopo la lettura (sito VeriFire parla ancora solo di F1)
```
Caso limite: una correzione in un file e non nell'altro (R1). Nessuna interazione utente.

### Sezione 5: Qualità
`.py` chiaro, ogni ingresso con etichetta e fonte; commento di riga 9 non allineato (R1). Nessuna funzione con più di 5
rami.

### Sezione 6: Prove
```
  COSA                  | PROVA ESISTENTE              | MANCA
  ----------------------|------------------------------|------------------------------------
  10 conti              | .py e .awk, stesse uscite    | secondo modo vero solo per 2 (R4)
  fonti citate          | rilettura a ogni giro        | -
  vantaggio "no sintesi"| nessuna misura (dichiarato)  | tempo modifica->test (sez. 6 punto 1)
```
Prova che farebbe dormire tranquilli: il tempo "modifica RTL → test" misurato, già indicato in sez. 6 con costo e sì di
Mirko. Asserzione: "uscita_py == uscita_awk a meno della formattazione"; `no_claim`: non prova che gli ingressi siano
giusti sulla fonte (lo fa la rilettura). Nessun rilievo nuovo oltre R4.

### Sezione 7: Prestazioni
Non applicabile come codice. Numeri di velocità: 125 MHz / 27,8 kHz ≈ 4.500 volte, giusto e già etichettato come solo
ordine di grandezza. Nessun rilievo.

### Sezione 8: Osservabilità
Sez. 8 del documento elenca giri e rilievi; i rapporti interi del revisore non sono salvati, solo il riassunto
(dichiarato). Nessun rilievo.

### Sezione 9: Rilascio
Il documento è in commit `88125b6`. Le correzioni G4 vanno fatte e rilette da un revisore nuovo prima del prossimo
commit. Ritorno indietro: `git revert`, minuti.

### Sezione 10: Futuro
Reversibilità 5/5 (solo testo). Debito: 4 BASSO. Il documento invecchia con le release di FireSim (FireAxe ora anche su
schede Corigine) e con Oboe: già in sez. 6 punto 2 e sez. 7.

### Sezione 11: Design
SKIPPED (no UI scope).

## Voce esterna

Preflight: `codex_reviews` non impostato (abilitato), `CODEX_MODE: not_installed`. Ripiego nativo: in questa sessione
non ci sono lo strumento Agent né il tipo di agente Plan, quindi niente lancio.
**Outside voice unavailable: codex non installato; strumento Agent / tipo Plan non offerto in questa sessione. Fix:
lanciare il revisore esterno dalla sessione madre (istanza nuova di Claude, solo file e domanda), come vuole CLAUDE.md.
(OUTSIDE_VOICE_UNAVAILABLE)** Copertura esterna mancante, non revisione pulita.

## Uscite richieste

### Fatti della revisione
Modo HOLD SCOPE; 4 rilievi BASSO; 4 scelte in attesa (correzioni, raccomandazione "correggere"); 0 buchi critici; voce
esterna non disponibile. Stato: `issues_open`.

### Non in perimetro
- Studiare Oboe e Correva: fuori da HOLD SCOPE (il documento li nomina e propone Oboe come prossimo studio).
- Dati nuovi su GEM/Jacquard: fuori perimetro, il documento lo dice (riga 39).
- Misurare il tempo "modifica → test": costa una sintesi, serve il sì di Mirko (sez. 6).

### Cosa esiste già
Vedi 0B: piani, NUMERI, CONCORRENTI-16-12, memo del 14/12, `costi_v4.py`. Riusati, non rifatti.

### Distanza dallo stato ideale
Manca solo il numero misurato "modifica RTL → test" contro la sintesi su F2; il documento lo indica con costo
(9,97-14,50 € STIMATO).

### Registro errori e rimedi
4 righe (sez. 2), 0 buchi.

### Registro dei modi di guasto
```
  CAPACITÀ     | GUASTO                          | GESTITO? | PROVA? | CHI LEGGE VEDE      | SCRITTO?
  -------------|---------------------------------|----------|--------|---------------------|---------
  fonti        | frase fuori contesto (R1, R2)   | S        | S      | frase imprecisa     | S
  metodo       | fatto mancante (R3)             | S        | S      | descrizione parziale| S
  conti        | secondo modo sovrastimato (R4)  | S        | S      | etichetta larga     | S
  venditori    | numeri non misurati             | S        | N      | DICHIARATO          | S
  revisore     | rapporti solo in riassunto      | S        | N      | "riassunto fedele"  | S
```
Nessuna riga con GESTITO=N, PROVA=N e silenzioso insieme: **0 CRITICAL GAP**.

### Decisioni di perimetro
HOLD SCOPE: nessuna proposta di aggiunta.

### Diagrammi
Prodotti: architettura del ragionamento (sez. 1), flusso dei dati con percorsi d'ombra (sez. 4), mappa errori (sez. 2),
stato ideale (0C). Macchina a stati, rilascio e ritorno indietro: non applicabili (solo testo; ritorno = `git revert`).

### Controllo diagrammi vecchi
VERIFIRE.md non ha diagrammi ASCII: niente da controllare.

## Implementation Tasks
Ricavati dai rilievi di questa revisione. Li fa la sessione madre, poi revisore nuovo.

- [ ] **T1 (P2, persona: ~3 min / CC: ~1 min)** — calcoli — commento "80%" del .py
  - Surfaced by: rilievo 1 — `conti_verifire.py` riga 9
  - Files: docs/rtl-fpga/concorrenti/calcoli/conti_verifire.py
  - Verify: `grep -n "80%" docs/rtl-fpga/concorrenti/calcoli/conti_verifire.py` mostra "solo nei metadati"; uscita del .py invariata
- [ ] **T2 (P2, persona: ~5 min / CC: ~2 min)** — VERIFIRE.md — frase FPU e 125 MHz
  - Surfaced by: rilievo 2 — riga 75
  - Files: docs/rtl-fpga/concorrenti/VERIFIRE.md
  - Verify: la riga 75 dice che nell'esempio FPU il VeriFire Engine gira a 125 MHz e che la frequenza della FPU non è data
- [ ] **T3 (P2, persona: ~10 min / CC: ~3 min)** — VERIFIRE.md — simulazione di VeriFire basata su Verilator
  - Surfaced by: rilievo 3 — sez. 3 righe 67-68, righe 77 e 108
  - Files: docs/rtl-fpga/concorrenti/VERIFIRE.md
  - Verify: sez. 3 cita "built upon Verilator" (DICHIARATO) e il conto 125 milioni di cicli = 1,5 giorni
- [ ] **T4 (P3, persona: ~5 min / CC: ~2 min)** — VERIFIRE.md — etichetta del secondo modo
  - Surfaced by: rilievo 4 — righe 8-9
  - Files: docs/rtl-fpga/concorrenti/VERIFIRE.md
  - Verify: Aldec non è più chiamato "secondo modo vero"; 72,51 € descritto come "altro programma, stessi prezzi"

Elenchi precedenti (`gstack-tasks prior --phase ceo-review`): nessuno. File JSONL dei compiti non scritto (vincolo: niente
file oltre al rapporto); elenco qui sopra = **not persisted** come JSONL.

### Completion Summary
```
  +====================================================================+
  |            MEGA PLAN REVIEW — COMPLETION SUMMARY                   |
  +====================================================================+
  | Mode selected        | HOLD SCOPE                                  |
  | System Audit         | commit 88125b6, albero pulito, no TODOS.md  |
  | Step 0               | HOLD SCOPE; 0D: B correggere (Claude, rev.) |
  | Section 1  (Arch)    | 1 issue found (R3)                          |
  | Section 2  (Errors)  | 4 error paths mapped, 0 GAPS                |
  | Section 3  (Security)| 0 issues found, 0 High severity             |
  | Section 4  (Data/UX) | 4 edge cases mapped, 0 unhandled            |
  | Section 5  (Quality) | 1 issue found (R1)                          |
  | Section 6  (Tests)   | Diagram produced, 1 gap (R4)                |
  | Section 7  (Perf)    | 0 issues found                              |
  | Section 8  (Observ)  | 0 gaps found                                |
  | Section 9  (Deploy)  | 1 risk flagged (correzioni prima del commit)|
  | Section 10 (Future)  | Reversibility: 5/5, debt items: 4           |
  | Section 11 (Design)  | SKIPPED (no UI scope)                       |
  +--------------------------------------------------------------------+
  | NOT in scope         | written (3 items)                           |
  | What already exists  | written                                     |
  | Dream state delta    | written                                     |
  | Error/rescue registry| 4 rows, 0 CRITICAL GAPS                     |
  | Failure modes        | 5 total, 0 CRITICAL GAPS                    |
  | TODOS.md updates     | 0 items proposed                            |
  | Scope proposals      | 0 proposed, 0 accepted (HOLD)               |
  | CEO plan             | skipped by mode                             |
  | Outside voice        | codex: unavailable (no Agent/Plan)          |
  | Lake Score           | N/A (nessuna domanda con punteggio)         |
  | Diagrams produced    | 4 (architettura, flusso, errori, ideale)    |
  | Stale diagrams found | 0                                           |
  | Unresolved decisions | 4 (G4-R1..R4, in attesa di correzione)      |
  | Reality rows         | 7/7 rows (PLAN_REALITY), 1 unverified       |
  +====================================================================+
```

### Unresolved Decisions
Nessuna domanda è stata fatta (vincolo del compito). Le 4 correzioni sono raccomandate e "decise da Claude, da
rivedere"; restano aperte finché la sessione madre non le applica e un revisore nuovo non le rilegge.

## GSTACK REVIEW REPORT

| Review | Trigger | Why | Runs | Status | Findings |
|--------|---------|-----|------|--------|----------|
| CEO Review | `/plan-ceo-review` | Scope & strategy | 4 | ISSUES OPEN | mode: HOLD_SCOPE, 0 critical gaps; 0 CRITICO, 0 ALTO, 0 MEDIO, 4 BASSO |
| Outside Review | codex (plan-review, automatico) | Independent 2nd opinion | 4 | unavailable | codex non installato; Agent/Plan non offerto: no completed external review |
| Eng Review | `/plan-eng-review` | Architecture & tests (required) | 0 | — | — |
| Design Review | `/plan-design-review` | UI/UX gaps | 0 | — | — |
| DX Review | `/plan-devex-review` | Developer experience gaps | 0 | — | — |

- **OUTSIDE COVERAGE:** codex, plan-review, unavailable in tutti e 4 i giri (codex non installato; nessun ripiego
  nativo possibile). Il revisore esterno richiesto da CLAUDE.md lo lancia la sessione madre.
- **CROSS-MODEL:** non applicabile (nessuna revisione esterna completata).
- **VERDICT:** nessuna revisione CLEAR; per questo giro i rilievi sono solo BASSO (0 critici o alti). eng review required
  (non pertinente a uno studio di concorrenti: la raccomando solo per la regola del cruscotto).

**UNRESOLVED DECISIONS:**
- G4-R1: commento "accelerated by 80%" in `calcoli/conti_verifire.py` riga 9
- G4-R2: riga 75, 125 MHz nell'esempio FPU
- G4-R3: sez. 3, simulazione di VeriFire basata su Verilator
- G4-R4: righe 8-9, Aldec chiamato "secondo modo vero"
