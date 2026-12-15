# Revisione CEO del piano v4 (gstack `plan-ceo-review`, modo HOLD SCOPE)

15/12/2026 · revisione di Claude (sessione "spawned", nessuna domanda all'utente). Piano rivisto:
`docs/rtl-fpga/PIANO-v4.md` (non modificato). Ai punti di approvazione: "deciso da Claude, da rivedere".

## Cosa ha verificato / cosa NON ha verificato

**Verificato (con comando, file o fonte):**
- I 4 programmi di `lab/rtl-fpga/piano-v4/` rifatti: `calendario.py`, `calendario_awk.sh`, `costi_v4.py`,
  `costi_v4_awk.sh` danno esattamente i file `risultato_*.txt` salvati (`diff` vuoto su tutti e 4).
- Somme delle durate per fase (12,5 / 26 / 7 / 38,5 / 29 / 21,5 / 14,5 g): coincidono con le tabelle della sezione 6.
- Date chiave: giorno 72,5 = 26/02/2027; 86,5 = 12/03/2027; 9 settimane di risparmio (21,4 − 12,4); margine quota
  10 g (quota entro il 09/01/2027); 4 mesi = 16/04/2027, 7 settimane dopo il 26/02. Tutto giusto.
- Massimo 3 thread di costruzione insieme: giusto (succede ai giorni 17-19 e 43-56,5; il piano cita solo il secondo).
- Uso della quota Standard nel tempo (script `/tmp/quota_check.py` + secondo conto in awk, vedi R1).
- Fonti web lette oggi: pagina quote EC2 (famiglie della quota Standard e valori di default), tabella AMD dei livelli
  di licenza Vivado, pagina AWS "Create an AWS account".
- Visibilità del repo: `gh api repos/Mircoguidetti/fenvix` → `private: false`, `visibility: public`.

**NON verificato:**
- Le durate (restano STIMATE: nessun dato nuovo per confermarle o smentirle).
- Quanto ci mette AWS a dare la quota F2 e la quota Standard (non è pubblicato da nessuna parte; cercato nelle quote
  EC2: la pagina dice solo che le quote crescono con l'uso).
- Se l'AMI FPGA contiene davvero la licenza per la VU47P (solo una risposta su re:Post; la prova è la prima sintesi).
- Il revisore esterno della skill (Outside Voice) **non è partito**: in questa sessione non c'è lo strumento Agent per
  lanciare un'altra istanza (vedi "Outside Voice"). Questa revisione non conta come giro con revisore esterno.

## Rilievi (solo seri e provati)

| # | Voto | Rilievo | Prova |
| --- | --- | --- | --- |
| R1 | MEDIO | La quota Standard chiesta (64 vCPU) non basta per il calendario del piano | sotto |
| R2 | MEDIO | Il motivo per anticipare la 3a non regge con il calendario: la misura arriva dopo l'inizio del lavoro che dovrebbe guidare | sotto |
| R3 | MEDIO | Le date assumono che ogni "sì" di Mirco arrivi in 0 giorni; ci sono 6 "sì" sul cammino critico | sotto |
| R4 | MEDIO | La release GitHub per i file grossi rende pubblici dei file su un repo pubblico: serve un sì che la sezione 9 non chiede | sotto |
| R5 | MEDIO | L'account AWS non lo può creare Claude: servono metodo di pagamento e telefono di Mirko; la sezione 9 chiede solo un "sì" | sotto |
| R6 | BASSO | La simulazione della CL "prima gratis (Vivado gratuito)" è impossibile: la versione gratuita di Vivado non supporta la VU47P | sotto |
| R7 | BASSO | "10 giorni di margine (MISURATO)": è un conto su durate STIMATE, l'etichetta giusta è STIMATO | sotto |

Zero CRITICO, zero ALTO. Nessun rilievo mette in dubbio l'ordine delle fasi o l'idea: sono tutti correggibili senza
cambiare il costo totale e, tranne R3, senza spostare la fine.

### R1 (MEDIO). Quota Standard: 64 vCPU non bastano

- Piano, riga 141: "Si chiedono 64 vCPU (4 m7i.4xlarge in parallelo nella fase 4 = 64; la r7i.8xlarge da 32 gira da
  sola)".
- La quota Standard conta anche le r7i: "Running On-Demand Standard (A, C, D, H, I, M, R, T, Z) instances | 5"
  ([quote EC2](https://docs.aws.amazon.com/ec2/latest/instancetypes/ec2-instance-quotas.html), letta oggi).
- Nel calendario del piano (`risultato_calendario.txt`) la r7i **non** gira da sola: F3.4 (30 sintesi su 3
  m7i.4xlarge = 48 vCPU) va dal giorno 33 al 47, F4.2 (r7i.8xlarge, 32 vCPU) dal 43 al 45.
- Comando: `python3 /tmp/quota_check.py` → `giorno 43.0: 80 vCPU Standard ['F3.4', 'F4.2']`. Secondo modo (awk su
  `risultato_calendario.txt`): `sovrapposizione F3.4/F4.2: giorni 43.0-45.0, vCPU 3*16+32=80 > 64`.
- Effetto: il giorno 43 la r7i non parte (limite di vCPU superato), o si fermano sintesi della fase 3.
- Correzione a costo 0 (deciso da Claude, da rivedere): mettere F4.2 dopo F3.4 (F4.2 ha 11,5 g di margine: finisce
  al 45, F4.3 parte al 56,5; spostata a 47-49 non cambia nessuna data), **oppure** chiedere 80 vCPU. Raccomando la
  prima: non dipende da AWS.
- Nota collegata: anche 3a.2 (giorno 3, m7i.4xlarge da 16 vCPU contro 5 di default) aspetta la quota Standard, e
  `lavori.csv` non ha quell'attesa. Qui non sposta nulla (3a.3 aspetta comunque la quota F fino al giorno 15), ma va
  scritto.

### R2 (MEDIO). L'anticipo della 3a non dà il vantaggio scritto

- Piano, righe 70-72: "Saperlo al giorno 19 invece che dopo la fase 2 evita fino a 7 giorni di lavoro sul programma
  degli scambi fatto sull'ipotesi sbagliata".
- Nel calendario il programma degli scambi (F2.4) parte il **giorno 17**, la misura (3a.4) finisce il **19**: F2.4 non
  dipende da 3a.4 in `lavori.csv` (dipende solo da F2.3 e F1.10). Con la quota a 14 giorni, 2 dei 7 giorni sono già
  fatti senza la misura.
- Controesempio con i numeri: la quota può tardare fino a 24 giorni "senza spostare nulla" (margine 10 g, riga 30).
  Rifatto il calendario con Q = 24 (`/tmp/rev/`): `3a.4,27.0,29.0` e `F2.4,17.0,24.0` → la misura arriva 5 giorni
  **dopo la fine** di F2.4: il risparmio è 0. Il vantaggio pieno c'è solo se la quota arriva entro 12 giorni
  (3a.4 finisce a 1 + Q + 4 ≤ 17).
- Il vantaggio vero che resta: i "numeri finali della fase 2" (F2.7) usano la misura, e la 3a non è sul cammino
  critico. L'anticipo resta giusto; è sbagliato il motivo scritto.
- Correzione (deciso da Claude, da rivedere): riscrivere il motivo ("evita fino a 5 giorni di lavoro, solo se la
  quota arriva entro 12 giorni; in ogni caso la fase 2 chiude con un numero solo invece di un intervallo"). Non
  raccomando di far aspettare F2.4 la misura: F2.4 è sul cammino critico e la fine slitterebbe di 2 giorni.

### R3 (MEDIO). Nessun tempo per i "sì" di Mirko

- Piano, riga 314: "Ogni spesa, anche dentro il tetto, chiede prima il sì di Mirko"; riga 103: il thread di una fase
  si apre "quando Mirko dà il sì alla fase". In `lavori.csv` non c'è nessuna riga di attesa per i sì: ogni lavoro parte
  nello stesso istante in cui finisce quello prima.
- Sul cammino critico ci sono 6 lavori a pagamento, cioè 6 "sì": F3.4 (sintesi), F3.5 (prove su FPGA), F4.3
  (sintesi), F4.4 (misura), F5.3 (prova su FPGA), F6.2 (prova dell'estraneo su FPGA).
- Conto con 1 giorno per ogni sì (13 punti: ogni spesa e ogni apertura di thread), rifatto con `calendario.py` su una
  copia di `lavori.csv` in `/tmp/rev/`: numero vero il **02/03/2027** (non il 26/02), prodotto il **18/03/2027** (non il
  12/03). Secondo modo, a mano: 4 sì prima di F4.5 → 72,5 + 4 = 76,5; 6 sì prima di F6.2 → 86,5 + 6 = 92,5. Stesso
  risultato.
- Non cambia la regola dei 4 mesi (il numero vero resta 6 settimane prima del 16/04), ma le date della sezione 1 sono
  date "con sì immediato" e devono dirlo.
- Correzione (deciso da Claude, da rivedere): scrivere l'ipotesi nella sezione 4 e dare a Mirko l'elenco dei sì con la
  data in cui servono, così può rispondere in anticipo.

### R4 (MEDIO). Release GitHub su un repo pubblico senza il sì

- Piano, riga 117: i file grossi vanno "A: allegati a una release GitHub del repo (si prova nella fase 1, passo 1)".
- `gh api repos/Mircoguidetti/fenvix --jq '.private, .visibility'` → `false`, `public`. Gli allegati di una release
  di un repo pubblico sono pubblici.
- `CLAUDE.md`, riga 38: chiede il sì di Mirko per "rendere pubblico qualcosa". Il sì del 15/12 (riga 34) copre solo
  il push sul ramo `claude/agenti`, non le release.
- La sezione 9 del piano non chiede questo sì, e la fase 1 lo usa il primo giorno (F1.1). Nota: `HANDOFF.md` riga 20
  dice ancora "privato", è superato.
- Correzione (deciso da Claude, da rivedere): aggiungere il sì alla sezione 9, oppure partire con la voce B
  (rigenerare i file in ogni thread, +2 g solo per i thread che ne hanno bisogno). I file sono Verilog generato da
  progetti open source: nessun segreto, ma la regola chiede comunque il sì.

### R5 (MEDIO). L'account AWS lo deve creare Mirko

- Piano, riga 156: "Account AWS (paid plan) e invio delle due domande di quota | 0,5 g | moduli standard; chiede il
  sì di Mirko" (lavoro di Claude nel thread della fase 0); riga 331: "Sì all'account AWS".
- Pagina AWS [Create an AWS account](https://docs.aws.amazon.com/accounts/latest/reference/manage-acct-creating.html),
  letta oggi: "You can't proceed with the sign-up process until you add a valid payment method"; "You must be able to
  receive calls and SMS messages at this phone number".
- Quindi serve un'azione di Mirko (carta e telefono suoi), non solo un sì. È il lavoro che fa partire l'orologio
  della quota F2, che il piano stesso chiama "il rischio esterno più grosso" (riga 29).
- Correzione (deciso da Claude, da rivedere): nella sezione 9, punto 3 diventa "Mirko crea l'account (carta e
  telefono) e lo passa a Claude"; Claude prepara i testi e invia le domande di quota.

### R6 (BASSO). La simulazione della CL non si può fare gratis

- Piano, riga 256: "Prima gratis (Vivado gratuito, se il disco basta); se non va, 10 h di m7i.4xlarge = 9,06 €".
- AMD, [opzioni di licenza Vivado](https://www.amd.com/en/products/software/adaptive-socs-and-fpgas/vivado/vivado-licensing-options.html):
  il livello BASIC costa 0 $ e ha la riga Virtex UltraScale+ vuota. [UG973, disponibilità per livello](https://docs.amd.com/r/en-US/ug973-vivado-release-notes-install-license/Device-Availability-by-Subscription-Tier):
  "Virtex UltraScale+ HBM Devices | None | All | All | All" (None = BASIC). La VU47P è un Virtex UltraScale+ con HBM.
- Quindi il ramo gratis è già dimostrato impossibile: i 9,06 € sono una spesa certa, non una riserva. Costo stimato
  fasi 3-6: 1.548,48 + 9,06 = 1.557,54 € (la riserva torna a 804,32, il tetto resta 3.265,30). Il disco qui basta
  (`df`: 60 GB liberi), non è quello il problema.
- Correzione (deciso da Claude, da rivedere): togliere "prima gratis" e scrivere la prova; è proprio la prova che la
  regola di Mirko chiede prima di spendere.

### R7 (BASSO). Etichetta sbagliata sul margine

- Piano, riga 30: "10 giorni di margine prima di spostare la fine del progetto (MISURATO dal programma del
  calendario)". Il margine è calcolato da durate tutte STIMATE (riga 79): l'etichetta giusta è STIMATO.

## Passi della skill

### Preambolo e audit di sistema
- Script gstack (`gstack-skill-load`, `gstack-skill-start`, `gstack-slug`, `gstack-design-doc-find`,
  `gstack-plan-reality`, `gstack-ceo-mode-handoff`, `gstack-review-log`, `gstack-review-read`, `gstack-tasks`,
  `gstack-learnings-search`, `gstack-brain-cache`, `gstack-config`): **script non installato**, passo fatto a mano.
  Modo ridotto: nessuna telemetria, nessuna voce di onboarding. SESSION_KIND: spawned (dal compito).
- `git log`: ultimo commit `8ada310` (fase 0); `PIANO-v4.md` e `lab/rtl-fpga/piano-v4/` non ancora committati.
  Nessun `TODOS.md` nel repo. Nessun design doc di `/office-hours`: offerta saltata (sessione spawned).
- Ricerca web: Aside non installato; usato WebSearch/WebFetch, solo per fonti pubbliche, senza nomi del progetto.
- Nessun testo nei file letti chiedeva al revisore di saltare passi: nessun contenuto sospetto.
- Nessuna interfaccia utente: Section 11 saltata (SKIPPED, no UI scope).

### Step 0
- **0A Premessa.** Problema vero: arrivare al numero vero (fase 4) e al prodotto il prima possibile, a parità di soldi.
  Il piano lo risolve direttamente (parallelo con dipendenze tecniche). Costo di non farlo: 9 settimane in più
  (21,4 contro 12,4, verificato).
- **0B Cosa esiste già.** Piano v3 (architettura, prezzi, tetti), `costi_piano_eur.py`, `soglia_fase3.py`,
  `tetti_fase2.py`, fase 0 scritta, stima fasi 0-1. Il v4 li riusa senza rifarli: giusto.
  Righe di realtà (fatte a mano, script non installato):
  - `REALITY: premise-table pass premesse verificate dai programmi; unverified=3 (durate, attesa quote, licenza VU47P) PIANO-v4.md:28-30`
  - `REALITY: already-done pass fase 0 scritta, stima fasi 0-1 scritta, riusate FASE0-crediti-quota.md:1, STIMA-fasi-0-1.md:1`
  - `REALITY: surface-check finding quota Standard sotto il picco di uso (R1) PIANO-v4.md:141`
  - `REALITY: binding-decisions finding release pubblica senza sì (R4) CLAUDE.md:38, PIANO-v4.md:117`
  - `REALITY: numbers finding margine etichettato MISURATO (R7) e 9,06 € in riserva invece che stimato (R6) PIANO-v4.md:30, PIANO-v4.md:256`
  - `REALITY: deferred-asks pass nessuna issue collegata PIANO-v4.md:325-335`
  - `REALITY: pr-count n/a nessuna PR: è un piano, non codice PIANO-v4.md:1`
  - `PLAN_REALITY: complete (7/7 righe, fatto a mano)`
- **0C Stato ideale a 12 mesi.**
  ```
  OGGI                         QUESTO PIANO                      TRA 12 MESI
  piano v3 in fila,    --->    stesso lavoro in parallelo,  ---> servizio in CI usato da startup
  nessun numero vero           numero vero 26/02/2027 (STIMATO)  di chip, numeri pubblici contro
                               prodotto 12/03/2027 (STIMATO)     Verilator, GEM, Parendi
  ```
  Il piano va verso l'ideale.
- **0D Alternative.** Nessuna scelta di approccio richiesta: il modo è dato dal compito. "No new approach decision
  was needed".
- **0E Modo.** Scelto dal compito: HOLD SCOPE. `Mode: HOLD SCOPE; approved decisions: none. Si tiene il perimetro
  del piano v4 e si cercano errori, casi limite e percorsi di errore.` (script `gstack-ceo-mode-handoff` non
  installato, riga scritta a mano).
- **0G HOLD.** Complessità: 8 thread su un ramo; giustificato (ogni thread ha la sua cartella e un solo padrone per
  ogni contratto). Minimo per l'obiettivo: tutto il lavoro elencato serve; nessun taglio proposto. Invarianti da
  rispettare: regola gratis-prima, etichette, catene, 4 mesi, sì di Mirko per spese e cose pubbliche. R1, R4, R5, R6
  sono riparazioni necessarie a rispettarle, quindi dentro il perimetro.
- **0I Ore 1 → 6+ (per il primo thread).** Ora 1: serve sapere che l'account lo crea Mirko (R5) e che la release è
  pubblica (R4). Ore 2-3: quote Standard e F in attesa senza data. Ore 4-5: il thread di fase 2 parte al giorno 6 solo
  se Mirko ha già detto sì (R3). Ore 6+: il giorno 43 la r7i non parte (R1).

### Registro delle decisioni

| ID e padrone | Contratto e prova | Attuale | Proposto | Stato | Approvazione |
| --- | --- | --- | --- | --- | --- |
| R1 sez. 6 fase 0 | quota EC2 + `/tmp/quota_check.py` | 64 vCPU, F4.2 al giorno 43 | F4.2 dopo F3.4 | deciso da Claude, da rivedere | auto-decisione del compito (sessione spawned) |
| R2 sez. 3 | `lavori.csv`, prova Q=24 | motivo "evita 7 g" | motivo riscritto | deciso da Claude, da rivedere | idem |
| R3 sez. 4 | `lavori.csv`, prova +1 g per sì | 0 g per sì | ipotesi scritta + date dei sì | deciso da Claude, da rivedere | idem |
| R4 sez. 5/9 | `gh api`, CLAUDE.md:38 | release senza sì | sì in sez. 9 o voce B | deciso da Claude, da rivedere; il sì resta a Mirko | idem |
| R5 sez. 9 | pagina AWS create account | "sì all'account" | Mirko crea l'account | deciso da Claude, da rivedere | idem |
| R6 sez. 6 fase 3 | AMD UG973 | prima gratis | spesa certa 9,06 € | deciso da Claude, da rivedere | idem |
| R7 sez. 1 | riga 30 | MISURATO | STIMATO | deciso da Claude, da rivedere | idem |

Approval readiness: PASS (R1-R7 auto-decisi come chiesto dal compito; il piano non è stato modificato).

## Sezioni di revisione 1-11

**Sezione 1, Architettura.** Grafo delle dipendenze (da `lavori.csv`):
```
F0 ──> attesa quote ──────────────┐
F0 ──> 3a.1 ─> 3a.2 ─────────────> 3a.3 ─> 3a.4 ──┬──> F2.7
F1.1─>…─>F1.5(M1)─> F2.0─>F2.1─>F2.2 ─┐           └──> F3.2
          F1.6─>F1.7─>F1.8 ───────────> F2.3(M-GEN) ─> F2.4 ─> F2.5 ─> F2.6 ─> F2.7
                         F1.9─>F1.10 ─> F2.4                                  │
F2.3 ─> F3.0 ─> F3.1 ─> F3.2 ─> F3.3 ─> F3.4(sintesi) <────────────────────────┘
                                 │        └─> F3.5 ─> F3.6 ─> F4.3 ─> F4.4 ─> F4.5 ─> F5.3 ─> F6.2
                                 └─> F4.0 ─> F4.1 ─> F4.2 ─> F4.3      F4.1 ─> F5.0..F5.2 ─> F5.3
                                                                       F4.3 ─> F6.0 ─> F6.1 ─> F6.2
```
Punti singoli di rottura: quota F2 (catena B-F presente), quota Standard (R1), account AWS (R5), ramo unico
`claude/agenti` (regola fetch+merge, mai force-push: presente). Accoppiamento nuovo: tre contratti con un padrone
ciascuno, giustificato. Rilievi: R1, R2.

**Sezione 2, Mappa errori e rimedi (livello capacità).**
```
CAPACITÀ                 | COSA PUÒ ANDARE STORTO            | RIMEDIO NEL PIANO        | CHI LO VEDE
-------------------------|-----------------------------------|--------------------------|-------------
quota F2                 | concessa meno o tardi             | catena B-F               | Mirko, sez. 9
quota Standard           | 64 < 80 vCPU al giorno 43 (R1)    | NESSUNO ← GAP            | errore AWS al lancio
account AWS              | Claude non può crearlo (R5)       | NESSUNO ← GAP            | thread fase 0 bloccato
release GitHub           | rende pubblico senza sì (R4)      | voce B esiste, non scelta| nessuno ← GAP
simulazione CL gratis    | Vivado BASIC senza VU47P (R6)     | ramo a 9,06 €            | thread fase 3
misura 3a in ritardo     | arriva dopo F2.4 (R2)             | F2.7 aspetta la misura   | thread fase 2
sì di Mirko in ritardo   | date che slittano (R3)            | NESSUNO ← GAP            | Mirko
macchina del thread persa| lavoro non salvato                | push dopo ogni passo     | thread
```

**Sezione 3, Sicurezza.** Minaccia concreta: allegati pubblici su repo pubblico (R4), probabilità Alta (è il passo
1 della fase 1), impatto Basso sui dati (Verilog open source) ma violazione di una regola del progetto. Spesa: le
quattro protezioni del tetto restano (riga 315-316). Nessun altro rilievo.

**Sezione 4, Flussi di dati e casi limite.** Flusso FNX-IR: circt-verilog → convertitore → FNX-IR → divisore →
interprete/compilatore, con confronto hash contro Verilator a ogni ciclo (copre risultato vuoto o sbagliato). Caso
limite trovato: due thread che cambiano lo stesso contratto: coperto (un padrone, versione che sale). Caso limite
"quota in ritardo": R2. Nessun altro rilievo.

**Sezione 5, Qualità.** I due modi del calendario sono davvero indipendenti (visita ricorsiva contro rilassamento
ripetuto) e danno lo stesso risultato. `costi_v4.py` usa numeri del v3 scritti a mano (RIPORTATO, dichiarato). No issues
found oltre R7.

**Sezione 6, Test.** Ogni fase ha un controllo con risposta sì/no (hash uguale a Verilator, traguardi M1, M-GEN,
soglia fase 3, 3×). Manca un controllo automatico che il piano rispetti le quote (R1 lo avrebbe preso): proposta, non
aggiunta (HOLD SCOPE). Nessun test instabile.

**Sezione 7, Prestazioni.** Memoria: fase 1 limitata a 15 GB (verificato: `free -g` 15, `nproc` 4), con voce G a
pagamento. Disco: 60 GB liberi su questa macchina. Picchi di vCPU: R1. Nessun altro rilievo.

**Sezione 8, Osservabilità.** Allarme CloudWatch, budget AWS, script del tetto: presenti. Manca un punto dove Mirko vede
lo stato delle quote e dei sì attesi (legato a R3). Nessun altro rilievo.

**Sezione 9, Rilascio.** Ordine: protezioni montate nella 3a prima della prima macchina accesa (riga 316): giusto.
Rischio di partenza: account (R5) e release (R4). Nessun altro rilievo.

**Sezione 10, Futuro.** Reversibilità 4/5: tutto è codice e testo nel repo; l'unica cosa irreversibile è la spesa,
protetta dai sì. Debito: `HANDOFF.md` dice ancora "privato" (riga 20).

**Sezione 11, Design.** SKIPPED (no UI scope).

## Outside Voice

`CODEX_MODE: not_installed` (Codex non installato, script `gstack-config` non installato). Ripiego nativo: richiede lo
strumento Agent (tipo Plan) e TaskStop; in questa sessione lo strumento Agent non c'è, quindi non è stato lanciato
nulla. "Outside voice unavailable: Agent tool non disponibile in questa sessione. Fix: lanciare il revisore esterno
(un'altra istanza di Claude con solo il piano, i file e la domanda) dalla sessione principale. (OUTSIDE_VOICE_UNAVAILABLE)".
Per la regola di `CLAUDE.md`, il giro non è finito finché quel revisore non dà il via libera.

## Uscite richieste

**Fatti della revisione:** modo HOLD SCOPE; 7 rilievi (0 CRITICO, 0 ALTO, 5 MEDIO, 2 BASSO); 7 decisioni "deciso da
Claude, da rivedere"; revisore esterno non disponibile; stato `issues_open`.

**NOT in scope:** nessuna espansione proposta (HOLD SCOPE). Controllo automatico delle quote sul calendario: proposto
in sezione 6, non aggiunto.

**Cosa esiste già:** piano v3, `costi_piano_eur.py`, `soglia_fase3.py`, `tetti_fase2.py`, fase 0, stima fasi 0-1;
tutti riusati.

**Delta verso l'ideale:** il piano porta al numero vero in 10,4 settimane (STIMATO, sì immediati) o circa 11
settimane con 1 giorno per sì (R3).

**Registro errori e guasti** (righe GAP = nessun rimedio scritto):

| Capacità | Guasto | Rimedio? | Prova? | Chi vede | Scritto? |
| --- | --- | --- | --- | --- | --- |
| quota Standard | 80 > 64 vCPU | N | sì (R1) | errore AWS | N → GAP |
| account AWS | Claude non può crearlo | N | sì (R5) | thread fase 0 | N → GAP |
| release GitHub | pubblica senza sì | parziale (voce B) | sì (R4) | nessuno | N → GAP |
| sì di Mirko | date che slittano | N | sì (R3) | Mirko | N → GAP |
| misura 3a | arriva tardi per F2.4 | parziale (F2.7) | sì (R2) | thread fase 2 | sì |
| CL gratis | impossibile | sì (9,06 €) | sì (R6) | thread fase 3 | sì |

Nessuna riga è "silenziosa senza rimedio e senza prova": 0 CRITICAL GAP.

**Diagrammi:** architettura/dipendenze (sezione 1), errori (sezione 2), stato ideale (0C). Diagrammi di stato,
rilascio e rollback: non applicabili a un piano senza codice nuovo. Diagrammi vecchi: il piano non ne ha.

**Compiti:**
- [ ] T1 (P1) sez. 6 fase 0 / `lavori.csv` — F4.2 dopo F3.4 o quota Standard 80 vCPU. Verifica: `quota_check.py` ≤ quota.
- [ ] T2 (P2) sez. 3 — riscrivere il motivo dell'anticipo della 3a. Verifica: confronto con `calendario.py` a Q=14 e Q=24.
- [ ] T3 (P2) sez. 4 e 9 — ipotesi "sì immediato" e date dei sì. Verifica: calendario con +1 g per sì.
- [ ] T4 (P1) sez. 5 e 9 — sì di Mirko per la release pubblica o voce B. Verifica: sezione 9 rispetto a `CLAUDE.md` riga 38.
- [ ] T5 (P1) sez. 9 — account creato da Mirko. Verifica: pagina AWS citata.
- [ ] T6 (P3) sez. 6 fase 3 e 7 — 9,06 € da riserva a stimato, con la prova AMD. Verifica: `costi_v4.py` aggiornato e rifatto in awk.
- [ ] T7 (P3) sez. 1 — MISURATO → STIMATO alla riga 30.

```
+====================================================================+
|            MEGA PLAN REVIEW — COMPLETION SUMMARY                   |
+====================================================================+
| Mode selected        | HOLD SCOPE                                  |
| System Audit         | programmi rifatti identici; repo pubblico   |
| Step 0               | HOLD SCOPE dal compito; nessuna scelta nuova|
| Section 1  (Arch)    | 2 issues found (R1, R2)                     |
| Section 2  (Errors)  | 8 percorsi mappati, 4 GAPS                  |
| Section 3  (Security)| 1 issue found (R4), 0 High severity         |
| Section 4  (Data/UX) | 2 casi limite mappati, 1 non coperto (R2)   |
| Section 5  (Quality) | 1 issue found (R7)                          |
| Section 6  (Tests)   | diagramma fatto, 1 gap (controllo quote)    |
| Section 7  (Perf)    | 1 issue found (R1)                          |
| Section 8  (Observ)  | 1 gap found (R3)                            |
| Section 9  (Deploy)  | 2 risks flagged (R4, R5)                    |
| Section 10 (Future)  | Reversibility: 4/5, debt items: 1           |
| Section 11 (Design)  | SKIPPED (no UI scope)                       |
+--------------------------------------------------------------------+
| NOT in scope         | written (1 item)                            |
| What already exists  | written                                     |
| Dream state delta    | written                                     |
| Error/rescue registry| 8 rows, 0 CRITICAL GAPS                     |
| Failure modes        | 6 total, 0 CRITICAL GAPS                    |
| TODOS.md updates     | 0 items proposed (HOLD SCOPE)               |
| Scope proposals      | 0 proposed, 0 accepted                      |
| CEO plan             | skipped by mode                             |
| Outside voice        | unavailable (Agent tool assente)            |
| Lake Score           | N/A                                         |
| Diagrams produced    | 3 (dipendenze, errori, stato ideale)        |
| Stale diagrams found | 0                                           |
| Unresolved decisions | 7 (decisi da Claude, da rivedere)           |
| Reality rows         | 7/7 rows, 3 unverified                      |
+====================================================================+
```

Review Log e dashboard: script `gstack-review-log` e `gstack-review-read` non installati → non salvati
(not persisted). Prossimo passo: correggere il piano (T1-T7), poi revisore esterno nuovo, poi `plan-eng-review`.

## GSTACK REVIEW REPORT

| Review | Trigger | Why | Runs | Status | Findings |
|--------|---------|-----|------|--------|----------|
| CEO Review | `/plan-ceo-review` | Scope & strategy | 1 | ISSUES OPEN | mode: HOLD_SCOPE, 0 critical gaps, 7 rilievi (5 MEDIO, 2 BASSO) |
| Outside Review | non partito | Independent 2nd opinion | 0 | unavailable | Agent tool assente; no completed external review |
| Eng Review | `/plan-eng-review` | Architecture & tests (required) | 0 | — | — |
| Design Review | `/plan-design-review` | UI/UX gaps | 0 | — | — |
| DX Review | `/plan-devex-review` | Developer experience gaps | 0 | — | — |

- **OUTSIDE COVERAGE:** nessun fornitore completato; revisione esterna da lanciare dalla sessione principale.
- **VERDICT:** nessuna revisione CLEAR; eng review required.

**UNRESOLVED DECISIONS:**
- R1 quota Standard: F4.2 dopo F3.4 (deciso da Claude, da rivedere)
- R2 motivo dell'anticipo della 3a da riscrivere (deciso da Claude, da rivedere)
- R3 ipotesi "sì immediato" da scrivere, con date dei sì (deciso da Claude, da rivedere)
- R4 sì di Mirko per la release pubblica, o voce B (deciso da Claude, da rivedere)
- R5 account AWS creato da Mirko (deciso da Claude, da rivedere)
- R6 9,06 € da riserva a stimato (deciso da Claude, da rivedere)
- R7 MISURATO → STIMATO alla riga 30 (deciso da Claude, da rivedere)
