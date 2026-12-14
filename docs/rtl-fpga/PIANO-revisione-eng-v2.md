# Revisione tecnica (gstack `plan-eng-review`, v2) del piano `docs/rtl-fpga/PIANO.md` (14/12/2026)

Obiettivo della revisione: `docs/rtl-fpga/PIANO.md` (commit b0f21cb), con `docs/rtl-fpga/VERIFICHE-PIANO.md`,
gli script in `lab/rtl-fpga/script/` e i dati in `lab/rtl-fpga/dati/`. Il piano NON è stato modificato.

## Cosa ha verificato / cosa NON ha verificato

- **Verificato (comandi eseguiti, risultati sotto):** tutti i conti di `tetto_spesa.py`, `tetto_spesa_awk.sh`,
  `budget_comunicazione.py`, `tetti_fase2.py`, `tetti_fase2_awk.sh` rifatti oggi: danno esattamente i numeri del piano
  e dei file `dati/risultato_*.txt`. Prezzi nei file `dati/prezzi_aws_*` uguali a quelli usati negli script.
  Fonti pubbliche lette oggi: tabella IVA di AWS per l'Italia; prezzo degli indirizzi IPv4 pubblici; comportamento
  dei dischi EBS quando la macchina viene terminata; pagina dell'esempio `cl_mem_perf` del kit AWS F2.
- **NON verificato (e perché):** la latenza vera dello scambio su F2 (non esiste un numero pubblico: va misurata, come
  dice il piano); quanti byte si scambiano le FPGA per ogni ciclo su lr10 (non trovato nei file del progetto; non ho
  cercato oltre negli articoli); se Mirko ha una partita IVA (non cambia l'esito: la tabella AWS mette 22% anche con
  numero fiscale, vedi C1).
- **Come è stata fatta:** skill gstack `plan-eng-review` completa (preambolo, controllo design doc, Step 0 Scope
  Challenge, sezioni 1-4, voce esterna, uscite richieste). Codex non è installato (`CODEX_MODE: not_installed`) e
  questa istanza non ha lo strumento per lanciare un'altra istanza: **il revisore esterno lo deve lanciare la
  sessione principale** (con solo i file e la domanda). Ai punti di approvazione: "deciso da Claude, da rivedere".
  Non ho fatto domande, non ho speso, non ho installato niente, non ho fatto push.

## Avvio della skill (preambolo)

- `gstack-skill-start`: `SKILL_START_PROTO: 1`, ramo `claude/project-thread-mg53jk`, `SESSION_KIND: interactive`
  (in realtà sono un agente lanciato dalla sessione principale: nessuna domanda all'utente, come da istruzioni).
- Scope gate: obiettivo nominato esplicitamente (il percorso del piano) → opzione B, nessuna domanda.
- Design doc: `No design doc found`, `No CEO plan found`. Offerta di `/office-hours`: saltata (agente lanciato, deciso
  da Claude, da rivedere). Brain context: non raggiungibile ("brain unreachable").
- Ricerca web: Aside non installato (`NEEDS_ASIDE`) → usato WebSearch.
- Learnings: nessuno; `cross_project_learnings` non impostato: non l'ho cambiato (scelta B "solo progetto", deciso da
  Claude, da rivedere). Storia git dei file: 8 commit, nessun "revert". `TODOS.md` non esiste.

## Step 0: Scope Challenge

### A. Valutazione

- **Cosa esiste già:** Parendi (divide SoC grandi), Manticore (core e compilatore), CIRCT/Arcilator, kit AWS F2 con
  esempi e **un'immagine FPGA pubblica già pronta** per `cl_mem_perf` (`agfi-064211c86af3e2d62`, us-east-1, pagina
  del kit AWS F2). Il piano riusa i primi quattro; non usa l'immagine già pronta (vedi P4).
- **Complessità:** piano di 6 fasi, 5 componenti nuovi (frontend, compilatore, motore RTL, runtime, servizio). Supera
  la soglia (8+ file o 2+ componenti nuovi). Domanda sulla struttura (`plan-eng-review-structure`): non c'è una
  disposizione più piccola che tenga gli stessi obiettivi; si conferma quella originale. **Deciso da Claude, da
  rivedere.** Nessun taglio proposto: il piano è già a fasi con soglie di stop.
- **Risultato Step 0:** `scope accepted as-is` (MODE: FULL_REVIEW).

### Righe di realtà (`gstack-plan-reality rows --phase eng`)

- REALITY: premise-table finding 6 premesse controllate, 2 sbagliate (soglia 3a compatibile con la fase 3; tetto = massimo pagato), unverified=2 (latenza F2, byte per ciclo) docs/rtl-fpga/PIANO.md:105 docs/rtl-fpga/PIANO.md:174
- REALITY: already-done pass nessun commit su main rifà questo lavoro; storia dei file vista con git log, nessun revert docs/rtl-fpga/PIANO.md:1
- REALITY: surface-check finding l'esempio del kit indicato per il passo 3a misura la latenza solo verso la HBM, non verso la memoria della CPU (pagina cl_mem_perf) docs/rtl-fpga/PIANO.md:105
- REALITY: binding-decisions pass la regola di Mirko sulle spese (sezione 0) è rispettata da tutte le fasi; nessuna decisione ribaltata docs/rtl-fpga/PIANO.md:24
- REALITY: numbers finding conti degli script rifatti e uguali lab/rtl-fpga/script/tetto_spesa.py:24; IVA 22% e IPv4 mancanti docs/rtl-fpga/PIANO.md:116; 5-6 mesi sono 4,8-6,4 mesi docs/rtl-fpga/PIANO.md:112
- REALITY: deferred-asks pass nessuna issue collegata; le richieste di Mirko (tetto sicuro, piano B per fase) sono coperte salvo i rilievi C1 e P1-P2 docs/rtl-fpga/PIANO.md:120
- REALITY: pr-count pass il piano non apre pull request; nessun file `.gstack/ship-policy.json` docs/rtl-fpga/PIANO.md:1

### C. Rilievi dello Step 0

Vedi le sezioni 1-4 sotto (i rilievi dello Step 0 sono gli stessi, non li ripeto).

## Sezione 1. Architettura

### A1 — ALTO — le soglie del passo 3a (14,68 µs) e della fase 3 (112.000) non stanno insieme

Righe: PIANO.md riga 105 "scambio più lento di 14,68 µs" e riga 106 "core × MHz ≥ 3 × (miglior Verilator MT in kHz) ×
(istruzioni per ciclo RTL in milioni) / 8 ... ≥ 112.000".

Prova (comando eseguito, lr10 con efficienza media, 32,2 M istruzioni per ciclo da `tetti_fase2.py`):
```
python3 -c "istr=32.2e6; t=1e3/(3*9.27); [print(C, round(istr/(8*C),2), round(t-istr/(8*C),2)) for C in (112000,189050)]"
112000 35.94 0.02      <- calcolo 35,94 µs per ciclo: per lo scambio restano 0,02 µs
189050 21.29 14.67     <- 14,68 µs restano solo con 398 core a 475 MHz
```
Quindi un core che passa la fase 3 con 112.000 (per esempio 448 core a 250 MHz, proposti dal piano B fase 3 B1, riga
145) lascia **zero** tempo allo scambio. Si possono passare sia il 3a sia la fase 3 e poi spendere fino a 982,85 $ in
fase 4 per un 3× che è già impossibile sulla carta.
Correzione proposta: una sola soglia che usa la misura del 3a: core × MHz ≥ 4.025.000 / (35,96 − scambio misurato
in µs). Esempi: scambio 1 µs → 115.137; 5 µs → 130.014; 10 µs → 155.056; 14,68 µs → 189.160.

### A2 — ALTO — il margine di 14,68 µs presume 475 MHz, ma la shell AWS dà 250 MHz

Righe: `budget_comunicazione.py` riga 7 usa i tetti di `tetti_fase2.py` (riga 20 e 28: `475e6`); PIANO.md riga 207
"la shell dà al nostro circuito un clock di 250 MHz".
Prova: 8 FPGA × 398 core a 250 MHz = 47,00 × 250/475 = **24,74 kHz < 27,81 kHz** (obiettivo 3×). Con l'efficienza
media e il clock della shell il 3× su lr10 non si raggiunge nemmeno con scambio a 0 µs. Il piano lo chiama "ottimista"
(riga 208) ma non lo porta nella soglia del 3a. Correzione: calcolare il margine anche a 250 MHz e scrivere che il
3× con efficienza media richiede un clock nostro sopra 281 MHz (112.000/398) oppure più di 448 core per FPGA.

### A3 — ALTO — il passo 3a misura una cosa diversa da quella che serve

Righe: PIANO.md riga 105 "latenza di uno scambio tra due FPGA dello stesso socket e di socket diversi" e "con un
esempio del kit AWS (niente nostro core)"; `budget_comunicazione.py` riga 4-5 "1 scambio per ciclo RTL".
Prove:
1. Il margine di 14,68 µs è per **tutto** lo scambio di un ciclo: 8 FPGA scrivono nella memoria della CPU, tutte
   aspettano le altre (sincronizzazione), poi leggono. Una misura tra 2 FPGA non contiene l'attesa delle 8 né il
   traffico di 8 FPGA insieme.
2. Il volume di dati per ciclo (quanti byte passano tra i pezzi di lr10) non è in nessuno script né nel piano
   (`grep -n "byte" PIANO.md` trova solo "8 byte" delle istruzioni).
3. La pagina dell'esempio `cl_mem_perf` (kit AWS F2): il generatore verso la CPU (PCIM) "can test peak PCIe transfer
   rates", ma la latenza si misura **solo per la HBM** (registri WR/RD_LATENCY_REG). Quindi "niente nostro core" non
   basta: serve un piccolo circuito o un programma di misura scritto da noi.
Correzione: il 3a misura "8 FPGA scrivono N byte ciascuna + attesa di tutte + lettura", con N preso dalla fase 2
(byte per ciclo contati dal modello software), e dice come si misura (contatori dentro la FPGA o tempo sulla CPU).

### Due forme (design-twice)

Il piano introduce nuovi componenti (compilatore, motore, runtime, servizio).
- Forma 1 (piano): 1 o 8 FPGA in una macchina, scambi via memoria della CPU, un ciclo RTL = calcolo + 1 scambio.
- Forma 2 (alternativa, 5 righe): `motore_1fpga(design) -> risultati` per i SoC che stanno in una FPGA, più
  `regressione(test[]) -> risultati` che usa le 8 FPGA per test diversi, senza scambi tra FPGA. Corpo: non scritto.
- Confronto: la forma 2 nasconde tutta la comunicazione (interfaccia più piccola, nessun rischio A1-A3) ma non arriva
  al 3× su lr10 (piano riga 199-200: 1,82× al massimo). La forma 1 resta la scelta per l'obiettivo, con la forma 2
  come ripiego già scritto. **Deciso da Claude, da rivedere.**
- Bandiere rosse: n. 8 "lista copiata a mano": i tetti per fase sono scritti due volte (dizionario in `tetto_spesa.py`
  righe 9-14 e righe di dati in `tetto_spesa_awk.sh` righe 8-15). Va bene come "secondo modo" voluto dal CLAUDE.md,
  ma nessun controllo fallisce se le ore cambiano in uno solo dei due. Le altre 7 bandiere: nessuna (non c'è codice).

### Diagramma: come il tetto di spesa è (o non è) garantito

```
 richiesta di sessione ──> registro ore (manuale)  ──> sì di Mirko ──> accensione con spegnimento interno a N ore
        │                    controlla: speso ≤ tetto?          │                   │
        │                    [MANCA: speso + N ore × prezzo ≤ tetto]  (C3)          ├── si spegne: termina + disco
        │                                                                          │   [MANCA: DeleteOnTermination
        │                                                                          │    esplicito sui dischi dati] (C5)
        │                                                                          └── il comando interno fallisce:
        │                                                                              resta accesa finché AWS Budgets
        └── AWS Budgets (dati aggiornati "almeno una volta al giorno") ─────────────>  vede la spesa (fino a ~1 giorno,
            azione al 100%: vieta NUOVE macchine, non spegne quelle accese              380,16 $ per una f2.48xlarge) (C4)
```

## Sezione 2. Qualità (conti e tetti)

### C1 — ALTO — il tetto è senza IVA: in fattura saranno circa 2.493 $, non 2.043,54 $

Righe: PIANO.md riga 116 "Spesa AWS: base 1.260,72 $, TETTO 2.043,54 $"; `tetto_spesa.py` non ha nessuna voce per
le tasse.
Prova: tabella IVA di AWS (https://aws.amazon.com/tax-help/emea-vat-tables/), riga "ITALY | 22% | 22%" (stessa
aliquota con e senza numero fiscale). Conto: 2.043,54 × 1,22 = **2.493,12 $**; la base diventa 1.260,72 × 1,22 =
1.538,08 $. Il piano promette a Mirko un massimo sicuro: il numero detto deve essere quello pagato, IVA compresa (e
in euro al cambio del giorno, che il piano non indica).

### C2 — BASSO — voci piccole non contate

- Indirizzo IPv4 pubblico: 0,005 $ all'ora per ogni indirizzo (blog AWS, in vigore dal 01/02/2024). Ore del tetto:
  680 sintesi + 150 f2.6xlarge + 72 f2.48xlarge = 902 h → **4,51 $** (senza IVA). Con IVA e IPv4: 2.498,62 $.
- Dominio "20 $ (stima, prezzo non letto)" (`tetto_spesa.py` riga 6): un prezzo che si poteva leggere.
- Traffico in uscita "non contato" (riga 6 dello script): piccolo per questi volumi, ma va scritto il perché.

### C3 — MEDIO — il controllo prima dell'accensione non conta la sessione che sta per partire

Riga PIANO.md 177: "prima di accendere si controlla che la fase non superi il suo tetto". Controesempio: fase 4, già
spesi 970 $ su 982,85 $; si accende una f2.48xlarge per una sessione di 8 h: 970 + 8 × 15,87 = **1.096,96 $**, sopra
il tetto di 114 $. Correzione: la regola è "speso + ore della sessione × prezzo orario ≤ tetto", e la sessione si
accorcia fino a starci.

### C4 — MEDIO — lo spegnimento automatico dipende solo dalla macchina stessa

Righe 174-179. Se il comando di spegnimento interno non parte (macchina bloccata, comando sbagliato), l'unica rete è
AWS Budgets, che vede la spesa "almeno una volta al giorno" (VERIFICHE-PIANO.md sezione 3) e la cui azione vieta
nuove macchine ma non spegne quelle accese. Il piano stesso scrive 380,16 $ al giorno per una f2.48xlarge.
Correzione: un secondo spegnimento **da fuori** della macchina (per esempio un'azione pianificata nell'account che
termina l'istanza all'ora prevista), provato una volta sulla macchina più economica (m7i.4xlarge) prima della prima
f2.48xlarge. Creare la regola nell'account chiede il sì di Mirko.

### C5 — MEDIO — i dischi da 300 GB possono restare (e costare) dopo lo spegnimento

Riga 167 "Disco: 300 GB per ogni macchina accesa, cancellato allo spegnimento". Guida EC2 "Preserve data when an
instance is terminated": un disco dati attaccato all'avvio dalla console ha come comportamento predefinito
**Preserve** (resta); dalla riga di comando invece Delete. Un disco rimasto costa 300 × 0,08 = 24 $ al mese.
Correzione: scrivere `DeleteOnTermination=true` per ogni disco e controllare dopo ogni sessione che non restino dischi
staccati.

### C6 — MEDIO — la compilazione del SoC grande in fase 4 non è nei costi

Righe: fase 4 riga 107 "SoC grande su f2.48xlarge"; riga 170-171 "r7i.8xlarge ... per un SoC grande in fase 1-2 ...
fuori dal totale". Il memo `docs/memos/rtl-fpga-verifica-14-12.md` riga 170-171: Parendi fino a 55 GB di memoria per
compilare; questa macchina ha 15 GB (`free -g`: 15). La fase 4 deve compilare il SoC grande da qualche parte: o la
r7i.8xlarge (127,01 $, oggi fuori dal totale) o le ore della f2.48xlarge (a 15,84 $/h, non previste nelle 45 h).
Correzione: mettere la compilazione dentro le ore della fase 4 o portare la r7i.8xlarge nel tetto.

### C7 — MEDIO — la fase 6 non conta dove gira il servizio

Riga 109 "un estraneo carica un design pubblico e ottiene il risultato". Il costo della fase 6 è solo 15 h di
f2.48xlarge e il dominio (`tetto_spesa.py` righe 13 e 15). Non c'è il server sempre acceso che riceve il design e
accende la FPGA, né la pagina. Correzione: dire dove gira (anche gratis, per esempio una pagina statica e un'azione
CI) o aggiungerne il costo.

### P1 — MEDIO — il piano B1 del passo 3a è già dentro il conto

Righe 133-134 "meno scambi per ciclo con il metodo RepCut ... scambi raggruppati in un solo trasferimento DMA per
ciclo"; `budget_comunicazione.py` riga 4-5: il conto **già assume** 1 scambio per ciclo. Quindi B1 non aumenta il
margine. In più RepCut copia logica (3,81%-25%, righe 122-123): più istruzioni → più tempo di calcolo → margine
**minore**. Esempio: +25% istruzioni con 8×398 a 475 MHz: calcolo 21,28 × 1,25 = 26,60 µs, margine 9,36 µs.
Correzione: B1 per il 3a va riscritto (per esempio sovrapporre calcolo e scambio, che il conto esclude come "caso
peggiore", riga 4 dello script) con il numero del margine guadagnato.

### P2 — MEDIO — il piano B1 della fase 5 aggiunge un giro sulla CPU per ogni ciclo

Riga 156-157 "scambiando dati a ogni ciclo con DMA". Nel test lungo ogni ciclo ha già 35,96 µs in tutto (A1): un
giro in più verso la CPU per ciclo consuma lo stesso margine dello scambio tra FPGA. Il piano B fase 5 non dice che
con DPI il 3× nel test lungo non vale più. Correzione: scriverlo, e indicare che il test con DPI si vende come
"funziona", non come "3×".

### P3 — BASSO — due piani B del 3a senza numeri

- B2 f2.12xlarge (righe 135-136): con l'efficienza media fa 47,00 × 2/8 = 11,75 kHz, sotto i 27,81 kHz su lr10. Il
  piano lo dice ("vale per i SoC che stanno in 2 FPGA"), ma non dice quale SoC ci sta.
- B3 Open Cloud Testbed (righe 137-139): nessun costo in soldi, uso commerciale "va chiesto" (scrivere a terzi chiede
  il sì di Mirko), e il tipo di FPGA non è scritto, quindi il costo del porting (3-4 settimane) non ha una base.

### P4 — BASSO — il 3a può partire senza sintesi

Riga 105: "2 sintesi di esempi da 1,5 h = 2,42 $". La pagina di `cl_mem_perf` dà un'immagine pubblica già pronta
(`agfi-064211c86af3e2d62`, us-east-1). Si risparmiano 2,42 $ e ore di attesa per la prima misura (serve comunque un
circuito nostro per la latenza, A3).

### D1 — BASSO — durata

Riga 112 "circa 5-6 mesi ... 21-28 settimane": 21/4,345 = 4,83 mesi, 28/4,345 = **6,44 mesi**. E le settimane dei
piani B (per esempio +2-3 settimane in fase 2 B1) non sono sommate a nessun totale. Correzione: "da 5 a 6,5 mesi
senza piani B".

## Sezione 3. Test

Nessun framework di test nel progetto per questo piano (rilevazione: nessun file di test sotto `lab/rtl-fpga`). Gli
script hanno un "secondo modo" in awk, che oggi dà gli stessi numeri.

```
PERCORSI (piano)                                   FLUSSI (Mirko / sessione)
[+] conti di spesa                                 [+] accendere una macchina
  ├── [★★ TESTATO] tetto per fase: py = awk          ├── [GAP] speso + sessione ≤ tetto (C3)
  ├── [GAP] IVA e IPv4 nel tetto (C1, C2)            ├── [GAP] spegnimento da fuori provato (C4)
  └── [GAP] ore py e awk tenute uguali (bandiera 8)  └── [GAP] nessun disco rimasto dopo (C5)
[+] soglie tecniche                                [+] passare da una fase alla successiva
  ├── [★★ TESTATO] 14,68 µs: py = awk               ├── [GAP] soglia unica 3a + fase 3 (A1)
  ├── [GAP] margine a 250 MHz (A2)                  └── [GAP] misura 3a = 8 FPGA + attesa + N byte (A3)
  └── [GAP] byte per ciclo dal modello (A3)
[+] motore (futuro)
  └── [proposto nel piano] stesso risultato di Verilator ciclo per ciclo (PIANO-revisione.md)

COPERTURA: 2/11 percorsi testati  |  QUALITÀ: ★★:2  |  GAP: 9
```

Test da aggiungere (proposte, non scritte; stato: in attesa del sì):
1. `lab/rtl-fpga/script/` — controllo che `tetto_spesa.py` e `tetto_spesa_awk.sh` leggano le stesse ore da un solo
   file di dati. Value: protects=tetti uguali nei due conti; fails_when=si cambiano le ore in uno solo; why_new=oggi
   le ore sono copiate a mano; seam=none; no_claim=che le ore siano realistiche.
2. Controllo della regola di accensione (C3) su casi con i numeri: speso 970 $, sessione 8 h f2.48xlarge → rifiuto.
   Value: protects=nessuna sessione supera il tetto; fails_when=la regola guarda solo lo speso; why_new=nessun
   controllo oggi; seam=none; no_claim=ritardo dei dati AWS.
3. Prova reale una volta (con sì di Mirko, sulla m7i.4xlarge, circa 1 h = 0,81 $ + IVA): spegnimento interno, spegnimento
   da fuori, nessun disco rimasto. Value: protects=la macchina sparisce da sola; fails_when=comando o regola sbagliati;
   why_new=mai provato; seam=none; no_claim=il comportamento su f2.
4. Script del margine (A1-A2): stampa la soglia core × MHz per ogni scambio misurato e per 250/475 MHz.

Test che diventano inutili: nessuno.

Piano dei test (artefatto per `/qa`): **non salvato** in `~/.gstack` per il vincolo "scrivi solo questo file"; il
contenuto è l'elenco sopra.

## Sezione 4. Prestazioni

Le prestazioni del prodotto sono il cuore del piano e sono già nei rilievi A1, A2, A3, P1, P2. Un punto in più:
- **MEDIO (confidenza 5/10, da verificare):** lo scambio tra i due socket di f2.48xlarge (4 FPGA per socket, piano
  riga 13) passa dal collegamento tra le CPU; la misura del 3a lo prevede ("socket diversi"), ma la soglia di 14,68 µs
  non dice se vale per il caso peggiore (socket diversi). Va scritto che vale il caso peggiore.

## Voce esterna (Outside Voice)

`CODEX_MODE: not_installed`. Il ripiego nativo (agente "Plan" in background) non è disponibile a questa istanza.
**Esito: non disponibile qui; lo lancia la sessione principale**, con solo il piano, gli script, i dati e la domanda
(non le mie conclusioni), come chiede il CLAUDE.md. Nessun credito di "revisione pulita" da questa revisione.

## Cosa NON è in questo lavoro

- Nessuna modifica a `PIANO.md`: le correzioni le applica la sessione principale con il sì di Mirko.
- Nessuna misura su AWS (costa soldi).
- Nessuna ricerca sul volume di dati per ciclo di lr10 negli articoli (va contato dal modello software in fase 2).

## Cosa esiste già

Script di costo e di soglia (riusati, tutti corretti nei conti); listino AWS salvato; immagine pubblica `cl_mem_perf`
(da riusare per il 3a, P4); Parendi, Manticore, CIRCT (riusati dal piano).

## Modi di fallire (failure modes)

| Percorso | Guasto realistico | Coperto? | Visibile? |
|---|---|---|---|
| spesa | macchina che non si spegne da sola | solo AWS Budgets, con ritardo | no, fino al giorno dopo → **lacuna critica** finché non c'è C4 |
| spesa | disco rimasto dopo lo spegnimento | no | no (24 $/mese silenziosi) → **lacuna critica** finché non c'è C5 |
| spesa | fattura con IVA sopra il tetto detto | no | sì, in fattura |
| 3a → fase 4 | 3a e fase 3 passano ma il 3× è impossibile | no | sì, ma dopo aver speso la fase 4 |

Lacune critiche segnalate: 2.

## Lavoro in parallelo

Implementazione in sequenza (correzioni a un solo documento e a pochi script), nessun parallelismo utile.

## Compiti (dai rilievi)

- [ ] **T1 (P1)** — soglie — una soglia unica 3a + fase 3, anche a 250 MHz (A1, A2). File: `PIANO.md`, nuovo script
  del margine. Verifica: lo script stampa 189.160 per 14,68 µs.
- [ ] **T2 (P1)** — 3a — riscrivere la misura: 8 FPGA, attesa di tutte, N byte dalla fase 2, metodo di misura (A3).
- [ ] **T3 (P1)** — costi — IVA 22% (e cambio in euro) nel tetto (C1); IPv4 e dominio letto (C2).
- [ ] **T4 (P2)** — tetto — regola "speso + sessione ≤ tetto", spegnimento da fuori, dischi con
  DeleteOnTermination (C3, C4, C5) e prova una volta sulla macchina più economica.
- [ ] **T5 (P2)** — costi — compilazione del SoC grande in fase 4 (C6) e servizio della fase 6 (C7).
- [ ] **T6 (P2)** — piani B — riscrivere 3a B1 e fase 5 B1 con i numeri del margine (P1, P2); numeri per 3a B2/B3 (P3).
- [ ] **T7 (P3)** — usare l'immagine pubblica di `cl_mem_perf` (P4); durata "5-6,5 mesi" (D1).

Artefatto JSONL dei compiti: **non salvato** (vincolo: un solo file).

## Riepilogo (Completion summary)

- Step 0: Scope Challenge — scope accepted as-is
- Righe di realtà: 7/7 emesse (`PLAN_REALITY: phase=eng rows=7/7 missing=none unverified=2 verdict=complete`)
- Architettura: 4 rilievi (A1, A2, A3 ALTO; bandiera 8 BASSO)
- Qualità: 12 rilievi (C1 ALTO; C3, C4, C5, C6, C7, P1, P2 MEDIO; C2, P3, P4, D1 BASSO)
- Test: diagramma fatto, 9 lacune
- Prestazioni: 1 rilievo (MEDIO, confidenza 5/10)
- TODOS.md: non esiste; 0 voci proposte
- Modi di fallire: 2 lacune critiche
- Decisioni aperte: 7 (T1-T7 aspettano il sì)
- Voce esterna: non disponibile in questa istanza (Codex non installato, nessun agente) → la lancia la sessione principale
- Parallelismo: 0 corsie, tutto in sequenza
- Lake Score: N/A (nessuna risposta con punteggio)

**Rilievi per voto:** CRITICO 0 · ALTO 4 (A1, A2, A3, C1) · MEDIO 8 (C3, C4, C5, C6, C7, P1, P2, scambio tra
socket) · BASSO 5 (C2, P3, P4, D1, bandiera 8). In tutto 17 rilievi, più 9 lacune di test.

I conti degli script sono giusti: il problema non è l'aritmetica, è cosa contano (IVA mancante) e come si collegano le
soglie tra loro (A1-A3).

Registro gstack non salvato (vincolo "un solo file"). Comando per la sessione principale:
PERSIST: ~/.claude/skills/gstack/bin/gstack-review-log '{"skill":"plan-eng-review","timestamp":"2026-12-14T22:30:00Z","status":"issues_open","unresolved":7,"critical_gaps":2,"issues_found":26,"mode":"FULL_REVIEW","commit":"b0f21cb"}'

## GSTACK REVIEW REPORT

| Review | Trigger | Why | Runs | Status | Findings |
|--------|---------|-----|------|--------|----------|
| CEO Review | `/plan-ceo-review` | Scope & strategy | 0 registrate | — | — |
| Outside Review | sessione principale (Codex non installato) | Independent 2nd opinion | 0 | unavailable qui | — |
| Eng Review | `/plan-eng-review` | Architecture & tests (required) | 1 (non salvata) | ISSUES OPEN | 26 issues (17 rilievi + 9 lacune di test), 2 critical gaps |
| Design Review | `/plan-design-review` | UI/UX gaps | 0 | — | — |
| DX Review | `/plan-devex-review` | Developer experience gaps | 0 | — | — |

- **OUTSIDE COVERAGE:** codex, plan-review, non disponibile (not_installed); ripiego nativo non disponibile in questa istanza; da lanciare nella sessione principale.
- **VERDICT:** nessuna revisione CLEAR — eng review required.

**UNRESOLVED DECISIONS:**
- T1 soglia unica 3a + fase 3 e margine a 250 MHz (A1, A2): aspetta il sì
- T2 nuova misura del passo 3a (A3): aspetta il sì
- T3 IVA, cambio in euro, IPv4 e dominio nel tetto (C1, C2): aspetta il sì
- T4 protezioni del tetto (C3, C4, C5) e prova sulla macchina più economica (spesa: chiede il sì di Mirko)
- T5 compilazione fase 4 e servizio fase 6 nei costi (C6, C7): aspetta il sì
- T6 piani B riscritti con i numeri (P1, P2, P3): aspetta il sì
- T7 immagine pubblica per il 3a e durata 5-6,5 mesi (P4, D1): aspetta il sì
