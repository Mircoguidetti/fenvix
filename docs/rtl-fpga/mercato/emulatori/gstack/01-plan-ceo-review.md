# plan-ceo-review su EMULATORI.md (19/12/2026)

- **Skill:** gstack `plan-ceo-review` versione 1.0.0 (preambolo condiviso `e9d45b034bd7`).
- **File della skill letti per intero:** `/root/.claude/skills/gstack/plan-ceo-review/SKILL.md`,
  `sections/preamble.md`, `sections/review-sections.md` (1.933 righe), `sections/checklist.md`, `sections/manifest.json`.
- **Bersaglio:** commit `ea2bb190` (`git show ea2bb190 --stat`): `docs/rtl-fpga/mercato/emulatori/EMULATORI.md`,
  `lab/rtl-fpga/mercato/emulatori/conti.py`, `conti.awk`, `uscita.txt`, `uscita_awk.txt`. Ramo `claude/agenti`.
- **File del repo letti per controllare le citazioni:** `CLAUDE.md`; `docs/rtl-fpga/mercato/MERCATO.md` §3, §6, §7;
  `docs/rtl-fpga/aziende-ai/ANALISI.md` §1; `docs/rtl-fpga/aziende-ai-revisione/REVISIONE.md` §3.2 e C8;
  `docs/rtl-fpga/testbench-clienti/STIMA.md` (inizio e §1); `studi/prezzi/PREZZI.md` §2.1-2.3;
  `docs/rtl-fpga/PIANO-v4.md` §9 voce 10; `docs/rtl-fpga/vendita/COME-VENDERE.md` §4.
- **Fonti web lette (WebFetch, che riassume; le frasi fra virgolette sono quelle che lo strumento dà come testo
  esatto):** SemiAnalysis EDA Market Primer; white paper Cadence (PDF su newstaging.cadence.com, stampato "10748 08/19");
  arXiv 2604.15073; GSA/Rizzatti; SemiEngineering 10/11/2016; Synopsys Hot Chips 2024; Synopsys "bumblebee"
  (Etched); webinar Synopsys per startup; deepchip ESNUG 522 e 580; DVCon Mentor (tabella I); comunicato Altair/Metrics
  sul sito Siemens; pagina Siemens del rapporto Wilson 2024.
- **NON lanciato, e perché:** `gstack-skill-start`, telemetria, `gstack-review-log`, `gstack-decision-log`,
  `gstack-learnings-log`, `gstack-ceo-mode-handoff`, Codex/voce esterna, `git fetch` (vietati dal compito).
  Domande interattive (AskUserQuestion) saltate: a ogni punto di decisione ho scelto la raccomandazione,
  **deciso da Claude, da rivedere**. Ricerca con Aside non usata (non c'è): usato WebSearch/WebFetch.
  Revisore della specifica (0H) e voce esterna: non lanciati (modo HOLD SCOPE non ha 0H; voce esterna vietata).
  Eseguito in sola lettura: `gstack-plan-reality rows --phase ceo` (stampa le righe da compilare),
  `gstack-decision-search` (nessuna decisione registrata).
- **Esito: NON PULITO. 0 CRITICO, 3 ALTO, 3 MEDIO, 1 BASSO.**

## Passo 0

**Modo: HOLD SCOPE** (deciso da Claude, da rivedere). Motivo: il documento risponde a una domanda precisa del
fondatore ("la tesi è vera? il prodotto è molto vendibile?"); allargarlo non serve, serve vedere se le conclusioni
reggono. Profondità: solo strategia (nessun codice da progettare). Nessuna nuova scelta di approccio era necessaria.

**0A. Premessa.** Il problema vero è: esiste un pezzo di lavoro di verifica, dentro aziende che hanno già un
emulatore, che pagherebbe noi? Il documento risponde bene alla prima metà (il lavoro su CPU esiste, con fonti) ma la
seconda metà (che pagherebbe **noi**) poggia su un confronto di costo per ora che non regge (rilievo A1) e su una
"sola misura" che il documento stesso contraddice (A3).

**0B. Riuso.** Il documento parte correttamente da MERCATO.md, ANALISI.md, REVISIONE.md, STIMA.md, PREZZI.md (verificato:
i file esistono ai percorsi relativi scritti). Non riusa però due cose già nel repo che cambiano le sue conclusioni:
la velocità dell'emulatore (ANALISI.md §1 punto 3) nel conto del costo, e la vendita di Palladium Cloud a blocchi di
32 M porte (PREZZI.md §2.3, COME-VENDERE.md §4), che dice che l'ora di emulatore non è un'unità indivisibile.

Righe di realtà (`gstack-plan-reality rows --phase ceo`):

```
REALITY: premise-table finding 7 affermazioni controllate a fonte; 3 non tornano (A2, A4/A5 citazioni, M3 50 M$) unverified=1 (Wilson 2024) EMULATORI.md:41,53,64,113
REALITY: already-done pass nessun lavoro duplicato: la misura S_c è già in MERCATO.md §7 punto 3 e PIANO-v4.md §9 voce 10 (git fetch non eseguito: vietato) MERCATO.md:377
REALITY: surface-check pass comando di §6 eseguito: python3 conti.py, awk -f conti.awk, diff vuoto EMULATORI.md:147
REALITY: binding-decisions pass gstack-decision-search: nessuna decisione; CLAUDE.md rispettato tranne "mai dire sbagliato senza dato verificato" (A2) CLAUDE.md:13
REALITY: numbers finding conti rifatti identici; manca il conto per test (A1), rifatto in /tmp/gs1 in due modi EMULATORI.md:59-61
REALITY: deferred-asks pass nessun issue collegato EMULATORI.md:3
REALITY: pr-count n/a documento di ricerca, nessuna PR EMULATORI.md:1
```

**0C. Stato ideale fra 12 mesi.**
```
  OGGI                          QUESTO DOCUMENTO                       IDEALE A 12 MESI
  "emulatori sempre occupati"   tesi divisa in 4 pezzi, con fonti;  ->  costo PER TEST misurato:
  (detto da Mirco)        --->  verdetti su 2 pezzi troppo forti;       noi vs simulatore vs ora di
                                conto per ora, non per test             emulatore in affitto, su 1-2
                                                                        sottosistemi veri
```
Il documento va nella direzione giusta; i rilievi A1-A3 lo spostano dalla "risposta" alla "lista onesta di cosa
manca".

**0G (HOLD).** Il documento è un file e un programma: nessuna complessità da tagliare. Restano obbligatori i
requisiti di CLAUDE.md (etichette, conto in un programma rifatto in un secondo modo, citazioni fedeli).

**0I. Domande nascoste** (ora 1 → 6): chi legge il documento deciderà su "è vendibile?". Ora 1: sapere che l'unità di
confronto è il test, non l'ora. Ora 2-3: sapere che 16 unità ZeBu possono essere un solo emulatore per il chip intero.
Ora 4-5: S_c da solo non decide il "posto in mezzo". Ora 6+: servono i prezzi di affitto (ZeBu Cloud, Palladium Cloud),
che REVISIONE.md C8/S3 indicava già come il confronto giusto.

## Rilievi (ognuno con prova)

### A1 — ALTO — il "posto in mezzo" è difeso con un costo per ORA, ma per lo stesso TEST l'emulatore può costare meno di noi
- **Dove:** `EMULATORI.md:59-61` (§1 punto 3: "Un'ora di emulatore costa almeno 228-571 $ ... contro 15,84 $/h ...
  la differenza di costo è grande"), `:40` (14-36 volte "un'ora di f2.48xlarge"), §3.2 punto 1.
- **Prova:** lo stesso documento (§1 punto 2, `:57`) e `ANALISI.md:50` dicono che l'emulatore va 21,6-50,4 volte il
  nostro traguardo. Il documento dice anche (`:52`) che "conta il costo per test". Costo per lo stesso test =
  costo orario / velocità. Programma `/tmp/gs1/costo_test.py`, rifatto in `/tmp/gs1/costo_test.awk` (stesse uscite):
  ```
  solo f2: emulatore/noi per test, solo software = 0.29-1.67
  solo f2: emulatore/noi per test, software+hardware = 0.34-5.00
  f2 + prezzo medio 23: emulatore/noi per test, solo software = 0.12-0.68
  f2 + prezzo medio 23: emulatore/noi per test, software+hardware = 0.14-2.04
  ```
  (Ingressi: 228-571 $/h e 2,5-50 M$ dal documento §2; ammortamento 5-7 anni da SemiAnalysis, "5-7 year depreciation";
  23 $/h prezzo medio da PREZZI.md §1.) Con i soli costi di software che il documento usa, e il nostro prezzo medio
  sopra la f2, il test costa **meno sull'emulatore** (0,12-0,68 volte); con l'hardware il segno non è deciso (0,14-2,04).
  In più, l'ora di emulatore del documento è un sistema intero, mentre Palladium Cloud vende capacità "a blocchi di
  32 M porte" (PREZZI.md §2.3, DICHIARATO): un sottosistema che entra nelle nostre 8 FPGA (lr10 circa 20 M porte,
  PREZZI.md §2.3) usa una parte del sistema, cosa che sposta il conto ancora verso l'emulatore (non calcolato: il prezzo
  di un blocco non è pubblico).
- **Correzione:** sostituire "la differenza di costo è grande" con il conto per test e i suoi limiti: "per lo stesso
  test, con i numeri pubblici, l'emulatore costa da 0,12 a 2 volte noi (STIMATO): il costo non decide da solo; decide
  se il test arriva all'emulatore (coda, compilazione, banco da riscrivere)". Aggiungere il punto a `conti.py` e
  `conti.awk`. La porta resta aperta, ma per **tempo d'accesso e compilazione**, non per costo.

### A2 — ALTO — verdetto "Sbagliato" sul quarto pezzo della tesi non sostenuto dalla fonte
- **Dove:** `EMULATORI.md:41` ("Sbagliato per l'esempio che abbiamo ... Etched ... ha 16 ZeBu per 40 sviluppatori"),
  `:94` e `conti.py:40-41` ("2,5 sviluppatori per emulatore").
- **Prova:** la fonte (Synopsys) dice, testo dato dallo strumento: "Etched deployed 16 units of ZeBu Server 5 for
  complete Sohu chip emulation" e "enabling 40 software developers to use the ZeBu hardware". Non dice che le 16 unità
  sono 16 emulatori separati; dice che servono per il chip **intero**. Il repo stesso lo legge così: `ANALISI.md:84`
  "Etched usa 16 emulatori per Sohu intero". Se le 16 unità fanno un solo emulatore del chip intero, Etched ha di fatto
  **un** posto di emulazione del chip per 40 sviluppatori: è il caso di Mirco, non il contrario. Le altre tre startup
  (NeuReality, SiMa.ai, Akeana) affittano: questo non smentisce "un solo emulatore", né "sempre occupato".
  CLAUDE.md: "mai ... ritirare un'idea senza essere sicuro al 100% con dati verificati".
- **Correzione:** esito "**Non deciso**: la fonte dice 16 unità ZeBu per il chip intero, non dice quanti lavori
  separati ci girano"; togliere "2,5 sviluppatori per emulatore" o scriverlo "per unità, se le unità lavorano separate
  (non detto dalla fonte)".

### A3 — ALTO — "si chiude con una sola misura (S_c)" è contraddetto dal documento stesso
- **Dove:** `EMULATORI.md:62-65` (§1 punto 4) e `:139` ("S_c decide da solo").
- **Prova:** `EMULATORI.md:141` dice che il "posto in mezzo" si decide con "le tre misure di ANALISI.md punto 3
  (nostra compilazione al crescere della taglia, velocità con il banco del cliente, compilazione dell'emulatore sui
  blocchi)"; `ANALISI.md:79-81`: "il posto 'in mezzo' esiste solo per blocchi abbastanza grandi ..., abbastanza piccoli
  da entrare nelle nostre FPGA, **e** solo se l'emulatore su quei blocchi si compila più lentamente di noi. Nessuna
  delle tre cose è dimostrata". S_c copre al più la seconda. Inoltre A1 mostra che il costo per test non segue da S_c.
- **Correzione:** "La domanda si chiude con S_c **più** le tre misure di ANALISI.md §1 punto 3 (due già nel piano) e,
  per il costo, un prezzo di affitto dell'emulatore". Togliere "S_c decide da solo" in `:139`.

### M1 — MEDIO — soglia 2,2 attribuita a S_c, ma in MERCATO.md è la soglia di S (contro Verilator)
- **Dove:** `EMULATORI.md:64`.
- **Prova:** `MERCATO.md:251` "al prezzo medio di 23 $/h con w = 0,25 serve S ≥ 2,2" è nel paragrafo "Gruppi A e B
  (oggi Verilator multithread)". Per S_c `MERCATO.md:293`: "Il pareggio, con w = 0,25 e L = 0, è a S_c = 1,58 a prezzo
  0 e a S_c = 2,43 al prezzo medio".
- **Correzione:** "Con S_c sopra 2,43 (prezzo medio, w = 0,25, L = 0; 1,58 a prezzo 0, MERCATO.md §6)".

### M2 — MEDIO — intervallo di S_c citato più stretto di quello della fonte
- **Dove:** `EMULATORI.md:53` ("S_c, che va da 1,3 a 11,5 secondo le ipotesi").
- **Prova:** MERCATO.md §6 dà anche `:281` "0,76-0,83" (G 2,30, OpenPiton8), "1,20-1,66" (G 2,30, GEM media) e `:287`
  "S_c 0,90-0,91" (OpenPiton8 con il suo G). 1,3-11,5 è solo la parte con G = 20,6. Il basso vero è 0,76: sotto 1,
  cioè più lenti del simulatore a pagamento.
- **Correzione:** "da 0,76 a 11,5 (1,3-11,5 se il chip scala con i thread come lr10)".

### M3 — MEDIO — "50 M$ di Palladium installati da un cliente" è un esempio ipotetico nella fonte
- **Dove:** `EMULATORI.md:38` e tabella §2 riga 1 ("Un cliente con Palladium installati | 50 M$ | RIPORTATO").
- **Prova:** testo SemiAnalysis dato dallo strumento: "Once a customer installs $50M of Palladium systems, four forces
  lock them in for the life of the hardware." È una frase condizionale, non un cliente reale. Le altre due frasi
  ("$3-5M annual software/maintenance fees per system"; "Every Palladium system pulls $2-3M in annual software
  licensing on top of the hardware investment") tornano e bastano per "costano milioni".
- **Correzione:** togliere la riga dei 50 M$ o scriverla "esempio della fonte, non un dato".

### B1 — BASSO — la pagina citata per Wilson 2024 non contiene le frasi attribuite
- **Dove:** `EMULATORI.md:111-113` e tabella §2 ("sopra 1 miliardo l'emulazione cresce di più, Wilson 2024").
- **Prova:** la pagina linkata è solo l'indice del rapporto; lo strumento: "It doesn't call UVM 'the predominant
  standard' ... says nothing about emulation adoption for designs above 1 billion gates".
- **Correzione:** citare il PDF e la pagina, o scrivere "RIPORTATO di seconda mano, non letto nel rapporto".

### Cosa torna (controllato)
- Conti: `python3 conti.py`, `awk -f conti.awk`: uguali fra loro e alle uscite salvate (diff vuoto, 3 confronti).
- Tabella I DVCon: tutti i 9 numeri di ingresso coincidono con la fonte; Face Recognition ½ h / 6,58 s = 273,6× contro
  128× dichiarato: il rilievo del documento è giusto.
- Citazioni del repo giuste: 5,55 (`MERCATO.md:252`), 21,6-50,4 (`ANALISI.md:50`), 800 M$ Etched (`ANALISI.md:42`),
  15,84 (`PREZZI.md:79`), 2,40 $/h (`PREZZI.md:116`), 15 su 19 e 1,4-2,1× (`STIMA.md:19,30`), C8 non verificato
  (`REVISIONE.md:172`), P3 (`PIANO-v4.md` §9 voce 10), DSim fino al 1/9/2026 (`MERCATO.md:378`).
- Fonti web giuste: Cadence ("when peak project needs exceed available emulation capacity", 59% e Wilson 2016,
  stampato 08/19), arXiv (tre frasi), Rizzatti, Mentor 2016 ("an emulator often sat idle", "typically see a 20%
  increase"), Synopsys 2024 ("3X more capacity"), webinar ("enables startups to access emulation on demand"),
  ESNUG 522 ("1-5 cents-per-gate"), ESNUG 580 ("$.04 per minute per simulation job", 23/02/2018, cliente anonimo),
  Altair-Metrics (1/7/2024).

## Sezioni 1-11 (profondità: solo strategia)

1. **Architettura del ragionamento:** tesi → 4 pezzi → verdetti → giudizio CEO → misura. Il nodo debole è il passaggio
   "verdetti → vendibile" (A1, A3). Diagramma:
   ```
   fonti (emulatori condivisi) --> lavoro su CPU esiste (OK)
                                      |
                                      v
   costo per ORA (14-36x) --X--> "costo grande a nostro favore"   [A1: va diviso per 21,6-50,4]
   Etched 16 unita' --X--> "startup non hanno 1 solo emulatore"   [A2: fonte non lo dice]
   S_c --X--> "decide da solo"                                     [A3: servono anche 3 misure]
   ```
2. **Mappa errori/recupero (per capacità):** conto per ora usato come conto per test → nessun recupero → il lettore
   crede a un vantaggio di costo (A1, GAP). Verdetto su fonte ambigua → nessun recupero (A2, GAP).
3. **Sicurezza:** nessun dato personale, nessun segreto; i link sono pubblici. Nessun rilievo.
4. **Casi limite dei dati:** il caso limite che manca è "test piccolo su emulatore diviso a blocchi" (A1).
5. **Qualità:** il documento è chiaro e onesto sui limiti delle fonti (dice che lo strumento riassume). Rilievi M1-M3, B1.
6. **Prove:** i conti hanno il secondo modo (awk) e tornano; manca il conto per test (A1).
7. **Prestazioni:** non pertinente (documento). Nessun rilievo.
8. **Osservabilità:** non pertinente. Nessun rilievo.
9. **Rilascio:** non pertinente; nessun commit fatto da questa revisione.
10. **Futuro:** reversibilità 5/5 (è un documento). Debito: il verdetto A2 potrebbe essere ripreso in altri file come
    "provato".
11. **Design/UI:** SKIPPED (nessuna interfaccia).

## Registri

| Capacità | Modo di rottura | Recupero? | Prova? | Chi vede | Esito |
|---|---|---|---|---|---|
| Giudizio "costo a nostro favore" | per ora invece che per test | N | N (ora sì: /tmp/gs1) | Mirco, decisione sbagliata | **CRITICAL GAP** → A1 |
| Verdetto Etched | fonte ambigua letta come certa | N | N | Mirco | **CRITICAL GAP** → A2 |
| "Una sola misura" | contraddizione interna | N | N | Mirco | **WARNING** → A3 |

**NOT in scope:** nuove ricerche web oltre il controllo delle fonti; prezzi di ZeBu Cloud / Palladium Cloud (da
cercare, REVISIONE.md S3).
**Già esistente:** MERCATO.md §6-7, ANALISI.md §1 punto 3, PREZZI.md §2.3.
**Delta verso l'ideale:** manca il confronto per test contro l'affitto dell'emulatore.

## GSTACK REVIEW REPORT

| Review | Trigger | Why | Runs | Status | Findings |
|--------|---------|-----|------|--------|----------|
| CEO Review | `/plan-ceo-review` | Scope & strategy | 1 | ISSUES OPEN (non registrato: log vietati) | mode: HOLD_SCOPE, 3 ALTO, 3 MEDIO, 1 BASSO |
| Outside Review | Codex | Independent 2nd opinion | 0 | non lanciato (vietato dal compito) | nessuna revisione esterna completata |
| Eng Review | `/review` | Architecture & tests | 1 | vedi `02-review.md` | — |

- **OUTSIDE COVERAGE:** Codex: non lanciato per istruzione; copertura esterna mancante.
- **VERDICT:** NON PULITO (0 CRITICO, 3 ALTO). Decisioni prese da Claude, da rivedere.

**UNRESOLVED DECISIONS:**
- A1, A2, A3, M1, M2, M3, B1: correzioni proposte, non applicate (il compito vieta di modificare EMULATORI.md)
