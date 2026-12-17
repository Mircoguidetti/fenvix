# gstack plan-ceo-review: studio del concorrente SilverLining EDA / VeriFire (VERIFIRE.md)

- Skill: gstack `plan-ceo-review` versione 1.112.1.0, commit `2f35fe3` (installata, non modificata). Letti per intero
  `SKILL.md`, `sections/preamble.md` e `sections/review-sections.md` (1.933 righe); letti anche `manifest.json` e
  `checklist.md`.
- Bersaglio: `docs/rtl-fpga/concorrenti/VERIFIRE.md` (145 righe) e i conti in `docs/rtl-fpga/concorrenti/calcoli/`.
  La cartella non ha ancora commit (`git status`: `?? docs/rtl-fpga/concorrenti/`). Ramo `claude/agenti`, HEAD `5087ada`.
- **Ora di avvio (da `gstack-skill-start`): TEL_START 1797501505 = 09:58:25 UTC del 17/12/2026** (`date -u -d @1797501505`).
  SESSION_ID `575-1797501505-b4358f52`, SKILL_START_PROTO 1, SESSION_KIND interactive.
- **Modo: HOLD SCOPE**, chiesto dalla sessione che mi ha lanciato. Si rinforza il documento, senza allargarlo.
- Sessione lanciata da un'altra: nessuna domanda fatta. Ogni scelta qui sotto è **"deciso da Claude, da rivedere"**.
- Vincoli rispettati: VERIFIRE.md e gli altri file del repo non toccati; nessun commit né push; nessuna spesa; nessun
  contatto con clienti. Ho scritto solo questo file (più le righe di storico di gstack in `~/.gstack`, fuori dal repo).
- Etichette usate qui: MISURATO (l'ho controllato io oggi), DICHIARATO (lo dice il venditore), RIPORTATO (fonte terza o
  altro file del repo), STIMATO (ragionamento o conto mio).

## Rilievi in breve

| # | Voto | Rilievo | Correzione proposta |
| --- | --- | --- | --- |
| 1 | ALTO | "Chip più grandi di una FPGA" come vantaggio contro FireSim: lo stesso documento dice che FireSim lo fa già (FireAxe) | Vantaggio valido contro VeriFire; contro FireSim vale solo su F2 e solo per ora |
| 2 | ALTO | Il vantaggio che resta ("niente sintesi a ogni modifica") è dichiarato anche da Oboe ("RTL to prototype in just minutes"), ma la sezione 6 non lo considera | Scrivere in sez. 6 che il vantaggio non è unico finché Oboe non è controllato |
| 3 | MEDIO | Il "tetto 47 kHz" è un numero vecchio e già giudicato ottimista; la stima di oggi (non approvata) è 18-33 kHz | Usare il traguardo 27,8 kHz (già nel .py) o la forbice di NUMERI.md |
| 4 | MEDIO | Velocità confrontata su design diversi (sommatore contro lr10), mentre esiste un numero pubblico su un SoC: FireSim "~150 MHz" | Aggiungere il numero di FireSim su un SoC Rocket |
| 5 | MEDIO | "Sintesi di un chip del cliente da 1 a 16 h come nel piano v4": nel piano è 6-16 h e riguarda il nostro motore, non un chip del cliente | Correggere numero e fonte |
| 6 | MEDIO | "Senza spesa in più": la misura proposta chiede almeno una sintesi in più (circa 14,50 € a 16 h, STIMATO) | Scrivere il costo e che serve il sì di Mirko; alternativa gratis con i tempi pubblicati |
| 7 | MEDIO | "Il più pericoloso resta FireSim, con Lotus": il piano dice che il più pericoloso è GEM, che qui non compare | Nominare GEM o dire con quale dato cambia il giudizio |
| 8 | BASSO | "Vende su F2 da due anni": su F2 da circa 1,5 anni al massimo | Correggere |
| 9 | BASSO | "Dentro la CI: loro, lo dichiarano già": la fonte dice AWS Batch, non CI | Correggere la riga della tabella |
| 10 | BASSO | Etichette: frasi di Oboe/Correva e prezzo F2 con l'etichetta sbagliata; "sperimentale" attribuito alla release e non al PR | Correggere le etichette |
| 11 | BASSO | Conti: un risultato con un'ipotesi non scritta, uno non usato; l'awk ricontrolla la trascrizione, non è un metodo diverso | Rinominare / togliere; dirlo in una riga |

Nessun rilievo CRITICO: la risposta principale ("sì, è concorrente sulla promessa e sul canale, non sul metodo") regge
sulle fonti che ho riletto. I rilievi 1 e 2 toccano il messaggio di vendita della sezione 6, non la risposta.

## Rilievi con prova e correzione

### 1. ALTO: "chip più grandi di una FPGA" non è un vantaggio contro FireSim

- **Dove:** VERIFIRE.md riga 28-29 (sez. 1 punto 3) e riga 132-133 (sez. 6 punto 1: "il confronto con VeriFire e
  FireSim non è 'più veloce' ma 'niente sintesi a ogni modifica e chip più grandi di una FPGA'").
- **Prova:** lo stesso documento, riga 119: FireSim "1 MHz su AWS F1 diviso su più FPGA con FireAxe". Anche
  `../CONCORRENTI-16-12.md` riga 10: FireAxe, "SoC con 24 core fuori ordine su 5 FPGA; 1,6 MHz con FPGA proprie, 1 MHz su
  AWS F1" (RIPORTATO). Quindi il metodo FireSim divide già un chip su più FPGA, e più veloce del nostro tetto stimato
  (1 MHz / 47 kHz = circa 21 volte, conto a mano).
- **Cosa regge:** sulle F2, oggi, FireAxe non c'è. Ho letto le note di FireSim 1.21.0 ("basic support for building F2
  AGFIs and running single-node simulations") e 1.22.0 (FireAxe nominato solo per schede Corigine): MISURATO,
  [release](https://github.com/firesim/firesim/releases). Contro VeriFire nessuna fonte parla di più FPGA (lo dice già
  il documento).
- **Correzione:** in sez. 1 e 6 scrivere: "chip più grandi di una FPGA" vale contro VeriFire; contro FireSim vale solo
  su F2 e solo finché FireAxe non arriva sulle F2 (oggi le release non lo mostrano). Il punto 2 della sez. 6 (tenere
  d'occhio le release) già copre il controllo.

### 2. ALTO: il vantaggio "niente sintesi" è dichiarato anche da Oboe

- **Dove:** riga 123-126 (Oboe nominato e non studiato) contro riga 132-136 (sez. 6: il messaggio di vendita si basa su
  "niente sintesi a ogni modifica").
- **Prova:** SemiWiki DAC 2026: "The Oboe FPGA prototyping system lets you go from RTL to prototype in just minutes"
  (MISURATO che la pagina lo dice, letta oggi: [SemiWiki](https://semiwiki.com/eda/370115-whats-new-at-the-2026-dac-exhibits/)).
  SemiEngineering DAC 2025: emulatore su FPGA "as simple, cheap, and collaborative as possible" ([pagina](https://semiengineering.com/eda-startups-at-dac-2025/)).
  Sono frasi del venditore, non misure.
- **Perché conta:** dopo il rilievo 1, "niente sintesi a ogni modifica" è l'unico vantaggio che resta contro il "chip su
  FPGA". Se Oboe compila in minuti, il vantaggio non è più nostro e basta. Non so su che taglia di chip vale (NON
  verificato).
- **Correzione (senza allargare lo studio):** in sez. 6 punto 1 aggiungere: "Oboe dichiara 'da RTL a prototipo in
  minuti' (DICHIARATO, via SemiWiki): finché non si controlla su che design vale, il vantaggio 'niente sintesi' non è
  unico". In sez. 7 aggiungere la riga "Oboe: non studiato". Lo studio di Oboe resta fuori (vedi "Fuori dal perimetro").

### 3. MEDIO: il "tetto 47 kHz" è vecchio e già giudicato ottimista

- **Dove:** riga 97 (tabella sez. 4) e `calcoli/conti_verifire.py` riga 13; risultato "2.659,57 volte".
- **Prova:**
  - `../PIANO.md` righe 134-135 e 145-146: il 47 kHz "scende molto" se gli scambi passano dalla CPU; "I tetti usano
    475 MHz e tutta la VU47P: sono ottimisti".
  - `../vendita/landing/gstack/01-revisione.md` riga 23: il revisore della pagina di vendita ha trovato "47 kHz troppo
    ottimista" e la correzione è stata fatta.
  - `../fase2/NUMERI.md` riga 22-24: stima di oggi del VCPL di lr10, 13.402-11.141 (R di oggi) e 8.576-7.129 (FPGA lenta
    corretta), STIMATO e **non approvata** (in attesa di Mirko). Con la formula di NUMERI.md (periodo = VCPL / 250 MHz +
    2 µs) vuol dire **18,0-32,8 kHz**, cioè VeriFire 125 MHz / noi = **3.815-6.951 volte** invece di 2.660.
  - Conto (non salvato, ho il vincolo di scrivere solo questo file), fatto in due modi con lo stesso risultato:
    `python3 -c "for v in (13402,11141,8576,7129): hz=1/(v/250e6+2e-6); print(v, round(hz), round(125e6/hz))"` e la
    stessa cosa in `awk`: 17.983, 21.476, 27.545, 32.770 Hz.
- **Cosa non cambia:** la conclusione "loro, di molto" diventa ancora più vera. È un problema di fonte, non di verso.
- **Correzione:** usare il traguardo 27,8 kHz (già nel .py: 4.496 volte) con l'etichetta OBIETTIVO, oppure la forbice
  18-33 kHz di NUMERI.md con "STIMATO, non approvata". Togliere "tetto 47 kHz" o scrivere accanto "superato".

### 4. MEDIO: c'è un numero di velocità su un SoC, non solo su un sommatore

- **Dove:** riga 69 e 97: il confronto è fra un sommatore in virgola mobile (VeriFire) e lr10 (noi), e il documento
  dice che "è solo l'ordine di grandezza".
- **Prova:** documentazione FireSim (stesso metodo di VeriFire, come dice riga 119): "individual simulations to run at
  ~150 MHz" (RIPORTATO, [FireSim Basics, doc 1.3.1](https://github.com/firesim/firesim/blob/1.3.1/docs/FireSim-Basics.rst)).
  Le simulazioni FireSim a un nodo sono SoC Rocket su F1. È un documento vecchio (versione 1.3.1) e il numero è il
  massimo, non una media con i test veri.
- **Correzione:** aggiungere una riga alla tabella "Velocità": FireSim, SoC Rocket su 1 FPGA, "~150 MHz" (RIPORTATO,
  doc vecchio). Così il "loro vincono di molto se il chip entra" ha un esempio su un SoC e non solo su un sommatore.

### 5. MEDIO: "sintesi di un chip del cliente da 1 a 16 h come nel piano v4" non è nel piano v4

- **Dove:** riga 135-136.
- **Prova:** `grep -n "1 a 16\|1-16 h" docs/rtl-fpga/PIANO-v4.md`: nessun risultato. Il piano v4 dice "Sintesi a 11 h
  l'una per il costo stimato (centro di 6-16 h), a 16 h per il tetto" (`../PIANO-v4.md` righe 423-424) e riguarda la
  sintesi del **nostro motore** (la CL della fase 3, riga 358: "30 sintesi in 3 macchine parallele"), non un chip del
  cliente. Le uniche sintesi brevi del piano sono "2 sintesi brevi da 1,5 h" della 3a (riga 330).
- **Correzione:** scrivere "STIMATO: non so quanto dura la sintesi di un chip del cliente; il nostro motore nel piano v4
  è stimato 6-16 h (centro 11 h); VeriFire dichiara 30 min su un sommatore". Non citare il piano v4 per il chip del
  cliente.

### 6. MEDIO: la misura della sezione 6 non è "senza spesa in più"

- **Dove:** riga 134-135: "Si misura in fase 3, quando abbiamo già la F2 per il nostro motore, senza spesa in più".
- **Prova:** per misurare "tempo da modifica dell'RTL a test finito, noi contro sintesi" serve **sintetizzare un chip
  del cliente** (per esempio un Rocket con FireSim). Non è tra le 30 sintesi del piano (che sono del nostro motore). Le
  sintesi girano su m7i.4xlarge, non sulla F2 (`../PIANO-v4.md` riga 60). Con la formula del piano, 5 sintesi a 16 h
  costano 72,51 € (riga 366), quindi **una sintesi a 16 h circa 14,50 €** (72,51 / 5, conto a mano; STIMATO). La regola di
  Mirko in `../HANDOFF.md` riga 3-6: ogni spesa solo se dimostrata impossibile gratis, con il suo sì.
- **Correzione:** scrivere "costo stimato circa 14,50 € per una sintesi a 16 h su m7i.4xlarge (STIMATO dalla formula del
  piano v4), da chiedere a Mirko in fase 3". Prima, gratis: raccogliere i tempi di costruzione pubblicati (VeriFire
  30 min DICHIARATO sul sommatore; i tempi di FireSim, che non ho verificato).

### 7. MEDIO: GEM manca nel giudizio "il più pericoloso"

- **Dove:** riga 32-33: "Il concorrente più pericoloso come tecnica resta FireSim ... insieme a Lotus".
- **Prova:** `../PIANO.md` riga 141-143: "GEM è l'alternativa più pericolosa: stesso cliente, hardware più comune".
  `../HANDOFF.md` riga 45-46 elenca GEM/Jacquard tra i concorrenti. GEM non compare in VERIFIRE.md (`grep -c GEM` = 0).
- **Correzione:** cambiare in "Come tecnica 'chip su FPGA' il più pericoloso resta FireSim; nel piano il più pericoloso
  in assoluto resta GEM (su GPU, nessuna sintesi FPGA), non toccato da questo studio". Se si vuole davvero cambiare il
  giudizio del piano, serve un dato (regola "Posizioni" di CLAUDE.md).

### 8. BASSO: "vende su F2 da due anni"

- **Dove:** riga 110.
- **Prova:** il blog AWS del 20/05/2025: "SilverLining EDA launched Verifier in August 2024 and originally developed it
  for F1 instances" (MISURATO, letto oggi). Il porting su F2 è del blog di maggio 2025. Da agosto 2024 a dicembre 2026
  sono circa 2,3 anni in tutto, ma su F2 al massimo circa 1,5 anni (da maggio 2025). La pagina VeriFire parla ancora
  solo di F1 ("Cloud based deployment on AWS EC2 F1 instances", MISURATO).
- **Correzione:** "vende da più di due anni (prima su F1, su F2 da maggio 2025)".

### 9. BASSO: "Dentro la CI: loro, lo dichiarano già"

- **Dove:** riga 102.
- **Prova:** la frase del blog 2025 è "orchestrators such as AWS Batch to execute 1000's of jobs in an AWS environment"
  (MISURATO). Non nomina la CI.
- **Correzione:** "Scala a migliaia di lavori con AWS Batch (DICHIARATO); l'aggancio alla CI non è dichiarato. Chi è
  avanti: loro sulla scala, non decidibile sulla CI".

### 10. BASSO: etichette

- Riga 124-125: le frasi di Oboe e Correva sono del venditore, riprese da SemiWiki/SemiEngineering: DICHIARATO (via
  SemiWiki), non RIPORTATO.
- Riga 85: i prezzi F2 sono MISURATI nel piano v4, ma qui sono copiati dal piano: RIPORTATO da `../PIANO-v4.md` (dove
  sono MISURATI).
- Riga 119: "ancora sperimentali" lo dice il PR 1894 ("uses an experimental platform config BaseF2PCIMConfig",
  MISURATO); la release 1.22.0 dice "opt-in". Attribuire la parola al PR.
- Riga 3: "Mirco" mentre CLAUDE.md scrive "Mirko". Il nome dell'account GitHub del repo è `Mircoguidetti`, quindi non so
  quale sia giusto: non lo correggo, lo segnalo solo.

### 11. BASSO: i conti

- `conti_verifire.py` riga 27: "VeriFire 'typically 10x' su Verilator a 1 kHz = 10.000 Hz" mette insieme due blog
  diversi: il 10x del 2025 non dice contro cosa. È un'ipotesi (STIMATO) che il nome del risultato non dice. Il numero non
  è usato nel testo.
- Riga 29: "Aldec al mese / f2.6xlarge = 1.191,67 ore" non è usato nel testo.
- `conti_verifire.awk` rifà le stesse formule con i numeri semplificati a mano (125000/47 invece di 125e6/47e3). Prende
  gli errori di trascrizione, non gli errori di formula. È la stessa abitudine del repo, va bene, ma va detto in una
  riga.
- MISURATO oggi: `python3 -I conti_verifire.py` e `awk -f conti_verifire.awk` danno gli stessi 9 risultati di
  `uscita_py.txt` e `uscita_awk.txt` (`diff` vuoto tutti e due).
- **Correzione:** rinominare il risultato del 10x come "ipotesi" o toglierlo; togliere il 1.191,67 o usarlo; una riga che
  dice cosa prende l'awk.

## Fonti ricontrollate oggi (17/12/2026, sola lettura)

| Affermazione del documento | Esito | Fonte |
| --- | --- | --- |
| "up to 125 MHz", "factor of up to 1 million", tradizionale "125 Hz", Verilator su F1 300 Hz - 1 kHz | Confermata | [blog AWS 2024](https://aws.amazon.com/blogs/industries/awsec2fiandverifire) |
| Esempio: unità in virgola mobile, somma a precisione singola | Confermata | stesso blog |
| Test in C/C++, AXI o interfaccia su misura, "100 percent visibility" | Confermata | stesso blog |
| "typically 10x", 2,5 h su F1 → 30 min su F2, lancio agosto 2024, AWS Batch "1000's of jobs", "first Verification-as-a-Service" | Confermata | [blog AWS 2025](https://aws.amazon.com/blogs/hpc/how-to-migrate-a-verifire-emulator-design-from-f1-to-to-f2-instances) |
| Pagina VeriFire: solo F1, "up to 125 Mhz", nessun prezzo | Confermata | [silverliningeda.cloud/verifire](https://silverliningeda.cloud/verifire) |
| GitHub: 9 repository, tutti fork, 0 membri pubblici, aggiornati 14-15/10/2026 | Confermata (ci sono anche llama.cpp, riscv-arch-test, busybox, non nominati) | [github.com/SilverLining-EDA](https://github.com/SilverLining-EDA) |
| Non è nelle liste DAC 2025 e DAC 2026 | Confermata | SemiEngineering, SemiWiki (link sopra) |
| FireSim su F2 dalla 1.21.0 (22 giugno), 1.22.0 (15 ottobre) | Confermata (la pagina non mostra l'anno; il PR 1894 è stato unito il 14/10/2026) | [release](https://github.com/firesim/firesim/releases), [PR 1894](https://github.com/firesim/firesim/pull/1894) |
| Aldec Cloud Edition: 2.359,50 $ al mese, fino a 4 FPGA, AMI su AWS Marketplace, schede FPGA separate | Confermata | [Aldec 02/06/2021](https://www.aldec.com/en/company/news/2021-06-02) |
| 1 dipendente, Pflugerville, fondata 2024 | Confermata (le due banche dati dicono la stessa cosa) | [RocketReach](https://rocketreach.co/silverlining-eda-profile_b6f479e2c6ab4b1b), [AeroLeads](https://aeroleads.com/c/silverlining-eda) |
| Sito: "Your podcast title here" (episodi #03 e #04), "News" senza contenuti | Confermata | [silverliningeda.cloud](https://silverliningeda.cloud/) |
| Bio: 18 anni, 7 anni RISC-V; Apple, Samsung, AMD | Confermata, ma divisa: la bio AWS dice 18 e 7 anni e non nomina aziende; Apple, Samsung, AMD ("more than 12 years") vengono da Sessionize | [bio AWS](https://aws.amazon.com/blogs/hpc/author/irfansilverliningeda/), [Sessionize](https://sessionize.com/irfan-waheed/) |
| Nessun finanziamento | Nessun risultato anche nella mia ricerca (`"SilverLining EDA" funding OR seed OR raises`): assenza di prove, come scrive il documento | WebSearch del 17/12/2026 |
| Siemens Veloce (comunicato 2024, blog 2026) | Non riletto: non decide nessuna conclusione del documento | - |

## Come ho eseguito la skill (passo per passo)

- **Avvio:** `gstack-skill-load preamble` e `gstack-skill-start` eseguiti (uscita sopra). Ho seguito le tre istruzioni di
  avvio: due file segnaposto toccati in `/root/.gstack` (`.feature-prompted-model-overlay`, `.completeness-intro-seen`);
  i messaggi di benvenuto ("Boil the Ocean", "Pick one: /office-hours, /qa, /review") non hanno un utente che li legga:
  li riporto qui e basta. Non ho aperto il link.
- **Step 0 della piattaforma:** ramo base `claude/agenti` (origin); il documento non è in nessun commit.
- **Ricerca:** Aside non installato (`command -v aside` vuoto): ho usato WebSearch e WebFetch, sola lettura.
- **Design doc:** `gstack-design-doc-find Mircoguidetti-fenvix claude-agenti` non stampa niente: nessun design doc.
  Offerta di `/office-hours`: **B) saltare, deciso da Claude, da rivedere** (il bersaglio è uno studio già scritto).
- **Learnings:** `gstack-learnings-search`: nessun risultato. `cross_project_learnings` non impostato: **B) solo questo
  progetto, deciso da Claude, da rivedere**; non ho cambiato la configurazione.
- **Brain context:** nessun digest (product, goals, recent-decisions vuoti).
- **Voce esterna:** `codex_reviews` non disabilitato, `codex` non installato (`CODEX_MODE: not_installed`). Il ripiego
  (sotto-agente "Plan" con timer di 5 minuti e TaskStop) non c'è in questa sessione: non ho lo strumento Agent.
  **Voce esterna non disponibile** (OUTSIDE_VOICE_UNAVAILABLE): copertura mancante, non revisione pulita.
  **Regola di CLAUDE.md (sopra la skill):** se il revisore della skill manca, si lancia comunque un'altra istanza di
  Claude con solo i file e la domanda. Da questa sessione non posso farlo (nessuno strumento per lanciare agenti).
  Quindi **mi fermo qui e lo dico alla sessione che mi ha lanciato**: questo rapporto **non è finito** per la regola
  del repo finché un revisore esterno nuovo (solo VERIFIRE.md, `calcoli/` e questo rapporto, più la domanda) non lo
  rilegge e dà "pulito". Giri fatti: 0.
- **Sezione 11 (design):** saltata, nessuna interfaccia.

## Verifica di sistema (PRE-REVIEW SYSTEM AUDIT)

- `git log --oneline -30`: ultimi commit sulla fase 2 (T6, T8, T10, voce C). Nessun commit su `concorrenti/`.
- `git status`: solo `docs/rtl-fpga/concorrenti/` non tracciata. `git stash list`: vuota. Nessun TODOS.md nel repo.
- File più toccati negli ultimi 30 giorni: `REGISTRO-GSTACK.md` (60), `converti.py` (31), `FNX-IR.md` (27): il lavoro
  vivo è la fase 2. Lo studio di VeriFire non tocca codice.
- Letti: `CLAUDE.md`, `HANDOFF.md`, `CONCORRENTI-16-12.md`, `PIANO.md` (rischi, righe 130-155), `PIANO-v4.md` (righe
  40, 60, 330-368, 418-428), `fase2/NUMERI.md` (righe 1-60), memo `rtl-fpga-verifica-14-12.md` (righe 20-70, 160-185),
  la revisione della pagina di vendita.
- **Già nei memo?** Sì, in parte: il memo del 14/12 (righe 27, 40-45, 67, 168-175) ha già VeriFire, i suoi due numeri in
  contraddizione e la mancanza del confronto. VERIFIRE.md lo approfondisce (azienda, metodo, GitHub, FireSim su F2, Aldec,
  Veloce): non è un doppione.
- **Retrospettiva:** stesso problema già visto due volte: il 47 kHz ottimista (pagina di vendita, rilievo 3) e frasi
  "senza spesa" da correggere (piano v4, riga 330: "la prima versione di questo piano diceva 'in simulazione 0 €'").

## Step 0

- **0A Premessa.** Domanda di Mirko: "questi possono essere concorrenti?". Il problema vero: sapere se qualcuno vende
  già la nostra promessa allo stesso cliente, e se questo cambia il piano o il messaggio di vendita. Il documento
  risponde in modo diretto (sì sulla promessa e sul canale, no sul metodo) e dice cosa cambia (sez. 6). Costo di non
  farlo: un messaggio di vendita sbagliato in fase 6. La premessa è giusta. Il punto debole è proprio la sez. 6
  (rilievi 1, 2, 5, 6).
- **0B Cosa esiste già.** Riusa bene `CONCORRENTI-16-12.md`, il memo del 14/12, i prezzi di PIANO-v4 e il tetto di
  HANDOFF. Non riusa i numeri più nuovi di `fase2/NUMERI.md` (rilievo 3) né il giudizio su GEM di `PIANO.md`
  (rilievo 7). Righe di realtà sotto.
- **0C Dove si arriva.**

```
  OGGI                          QUESTO DOCUMENTO                       TRA 12 MESI
  VeriFire = 1 riga nel   -->   azienda piccola, metodo "chip su  -->   numero misurato: tempo da modifica
  memo, 2 numeri in             FPGA", vantaggio nostro = niente        dell'RTL a test, noi contro sintesi
  contraddizione                sintesi + chip grandi (da               (FireSim su F2); messaggio di vendita
                                correggere: rilievi 1-2)                basato su quel numero
```

  Il documento va verso l'ideale. Gli mancano: il vantaggio scritto senza contraddizioni (1, 2) e il costo vero della
  misura (6).
- **0D Alternative.** A) tenere il documento com'è; B) tenerlo e applicare le correzioni sotto, solo testo; C) rifare lo
  studio allargandolo a Oboe, GEM e Correva. **Raccomandata B, deciso da Claude, da rivedere**: la risposta principale
  regge; C allarga il perimetro (non ammesso in HOLD SCOPE). Nota: le opzioni differiscono per tipo, nessun punteggio.
  Applicare B è un lavoro nuovo: serve il sì di Mirko (CLAUDE.md, "Autorizzazione").
- **0E Modo.** Scelta esplicita della sessione che mi ha lanciato: HOLD SCOPE. `gstack-ceo-mode-handoff "HOLD SCOPE"
  --decisions "none"` stampa: `Mode: HOLD SCOPE; approved decisions: none.` Si rinforza il documento senza allargarlo:
  ogni rilievo corregge una frase che c'è già. Provenienza: istruzione esplicita, nessuna domanda fatta. Nessuna
  nuova decisione di approccio è servita.
- **0F, 0H:** non si applicano in HOLD SCOPE (solo nei modi di espansione).
- **0G Analisi HOLD SCOPE.** (1) Complessità: un documento e due script, nessuna classe: niente da semplificare.
  (2) Minimo per l'obiettivo: correggere sez. 1, 4 e 6 e due righe dei conti; niente da rimandare. (3) Regole da
  rispettare (CLAUDE.md): ogni numero con etichetta e fonte (rilievi 3, 5, 10), nessuna spesa senza sì (rilievo 6),
  nessun giudizio cambiato senza dato (rilievo 7). Tutte le correzioni stanno dentro il perimetro.
- **0I Interrogatorio nel tempo** (chi applica le correzioni):
  - Ora 1: cosa deve sapere: i numeri nuovi sono in `fase2/NUMERI.md` e non sono approvati; il piano v4 parla del
    nostro motore, non di chip del cliente.
  - Ore 2-3: ambiguità: usare 27,8 kHz (OBIETTIVO) o 18-33 kHz (STIMATO non approvato)? Proposta: tutti e due, con
    etichetta.
  - Ore 4-5: sorpresa: FireAxe esiste già (rilievo 1); il vantaggio vale su F2 solo per ora.
  - Ore 6+: avrebbe voluto: un numero di tempo di costruzione di FireSim su F2 pubblicato; oggi non l'ho trovato.
  - Sforzo: persona circa 1 ora; Claude con gstack circa 10 minuti più un giro di revisore (STIMATO).

### Registro delle decisioni

| ID e responsabile | Contratto e prova | Attuale | Proposto | Stato | Approvazione e perimetro |
| --- | --- | --- | --- | --- | --- |
| D1 modo (sessione madre) | istruzione del compito | HOLD SCOPE | - | approvato | istruzione esplicita della sessione madre |
| D2 office-hours (Claude) | nessun design doc | - | saltare | deciso da Claude, da rivedere | solo questa revisione |
| D3 learnings (Claude) | config non impostata | - | solo progetto, config non cambiata | deciso da Claude, da rivedere | solo questa revisione |
| R1-R11 correzioni (Mirko) | rilievi sotto | testo attuale | correzioni proposte | in attesa | serve il sì di Mirko; questa revisione non tocca VERIFIRE.md |

Approval readiness: PASS (D1 con l'istruzione del compito; D2, D3 decisi da Claude e segnati da rivedere; R1-R11 non
applicati, restano proposte in attesa).

## Sezioni di revisione (adattate a un documento di ricerca)

**Perimetro attuale:** HOLD SCOPE (istruzione della sessione madre). Accettato: niente di nuovo. Rimandato: studio di
Oboe, GEM, Correva. Rifiutato: nessuno. In attesa: R1-R11.

### Sezione 1: Architettura (struttura della risposta)

Dipendenze delle conclusioni:

```
  fonti venditore (blog AWS, sito) --+
  banche dati, GitHub, DAC ---------+--> sez.2-3 chi è / cosa fa --> sez.4 tabella --> sez.1 risposta
  FireSim, Siemens, Aldec ----------+--> sez.5 altri tre ----------------------------+
  repo: HANDOFF 47 kHz, PIANO-v4 ------> sez.4 riga velocità, sez.6 costo/tempo      |
                                                                                     v
                                                              sez.6 messaggio di vendita
                                   punti deboli: 47 kHz vecchio (R3), 1-16 h (R5),
                                   "senza spesa" (R6), FireAxe ignorato in sez.6 (R1), Oboe (R2)
```

- Percorsi del dato: felice (fonte trovata e citata: quasi tutto); nullo (fonte che non esiste: prezzo, clienti, gestito
  bene in sez. 7); vuoto (ricerca senza risultati: Marketplace, finanziamenti, scritto bene "assenza di prove");
  errore (fonte vecchia o superata: 47 kHz, Aldec 2021: il primo non gestito, R3).
- Punto unico di rottura: tutto il "chi va più veloce" dipende da numeri del venditore (DICHIARATO). Il documento lo
  dice (riga 75).
- Valore dell'artefatto: serve a Mirco per decidere se VeriFire cambia il piano; cambia il messaggio della fase 6. Va
  bene così, la misura più piccola utile.
- Rilievi: R1, R7.

### Sezione 2: Mappa degli errori (affermazioni che possono cadere)

```
  AFFERMAZIONE                    | COSA PUÒ ANDARE STORTO             | CLASSE
  --------------------------------|-------------------------------------|----------------------
  "chip più grandi di una FPGA"   | FireAxe già lo fa (F1)              | contraddizione interna
  "niente sintesi" unico          | Oboe dichiara minuti                | fonte ignorata
  tetto 47 kHz                    | superato da NUMERI.md               | numero vecchio
  sintesi cliente 1-16 h          | il piano dice 6-16 h, altro oggetto | fonte sbagliata
  "senza spesa in più"            | serve una sintesi in più            | regola spese
  FireSim il più pericoloso       | il piano dice GEM                   | giudizio senza dato
  1 dipendente, nessun cliente    | banche dati sbagliate               | non verificabile

  CLASSE                   | GESTITA?  | COSA FA IL DOCUMENTO           | CHI LEGGE VEDE
  -------------------------|-----------|--------------------------------|----------------------
  contraddizione interna   | N ← GAP   | -                              | messaggio sbagliato (R1)
  fonte ignorata           | in parte  | nomina Oboe, non lo usa        | vantaggio sopravvalutato (R2)
  numero vecchio           | N ← GAP   | -                              | rapporto 2.660 invece di 3.800-7.000 (R3)
  fonte sbagliata          | N ← GAP   | -                              | tempo inventato (R5)
  regola spese             | N ← GAP   | -                              | spesa non chiesta (R6)
  giudizio senza dato      | N ← GAP   | -                              | GEM dimenticato (R7)
  non verificabile         | Y         | sez. 7, "non verificato"       | chiaro
```

### Sezione 3: Sicurezza e minacce

Danni concreti cercati: dati personali, segreti, pubblicazione. Il documento nomina il fondatore e due persone di
SilverLining prese da pagine pubbliche (bio AWS, Sessionize): dati pubblici e professionali, nessun dato privato. Il
repo è pubblico (HANDOFF riga 20): rischio basso, probabilità bassa, impatto basso. Nessun segreto, nessuna spesa fatta.
Nessun problema trovato.

### Sezione 4: Flusso dei dati e casi limite

```
  FONTE --> LETTURA (17/12) --> ETICHETTA --> CONTO (.py + .awk) --> TABELLA --> CONCLUSIONE
    |            |                  |              |                     |
    vecchia      pagina cambiata    sbagliata      ipotesi non scritta   design diversi
    (Aldec 2021, (silverlining      (R10)          (R11)                 (R4)
     47 kHz R3)   può cambiare)
```

- Fonte vecchia: Aldec 2021 gestito (sez. 7); 47 kHz no (R3).
- Pagina che cambia: il documento dà la data di lettura: bene.
- Etichetta: R10. Conto: R11. Design diversi: detto nel testo, ma esiste un dato migliore (R4).
- Ordine fra fonti: la stima del VCPL di lr10 in NUMERI.md (17/12) è dello stesso giorno ed è "in attesa"; usarla con
  l'etichetta "non approvata".

### Sezione 5: Qualità del testo

- Organizzazione chiara: risposta breve, poi prove, poi cosa cambia, poi cosa manca. Segue lo stile del repo.
- Doppioni: la riga "cosa vendiamo e a chi" è identica a HANDOFF riga 27-29: va bene, è la regola di CLAUDE.md.
- Contraddizioni interne: R1 (sez. 5 contro sez. 6), R8.
- Nessun eccesso: il documento non promette più del necessario.

### Sezione 6: Prove (cosa dimostra ogni affermazione)

| Affermazione | Prova che c'è | Prova che manca | Cosa non dimostra |
| --- | --- | --- | --- |
| VeriFire esiste e cosa fa | 2 blog AWS, sito (ricontrollati) | - | che funzioni su un SoC |
| Azienda piccola | 2 banche dati, GitHub, DAC | - | il numero vero di persone |
| Loro più veloci se il chip entra | 125 MHz su sommatore | numero su un SoC (R4) | velocità con i test del cliente |
| Noi senza sintesi | Parendi 26 s - 40 min (RIPORTATO) | misura nostra; Oboe (R2) | il nostro tempo vero |
| Chip più grandi di una FPGA | nessuna fonte per VeriFire | FireAxe lo fa (R1) | il nostro scambio fra 8 FPGA |
| Conti | 9 risultati, due modi, ricontrollati oggi | - | le formule (l'awk ricopia le formule, R11) |

Prova che darebbe fiducia: il numero "tempo da modifica dell'RTL a test finito" della sez. 6, misurato. Prova del
revisore ostile: confrontare con FireAxe e Oboe, non solo con VeriFire.

### Sezione 7: Prestazioni (dei numeri)

- I numeri di velocità sono tutti massimi dichiarati ("up to"), non medie: il documento lo dice per 125 MHz.
- Il rapporto 2.660 usa un nostro numero ottimista (R3). Con i numeri di oggi il distacco è più grande.
- Nessun altro problema.

### Sezione 8: Osservabilità (come si tiene aggiornato)

- Sez. 6 punto 2 dice cosa guardare (release FireSim, sito SilverLining). Manca: le note di release FireSim con
  "FireAxe" e "F2" insieme (è il segnale che rompe il rilievo 1), e Oboe. Proposta in R1-R2.
- Date di lettura presenti: bene.

### Sezione 9: Uso del documento (come entra nel piano)

- Il documento dice "niente fasi spostate e niente costi nuovi". Il secondo è sbagliato se si fa la misura (R6).
- Dove va: il documento non dice se va aggiunto a `CONCORRENTI-16-12.md` o al piano v4 (riga 378, confronto in fase 4).
  Proposta: una riga in sez. 6 su dove si collega. BASSO, incluso in R6.
- Ritorno indietro: è solo testo, si corregge in qualsiasi momento.

### Sezione 10: Futuro

- Debito: numeri presi da file che cambiano (47 kHz, VCPL): ogni volta che cambia NUMERI.md questo documento invecchia.
  Meglio citare il file con la data.
- Reversibilità: 5/5 (solo testo).
- Fra 12 mesi: chiaro per un nuovo lettore, con le correzioni R1-R3.

### Sezione 11: Design e interfaccia

SKIPPED (nessuna interfaccia).

## Uscite richieste

### Righe di realtà

`gstack-plan-reality rows --phase ceo` eseguito: 7 righe di livello 1.

Tabella delle premesse (affermazioni di fatto principali): 22 ricontrollate oggi, 2 smentite in parte (F2 da due
anni, CI), 1 non riletta perché non decide niente (Veloce): unverified=1.

REALITY: premise-table finding 22 affermazioni ricontrollate, 2 smentite in parte (F2 da due anni, CI), unverified=1 docs/rtl-fpga/concorrenti/VERIFIRE.md:110
REALITY: already-done pass la cartella concorrenti non ha commit; il memo del 14/12 ha già VeriFire in breve, lo studio non è un doppione docs/memos/rtl-fpga-verifica-14-12.md:67
REALITY: surface-check pass nessun comando nostro; firebolt build/debug sono comandi del venditore citati come DICHIARATO docs/rtl-fpga/concorrenti/VERIFIRE.md:58
REALITY: binding-decisions finding gstack-decision-search vuoto; la regola spese di HANDOFF è contraddetta da "senza spesa in più" docs/rtl-fpga/HANDOFF.md:3
REALITY: numbers finding 9 conti rifatti uguali; 47 kHz superato (18-33 kHz) e "1-16 h" non nel piano docs/rtl-fpga/fase2/NUMERI.md:22
REALITY: deferred-asks pass nessuna issue collegata docs/rtl-fpga/concorrenti/VERIFIRE.md:3
REALITY: pr-count pass nessuna PR: è un documento non ancora in un commit docs/rtl-fpga/concorrenti/VERIFIRE.md:1

`gstack-plan-reality check --phase ceo` su questo file: `PLAN_REALITY: phase=ceo rows=7/7 missing=none unverified=1 verdict=complete`

### Fuori dal perimetro (NOT in scope)

- Rimandati (da HOLD SCOPE, deciso da Claude, da rivedere): studio di Oboe (il documento stesso lo propone a Mirco),
  studio di GEM come confronto con VeriFire, Correva. Motivo: allargano lo studio. Nessun TODOS.md nel repo: restano qui.
- Rifiutati: nessuno.

### Cosa esiste già

- `CONCORRENTI-16-12.md` (Lotus, FireAxe): riusato.
- Memo `rtl-fpga-verifica-14-12.md` (VeriFire in breve, Parendi 26 s - 40 min): riusato.
- `PIANO-v4.md` (prezzi F2, sintesi): riusato, ma la sintesi citata male (R5).
- `fase2/NUMERI.md` (stima lr10 di oggi): **non** riusato (R3).
- `PIANO.md` rischio 4 (GEM): **non** riusato (R7).

### Distanza dall'ideale (dream state delta)

Con le correzioni il documento arriva a: concorrente descritto bene, vantaggio scritto senza contraddizioni, misura
della fase 3 con costo vero. Resta lontano dall'ideale su un punto: il vantaggio "niente sintesi" non è misurato e non
è confrontato con Oboe.

### Registro errori e rimedi (livello strategia)

| Capacità | Come cade | Effetto su chi legge | Protezione che c'è | Chi deve verificare |
| --- | --- | --- | --- | --- |
| Confronto di velocità | numero nostro vecchio | rapporto sbagliato (verso giusto) | nota "solo ordine di grandezza" | Claude, con NUMERI.md |
| Messaggio di vendita | FireAxe e Oboe ignorati | promessa non vera | nessuna | Claude, poi Mirko |
| Costo della misura | sintesi in più non contata | spesa non chiesta | nessuna | Mirko (sì alla spesa) |
| Dati azienda | banche dati sbagliate | azienda più piccola/grande | "non verificabile" scritto | nessuno: non verificabile |

### Registro dei modi di guasto

```
  CAPACITÀ             | GUASTO                    | GESTITO? | PROVA? | CHI LEGGE VEDE          | SCRITTO?
  ---------------------|---------------------------|----------|--------|-------------------------|---------
  vantaggio "chip      | FireAxe già lo fa         | N        | N      | promessa sbagliata      | N
   grandi" (R1)        |                           |          |        | (contraddizione visibile|
                       |                           |          |        |  fra sez.5 e sez.6)     |
  vantaggio "niente    | Oboe dichiara minuti      | in parte | N      | vantaggio sopravvalutato| in parte
   sintesi" (R2)       |                           |          |        |                         |
  rapporto velocità(R3)| 47 kHz vecchio            | N        | Y conti| numero sbagliato        | N
  costo misura (R6)    | sintesi non contata       | N        | N      | "0 €" non vero          | N
  dati azienda         | banche dati               | Y        | N      | "non verificabile"      | Y
```

Nessuna riga è insieme non gestita, senza prova e silenziosa: R1 si vede leggendo sez. 5 accanto a sez. 6. **0 CRITICAL
GAP.**

### Diagrammi

Prodotti: 1 architettura delle conclusioni (sez. 1), 2 flusso dei dati con percorsi d'ombra (sez. 4), 4 flusso degli
errori (sez. 2), dove si arriva (0C). Macchina a stati, rilascio e ritorno indietro: non si applicano (documento di solo
testo, si corregge e basta).

### Controllo dei diagrammi vecchi

VERIFIRE.md non ha diagrammi. Nessun diagramma vecchio.

## Compiti (dai rilievi)

`gstack-tasks prior --phase ceo-review`: `PRIOR_TASKS: none`. Il file JSONL dei compiti non è scritto (vincolo: solo
questo file); i compiti sono qui sotto, non salvati altrove.

- [ ] **T1 (P1, persona: ~20 min / CC: ~3 min)** — VERIFIRE.md — correggere il vantaggio "chip più grandi di una FPGA"
  - Da: Sezione 1 / R1. File: `docs/rtl-fpga/concorrenti/VERIFIRE.md`. Verifica: sez. 6 non contraddice più riga 119.
- [ ] **T2 (P1, ~15 min / ~3 min)** — VERIFIRE.md — condizionare "niente sintesi" a Oboe
  - Da: R2. Verifica: sez. 6 e sez. 7 nominano Oboe con DICHIARATO.
- [ ] **T3 (P2, ~20 min / ~5 min)** — VERIFIRE.md e conti — sostituire il 47 kHz
  - Da: R3. File: VERIFIRE.md, `calcoli/conti_verifire.py`, `.awk`. Verifica: due conti uguali, etichetta OBIETTIVO o
    STIMATO non approvata.
- [ ] **T4 (P2, ~10 min / ~2 min)** — VERIFIRE.md — aggiungere FireSim "~150 MHz" (R4).
- [ ] **T5 (P2, ~15 min / ~3 min)** — VERIFIRE.md — correggere tempo e costo della sintesi (R5, R6). Verifica: 72,51 / 5
  rifatto in due modi.
- [ ] **T6 (P2, ~5 min / ~1 min)** — VERIFIRE.md — GEM nella frase del più pericoloso (R7).
- [ ] **T7 (P3, ~15 min / ~3 min)** — VERIFIRE.md e conti — R8-R11 (F2 da due anni, CI, etichette, conti).

Tutti i compiti chiedono prima il sì di Mirko (CLAUDE.md, "Autorizzazione"). Sforzo: rapporto ricerca ~3x (STIMATO).

## Riepilogo finale

```
  +====================================================================+
  |            MEGA PLAN REVIEW — COMPLETION SUMMARY                   |
  +====================================================================+
  | Mode selected        | HOLD SCOPE                                  |
  | System Audit         | doc non in commit; 47 kHz e GEM non allineati|
  | Step 0               | HOLD SCOPE; D2, D3 decisi da Claude          |
  | Section 1  (Arch)    | 2 issues found (R1, R7)                     |
  | Section 2  (Errors)  | 7 error paths mapped, 5 GAPS                |
  | Section 3  (Security)| 0 issues found, 0 High severity             |
  | Section 4  (Data/UX) | 5 edge cases mapped, 3 unhandled            |
  | Section 5  (Quality) | 2 issues found (R1, R8)                     |
  | Section 6  (Tests)   | Diagram produced, 2 gaps (R1, R2)           |
  | Section 7  (Perf)    | 1 issue found (R3)                          |
  | Section 8  (Observ)  | 1 gap found                                 |
  | Section 9  (Deploy)  | 1 risk flagged (R6)                         |
  | Section 10 (Future)  | Reversibility: 5/5, debt items: 1           |
  | Section 11 (Design)  | SKIPPED (no UI scope)                       |
  +--------------------------------------------------------------------+
  | NOT in scope         | written (3 items)                           |
  | What already exists  | written                                     |
  | Dream state delta    | written                                     |
  | Error/rescue registry| 4 rows, 0 CRITICAL GAPS                     |
  | Failure modes        | 5 total, 0 CRITICAL GAPS                    |
  | TODOS.md updates     | 0 items proposed (nessun TODOS.md)          |
  | Scope proposals      | 0 proposed, 0 accepted (HOLD SCOPE)         |
  | CEO plan             | skipped by mode                             |
  | Outside voice        | codex: unavailable (not installed, no Plan) |
  | Lake Score           | N/A                                         |
  | Diagrams produced    | 4 (architettura, flusso, errori, 0C)        |
  | Stale diagrams found | 0                                           |
  | Unresolved decisions | 2 (R1-R11; revisore esterno da lanciare)    |
  | Reality rows         | 7/7 rows, 1 unverified                      |
  +====================================================================+
```

### Decisioni non risolte

- Applicare le correzioni R1-R11 a VERIFIRE.md: serve il sì di Mirko. Nessuna domanda fatta (sessione lanciata da
  un'altra); nessuna scelta fatta al suo posto.
- Revisore esterno (regola di CLAUDE.md): da lanciare dalla sessione madre; finché non dà "pulito" il rapporto non è finito.

## GSTACK REVIEW REPORT

| Review | Trigger | Why | Runs | Status | Findings |
|--------|---------|-----|------|--------|----------|
| CEO Review | `/plan-ceo-review` | Scope & strategy | 1 | ISSUES OPEN | mode: HOLD_SCOPE, 0 critical gaps; 11 rilievi (2 ALTO, 5 MEDIO, 4 BASSO) |
| Outside Review | codex (automatico) | Independent 2nd opinion | 1 | unavailable | codex non installato, ripiego Plan non offerto: no completed external review |
| Eng Review | `/plan-eng-review` | Architecture & tests (required) | 0 | — | — |
| Design Review | `/plan-design-review` | UI/UX gaps | 0 | — | — |
| DX Review | `/plan-devex-review` | Developer experience gaps | 0 | — | — |

- **OUTSIDE COVERAGE:** codex, plan-review, unavailable (non installato; sotto-agente Plan e TaskStop non disponibili).
  Nessuna revisione esterna completata.
- **CROSS-MODEL:** non applicabile (nessuna revisione esterna completata).
- **VERDICT:** nessuna revisione CLEAR; eng review required.

**UNRESOLVED DECISIONS:**
- Applicare le correzioni R1-R11 a VERIFIRE.md (serve il sì di Mirko)
- Lanciare il revisore esterno nuovo su questo rapporto (CLAUDE.md; da qui non si può)
