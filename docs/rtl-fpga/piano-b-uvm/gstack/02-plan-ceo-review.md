# plan-ceo-review (HOLD SCOPE) del "Piano B UVM anticipato" in PIANO-v4 (commit 2dbad82, 19/12/2026)

Bersaglio (fisso, nominato da chi ha chiesto la revisione): il commit `2dbad82` su `docs/rtl-fpga/PIANO-v4.md`
(nota della sezione 2, tabella 3, margini della sezione 4, fase 5: P0, P1, U5c, paragrafo "Piano B (UVM),
anticipato", fase 5b: P2, sezione 9 voce 10) e i file `lab/rtl-fpga/piano-b-uvm/`. Copia invariata della parte
cambiata: appendice A di `01-plan-eng-review.md` (stessa cartella). Decisione di partenza, non in discussione: Mirco,
19/12/2026, "Sì, anticiparlo".

## Cosa ha verificato / cosa NON ha verificato

- **Verificato:** tutto quello che è nella sezione omonima di `01-plan-eng-review.md` (margini rifatti in due modi
  su una copia in `/tmp/gp1/`, P0 rifatto con `pyslang==9.1.0`, P1 provato con due librerie, convertitore FNX-IR
  provato sul reset attivo basso, rete verso AMD chiusa, fonti AMD/AWS/Altair lette oggi, gruppo C1 ricontato).
  In più, per questa revisione: la riga "cosa vendiamo e a chi" del piano (§2, r. 36-38) contro i numeri citati nel
  Piano B (r. 517-518); `MERCATO.md` "Scostamento dal piano, voluto" (r. 15-21) e §7 punti 1-3 (r. 353-372); la
  sezione 9 voce 8 (decisione sulla riga) e voce 10 (sì per P2 e P3); la regola "Calcoli e mercato" di `CLAUDE.md`.
- **NON verificato:** quante aziende del gruppo C1 hanno chip con reset asincrono attivo basso (provato solo per
  OpenTitan, il banco che motiva il Piano B); quanto costa una licenza o un account per P3 (prezzi non pubblici,
  `MERCATO.md` r. 39); se i contratti di licenza di VCS, Xcelium o Questa permettono l'uso sull'host di una f2 nel
  conto del cliente (termini non pubblici).

## Skill e modo

- gstack `plan-ceo-review` 1.0.0 (in `~/.claude/skills/gstack`, non modificata). `gstack-skill-start` con
  `GSTACK_SESSION_KIND=spawned`: SKILL_START_PROTO 1, TELEMETRY off; blocco "spawned-session" seguito (nessuna
  AskUserQuestion, raccomandazione a ogni punto, "deciso da Claude, da rivedere"; nessun consenso, nessuna
  configurazione cambiata).
- Step 0 della piattaforma: ramo base non letto con `gh` (nessuna PR, niente rete verso GitHub per questo); base =
  `origin/claude/agenti` locale = `2dbad82`.
- Audit di sistema: `git log -30` (ultimi lavori: mercato, prova licenza Vivado, ISA v2); nessuno `stash`; file più
  toccati negli ultimi 7 giorni: `REGISTRO-GSTACK.md`, `converti.py`, `FNX-IR.md`, `PIANO-v4.md`; nessun TODO/FIXME
  nei file del bersaglio; il repo non ha `TODOS.md`. Design doc: "No design doc found". Offerta di `/office-hours`:
  saltata (spawned). Brain context: digest vuoti (freddi). Learnings: `CROSS_PROJECT: unset`, domanda non fatta
  (cambierebbe la configurazione, vietato dal compito; deciso da Claude, da rivedere); nessun learning.
- Ricerca: Aside non installato (`NEEDS_ASIDE`); WebSearch/WebFetch. Paesaggio **[Layer 1]**: la strada "banco nel
  simulatore, chip su un acceleratore" è la "simulation acceleration" degli emulatori; quando il banco diventa il
  collo di bottiglia l'industria passa a transazioni (SCE-MI; es. DVCon, "Efficient SCE-MI Usage to Accelerate TBA
  Performance"). Il piano lo sa già (fase 5, "strada a transazioni ... 80-160 h", r. 539-541): nessun rilievo.
- **Modo: HOLD SCOPE** (scelto da chi ha chiesto la revisione: "deciso da Claude, da rivedere"). Helper:
  `gstack-ceo-mode-handoff "HOLD SCOPE" --decisions "none"` → "Mode: HOLD SCOPE; approved decisions: none."
  Applicazione: nessuna aggiunta proposta; si cercano buchi, errori e casi limite dentro lo scope deciso da Mirco.
  Perché HOLD e non SELECTIVE: il commit esegue una decisione già presa con 3-6 h a 0 € e due prove con il sì; il
  rischio è che non funzioni come scritto, non che sia piccolo. No new approach decision was needed.
- File scritti: solo questo rapporto. CEO plan (0H): saltato dal modo. Compiti JSONL, registro delle revisioni e
  delle decisioni di gstack: **non salvati** (il compito vieta altri file), riportati qui.

## Step 0

### 0A. Premessa

Problema vero: il gruppo che usa UVM con un simulatore a pagamento non può usare il prodotto, perché un banco UVM
vero (OpenTitan) non compila con Verilator (MISURATO, 18/12). Risultato voluto: che il guscio, quando nasce, giri
anche dentro il simulatore del cliente, così il cliente tiene banco e licenza. Il piano attacca il problema
direttamente (guscio standard, P0, P1), non un sostituto. Costo del non fare nulla: un guscio legato a Verilator
(`$c`, `verilated.h`) da rifare dopo, con il cliente già davanti. Il commit costa 3-6 h nel margine: la premessa
regge. **Ma** (rilievo C1) per il banco che motiva il Piano B il guscio da solo non basta: il chip di quel banco non
entra nel motore di oggi.

### 0B. Cosa c'è già

Riuso: `mercato/uvm/*.sh` (U5c), `guscio-slang/prova.py` (P0), `svdpi.h` (P1), xsim nell'AMI AWS già pagata nel
piano (P2 voce B), `ordine-uvm/margine.*` (base del conto). Nessuna ricostruzione.

Righe di realtà (`gstack-plan-reality rows --phase ceo`, livello 1):

| Premessa | Ricevuta | Esito |
|---|---|---|
| un banco UVM vero scritto per VCS non compila con Verilator | `RISULTATI-UVM.md` (29/26/3 errori, rifatta da zero) | vero |
| C1 = "aziende con UVM e simulatore a pagamento", 83 su 280 | `gruppi-per-azienda.csv`: 19 con tutti e due, 62 solo UVM, 2 solo simulatore | falso nella forma (C2) |
| Verilator: 18 aziende | `MERCATO.md` r. 43 | vero |
| sulla riga del piano: da 1 a 4 aziende | `MERCATO.md` r. 15-21 | vero |
| il guscio "nasce già adatto al simulatore del cliente" | P0, P1 provati; ma il chip OpenTitan non passa il convertitore (reset attivo basso) | vero per il guscio, non per il banco che motiva il Piano B (C1) |
| U5c "con il Verilator del momento" | `installa.sh` r. 47-48: 5.054 fissato | ripete il 18/12 (C4) |
| P2: limiti di BASIC e licenza dell'AMI da leggere | UG973 (50 K istanze), guida F2 (XSIM di serie, licenza nell'AMI) | già nelle fonti (C5) |
| DSim gratuito finito il 1/9/2026 | forum Altair 66837 | vero |

- `REALITY: premise-table finding 8 premesse; C1 vale per il guscio ma non per il banco che motiva il Piano B; C2, C4, C5; unverified=3 (reset attivo basso nel resto di C1; prezzo di P3; licenza su host f2) docs/rtl-fpga/PIANO-v4.md:520`
- `REALITY: already-done pass origin/claude/agenti = 2dbad82; MERCATO.md §7 punto 1 aggiornato al "deciso il 19/12" docs/rtl-fpga/mercato/MERCATO.md:356`
- `REALITY: surface-check pass -sv_lib e -L uvm (UG900); nm -D --undefined-only e prova.py provati oggi lab/rtl-fpga/mercato/guscio-slang/prova.py:17`
- `REALITY: binding-decisions pass "Sì, anticiparlo" (Mirco 19/12) e ordine UVM poi cocotb (17/12) rispettati; la riga del §2 resta, cambiarla è di Mirco (sezione 9 voce 8) docs/rtl-fpga/PIANO-v4.md:49`
- `REALITY: numbers finding margine identico in due modi; C1 descritto male (19+62+2); costo di P2 voce B non scritto (3,63-7,25 €) docs/rtl-fpga/PIANO-v4.md:518`
- `REALITY: deferred-asks pass nessuna issue collegata; la richiesta di Mirco (guscio pronto per il simulatore del cliente) è coperta da P0 e P1 docs/rtl-fpga/PIANO-v4.md:520`
- `REALITY: pr-count pass nessuna PR; lavoro di documento sul ramo claude/agenti, commit 2dbad82`
- `PLAN_REALITY: phase=ceo rows=7/7 missing=none unverified=3 verdict=complete`

### 0C. Stato ideale

```
  OGGI (19/12)                       QUESTO PIANO                             IDEALE A 12 MESI
  guscio non esiste; banco UVM  ---> guscio standard (P0, P1) e collaudo ---> clienti C con banco UVM e simulatore
  vero non compila in Verilator      su OpenTitan (U5c); prova xsim (P2)       loro, chip sulle FPGA, S_c misurato;
  (MISURATO); S_c non misurato       e simulatore a pagamento (P3) con un sì   chip con reset asincrono e più clock
                                                                              (N5) supportati
```
Il piano va verso l'ideale; il pezzo che manca nel collegamento è N5 per i chip come quello di OpenTitan (C1).

### 0D-0E. Alternative e modo

Nessuna scelta di strada richiesta (la strada è decisa da Mirco). Modo: HOLD SCOPE (sopra).

### 0G. Analisi HOLD SCOPE

1. Complessità: 8 file nel commit, 0 classi o servizi; 4 sono dati e uscite del conto. Nessun pezzo da togliere: il
   secondo modo del conto è chiesto dalle regole del progetto.
2. Minimo per lo scopo: P0 + P1 (2-4 h). U5c (1-2 h) è utile solo se cambia il Verilator (C4). P2 e P3 sono fuori
   dal margine e con un sì: corretto.
3. Invarianti e criteri: "il guscio passa G4 solo con 0 errori e 0 funzioni sconosciute" (P0) e "nessun simbolo di
   Verilator" (P1): provabili, provati oggi su esempi. Riparazioni necessarie per rispettarli: nessuna. Riparazioni
   necessarie perché P3 serva: C1.
Nessun rinvio proposto (nessuna voce dello scope deciso da mandare in `TODOS.md`).

### 0I. Interrogatorio nel tempo (per chi farà la fase 5)

```
  ORA 1 (basi):        il lato C del guscio usa solo svdpi.h (P1); slang a versione fissa in una cartella isolata (P0)
  ORE 2-3 (logica):    quale banco per P3? OpenTitan non entra senza N5 (C1); scegliere un banco di U5 il cui chip passa
                       il convertitore
  ORE 4-5 (insieme):   P2: account AMD + rete (voce A) o AMI AWS già usata nella 3a/3 (voce B, 3,63-7,25 €); limite
                       BASIC 50 K istanze (C5)
  ORE 6+ (prove):      S_c: stessa corsa con e senza guscio nel simulatore a pagamento; tempi al fronte (G3) da
                       confrontare con Verilator, cosa che solo P2/P3 provano
```
Sforzo: correzioni del piano ~1 h umano / ~15 min CC; nessun blocco di fattibilità oltre C1.

## Sezione 1. Architettura

Scope corrente: modo HOLD SCOPE; righe approvate: nessuna di scope; accettato: P0, P1, U5c (fase 5), P2 (5b), P3 (a
parte), come nel commit; nessun rinvio, nessun rifiuto; rimedi in attesa: C1-C7.

```
                        cliente C (UVM + VCS/Xcelium/Questa, sua licenza)
                                   │ banco UVM così com'è
                                   ▼
   ┌───────────── simulatore del cliente ─────────────┐
   │  banco UVM ──porte── guscio .sv (P0: standard)   │
   │                        │ DPI-C, -sv_lib (P1: svdpi.h)
   └────────────────────────┼─────────────────────────┘
                            ▼
                     libmotore.so ── modello C++ (fase 5) / FPGA f2 (C6)
                            ▲
           chip del cliente ── convertitore FNX-IR v0 ──X── reset asincrono attivo basso, più clock → serve N5 (C1)
```

- **C1 — ALTO (prova: esperimento e fonte).** `PIANO-v4.md` r. 516-521 motiva il Piano B con il banco di OpenTitan
  e dice che con P0, P1 e U5c "il guscio nasce già adatto al simulatore del cliente"; r. 476 e 528 fanno del banco di
  U5c il primo banco di P2/P3. Ma il chip di quel banco usa `negedge rst_ni` (`uart_core.sv` 9 volte, `uart_rx.sv` 2,
  `uart_tx.sv` 2, `uart_reg_top.sv` 1) e FNX-IR v0 rifiuta il reset asincrono attivo basso (FNX-IR §5 r. 128-129;
  provato oggi: il convertitore esce con 2, "attivo basso ... non supportato in v0"; con reset attivo alto esce con 0).
  Quindi, per il caso che motiva il Piano B, arrivare al cliente C chiede Piano B **e** N5 ("più clock e reset
  asincrono", 8,5-11,5 g, sì di Mirco, sezione 9 voce 9), e il piano non lo dice né nella tabella 3 (r. 77) né nel
  paragrafo del Piano B. Danno: la prima prova pagata (P3) fallirebbe sul primo banco per un motivo noto oggi, e la
  promessa "il cliente tiene il suo banco UVM" vale solo per chip senza reset attivo basso finché N5 non c'è.
  **Rimedio raccomandato (deciso da Claude, da rivedere):** scrivere nel paragrafo del Piano B e nella tabella 3 che
  per chip come quello di OpenTitan serve anche N5 (o una voce più piccola del convertitore per il solo reset attivo
  basso preso da una porta, da stimare e da chiedere a Mirco: lavoro nuovo); P3 parte su un banco di U5 il cui chip
  passa il convertitore; il banco di U5c entra in P3 dopo N5.
- Accoppiamento nuovo: il guscio dipende solo da `svdpi.h` (meno accoppiamento di prima, buono). Punto unico di
  guasto: `libmotore.so` caricata dal simulatore del cliente (ABI, P2/P3). Scala: non cambia. Sicurezza: vedi
  sezione 3. Ritiro: il commit è solo testo e conti, `git revert` in 1 minuto.
- Valore degli artefatti: `margine.py`/`margine.awk` servono la regola "ogni calcolo in due modi" e cambiano una
  decisione (rimedio del margine): hanno un uso.

## Sezione 2. Mappa errori e rimedi (a livello di capacità)

```
  CAPACITÀ                    | COSA PUÒ ANDARE STORTO                      | CLASSE
  ----------------------------|---------------------------------------------|---------------------------
  P0 controllo slang          | costrutto di Verilator che non è `$...`     | non visto da slang
                              | file senza moduli / nessun file             | uscita 2 (prova.py)
  P1 lato C standard          | include di verilated.h                      | simbolo indefinito (nm)
                              | ABI C++ diversa nel simulatore del cliente  | errore al caricamento -sv_lib
  U5c collaudo                | stesso Verilator 5.054                      | nessun errore, nessuna notizia (C4)
                              | chip non convertibile (reset attivo basso)  | uscita 2 del convertitore (C1)
  P2 xsim                     | sopra 50 K istanze in BASIC                 | limite di licenza (C5)
                              | rete AMD chiusa / account mancante          | 403 dal proxy (provato)
  P3 simulatore a pagamento   | licenza non permessa sull'host f2           | termini del venditore (C7)

  CLASSE                      | GESTITA? | RIMEDIO                                  | CHI LO VEDE
  ----------------------------|----------|------------------------------------------|-----------------------
  non visto da slang          | N ← GAP  | P2/P3 come rete di sicurezza             | errore del simulatore
  uscita 2 prova.py           | S        | messaggio "nessun file"                  | chi lancia
  simbolo indefinito          | S        | G4 non passa                             | chi lancia
  errore -sv_lib              | S        | si vede in P2/P3                         | messaggio del simulatore
  nessuna notizia (U5c)       | N ← GAP  | C4: Verilator nuovo a versione fissa     | silenzioso: "fallisce come prima"
  uscita 2 convertitore       | S        | C1: N5 prima del banco UART              | messaggio chiaro
  limite 50 K istanze         | N ← GAP  | C5: contare le istanze in P2             | errore di licenza
  403 / account               | S        | sì di Mirco (sezione 9 voce 10)          | Mirco
  termini della licenza       | N ← GAP  | C7: dire che P3 non lo verifica          | cliente
```
Lacune: 4; nessuna silenziosa che dia un risultato sbagliato (U5c dà un risultato vero ma inutile).

## Sezione 3. Sicurezza e minacce

Danni concreti possibili: (a) creare un account AMD e aprire la rete verso AMD (P2 voce A) — è "creare account" e
"cambiare impostazioni", casi 2 di "Autorizzazione": il piano chiede il sì (sezione 9 voce 10). Probabilità bassa,
impatto basso, mitigato. (b) Spesa (P2 voce B, P3): sì di Mirco, mitigato; il costo di P2 voce B non è scritto (C6).
(c) Licenza di un simulatore usata fuori dai termini: P3 con licenza o account di prova presi da Mirco; termini non
pubblici: impatto medio (account), mitigato solo dal sì con il costo davanti; va scritto che i termini si leggono prima
(rientra in C7). Nessun segreto, nessun dato di clienti. Nessun rilievo nuovo oltre C6 e C7.

## Sezione 4. Flussi di dati e casi limite

```
  banco UVM ─ingressi─► guscio ─DPI─► libmotore ─uscite─► guscio ─► banco
     │ nil: banco senza clock unico   → fuori supporto (FNX-IR un clock), messaggio (N5)
     │ vuoto: chip senza porte        → guscio vuoto, P0 passa: caso innocuo
     │ errore: chip con reset attivo basso → convertitore esce con 2 (C1)
     │ stato vecchio: uscite lette prima del fronte → G3 (fotografia) o piano B di G3 (solo al fronte)
     └ ordine delle chiamate DPI nello stesso istante in un altro simulatore → NON VERIFICATO, solo P2/P3
```
Interazioni utente: nessuna interfaccia. Nessun rilievo nuovo oltre C1.

## Sezione 5. Qualità

`margine.py` e `margine.awk`: intestazione "cosa conta", uso, dati in un file separato per il secondo modo; uscite
salvate; rifatti oggi, uguali. `prova.py`: conta l'avviso giusto (`unknown-sys-name`), esce con 1/2. Rilievi di testo
(dal rapporto eng, stessi fatti): "così come sono" contro "con il guscio" (E6) e posto di P0/P1/U5c nell'ordine (E8):
BASSI, non ripetuti come rilievi CEO.

## Sezione 6. Prove

Diagramma delle cose nuove e delle prove: vedi `01-plan-eng-review.md`, sezione 3 (4 strade su 8 provate; gap: non
standard che non è `$...`, caricamento reale con `-sv_lib`, Verilator più nuovo, banco sul guscio). Prova da venerdì
alle 2 di notte: P3 su un banco di U5 che passa il convertitore, con stesso esito e stessa copertura con e senza
guscio. Prova di un QA ostile: un guscio che usa `$c32` o una funzione `$...` di Verilator dentro un `ifdef` — P0 lo
vede solo se il file è letto senza la definizione `VERILATOR` (da scrivere in P0: deciso da Claude, da rivedere, è
parte di E8/R9 dell'altro rapporto). Prova di caos: libreria del guscio caricata due volte (`-sv_lib` e collegamento)
— NON VERIFICATO, si vede in P2.

## Sezione 7. Prestazioni

Margine (rifatto in due modi): caso basso restano 4,25 g; caso alto −1,62 g senza rimedio, 0,25-0,67 g con il
rimedio; al ritmo della fase 2 37,6-61,4 g contro 13,5 (la fine si sposta, come già prima del commit). Il commit pesa
3-6 h. S_c non misurato (P3). Nessun rilievo nuovo.

## Sezione 8. Osservabilità

`prova.py` stampa tutte le diagnostiche senza tagli; `esegui.sh` salva i riassunti degli errori in `log/`; P1 è un
comando con un'uscita leggibile. Per P2/P3: scrivere in un `RISULTATI.md` comando, versione del simulatore, numero di
istanze (C5) ed esito, come per le altre prove. Nessun rilievo nuovo.

## Sezione 9. Rilascio

Nessuna migrazione. Ordine: P1 dentro G1-G2, P0 a G4 (e su G0, E8), U5c accanto a U0, P2 dopo la prova finale, P3
con il sì. Ritiro: `git revert 2dbad82`. Nessun rilievo nuovo.

## Sezione 10. Traiettoria

Debito nuovo: nessuno (il guscio standard toglie debito). Reversibilità: 5/5. Dipendenza di percorso: il guscio
standard rende più facile, non più difficile, ogni simulatore. Fra 12 mesi un ingegnere nuovo capisce P0-P3 dalla
tabella. Unico debito di conoscenza: il legame Piano B ↔ N5 non scritto (C1).

## Sezione 11. Design e UX

SKIPPED (no UI scope).

## Rilievi CEO (con prova e voto)

| ID | Voto | Prova | Rimedio raccomandato (deciso da Claude, da rivedere) |
|---|---|---|---|
| C1 | ALTO | convertitore su reset attivo basso → uscita 2; UART OpenTitan `negedge rst_ni` (14 volte in 4 file); FNX-IR §5 r. 128-129; PIANO r. 476, 516-521, 528 | scrivere che per chip come OpenTitan serve anche N5 (o voce piccola da stimare e chiedere); P3 parte su un banco di U5 il cui chip passa il convertitore |
| C2 | MEDIO | `gruppi-per-azienda.csv`: C1 = 83 = 19 (UVM e simulatore) + 62 (solo UVM) + 2 (solo simulatore), contato in awk e Python; `MERCATO.md` r. 46 "UVM o un simulatore a pagamento"; PIANO r. 517-518 dice "UVM e simulatore a pagamento" | correggere la frase: "83 che nominano UVM o un simulatore a pagamento senza Verilator; 21 nominano un simulatore a pagamento, per le altre 62 è probabile ma non scritto" |
| C4 | MEDIO | `installa.sh` r. 47-48 (v5.054 e hash); `RISULTATI-UVM.md` r. 56 (rifatta da zero, stessi conteggi) | U5c prova anche l'ultimo Verilator a versione fissa, o la riga dice che è una ripetizione |
| C5 | MEDIO | UG973: "XSIM Simulation: Limited (50 K instance max)", "Features not listed are available in all tiers"; guida F2: "XSIM by default", AMI con "Vivado tools and license"; PIANO r. 342, 369, 524-527 | scrivere i due fatti (RIPORTATO) e la domanda che resta (istanze sotto 50 K; licenza dell'AMI su m7i) |
| C3 | BASSO | `CLAUDE.md` "Ogni numero fuori da quella riga si butta"; riga del §2 (r. 36-38: startup che usano Verilator); PIANO r. 517-518 usa il gruppo C1, fuori dalla riga; la nota del §2 (r. 47-49) lo dichiara | nel paragrafo del Piano B dire che il numero è fuori dalla riga del §2 e serve solo come motivo della decisione di Mirco; il motivo tecnico (OpenTitan non compila, MISURATO) basta da solo |
| C6 | BASSO | PIANO r. 527 "ore a pagamento" senza cifra; sezione 7 r. 597-600 senza la voce; conto: 0,8064 $/h ÷ 1,0855 × 1,22 × 4-8 h = 3,63-7,25 € (Python e awk), tetto 5,99-11,96 € | scrivere il costo e aggiungere la voce alla sezione 7 |
| C7 | BASSO | PIANO r. 528-532: P3 "una volta ... sul banco di U5c e su un banco di U5" non gira sull'host f2 né con il server delle licenze del cliente, ma r. 532 dice "si verifica con P3" | dire cosa P3 non verifica, e che i termini della licenza si leggono prima di P3 |

Corrispondenza con il rapporto eng: C1 = E1, C2 = E5, C4 = E2, C5 = E3, C6 = E4, C7 = E7; C3 è solo qui.
Totale CEO: **CRITICO 0, ALTO 1, MEDIO 3, BASSO 3.** Esito della skill: **NON PULITO** (1 ALTO provato: C1).

## Voce esterna (Outside Voice)

Preflight: `CODEX_MODE: not_installed`. Native fallback: lo strumento Agent (tipo Plan) non c'è in questa istanza.
"Outside voice unavailable: Plan agent type not offered; codex not installed. Fix: lanciare il revisore esterno
(altra istanza di Claude, solo file e domanda) dalla sessione principale. Continuing to planning decisions and
Approval readiness. (OUTSIDE_VOICE_UNAVAILABLE)". Registro (non salvato):
`{"skill":"codex-plan-review","status":"unavailable","source":"none","host":"claude","outside_provider":"codex","outside_status":"unavailable","unavailable_reason":"Plan agent type not offered; codex not installed","phase":"plan-review","commit":"2dbad82"}`.

## TODO

In HOLD SCOPE nessun TODO: i rimedi sono correzioni dello scope accettato, non lavori rimandati. Il repo non ha
`TODOS.md`. (N5 esiste già come voce del piano, sezione 11, con il suo sì.)

## Decision ledger

| ID e padrone | Contratto e prova | Attuale | Proposto | Stato | Approvazione esatta e scope |
|---|---|---|---|---|---|
| MODE (Step 0E) | compito del chiamante | — | HOLD SCOPE | approvato | "modo HOLD SCOPE (deciso da Claude, da rivedere)" nel compito |
| C1 (Sez. 1, piano fase 5) | vedi tabella | P3 sul banco di U5c senza N5 | dipendenza N5 scritta; P3 prima su un banco di U5 convertibile | approvato (auto, spawned) | solo testo del piano; nessun lavoro N5 avviato (chiede il sì) |
| C2 (0B, numeri) | vedi tabella | "UVM e simulatore a pagamento, 83" | "UVM o ..., 83 = 19 + 62 + 2" | approvato (auto) | solo la frase r. 517-518 |
| C3 (0A, riga di vendita) | vedi tabella | numero fuori riga senza nota | nota "fuori dalla riga del §2" | approvato (auto) | solo la frase; la riga resta (decide Mirco) |
| C4 (0B) | vedi tabella | Verilator 5.054 | ultimo Verilator a versione fissa, o "ripetizione" | approvato (auto) | riga U5c |
| C5 (Sez. 1) | vedi tabella | due domande aperte | fatti RIPORTATI + domanda che resta | approvato (auto) | P2 voce A e B |
| C6 (Sez. 3) | vedi tabella | costo assente | 3,63-7,25 € (tetto 5,99-11,96 €) | approvato (auto) | P2 voce B e sezione 7 |
| C7 (Sez. 2) | vedi tabella | "si verifica con P3" | cosa P3 non verifica | approvato (auto) | frase r. 531-532 |

Nessuna scelta rientra nei casi 1-5 di "Autorizzazione" (nessuna spesa, nessun lavoro nuovo avviato, nessun cambio
fuori dal progetto). Approval readiness: PASS (MODE, C1-C7, ciascuna con l'auto-decisione della sessione spawned o
l'istruzione del compito; nessuna applicata al piano da questa istanza).

## NOT in scope

- Cambiare la riga "cosa vendiamo e a chi" (decisione di Mirco, sezione 9 voce 8): non toccata.
- Stimare o avviare N5 (o la sola parte del reset attivo basso): lavoro nuovo, sì di Mirco.
- CORE-V-VERIF come secondo banco (`MERCATO.md` §8): non nel commit (HOLD).
- La strada "a transazioni" (SCE-MI): già nel piano come dopo la fase 6.

## What already exists

Vedi 0B: script UVM, `prova.py`, `svdpi.h`, xsim nell'AMI, conti del margine del 17/12. Tutti riusati.

## Dream state delta

Dopo questo piano (con C1 corretto): guscio standard provato a 0 €, un simulatore non Verilator provato (P2), uno a
pagamento (P3) con S_c. Manca ancora verso l'ideale: N5 (reset asincrono e più clock), la licenza sull'host f2, e
banchi dei clienti veri.

## Error & Rescue Registry

Tabella della sezione 2 (9 righe di capacità, 4 lacune; padrone della verifica: il thread della fase 5 per P0, P1,
U5c; Mirco con il sì per P2 e P3).

## Failure Modes Registry

```
  CAPACITÀ   | GUASTO                         | RIMEDIO? | PROVA? | CHI LO VEDE        | REGISTRATO?
  -----------|--------------------------------|----------|--------|--------------------|------------
  P0         | non standard che non è `$...`  | N        | N      | errore in P2/P3    | sì (log del simulatore)
  P1         | ABI al caricamento             | S        | N      | errore -sv_lib     | sì
  U5c        | stesso Verilator               | N        | S      | "fallisce come prima" | sì (log/)
  U5c / P3   | chip con reset attivo basso    | S        | S      | messaggio del convertitore | sì
  P2         | sopra 50 K istanze             | N        | N      | errore di licenza  | sì
  P3         | termini della licenza          | N        | N      | cliente            | no
```
CRITICAL GAP (rimedio N, prova N, silenzioso): **0**.

## Diagrammi prodotti

Architettura (sezione 1), flusso con i rami d'ombra (sezione 4), mappa errori (sezione 2), stato ideale (0C), ore
(0I). Macchina a stati, rilascio e ritiro: non applicabili (documento; ritiro = `git revert`). Diagrammi vecchi nei
file toccati: `PIANO-v4.md` non ha diagrammi ASCII nella fase 5; nessuno da aggiornare.

## Implementation Tasks

Compiti non salvati in JSONL (vietato dal compito). Stessi compiti T1-T6 di `01-plan-eng-review.md`, più:

- [ ] **T7 (P3, umano: ~10 min / CC: ~2 min)** — PIANO-v4 — nel paragrafo del Piano B, nota "numero fuori dalla
  riga del §2, motivo della decisione di Mirco" (C3)
  - Files: `docs/rtl-fpga/PIANO-v4.md`
  - Verify: rileggere r. 516-521 contro r. 36-38 e r. 47-49

## Completion Summary

```
  +====================================================================+
  |            MEGA PLAN REVIEW — COMPLETION SUMMARY                   |
  +====================================================================+
  | Mode selected        | HOLD SCOPE (deciso da Claude, da rivedere)  |
  | System Audit         | ramo pulito, 2dbad82 = remoto; no TODOS.md  |
  | Step 0               | HOLD; premessa regge; C1 dal 0A/0B          |
  | Section 1  (Arch)    | 2 issues found (C1, C5)                     |
  | Section 2  (Errors)  | 9 error paths mapped, 4 GAPS                |
  | Section 3  (Security)| 1 issues found (C6), 0 High severity        |
  | Section 4  (Data/UX) | 5 edge cases mapped, 1 unhandled (C1)       |
  | Section 5  (Quality) | 0 issues found (E6, E8 nel rapporto eng)    |
  | Section 6  (Tests)   | Diagram produced (in 01), 4 gaps            |
  | Section 7  (Perf)    | 0 issues found                              |
  | Section 8  (Observ)  | 0 gaps found                                |
  | Section 9  (Deploy)  | 0 risks flagged                             |
  | Section 10 (Future)  | Reversibility: 5/5, debt items: 0           |
  | Section 11 (Design)  | SKIPPED (no UI scope)                       |
  +--------------------------------------------------------------------+
  | NOT in scope         | written (4 items)                           |
  | What already exists  | written                                     |
  | Dream state delta    | written                                     |
  | Error/rescue registry| 9 rows, 0 CRITICAL GAPS                     |
  | Failure modes        | 6 total, 0 CRITICAL GAPS                    |
  | TODOS.md updates     | 0 items proposed                            |
  | Scope proposals      | 0 proposed, 0 accepted (HOLD)               |
  | CEO plan             | skipped by mode                             |
  | Outside voice        | codex not installed; native unavailable     |
  | Lake Score           | N/A                                         |
  | Diagrams produced    | 5 (architettura, flusso, errori, ideale, ore) |
  | Stale diagrams found | 0                                           |
  | Unresolved decisions | 0                                           |
  | Reality rows         | 7/7 rows (PLAN_REALITY), 3 unverified       |
  +====================================================================+
```
Rilievi del progetto: CRITICO 0, ALTO 1 (C1), MEDIO 3 (C2, C4, C5), BASSO 3 (C3, C6, C7). C2 e C3 nascono in 0B/0A,
C4 in 0B, C7 in sezione 2: non tutti stanno nelle righe delle sezioni qui sopra.

## Unresolved Decisions

Nessuna (tutte auto-decise, da rivedere). Aperto fuori dalle decisioni: il revisore esterno, da lanciare dalla
sessione principale.

## GSTACK REVIEW REPORT

| Review | Trigger | Why | Runs | Status | Findings |
|--------|---------|-----|------|--------|----------|
| CEO Review | `/plan-ceo-review` | Scope & strategy | 1 (non salvato nel registro di gstack) | ISSUES OPEN | mode: HOLD_SCOPE, 0 critical gaps (rilievi del progetto: CRITICO 0, ALTO 1, MEDIO 3, BASSO 3) |
| Outside Review | codex non installato; native fallback (Plan) non offerto | Independent 2nd opinion | 0 | unavailable | Plan agent type not offered; no completed external review |
| Eng Review | `/plan-eng-review` | Architecture & tests (required) | 1 (non salvato; `01-plan-eng-review.md`) | ISSUES OPEN | 11 issues, 0 critical gaps |
| Design Review | `/plan-design-review` | UI/UX gaps | 0 | — | nessuna interfaccia |
| DX Review | `/plan-devex-review` | Developer experience gaps | 0 | — | — |

- **OUTSIDE COVERAGE:** codex, plan-review (CEO e eng), unavailable in tutte e due: Codex non installato, Agent di
  tipo Plan non offerto a questa istanza. Il revisore esterno va lanciato dalla sessione principale.
- **VERDICT:** nessuna revisione CLEAR. CEO: NON PULITO (1 ALTO provato: C1). eng review required.

NO UNRESOLVED DECISIONS
