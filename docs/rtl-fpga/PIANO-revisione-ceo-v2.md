# Revisione CEO del piano FPGA, versione 2 (14/12/2026)

Piano rivisto: `docs/rtl-fpga/PIANO.md` (commit b0f21cb). Collegati: `VERIFICHE-PIANO.md`, `HANDOFF.md`, `CLAUDE.md`.
Skill: gstack `plan-ceo-review`, completa, modo **HOLD SCOPE** (perimetro fermo: niente aggiunte di prodotto, si
cercano buchi, errori, costi e tempi mancanti). Questo file non cambia il piano: elenca rilievi e correzioni proposte.

## Cosa ha verificato / cosa NON ha verificato

- **Verificato (fonti lette il 14/12/2026):** conti del tetto rifatti (`lab/rtl-fpga/script/tetto_spesa.py`: 2.043,54 $,
  uguale all'awk); IVA AWS per l'Italia 22% sia senza sia con partita IVA (tabella AWS EMEA); cambio BCE dell'11/12/2026
  1 € = 1,0820 $ (Banca d'Italia); i crediti AWS non coprono le tasse né la registrazione dei domini (termini dei
  crediti promozionali); Activate Founders 1.000 $ (fino a 5.000); account nuovo 100 $ + fino a 100 $; IPv4 pubblico
  0,005 $/h; i primi 2 budget con azioni sono gratis, poi 0,10 $/giorno; dominio .com su Route 53 16 $/anno da luglio
  2026; la VU47P non è nel livello gratuito ("Basic") di Vivado (AMD UG973); il team AWS F2 dice che la sintesi non
  richiede una macchina F2; esiste un'AFI pubblica dell'esempio `cl_dram_hbm_dma` (solo us-east-1) con accesso alla
  memoria della CPU (bus PCIM); allarmi CloudWatch possono terminare un'istanza.
- **Riportato da terzi, da ricontrollare con la fonte ufficiale (gratis, appena c'è l'account):** prezzo Spot di
  f2.48xlarge (Spare Cores, 14/12/2026). Si ricontrolla con `describe-spot-price-history`, chiamata gratuita.
- **Cercato, senza numero pubblico:** quanto tempo AWS impiega ad alzare la quota vCPU per le F2 (un caso su re:Post:
  8 vCPU concessi, richiesta in attesa da 2 giorni; nessun tempo ufficiale); andamento futuro del cambio € / $.
- **Non fatto qui:** revisore esterno (Codex non installato; lo lancia la sessione principale, vedi sezione 9).

## 0. Riassunto per Mirko (una pagina)

**Il tetto del piano (2.043,54 $) non è quello che esce dal conto.** Mancano IVA, cambio in euro, voci messe "fuori
dal totale" e i soldi dei piani B. Conto tutto compreso (sezione 2):

| Cosa | $ | con IVA 22% | € (1,0820) |
|---|---|---|---|
| Tetto del piano, come scritto | 2.043,54 | 2.493,12 | 2.304,18 |
| + voci fuori dal totale e piccole spese AWS non contate | 2.194,18 | 2.676,90 | **2.474,03** |
| + riserva per i piani B (stimata) e S3 per più mesi | 2.849,54 | 3.476,43 | **3.212,97** |

**Proposta:** tetto unico **3.500 €** IVA compresa, che regge anche se il cambio scende fino a 0,993 $ per euro.
Sopra quel numero non si spende nulla senza un tuo sì scritto, con il motivo. [deciso da Claude, da rivedere]

**Il tempo non ha un tetto.** Il piano dice 21-28 settimane, ma i piani B aggiungono fino a 14 settimane (più la
fase 4, che non ha durata): caso peggiore **42 settimane, circa 9,7 mesi**, più l'attesa per la quota AWS.

**Rilievi:** 1 CRITICO, 4 ALTI, 5 MEDI, 3 BASSI (tabella in sezione 3). Nessun rilievo chiede di fermare l'idea.

## 1. Controllo iniziale (System Audit, passo 0)

- Ramo `claude/project-thread-mg53jk`, ultimo commit b0f21cb ("piani B per ogni fase con fonti"). Nessun file
  modificato, nessuno stash. Nessun `TODOS.md` nel repo. Nessun design doc gstack per questo ramo.
- Revisioni precedenti: `PIANO-revisione.md` (office-hours, plan-ceo-review, plan-eng-review, 3 giri di revisore,
  ultimo pulito) e `MESI-E-SOLDI.md`. Questa revisione guarda la versione nuova (tetti e piani B), non rivista.
- Ricerca sul web: Aside non disponibile, usata la ricerca web normale, senza nomi del progetto.
- Domande della skill (design doc, learnings fra progetti, modo): sessione avviata da un'altra sessione, nessuna
  domanda all'utente; scelte "deciso da Claude, da rivedere".

### Paesaggio (Landscape Check)
- **Strada classica:** Verilator su più CPU; emulatori commerciali; FireSim (chip messo sulla FPGA).
- **Cosa dice la ricerca:** GEM (NVIDIA) dichiara "up to 64× speed-up over the best CPU simulators" (abstract,
  research.nvidia.com); servizio su FPGA AWS esiste già (VeriFire, nel piano).
- **Dove il piano è diverso:** compilazione in minuti (niente sintesi per ogni modifica del chip) e chip più grandi di
  una FPGA. Il piano lo deve dimostrare in fase 4 (lo dice già, rischio 4).

## 2. Il conto tutto compreso (risponde a "costi sicuri")

Cosa si conta: tutto quello che esce dal conto di Mirko per le fasi 1-6, compresi i piani B scritti nel piano.
Calcolo fatto in Python e rifatto in awk (stesso risultato); i programmi sono in `/tmp` (regola: questo passo scrive
solo questo file). Da salvare in `lab/rtl-fpga/script/` nel passo di correzione.

| Voce | Calcolo | $ | Fonte |
|---|---|---|---|
| Tetto del piano | fasi 3-6, dischi, S3, dominio | 2.043,54 | `tetto_spesa.py` |
| r7i.8xlarge (piano: "fuori dal totale") | 60 h × 2,1168 | 127,01 | PIANO.md riga 198-199 |
| Prova GPU (fase 2 B3) | 20 h × 0,8048 | 16,10 | PIANO.md riga 125-127 |
| IPv4 pubblico, ogni macchina accesa | (902 + 80) h × 0,005 | 4,91 | blog AWS, IPv4 0,005 $/h |
| Disco delle due macchine sopra | 80 h × 300 GB × 0,08 / 730 | 2,63 | listino nel piano |
| **Totale senza riserva** | | **2.194,18** | |
| Riserva piani B (STIMATA, sotto) | | 649,60 | |
| S3 per 5 mesi in più (piano lungo) | 50 GB × 0,023 × 5 | 5,75 | listino nel piano |
| **Totale con riserva** | | **2.849,54** | |
| IVA 22% | × 1,22 | 3.476,43 | tabella IVA AWS EMEA: "ITALY 22% 22%" |
| In euro | / 1,0820 | **3.212,97 €** | Banca d'Italia, 11/12/2026 |

902 h = ore del tetto del piano (360 + 90 + 4 + 320 + 45 + 60 + 8 + 15).

**Riserva per i piani B (STIMATA, deciso da Claude, da rivedere).** Per ogni piano B che il piano dice "dentro il
tetto" o che non ha soldi, si prendono le ore al ritmo del tetto della fase per le settimane in più scritte nel piano:
- fase 3, B1/B2 (+2 settimane): 10 sintesi × 12 h × 0,8064 = 96,77 $ + 30 h di f2.6xlarge × 1,98 = 59,40 $;
- fase 4, B1 (lavoro sul compilatore e nuova misura): 15 h di f2.48xlarge × 15,84 = 237,60 $ (un terzo delle ore del tetto);
- fase 5, B1 (+3 settimane): 45 h di f2.6xlarge × 1,98 = 89,10 $;
- fase 6, B2 (+2 settimane): 10 h di f2.48xlarge × 15,84 = 158,40 $;
- dischi e IPv4 di queste 220 h: 8,33 $. Totale 649,60 $.

**Cosa abbassa il conto (piani B sui costi, con fonte):**
1. Crediti: account nuovo 100 $ subito + fino a 100 $ (blog AWS, luglio 2025); Activate Founders 1.000 $, fino a
   5.000 $ (pagina AWS Startups; serve un account "Paid Tier Plan"). **I crediti non coprono l'IVA** ("will not be
   applied against sales, use ... taxes", termini dei crediti, sezione 7) né la registrazione dei domini.
2. Spot: f2.48xlarge Spot a Francoforte 1,98-2,72 $/h contro 19,80 $/h on-demand lì e 15,84 $/h in US East (Spare
   Cores, osservato il 14/12/2026; da ricontrollare). Con prezzo massimo uguale all'on-demand, il tetto non cambia mai;
   se AWS si riprende la macchina, si perde solo la prova in corso. Va bene per misure brevi (passo 3a, fase 4).
3. Sintesi su r7a.2xlarge invece di m7i.4xlarge (consiglio del team AWS F2 su re:Post): stessa memoria (64 GiB),
   meno core. Il prezzo di r7a.2xlarge va letto dal listino ufficiale prima di cambiare.
4. Passo 3a con l'AFI pubblica dell'esempio: niente sintesi, -2,42 $ e qualche ora (rilievo A5).

## 3. Rilievi (ognuno con prova e voto)

| ID | Voto | Rilievo | Prova | Correzione proposta [deciso da Claude, da rivedere] |
|---|---|---|---|---|
| A1 | **CRITICO** | Il tetto è in dollari senza IVA e senza le voci "fuori dal totale": il numero che Mirko legge (2.043,54 $) non è quello che paga (fino a 2.474,03 € senza piani B). Mirko ha chiesto un tetto sicuro. | PIANO.md riga 103 ("TETTO 2.043,54 $") e riga 198 ("Fuori dal totale ... 127,01 $"); IVA Italia 22% anche con partita IVA (tabella AWS: "ITALY 22% 22%"); crediti non coprono le tasse (termini, sez. 7); calcolo in sezione 2. | Un solo tetto in euro, IVA compresa, con tutte le voci: 3.500 €. Budget AWS impostato in $ al valore senza IVA corrispondente (3.500 × 0,993 / 1,22 = 2.849 $). |
| A2 | ALTO | I piani B delle fasi 3, 5, 6 dicono "dentro il tetto" ma aggiungono settimane di macchina: o sforano, o il tetto li blocca e il piano B non si fa. Fase 4 B1 non ha costo. | PIANO.md righe 142, 144, 157, 162 e 148-149; tetto fase 3 = 30 sintesi (riga 191): +2 settimane = altre sintesi non contate. | Riserva piani B di 649,60 $ (sezione 2) dentro il tetto unico; ogni piano B scrive ore e $ come le fasi. |
| A3 | ALTO | Il tempo non ha un tetto. Piani B: fase 1 +2, fase 2 +3, passo 3a +2 (o +4 con B3), fase 3 +2, fase 5 +3, fase 6 +2 settimane = +14; fase 4 B1 senza durata. Caso peggiore 42 settimane = 9,7 mesi, non 5-6. | PIANO.md righe 101, 115-162; 42 / 4,33 = 9,7. | Scrivere "5-6 mesi se tutto passa, fino a circa 10 mesi se ogni fase usa il suo primo piano B" e dare una durata a fase 4 B1. |
| A4 | ALTO | Manca la quota vCPU delle F2. Un account nuovo spesso non può accendere F2 subito; f2.48xlarge ha 192 vCPU, f2.6xlarge 24. Un caso pubblico: 8 vCPU concessi, richiesta di aumento in attesa da 2 giorni. Senza quota il passo 3a e la fase 3 non partono. | re:Post "F2 instance quota increase blocked, need 24 vCPUs" (risposta del team AWS F2: chiedere al supporto); vCPU dal listino in VERIFICHE-PIANO.md riga 18-20. | Chiedere la quota in fase 1 (gratis, richiesta al supporto, con sì di Mirko perché tocca l'account). Piani B: altra regione con F2 (Francoforte +25%); quota Spot separata; partire con f2.12xlarge (48 vCPU, 2 FPGA) per la misura dentro lo stesso socket. Costo in tempo: da giorni a settimane, in parallelo alle fasi 1-2 se chiesta subito. |
| A5 | ALTO | Il passo 3a misura uno scambio tra **due** FPGA. Il motore a 8 FPGA fa a ogni ciclo uno scambio fra tutte e 8 più l'attesa che tutte abbiano finito. Il passo 3a può passare e la fase 4 fallire dopo aver speso fino a 1.529,64 $. | PIANO.md riga 95 ("latenza di uno scambio tra due FPGA"); `budget_comunicazione.py` riga 4-5 ("1 scambio per ciclo RTL"); tetto cumulato riga 192. | Il passo 3a misura un giro completo a 8 FPGA (scrittura in memoria della CPU, lettura delle altre 7, attesa comune) con dati di 64 B, 1 KB e 64 KB. Stesso tetto (4 h). Usare l'AFI pubblica `agfi-09d63a981b83fa3ea` (bus PCIM, solo us-east-1): niente sintesi. |
| A6 | MEDIO | Il piano dice di "controllare se la sintesi gira su una macchina gratuita". Si può già chiudere: no. La VU47P non è nel livello Basic di Vivado; la licenza gratuita AWS vale solo su EC2. | AMD UG973, "Virtex UltraScale+ HBM Devices: Basic None"; re:Post AWS: "free license specifically for use on EC2" (VERIFICHE-PIANO.md riga 61-62). | Scrivere "verificato: impossibile gratis fuori da AWS" (rispetta la regola 0 di Mirko con la prova). |
| A7 | MEDIO | Lo spegnimento automatico vive dentro la macchina: se il sistema si blocca, non parte, e AWS Budgets vede la spesa una volta al giorno (380,16 $/giorno per una f2.48xlarge). | PIANO.md righe 201-207; AWS: Budgets aggiornato "at least once per day". | Quarta protezione dal lato AWS: allarme CloudWatch che termina la macchina (CPU bassa per 1 h, o controllo di stato fallito). Documentazione EC2: "create an alarm that terminates an EC2 instance automatically". Un solo budget con azione (i primi 2 sono gratis; il piano ne prevede uno per fase). |
| A8 | MEDIO | I crediti sono nominati ma non contati, e il piano dice "meno i crediti" anche dove c'è IVA. | HANDOFF.md riga 59; termini crediti sez. 7. | Scrivere: crediti possibili 100-200 $ + 1.000-5.000 $, valgono solo sul prezzo senza IVA. Il tetto resta 3.500 € finché i crediti non sono sul conto. |
| A9 | MEDIO | Piano B sui costi mancante: Spot. f2.48xlarge Spot a Francoforte 1,98-2,72 $/h contro 15,84-19,80 $/h. | Spare Cores, 14/12/2026 (fonte di terzi, da ricontrollare). | Piano B scritto per passo 3a e fase 4: Spot con prezzo massimo = on-demand. Il tetto non cambia; il risparmio può essere grande. Prima si legge il prezzo ufficiale. |
| A10 | MEDIO | L'ultima fase non ha piano B se nessuno compra: il piano finisce con la demo. Mirko ha scelto di parlare ai clienti solo con il prodotto in mano (si rispetta), ma "cosa succede dopo la demo se i primi 5 clienti dicono no" non è scritto. | PIANO.md righe 160-162 e 238-239. | Aggiungere alla fase 6: B3 vendere la regressione su SoC medi (fase 2 B2); B4 offrire il motore come pilota a prezzo fisso (CLAUDE.md, Vincoli). Ultima voce: decisione di Mirko. |
| A11 | BASSO | Dominio "20 $ (stima, prezzo non letto)". | PIANO.md riga 185; Route 53 .com 16 $/anno da luglio 2026 (classmethod, aggiornamento prezzi). | Scrivere 16 $, con fonte. Non pagabile con i crediti. |
| A12 | BASSO | S3 contato per 7 mesi; con i piani B il lavoro può durare circa 10-12. | PIANO.md riga 185; A3. | +5,75 $ (già nel conto della sezione 2). |
| A13 | BASSO | GEM ha due numeri diversi nello stesso piano: "fino a 64×" (riga 125, uguale all'abstract NVIDIA) e "5-40× dichiarati" (riga 235, senza fonte). | PIANO.md righe 125 e 235; abstract NVIDIA. | Usare 64× con la fonte, o mettere la fonte del 5-40×. |

## 4. Passo 0 della skill

### 0A. La premessa
Problema vero: i test lunghi su SoC grandi sono lenti con Verilator e non si accelerano comprando più CPU. Il piano
attacca il problema direttamente (test lungo) e anche un caso vicino (regressione). Costo del non fare niente: zero
soldi, ma nessun prodotto. Il piano non cura un problema finto. Nessun cambio proposto.

### 0B. Cosa esiste già e righe di realtà
| Pezzo | Riuso | Dove |
|---|---|---|
| Lettura e divisione del chip | Parendi (base A), CIRCT/Arcilator (base B), Yosys | PIANO.md righe 62-64, 112-117 |
| Core e compilatore statico | idee di Manticore | righe 66-67 |
| Runtime e scambi con la CPU | bridge di FireSim; esempi del kit AWS (AFI pubblica) | righe 155-156; A5 |
| Conti | `lab/rtl-fpga/script/*.py` e `*_awk.sh` | sezione 2 |

Tabella delle premesse (premise table):
| Premessa | Dove | Esito |
|---|---|---|
| Prezzi AWS F2/m7i/r7i | VERIFICHE-PIANO.md righe 16-22 | verificata (listino ufficiale) |
| Nessun collegamento diretto fra FPGA | VERIFICHE-PIANO.md righe 28-35 | verificata |
| Licenza Vivado AMI gratuita su EC2 | VERIFICHE-PIANO.md riga 61 | verificata (VU47P non nominata) |
| Tetto 2.043,54 $ "massimo" | PIANO.md riga 103 | **falsa come importo pagato** (A1) |
| Sintesi forse gratis fuori da AWS | PIANO.md riga 213 | **falsa** (A6) |
| Piani B "dentro il tetto" | PIANO.md righe 142-157 | **non dimostrata** (A2) |
| Durate delle fasi | PIANO.md riga 101 | stima, senza tetto (A3) |
| Si può accendere F2 subito | implicita | **mancante** (A4) |
unverified=1 (le durate: si possono solo stimare).

```
REALITY: premise-table finding 3 premesse false o mancanti, unverified=1 docs/rtl-fpga/PIANO.md:103
REALITY: already-done pass nessun commit successivo cambia il piano (git log, ramo corrente b0f21cb) docs/rtl-fpga/PIANO.md:1
REALITY: surface-check pass InstanceInitiatedShutdownBehavior, firtool, circt-verilog esistono (guida EC2, CIRCT) docs/rtl-fpga/PIANO.md:204
REALITY: binding-decisions pass regola di Mirko sulle spese rispettata; nessuna decisione registrata in gstack docs/rtl-fpga/PIANO.md:23
REALITY: numbers finding tetto rifatto: 2.043,54 $ giusto come conto, sbagliato come tetto pagato docs/rtl-fpga/PIANO.md:196
REALITY: deferred-asks pass nessuna issue collegata docs/rtl-fpga/PIANO.md:253
REALITY: pr-count pass nessun .gstack/ship-policy.json: default una PR per ondata; questo passo non apre PR docs/rtl-fpga/PIANO.md:1
```
`PLAN_REALITY: phase=ceo rows=7/7 missing=none unverified=1 verdict=complete`

### 0C. Stato ideale a 12 mesi
```
  OGGI                         QUESTO PIANO                          12 MESI
  piano scritto,      --->     6 fasi, 5-10 mesi, tetto unico  --->  servizio con clienti pilota a
  nessun codice,               3.500 € IVA compresa, numero          prezzo fisso, numeri pubblicati
  nessun account AWS           vero in fase 4                        contro Verilator e GEM
```
Il piano va nella direzione giusta. Nessuna scelta di approccio da fare: "No new approach decision was needed".

### 0D. Alternative
Già decise nella revisione precedente (`PIANO-revisione.md` righe 41-45: FPGA, GPU come ripiego, VeriFire-style
scartato). Nessuna prova nuova per riaprirle.

### 0E. Modo
`Mode: HOLD SCOPE; approved decisions: none. Il piano resta com'è come prodotto; la revisione cerca solo costi, tempi
e piani B mancanti, che è la richiesta di Mirko.` (Scelto dalla sessione principale, istruzione esplicita.)

### 0G. Analisi HOLD SCOPE
1. Complessità: 5 componenti (frontend, compilatore, motore, runtime, servizio), tutti necessari. Nessun taglio.
2. Minimo per l'obiettivo: le fasi 1-4 servono per il numero vero; 5-6 per il prodotto. Niente da rimandare.
3. Garanzie da tenere: "il tetto non si supera" e "piano B per ogni fase". Le correzioni A1-A5 servono per rispettarle.

### 0I. Le prime ore di chi comincia
```
  ORA 1   (basi):        account AWS? quota F2? regione? (A4) -> oggi nessuna risposta nel piano
  ORE 2-3 (lavoro):      Parendi vuole Poplar su Ubuntu 20.04: container = sì di Mirko (riga 93)
  ORE 4-5 (incastri):    il passo 3a: quale esempio, quale misura (A5), AFI pubblica solo us-east-1
  ORE 6+  (rifinire):    registro ore + allarmi + budget (A7) prima della prima accensione
```
Lavoro: persona esperta circa 1 giorno per account, quota e protezioni; Claude + gstack circa 2 ore di scrittura,
più l'attesa di AWS per la quota.

## 5. Le 10 sezioni della revisione (profondità: strategia, non codice)

**Sezione 1, Architettura.** Perimetro attuale: HOLD SCOPE, nessuna aggiunta. Il diagramma del piano (righe 58-76) è
giusto. Manca nel diagramma il pezzo "controllo spesa", che tocca tutte le fasi 3-6:
```
  [registro ore nel repo] --prima di accendere--> [AWS: lancio con spegnimento interno]
            ^                                              |
            |                                     [allarme CloudWatch: termina]  (A7)
            |                                              |
   [budget AWS unico, azione: vieta nuovi lanci] <---- spesa (aggiornata 1 volta al giorno)
```
Punto debole unico: lo scambio fra FPGA via memoria della CPU (rischio 1 del piano). Rilievi: A5, A7.

**Sezione 2, Errori e rimedi (per fase).**
```
  FASE / PASSO      | COSA PUÒ ANDARE STORTO                  | RIMEDIO NEL PIANO        | BUCO
  ------------------|------------------------------------------|--------------------------|-------------------
  account AWS       | quota F2 a 0 o 8 vCPU                    | nessuno                  | A4
  fase 1            | nessuna base legge i chip                | B1 firtool, B2 Yosys     | -
  fase 2            | stima sotto 3x                           | B1 RepCut, B2, B3 GPU    | B3 senza durata
  passo 3a          | scambio lento                            | B1-B3                    | misura su 2 FPGA (A5)
  fase 3            | core lento o grande                      | B1, B2 "dentro il tetto" | soldi non contati (A2)
  fase 4            | numero sotto 3x                          | B1-B3                    | B1 senza tempo e $ (A2, A3)
  fase 5            | DPI/C++ non eseguibili                   | B1 bridge, B2            | soldi (A2)
  fase 6            | design sconosciuto fallisce              | B1, B2                   | nessuno compra (A10)
  ogni fase AWS     | macchina dimenticata o bloccata          | spegnimento interno      | A7
  ogni fase AWS     | tetto raggiunto a metà di un piano B     | stop + decisione Mirko   | riserva (A2)
```
Nessun errore finisce "in silenzio" dopo le correzioni: ogni stop è scritto nel registro e porta a una decisione di Mirko.

**Sezione 3, Sicurezza.** Rischi concreti: (1) chiavi AWS nel repo: il piano dice "creare le chiavi chiede il sì"
(riga 209), ma non dice dove stanno. Probabilità media, danno alto (qualcuno accende macchine sul conto). Correzione:
chiavi solo fuori dal repo, con permessi minimi (solo EC2 e S3 di questo progetto) e controllo del diff prima di ogni
push (CLAUDE.md lo chiede già). (2) Codice dei clienti in fase 6: design caricati da estranei. Il piano non dice dove
finiscono; bassa probabilità ora (design pubblici), alto danno dopo. Da scrivere prima dei clienti veri. Incluso in A7
come compito; nessun voto a parte perché la fase 6 usa design pubblici.

**Sezione 4, Flussi di dati e casi limite.**
```
  design (SV) -> lettura (Parendi/CIRCT) -> divisione -> compilatore -> immagine FPGA (AFI su S3) -> esecuzione -> risultati
     | vuoto/errato: messaggio e stop  | troppo grande per 1 FPGA: 8 FPGA o errore chiaro
     | sintesi fallita: frequenza più bassa, registrata | AFI in attesa per ore: lavoro in parallelo
     | risultato diverso da Verilator: stop, primo ciclo diverso stampato (PIANO-revisione.md riga 58)
```
Caso limite nuovo: AFI pubblica e prezzi validi solo in us-east-1, Spot conveniente a Francoforte (A5, A9): scegliere
una regione e copiare l'AFI se serve.

**Sezione 5, Qualità.** Nessun codice ancora. Gli script di costo seguono la regola dei due modi. Il nuovo conto della
sezione 2 va salvato come script con il suo awk (compito T2).

**Sezione 6, Test.** I test del piano (`PIANO-revisione.md` righe 57-61) restano. Aggiunte che vengono dai rilievi:
- test del tetto: prima di ogni accensione, il registro ore rifiuta un lancio che supera il tetto (prova a vuoto, gratis);
- test delle protezioni: alla prima accensione, una macchina piccola con spegnimento a 10 minuti e allarme; si
  controlla che sparisca da sola (costo: centesimi, con sì di Mirko);
- passo 3a: giro completo a 8 FPGA con 3 dimensioni di dati (A5).
Che cosa un "passa" non dimostra: il passo 3a con l'esempio AWS non dimostra il ritmo del nostro core.

**Sezione 7, Prestazioni.** Il punto lento è la sincronizzazione a 8 FPGA per ciclo (A5). Budget: 14,68 µs per ciclo
con l'efficienza media (`budget_comunicazione.py`), contro 0,5-1,2 µs per una lettura DMA su Xeon (non F2).

**Sezione 8, Osservabilità.** Il registro ore è la cosa giusta. Manca: un controllo giornaliero della spesa reale
contro il registro (Cost Explorer, gratis) e l'allarme A7. Tempo per scoprire un errore: oggi fino a 1 giorno; con
l'allarme circa 1 ora.

**Sezione 9, Avvio e ritorno indietro.** Ogni fase AWS parte da zero (macchina nuova, disco cancellato): ritorno
indietro facile. Unico punto che non si annulla: la spesa. Ordine giusto: account → quota → budget e allarmi →
prova di spegnimento → passo 3a.

**Sezione 10, Lungo periodo.** Reversibilità 4 su 5 (si può fermare in ogni fase; i soldi spesi no). Debito: due
basi del frontend (A e B) se la A non regge; il piano lo decide in fase 1. Nessun nuovo debito dai rilievi.

**Sezione 11, Design e interfaccia.** SALTATA (nessuna interfaccia grafica in questo piano; la pagina della fase 6 è
una pagina di numeri).

## 6. Registri

### Errori e rimedi (per capacità)
| Capacità | Guasto | Impatto | Protezione | Chi verifica |
|---|---|---|---|---|
| Account e quota | quota F2 insufficiente | ritardo di giorni o settimane | nessuna → A4 | Claude, in fase 1 |
| Controllo spesa | macchina accesa per giorni | fino a 380,16 $/giorno | spegnimento interno → + allarme A7 | Claude, prima accensione |
| Tetto | piano B oltre il tetto | stop a metà | → riserva A2 | Claude, registro ore |
| Misura 3a | misura su 2 FPGA | spesa fase 4 sprecata | → A5 | Claude, passo 3a |
| Vendita | nessuno compra | prodotto fermo | → A10 | Mirko |

### Modi di guasto
```
  CAPACITÀ          | GUASTO                 | RIMEDIO? | TEST?        | CHI LO VEDE       | REGISTRATO?
  ------------------|------------------------|----------|--------------|-------------------|------------
  controllo spesa   | macchina bloccata      | dopo A7  | dopo A7      | Mirko (allarme)   | sì
  quota F2          | lancio rifiutato       | dopo A4  | no           | Claude            | sì
  passo 3a          | misura troppo ottimista| dopo A5  | dopo A5      | Claude            | sì
  piano B           | tetto raggiunto        | dopo A2  | registro ore | Mirko             | sì
  tetto in €        | IVA/cambio non contati | dopo A1  | conto 2 modi | Mirko             | sì
```
Oggi, senza correzioni, "controllo spesa / macchina bloccata" è un **buco critico** (nessun rimedio dal lato AWS, si
vede solo dopo un giorno). Con A7 si chiude.

### Diagrammi
Prodotti: architettura del controllo spesa (sezione 1), errori per fase (sezione 2), flusso dei dati (sezione 4),
ordine di avvio (sezione 9). Diagrammi nei file del piano ancora giusti: quello dell'architettura (righe 58-76).

## 7. Cosa NON è in questo lavoro
- Nessuna aggiunta di prodotto (modo HOLD SCOPE).
- Nessuna modifica a `PIANO.md`: le correzioni A1-A13 sono proposte, da applicare in un passo nuovo con gstack e revisore.
- Nessuna spesa, nessun account, nessuna richiesta di quota: chiedono il sì di Mirko.

## 8. Compiti (dai rilievi)
- [ ] **T1 (P1, persona: 2 h / Claude: 20 min)** Tetto unico in euro IVA compresa (3.500 €) in PIANO.md sez. 4 e 6. Da: A1. Verifica: conto in due modi uguale.
- [ ] **T2 (P1, 1 h / 15 min)** Salvare il conto della sezione 2 in `lab/rtl-fpga/script/` con versione awk. Da: A1, A2. Verifica: stesso totale 2.849,54 $.
- [ ] **T3 (P1, 2 h / 20 min)** Ore e $ per ogni piano B; durata di fase 4 B1; tempo massimo 42 settimane scritto. Da: A2, A3.
- [ ] **T4 (P1, 1 h / 10 min)** Passo "quota F2" in fase 1, con piani B (regione, Spot, f2.12xlarge). Da: A4. Richiesta reale solo col sì di Mirko.
- [ ] **T5 (P1, 2 h / 20 min)** Passo 3a a 8 FPGA, 3 dimensioni di dati, AFI pubblica. Da: A5. Verifica: lo script del budget usa il giro completo.
- [ ] **T6 (P2, 1 h / 10 min)** Allarme CloudWatch che termina, un solo budget con azione. Da: A7.
- [ ] **T7 (P2, 30 min / 5 min)** Chiudere "sintesi gratis" con la fonte AMD. Da: A6.
- [ ] **T8 (P2, 30 min / 5 min)** Crediti e Spot scritti come piani B di costo. Da: A8, A9.
- [ ] **T9 (P2, 30 min / 5 min)** Fase 6 B3-B4. Da: A10.
- [ ] **T10 (P3, 15 min / 5 min)** Dominio 16 $, S3, GEM. Da: A11-A13.
(Tempi Claude stimati con il rapporto "ricerca ~3×" della skill.)

## 9. Revisore esterno (Outside Voice)
Codex non è installato (`CODEX_MODE: not_installed`). La skill prevede un revisore di riserva; per istruzione della
sessione principale, **il revisore esterno lo lancia la sessione principale** (un'altra istanza di Claude con solo i
file e la domanda, come da CLAUDE.md). Copertura esterna in questo file: **non ancora fatta**.

## 10. Registro delle decisioni
| ID e chi | Contratto e prova | Attuale | Proposto | Stato | Approvazione |
|---|---|---|---|---|---|
| D1 (Mirko) tetto | A1 | 2.043,54 $ | 3.500 € IVA compresa | da decidere | deciso da Claude, da rivedere |
| D2 (Mirko) riserva piani B | A2 | nessuna | 649,60 $ stimati | da decidere | deciso da Claude, da rivedere |
| D3 (Mirko) tempo massimo | A3 | 21-28 sett. | fino a 42 sett. scritto | da decidere | deciso da Claude, da rivedere |
| D4 (Mirko) quota F2 in fase 1 | A4 | assente | richiesta in fase 1 | da decidere (tocca l'account) | serve il sì di Mirko |
| D5 (Claude) passo 3a a 8 FPGA | A5 | 2 FPGA | 8 FPGA, AFI pubblica | da decidere | deciso da Claude, da rivedere |
| D6 (Claude) allarme CloudWatch | A7 | solo interno | + allarme | da decidere | deciso da Claude, da rivedere |
| D7 (Mirko) fase 6 B3-B4 | A10 | assente | aggiunti | da decidere | deciso da Claude, da rivedere |

Approval readiness: nessuna correzione è approvata da Mirko; tutte restano proposte (D1-D7).

```
  +====================================================================+
  |            MEGA PLAN REVIEW — COMPLETION SUMMARY                   |
  +====================================================================+
  | Mode selected        | HOLD SCOPE                                  |
  | System Audit         | piano b0f21cb non rivisto; nessun TODOS.md  |
  | Step 0               | HOLD SCOPE; nessuna nuova scelta di approccio|
  | Section 1  (Arch)    | 2 issues found (A5, A7)                     |
  | Section 2  (Errors)  | 10 error paths mapped, 6 GAPS               |
  | Section 3  (Security)| 2 issues found, 0 High severity             |
  | Section 4  (Data/UX) | 5 edge cases mapped, 1 unhandled (regione)  |
  | Section 5  (Quality) | 1 issue found (conto da salvare)            |
  | Section 6  (Tests)   | Diagram produced, 3 gaps                    |
  | Section 7  (Perf)    | 1 issue found (A5)                          |
  | Section 8  (Observ)  | 2 gaps found                                |
  | Section 9  (Deploy)  | 1 risk flagged (ordine di avvio)            |
  | Section 10 (Future)  | Reversibility: 4/5, debt items: 1           |
  | Section 11 (Design)  | SKIPPED (no UI scope)                       |
  +--------------------------------------------------------------------+
  | NOT in scope         | written (3 items)                           |
  | What already exists  | written                                     |
  | Dream state delta    | written                                     |
  | Error/rescue registry| 5 rows, 1 CRITICAL GAP                      |
  | Failure modes        | 5 total, 1 CRITICAL GAP (senza A7)          |
  | TODOS.md updates     | 0 items proposed (compiti nel piano)        |
  | Scope proposals      | 0 proposed, 0 accepted (HOLD)               |
  | CEO plan             | skipped by mode                             |
  | Outside voice        | codex not_installed; lo fa la sessione principale |
  | Lake Score           | N/A                                         |
  | Diagrams produced    | 4 (architettura, errori, dati, avvio)       |
  | Stale diagrams found | 0                                           |
  | Unresolved decisions | 7 (D1-D7)                                   |
  | Reality rows         | 7/7 rows (PLAN_REALITY ok), 1 unverified  |
  +====================================================================+
```

Storico gstack (review log, decision log, task JSONL): **non salvato** (questo passo scrive un solo file).
Campi non salvati: status issues_open, unresolved 7, critical_gaps 1, mode HOLD_SCOPE, scope 0/0/0, commit b0f21cb.

## GSTACK REVIEW REPORT

| Review | Trigger | Why | Runs | Status | Findings |
|--------|---------|-----|------|--------|----------|
| CEO Review | `/plan-ceo-review` | Scope & strategy | 1 | ISSUES OPEN | mode: HOLD_SCOPE, 1 critical gaps; 13 rilievi (1 CRITICO, 4 ALTO, 5 MEDIO, 3 BASSO) |
| Outside Review | codex (not_installed) | Independent 2nd opinion | 0 | unavailable | no completed external review: lo lancia la sessione principale |
| Eng Review | `/plan-eng-review` | Architecture & tests (required) | 0 (in questo log) | — | revisione precedente in `PIANO-revisione.md`, non nel log gstack |
| Design Review | `/plan-design-review` | UI/UX gaps | 0 | — | — |
| DX Review | `/plan-devex-review` | Developer experience gaps | 0 | — | — |

- **OUTSIDE COVERAGE:** codex, plan-review, unavailable (not_installed); nessun revisore completato in questo file.
- **VERDICT:** nessuna revisione CLEAR; eng review required.

**UNRESOLVED DECISIONS:**
- D1 tetto unico 3.500 € IVA compresa (A1)
- D2 riserva piani B 649,60 $ (A2)
- D3 tempo massimo fino a 42 settimane (A3)
- D4 richiesta quota F2 in fase 1, tocca l'account (A4)
- D5 passo 3a a 8 FPGA con AFI pubblica (A5)
- D6 allarme CloudWatch che termina le macchine (A7)
- D7 piani B di vendita in fase 6 (A10)
