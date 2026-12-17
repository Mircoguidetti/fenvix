# gstack plan-ceo-review, giro 2: VERIFIRE.md dopo le correzioni del giro 1

- Skill: gstack `plan-ceo-review` 1.112.1.0, commit `2f35fe3` (`~/.claude/skills/gstack`, non modificata: `git status`
  vuoto). Letti per intero `SKILL.md`, `sections/preamble.md`, `sections/review-sections.md` (1.933 righe), più
  `manifest.json` e `checklist.md`.
- Bersaglio: `docs/rtl-fpga/concorrenti/VERIFIRE.md` (164 righe) e `calcoli/` (py, awk, due uscite). Confronto con il
  rapporto del giro 1 `gstack/01-plan-ceo-review.md`.
- **Ora di avvio (da `gstack-skill-start`): TEL_START 1797502084 = 10:08:04 UTC del 17/12/2026** (`date -u -d @1797502084`).
  SESSION_ID `575-1797502084-934d2833`, SKILL_START_PROTO 1, ramo `claude/agenti`, HEAD `5087ada` (la cartella
  `concorrenti/` non è ancora in un commit).
- **Modo: HOLD SCOPE** (istruzione della sessione madre). Nessuna domanda fatta: ogni scelta qui è **"deciso da Claude,
  da rivedere"**.
- Vincoli rispettati: nessun file esistente del repo modificato (scritto solo questo file); nessun commit o push;
  nessuna spesa; nessun contatto. Le righe di storico gstack vanno in `~/.gstack` (fuori dal repo).
- Etichette: MISURATO (controllato da me oggi), DICHIARATO (venditore), RIPORTATO (fonte terza o altro file del repo),
  STIMATO (conto o ragionamento mio).

## Rilievi in breve

| # | Voto | Rilievo | Correzione |
| --- | --- | --- | --- |
| 1 | ALTO | Rilievo 1 del giro 1 corretto solo in parte: la sez. 6 (righe 138-139) usa ancora "chip più grandi di una FPGA" come messaggio contro FireSim, mentre sez. 1 (riga 31) e sez. 4 (riga 104) dicono "contro FireSim no". La riga 164 dice "tutti corretti" | In sez. 6: contro FireSim solo "niente sintesi a ogni modifica"; "chip più grandi di una FPGA" solo contro VeriFire (o con la sfumatura del rilievo 2). Correggere "tutti corretti" a riga 164 |
| 2 | MEDIO | "Contro FireSim no" è più forte di quanto dicono i dati: sul nostro canale (AWS) FireAxe oggi non c'è (non nelle release F2; F1 chiusa ai nuovi utenti, RIPORTATO di seconda mano). Vale solo su FPGA proprie | Scrivere: "su FPGA proprie no (FireAxe 1,6 MHz); su AWS oggi sì, finché FireAxe non arriva sulle F2" |
| 3 | BASSO | Sez. 6 dice "niente costi nuovi" e due righe dopo propone una sintesi in più, senza la cifra (il giro 1 la chiedeva) | "Un costo possibile, solo con il sì di Mirko: circa 14,50 € per una sintesi a 16 h (9,97 € a 11 h), STIMATO" |
| 4 | BASSO | Prezzi F2 (1,98 e 15,84 $/h) citati da "`../PIANO-v4.md` sez. 7", che non li contiene | Citare `../PIANO-v3.md` righe 69-70 o `lab/rtl-fpga/dati/listino-14-12/prezzi_price_list_api.csv` |
| 5 | BASSO | Conti: il "metodo diverso per Aldec (12/8760 invece di /730)" è la stessa formula (8.760/12 = 730); il risultato "typically 10x" stampa ancora un nome senza "ipotesi" | Togliere la frase sul metodo diverso (dire che l'awk controlla solo la trascrizione); rinominare il risultato del 10x |
| 6 | BASSO | FireSim 1.21.0 datata 21/06/2026; le fonti dicono 22/06 | Scrivere 22/06/2026 |
| 7 | BASSO | Aldec: "le schede FPGA sono le sue"; il comunicato dice "Aldec HES, third party or even in-house-developed FPGA boards" | "schede FPGA del cliente (Aldec, di terzi o fatte in casa), non nel cloud" |

0 CRITICO, 1 ALTO, 1 MEDIO, 5 BASSO. La risposta principale ("concorrente sulla promessa e sul canale, non sul metodo")
regge; i problemi stanno ancora nel messaggio di vendita della sez. 6 e in dettagli di fonti.

## Controllo dei rilievi del giro 1

| Giro 1 | Esito oggi | Prova (riga di VERIFIRE.md) |
| --- | --- | --- |
| R1 ALTO FireAxe | **in parte**: corretto in sez. 1 e 4, **non** in sez. 6 | righe 31, 104 contro 138-139 (rilievo 1) |
| R2 ALTO Oboe | corretto | righe 144-145 e 155 |
| R3 MEDIO 47 kHz | corretto (27,8 kHz OBIETTIVO; 47 kHz detto "vecchio, ottimista") | riga 102; `NUMERI.md` riga 16 dice 27,8 kHz (RIPORTATO da PIANO-v3) |
| R4 MEDIO FireSim ~150 MHz | corretto; fonte riletta: "individual simulations to run at ~150 MHz" (Rocket Chip, nodo singolo) | riga 102; [FireSim Basics 1.3.1](https://github.com/firesim/firesim/blob/1.3.1/docs/FireSim-Basics.rst) |
| R5 MEDIO "1-16 h" | corretto ("6-16 h del nostro motore; chip del cliente non stimato") | righe 142-143; `PIANO-v4.md` riga 424 |
| R6 MEDIO "senza spesa" | **in parte**: c'è "è una spesa e chiede il sì", manca la cifra e resta "niente costi nuovi" | righe 136, 141-143 (rilievo 3) |
| R7 MEDIO GEM | corretto; "5-40× DICHIARATI" uguale a `PIANO.md` riga 144 | righe 34-37 |
| R8 BASSO F2 da due anni | corretto ("su F2 da maggio 2025") | riga 115 |
| R9 BASSO CI | corretto (AWS Batch, CI non nominata) | riga 107 |
| R10 BASSO etichette | corretto (Oboe/Correva DICHIARATO; F2 RIPORTATO; "experimental" del PR) | righe 89, 124, 128-131; ma il rimando di riga 89 è sbagliato (rilievo 4) |
| R11 BASSO conti | **in parte**: tolto il 1.191,67; detto cosa fa l'awk; il 10x ha solo un commento nel codice | `.py` righe 25-26 (rilievo 5) |

Conti rifatti oggi (MISURATO): `python3 -I conti_verifire.py | diff - uscita_py.txt` e
`awk -f conti_verifire.awk | diff - uscita_awk.txt`: tutti e due vuoti (8 risultati uguali).

## Rilievi con prova

### 1. ALTO: sez. 6 contraddice sez. 1 e 4 su FireSim

- Riga 31: "contro VeriFire, chip più grandi di una FPGA (contro FireSim no: con FireAxe divide già un chip su più
  FPGA)". Riga 104: "**noi** contro VeriFire, sulla carta; non contro FireSim/FireAxe".
- Riga 138-139: "il confronto con VeriFire e FireSim non è 'più veloce' [...] ma '**niente sintesi a ogni modifica e
  chip più grandi di una FPGA**'". È la stessa frase che il giro 1 chiedeva di correggere (rilievo 1, "in sez. 1 e 6").
- Riga 164: "tutti corretti". Non è vero per R1 (e solo in parte per R6, R11).
- Perché ALTO: è il messaggio di vendita della fase 6, cioè la parte che il documento dice di "tenere".
- Correzione: sez. 6 punto 1: "contro FireSim: niente sintesi a ogni modifica; contro VeriFire anche chip più grandi
  di una FPGA" (con la sfumatura del rilievo 2 se accettata). Riga 164: "corretti tutti tranne R1 in sez. 6".

### 2. MEDIO: "contro FireSim no" non tiene conto del canale AWS

- Lo stesso documento, riga 124: "FireAxe sulle F2 non compare in nessuna delle due [release]". Riletto oggi
  (MISURATO, [release](https://github.com/firesim/firesim/releases)): 1.21.0 "Add AWS F2 instance support, including
  basic support for building F2 AGFIs"; 1.22.0 nomina FireAxe solo per "Corigine MimicTurbo GT"; la divisione su più
  FPGA compare solo nella 1.19.0.
- Il numero di FireAxe su AWS (1 MHz) è su **F1**. Un utente del forum Chipyard riporta che il supporto AWS gli ha
  detto: "F1 instances are no longer available to new users" (7/4/2025; RIPORTATO di seconda mano, non è una frase di
  AWS: [Chipyard group](https://groups.google.com/g/chipyard/c/vCbYQC-ZqSI)). Il README di `aws/aws-fpga` (ramo master)
  parla ormai solo di F2 (MISURATO con `curl` sul file grezzo).
- Quindi oggi, per un cliente che usa il cloud (il nostro canale), FireAxe non c'è: su F1 non si entra più (di seconda
  mano) e su F2 non è uscito. Vale invece su FPGA proprie (1,6 MHz, `../CONCORRENTI-16-12.md` riga 10).
- CLAUDE.md, "Revisori": prima si difende la posizione con le prove. Il documento ha ceduto più di quanto chiedevano
  i dati (il giro 1 proponeva "contro FireSim vale solo su F2 e solo per ora").
- Correzione: riga 31 e 104: "contro FireSim: no su FPGA proprie (FireAxe); su AWS oggi sì, finché FireAxe non arriva
  sulle F2 (da tenere d'occhio, sez. 6 punto 2)". Lo stato di F1 va scritto RIPORTATO di seconda mano.

### 3. BASSO: "niente costi nuovi" e cifra mancante

- Riga 136: "Niente fasi spostate e niente costi nuovi (STIMATO)". Righe 141-143: "costa almeno una sintesi in più
  su m7i.4xlarge [...] è una spesa e chiede prima il sì di Mirko".
- Conto (STIMATO, prezzo m7i.4xlarge 0,8064 $/h MISURATO in `PIANO-v3.md` riga 67, cambio 1,0855, IVA 22%): 0,9063 €/h;
  16 h = **14,50 €**, 11 h = **9,97 €**. Fatto in due modi: `python3 -c "e=0.8064/1.0855*1.22; print(e*16, e*11)"` e
  `awk 'BEGIN{e=0.8064*1.22/1.0855; printf "%.2f %.2f\n",16*e,11*e}'`: stessi numeri. Uguale al 72,51/5 del giro 1.
- Correzione: "niente costi nuovi obbligatori; una spesa possibile, solo con il sì di Mirko: circa 10-15 € per una
  sintesi (STIMATO)". La durata della sintesi di un chip del cliente resta non stimata.

### 4. BASSO: rimando sbagliato per i prezzi F2

- Riga 89: "f2.6xlarge 1,98 $/h, f2.48xlarge 15,84 $/h, RIPORTATO da `../PIANO-v4.md` sez. 7". `grep -n "1,98\|15,84"
  docs/rtl-fpga/PIANO-v4.md`: nessun risultato. I numeri sono in `PIANO-v3.md` righe 69-70 e nel file
  `lab/rtl-fpga/dati/listino-14-12/prezzi_price_list_api.csv` (1.98 e 15.84, listino 20261211174825), che la sez. 7 del
  v4 usa tramite `costi_v4.py`.
- Correzione: citare `PIANO-v3.md` righe 69-70 (o il csv).

### 5. BASSO: conti

- Riga 7-8: "il metodo diverso c'è solo per Aldec (12/8760 invece di /730)". 8.760/12 = 730: è la stessa divisione
  scritta in altro modo, prende gli stessi errori. Verificato: `python3 -c "print(2359.5/730, 2359.5*12/8760)"` dà
  3,2322 e 3,2322.
- `conti_verifire.py` riga 25-26: l'ipotesi del 10x è un commento; il nome stampato ("VeriFire 'typically 10x' su
  Verilator a 1 kHz (Hz)") non lo dice. Il numero non è usato nel testo.
- Correzione: "l'awk ricontrolla solo la trascrizione; nessun metodo indipendente"; nome del risultato "IPOTESI: ...".
  In alternativa, togliere il risultato 10x, che non serve al testo.

### 6. BASSO: data di FireSim 1.21.0

- Riga 124: "21/06/2026" (riga 35 dice solo "giugno 2026"). Annuncio: "June 22, 2026" ([Google Groups](https://groups.google.com/g/firesim/c/7iS2a-VTZuo));
  release: "22 Jun 01:12" (MISURATO oggi). Il giro 1 aveva scritto 22 giugno. Forse 21 sera in ora americana: non lo so.
- Correzione: 22/06/2026, come dicono le due fonti.

### 7. BASSO: schede Aldec

- Riga 126: "le schede FPGA sono le sue, da tenere in ufficio (STIMATO dal comunicato)". Il comunicato
  ([Aldec 02/06/2021](https://www.aldec.com/en/company/news/2021-06-02)) dice che funziona con "Aldec HES, third party
  or even in-house-developed FPGA boards" e non nomina F1 (MISURATO oggi). "Le sue" è più stretto della fonte.
- Correzione: "le schede FPGA sono del cliente (Aldec, di terzi o fatte in casa); il cloud fa compilazione e
  divisione".

## Fonti ricontrollate oggi (nuove rispetto al giro 1 o toccate dalle correzioni)

| Affermazione | Esito | Fonte |
| --- | --- | --- |
| FireSim "~150 MHz" su un nodo Rocket | confermata (doc 1.3.1, piattaforma non nella frase) | FireSim Basics 1.3.1 |
| Siemens Veloce CS: 40 milioni - "40+ miliardi" di porte; Strato CS "up to 5x" su Strato; 20/02/2024 | confermata | [Siemens](https://news.siemens.com/pl-pl/siemens-veloce-cs/) |
| Veloce Cloud Capacity: base e picco, per clienti Veloce, nessun prezzo, cloud non nominato, 12/01/2026 | confermata | [blog Siemens](https://blogs.sw.siemens.com/hardware-assisted-verification/2026/01/12/veloce-cloud-capacity/) |
| VU47P 2,85 milioni di celle logiche; NeuroBlade, AstraZeneca; nessun cliente di emulazione | confermata (post AWS 11/12/2024) | [AWS F2](https://aws.amazon.com/blogs/aws/now-available-second-generation-fpga-powered-amazon-ec2-instances-f2) |
| Oboe "RTL to prototype in just minutes"; Correva fino a 128 FPGA | confermata | SemiWiki DAC 2026 |
| Oboe "si collega alla CI" | confermata ("integrates with existing CI/CD platforms") | SemiEngineering DAC 2025 |
| Aldec 2.359,50 $/mese, fino a 4 FPGA, AMI | confermata; schede: vedi rilievo 7 | Aldec 2021 |
| FireSim 1.21.0 / 1.22.0, FireAxe non su F2 | confermata; data: rilievo 6 | release FireSim |
| Parendi 26 s - 40 min | confermata nel memo | `docs/memos/rtl-fpga-verifica-14-12.md` riga 170 |
| GEM 5-40× DICHIARATI, "il più pericoloso" | confermata | `PIANO.md` righe 143-144 |

## Come ho eseguito la skill

- **Avvio:** `gstack-skill-start` eseguito (uscita sopra). Il blocco "telemetry-prompt" chiede una domanda con
  AskUserQuestion e un cambio di configurazione: non fatto (vincolo: niente domande; cambiare config è un cambio di
  impostazioni). Resta da fare alla prossima sessione interattiva. Telemetria: off. Il consiglio "first-loop-tip"
  (plan → review → ship) riportato qui e basta.
- **Step 0 piattaforma:** ramo base `claude/agenti`, HEAD `5087ada`.
- **Ricerca:** Aside non installato (`NEEDS_ASIDE`): WebSearch e WebFetch, sola lettura, senza nomi del progetto.
  `api.github.com` su `aws/aws-fpga` non permesso in questa sessione; letto il README grezzo con `curl`.
- **Design doc:** `gstack-design-doc-find Mircoguidetti-fenvix claude-agenti`: niente. Offerta di `/office-hours`:
  **B) saltare, deciso da Claude, da rivedere** (è un secondo giro su uno studio scritto).
- **Learnings:** 1 trovato. **Prior learning applied: tetto-47khz-superato (confidence 8/10, from 2026-12-17)**: il
  documento ora usa 27,8 kHz e chiama il 47 kHz "vecchio"; regola rispettata. `cross_project_learnings` non
  impostato: **solo progetto, deciso da Claude, da rivedere**, configurazione non cambiata.
- **Brain context:** nessun digest. **Decisioni vincolanti** (`gstack-decision-search`): solo la riga del giro 1
  (HOLD SCOPE). Nessun contrasto.
- **Voce esterna:** `codex_reviews` non impostato, `codex` non installato (`CODEX_MODE: not_installed`). Il ripiego
  (agente "Plan" con timer e TaskStop) richiede lo strumento Agent, che in questa sessione non c'è:
  **OUTSIDE_VOICE_UNAVAILABLE**, copertura mancante, non revisione pulita. Per CLAUDE.md il revisore esterno nuovo va
  lanciato dalla sessione madre (solo VERIFIRE.md, `calcoli/` e la domanda).
- **Sezione 11:** saltata (nessuna interfaccia).

## Verifica di sistema

- `git log --oneline -10`: lavoro della fase 2 (T6, T8, T10). `git status`: solo `docs/rtl-fpga/concorrenti/` non
  tracciata. `git stash list`: vuota. Nessun `TODOS.md`.
- CLAUDE.md riletto (versione con la regola "gstack e revisore esterno sempre" e "Autorizzazione" 1-5). Nota: CLAUDE.md
  scrive sia "Mirko" sia "Mirco": il nome nel documento non è un rilievo.
- Retrospettiva: terzo caso nel repo di una correzione fatta in una sezione e non in un'altra (qui sez. 6, rilievo 1).

## Step 0

- **0A Premessa.** Domanda di Mirko: "questi possono essere concorrenti?". Il documento risponde in modo diretto e
  dice cosa cambia. Premessa giusta. Punto debole: ancora la sez. 6 (rilievi 1, 3).
- **0B Cosa esiste.** Ora riusa NUMERI.md (27,8 kHz), PIANO.md (GEM), PIANO-v4 (6-16 h), CONCORRENTI-16-12 (FireAxe).
  Rimando sbagliato solo per i prezzi F2 (rilievo 4). Righe di realtà sotto.
- **0C Dove si arriva.**

```
  GIRO 1                         GIRO 2 (OGGI)                        TRA 12 MESI
  vantaggio "chip grandi"  -->   corretto in sez.1/4, non in    -->   messaggio di vendita basato sul
  contro FireSim, Oboe           sez.6; Oboe e GEM dentro;            tempo misurato "modifica RTL ->
  ignorato, 47 kHz               27,8 kHz; costo senza cifra          test" (noi contro sintesi su F2)
```

- **0D Alternative.** A) lasciare com'è; B) correggere i 7 rilievi, solo testo; C) allargare a Oboe/FireAxe in
  dettaglio. **Raccomandata B, deciso da Claude, da rivedere**: C allarga il perimetro (non ammesso in HOLD SCOPE).
  Opzioni diverse per tipo, nessun punteggio. Le correzioni sono il seguito di un passo già autorizzato (correzioni
  dopo revisione, CLAUDE.md "gstack e revisore esterno"): non sono un lavoro nuovo, ma le fa la sessione madre.
- **0E Modo.** `gstack-ceo-mode-handoff "HOLD SCOPE" --decisions "none"` stampa:
  `Mode: HOLD SCOPE; approved decisions: none.` Provenienza: istruzione esplicita, nessuna domanda.
  No new approach decision was needed.
- **0F, 0H:** non si applicano in HOLD SCOPE.
- **0G HOLD SCOPE.** (1) Un documento e due script: niente da semplificare. (2) Minimo: sez. 6 punto 1 e intro,
  righe 31/104, riga 89, righe 7-8, riga 126, data FireSim. (3) Regole: etichetta e fonte per ogni numero, nessuna
  spesa senza sì, difendere le posizioni con le prove (rilievo 2). Tutto dentro il perimetro.
- **0I Interrogatorio nel tempo.** Ora 1: la sez. 6 va riletta contro sez. 1 e 4 dopo ogni correzione. Ore 2-3:
  ambiguità: lo stato di F1 è solo di seconda mano, va scritto così. Ore 4-5: sorpresa: la data FireSim cambia di un
  giorno col fuso. Ore 6+: un `grep` di "chip più grandi" su tutto il file prima di chiudere. Sforzo: persona ~30 min;
  Claude ~5 min più il revisore (STIMATO).

### Registro delle decisioni

| ID e responsabile | Contratto e prova | Attuale | Proposto | Stato | Approvazione e perimetro |
| --- | --- | --- | --- | --- | --- |
| D1 modo (sessione madre) | istruzione del compito | HOLD SCOPE | - | approvato | istruzione esplicita |
| D2 office-hours (Claude) | nessun design doc | - | saltare | deciso da Claude, da rivedere | solo questo giro |
| D3 learnings (Claude) | config non impostata | - | solo progetto | deciso da Claude, da rivedere | config non cambiata |
| D4 telemetria (Claude) | blocco di avvio | off | non chiesta | rimandata | nessun cambio di config |
| G2-1..G2-7 correzioni (sessione madre) | rilievi sopra | testo attuale | correzioni proposte | in attesa | questo giro non tocca VERIFIRE.md |

Approval readiness: PASS (D1 da istruzione; D2-D4 decisi da Claude e segnati; G2-1..7 non applicati, in attesa).

## Sezioni di revisione

**Perimetro attuale:** HOLD SCOPE. Accettato: niente di nuovo. Rimandato: studio di Oboe e FireAxe su F2. In attesa:
G2-1..7.

### Sezione 1: Architettura (struttura delle conclusioni)

```
  fonti venditore -----+
  banche dati, GitHub -+--> sez.2-3 --> sez.4 tabella --+--> sez.1 risposta (riga 31: "contro FireSim no")
  FireSim/Siemens/Aldec --> sez.5 ----------------------+
  repo (NUMERI, PIANO, v4) --> sez.4 riga 102, sez.6    +--> sez.6 vendita (riga 138: "chip grandi" anche
                                                               contro FireSim)  <-- CONTRADDIZIONE (G2-1)
```

Rilievi: 1, 2. Valore del documento: serve a Mirko per il messaggio della fase 6; misura giusta.

### Sezione 2: Mappa degli errori

```
  AFFERMAZIONE                 | COSA PUÒ ANDARE STORTO              | CLASSE
  -----------------------------|-------------------------------------|---------------------
  sez.6 "chip più grandi"      | sez.1/4 dicono il contrario         | contraddizione interna
  "contro FireSim no"          | su AWS FireAxe oggi non c'è         | posizione ceduta senza dato
  "niente costi nuovi"         | la sez. 6 propone una sintesi       | regola spese
  prezzi F2 da PIANO-v4 sez.7  | numeri non lì                       | fonte sbagliata
  awk "metodo diverso"         | stessa formula                      | controllo debole
  data 21/06                   | fonti dicono 22/06                  | data sbagliata
  "schede Aldec sue"           | fonte: anche di terzi               | fonte letta stretta

  CLASSE                       | GESTITA? | CHI LEGGE VEDE
  -----------------------------|----------|------------------------------------
  contraddizione interna       | N ← GAP  | messaggio di vendita falso (G2-1)
  posizione ceduta             | N ← GAP  | vantaggio su AWS sottovalutato (G2-2)
  regola spese                 | in parte | "sì di Mirko" scritto, cifra no (G2-3)
  fonte sbagliata              | N        | rimando che non si trova (G2-4)
  controllo debole             | in parte | "metodo diverso" non vero (G2-5)
  data / fonte stretta         | N        | dettagli sbagliati (G2-6, G2-7)
```

### Sezione 3: Sicurezza

Persone nominate solo da pagine pubbliche professionali; nessun segreto; nessuna spesa fatta. Ricerche senza nomi del
progetto. Nessun problema trovato.

### Sezione 4: Flusso dei dati e casi limite

```
  FONTE --> LETTURA 17/12 --> ETICHETTA --> CONTO (.py/.awk) --> TABELLA --> CONCLUSIONE (sez.1, sez.6)
    |           |                 |              |                                |
  seconda     fuso orario       rimando        stessa formula               corretta in un punto
  mano (F1,   (data FireSim,    sbagliato      (G2-5)                       e non nell'altro (G2-1)
  G2-2)       G2-6)             (G2-4)
```

Nuovo caso limite: una correzione applicata in una sezione e non in un'altra. Gestione proposta: `grep` della frase
corretta su tutto il file (0I).

### Sezione 5: Qualità del testo

Chiaro e ordinato. Contraddizione interna: G2-1. Riga 164 "tutti corretti" non esatta. Nessun eccesso.

### Sezione 6: Prove

| Affermazione | Prova che c'è | Prova che manca | Cosa non dimostra |
| --- | --- | --- | --- |
| Loro più veloci se il chip entra | 125 MHz (sommatore), FireSim ~150 MHz (Rocket) | numero con test del cliente | velocità vera su SoC grandi |
| Noi senza sintesi | Parendi 26 s - 40 min (RIPORTATO) | misura nostra; Oboe "minuti" | il nostro tempo |
| Chip più grandi | nessuna fonte per VeriFire; FireAxe non su F2 | stato ufficiale di F1 | il nostro scambio fra 8 FPGA |
| Conti | 8 risultati uguali in due programmi | metodo davvero indipendente | le formule |

Prova del revisore ostile: `grep -n "chip più grandi" VERIFIRE.md` trova righe 31, 104 e 139 con tre versioni diverse.

### Sezione 7: Prestazioni (dei numeri)

125 MHz / 27,8 kHz = 4.496 (rifatto). Il confronto ora ha un esempio su SoC (FireSim). Nessun problema nuovo.

### Sezione 8: Osservabilità

Sez. 6 punto 2 dice cosa guardare (release FireSim, sito SilverLining). Andrebbe guardato anche lo stato di F1, da cui
dipende il rilievo 2: incluso nella correzione di G2-2, nessun rilievo a parte.

### Sezione 9: Uso del documento

Riga 136 "niente costi nuovi": G2-3. Ritorno indietro: solo testo, sempre possibile.

### Sezione 10: Futuro

Debito: numeri presi da file che cambiano (NUMERI.md, stato di F1). Reversibilità 5/5. Fra 12 mesi chiaro, dopo G2-1.

### Sezione 11: Design

SKIPPED (no UI scope).

## Uscite richieste

### Righe di realtà

Tabella delle premesse: 31 affermazioni ricontrollate (giro 1 più quelle nuove sopra), 4 sbagliate o strette
(rimando F2, data FireSim, schede Aldec, "metodo diverso"), unverified=1 (stato ufficiale di F1, solo di seconda mano).

REALITY: premise-table finding 31 affermazioni ricontrollate, 4 sbagliate o strette, unverified=1 docs/rtl-fpga/concorrenti/VERIFIRE.md:89
REALITY: already-done pass concorrenti/ non in commit; giro 1 già fatto e qui ricontrollato docs/rtl-fpga/concorrenti/gstack/01-plan-ceo-review.md:17
REALITY: surface-check pass nessun comando nostro; firebolt è del venditore (DICHIARATO) docs/rtl-fpga/concorrenti/VERIFIRE.md:63
REALITY: binding-decisions pass solo HOLD SCOPE del giro 1, rispettato docs/rtl-fpga/concorrenti/gstack/01-plan-ceo-review.md:10
REALITY: numbers finding 8 conti rifatti uguali; rimando prezzi F2 sbagliato; costo sintesi 14,50 € non scritto docs/rtl-fpga/concorrenti/VERIFIRE.md:89
REALITY: deferred-asks pass nessuna issue collegata docs/rtl-fpga/concorrenti/VERIFIRE.md:3
REALITY: pr-count pass nessuna PR, documento non in commit docs/rtl-fpga/concorrenti/VERIFIRE.md:1

### Fuori dal perimetro (NOT in scope)

- Rimandati (HOLD SCOPE, deciso da Claude, da rivedere): studio di Oboe (anche il suo visualizzatore di forme d'onda,
  vicino alla nostra idea di debug), FireAxe sulle F2, Correva. Nessun TODOS.md: restano qui.
- Rifiutati: nessuno.

### Cosa esiste già

`CONCORRENTI-16-12.md`, memo del 14/12, `PIANO.md`, `PIANO-v3.md`, `PIANO-v4.md`, `fase2/NUMERI.md`: ora riusati tutti;
rimando ai prezzi da spostare da v4 a v3 (G2-4).

### Distanza dall'ideale

Dopo G2-1..7 il documento è coerente. Resta lontano dall'ideale solo sul numero misurato "modifica RTL → test", che è
lavoro della fase 3 e chiede una spesa.

### Registro errori e rimedi (livello strategia)

| Capacità | Come cade | Effetto | Protezione | Chi verifica |
| --- | --- | --- | --- | --- |
| Messaggio di vendita | sez. 6 non allineata | promessa falsa contro FireSim | nessuna | sessione madre + revisore |
| Vantaggio su AWS | posizione ceduta | vantaggio sottovalutato | nessuna | sessione madre, con le release FireSim |
| Costo della misura | cifra mancante | Mirko decide senza numero | "serve il sì" scritto | sessione madre |
| Fonti e date | rimandi/date sbagliati | lettore non trova il dato | date di lettura scritte | sessione madre |

### Registro dei modi di guasto

```
  CAPACITÀ           | GUASTO                  | GESTITO? | PROVA? | CHI LEGGE VEDE            | SCRITTO?
  -------------------|-------------------------|----------|--------|---------------------------|---------
  vendita (G2-1)     | sez.6 contro sez.1/4    | N        | N      | contraddizione visibile   | N
  canale AWS (G2-2)  | FireAxe non su F2/F1    | in parte | Y fonti| "contro FireSim no"       | in parte (riga 124)
  costo (G2-3)       | cifra mancante          | in parte | N      | "serve il sì"             | Y
  fonti (G2-4..7)    | rimandi, data, schede   | N        | Y      | dettaglio sbagliato       | N
```

Nessuna riga è insieme non gestita, senza prova e silenziosa (G2-1 si vede leggendo sez. 1 accanto a sez. 6):
**0 CRITICAL GAP.**

### Diagrammi

Prodotti: architettura delle conclusioni (sez. 1), flusso dei dati (sez. 4), flusso degli errori (sez. 2), 0C.
Macchina a stati, rilascio, ritorno indietro: non si applicano (solo testo).

### Controllo dei diagrammi vecchi

VERIFIRE.md non ha diagrammi.

## Compiti (dai rilievi)

`gstack-tasks prior --phase ceo-review`: `PRIOR_TASKS: none`. JSONL non scritto (vincolo: solo questo file).

- [ ] **T1 (P1, persona ~10 min / CC ~2 min)** — VERIFIRE.md sez. 6 e riga 164 — togliere "chip più grandi" contro FireSim (G2-1). Verifica: `grep -n "chip più grandi"` dà la stessa versione ovunque.
- [ ] **T2 (P2, ~10 min / ~2 min)** — righe 31 e 104 — sfumatura AWS/FPGA proprie con F1 RIPORTATO di seconda mano (G2-2).
- [ ] **T3 (P3, ~5 min / ~1 min)** — riga 136 e 141-143 — cifra 10-15 € e "niente costi obbligatori" (G2-3). Verifica: conto in due modi.
- [ ] **T4 (P3, ~5 min / ~1 min)** — riga 89 — rimando a PIANO-v3 righe 69-70 (G2-4).
- [ ] **T5 (P3, ~10 min / ~2 min)** — righe 7-8 e `.py` — "metodo diverso" e nome del 10x (G2-5). Verifica: `diff` delle uscite.
- [ ] **T6 (P3, ~5 min / ~1 min)** — righe 124, 126 — data 22/06 e schede Aldec (G2-6, G2-7).

Ogni correzione ripassa da gstack e da un revisore esterno nuovo (CLAUDE.md).

## Riepilogo finale

```
  +====================================================================+
  |            MEGA PLAN REVIEW — COMPLETION SUMMARY                   |
  +====================================================================+
  | Mode selected        | HOLD SCOPE                                  |
  | System Audit         | doc non in commit; R1, R6, R11 in parte     |
  | Step 0               | HOLD SCOPE; D2-D4 decisi da Claude          |
  | Section 1  (Arch)    | 2 issues found (G2-1, G2-2)                 |
  | Section 2  (Errors)  | 7 error paths mapped, 4 GAPS                |
  | Section 3  (Security)| 0 issues found, 0 High severity             |
  | Section 4  (Data/UX) | 4 edge cases mapped, 2 unhandled            |
  | Section 5  (Quality) | 1 issue found (G2-1)                        |
  | Section 6  (Tests)   | Diagram produced, 1 gap (G2-1)              |
  | Section 7  (Perf)    | 0 issues found                              |
  | Section 8  (Observ)  | 0 gaps found (stato F1 dentro G2-2)         |
  | Section 9  (Deploy)  | 1 risk flagged (G2-3)                       |
  | Section 10 (Future)  | Reversibility: 5/5, debt items: 1           |
  | Section 11 (Design)  | SKIPPED (no UI scope)                       |
  +--------------------------------------------------------------------+
  | NOT in scope         | written (3 items)                           |
  | What already exists  | written                                     |
  | Dream state delta    | written                                     |
  | Error/rescue registry| 4 rows, 0 CRITICAL GAPS                     |
  | Failure modes        | 4 total, 0 CRITICAL GAPS                    |
  | TODOS.md updates     | 0 items proposed (nessun TODOS.md)          |
  | Scope proposals      | 0 proposed, 0 accepted (HOLD SCOPE)         |
  | CEO plan             | skipped by mode                             |
  | Outside voice        | codex: unavailable (not installed, no Agent)|
  | Lake Score           | N/A                                         |
  | Diagrams produced    | 4 (architettura, flusso, errori, 0C)        |
  | Stale diagrams found | 0                                           |
  | Unresolved decisions | 2 (G2-1..7; revisore esterno da lanciare)   |
  | Reality rows         | 7/7 rows, 1 unverified                      |
  +====================================================================+
```

### Decisioni non risolte

- Applicare G2-1..G2-7 a VERIFIRE.md (lo fa la sessione madre, poi nuovo giro).
- Revisore esterno nuovo (CLAUDE.md): da lanciare dalla sessione madre; finché non dà "pulito" il giro non è chiuso.

## GSTACK REVIEW REPORT

| Review | Trigger | Why | Runs | Status | Findings |
|--------|---------|-----|------|--------|----------|
| CEO Review | `/plan-ceo-review` | Scope & strategy | 2 | ISSUES OPEN | mode: HOLD_SCOPE, 0 critical gaps; 7 rilievi (1 ALTO, 1 MEDIO, 5 BASSO) |
| Outside Review | codex (automatico) | Independent 2nd opinion | 2 | unavailable | codex non installato, strumento Agent assente: no completed external review |
| Eng Review | `/plan-eng-review` | Architecture & tests (required) | 0 | — | — |
| Design Review | `/plan-design-review` | UI/UX gaps | 0 | — | — |
| DX Review | `/plan-devex-review` | Developer experience gaps | 0 | — | — |

- **OUTSIDE COVERAGE:** codex, plan-review, unavailable in tutti e due i giri (non installato; ripiego Plan non
  disponibile). Nessuna revisione esterna completata da gstack.
- **CROSS-MODEL:** non applicabile.
- **VERDICT:** nessuna revisione CLEAR; eng review required.

**UNRESOLVED DECISIONS:**
- Applicare le correzioni G2-1..G2-7 a VERIFIRE.md (sessione madre, poi nuovo giro)
- Lanciare il revisore esterno nuovo su VERIFIRE.md e calcoli/ (CLAUDE.md; da qui non si può)
