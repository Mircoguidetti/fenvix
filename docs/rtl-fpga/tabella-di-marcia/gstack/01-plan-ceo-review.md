# plan-ceo-review (HOLD SCOPE) su TABELLA-DI-MARCIA.md, 24/12/2026

**Esito: NON PULITO. 0 CRITICO, 2 ALTO, 3 MEDIO, 0 BASSO.** L'obiettivo 5,5× non è in discussione.

Skill letta da `garrytan/gstack/plan-ceo-review`. gstack non è installato: saltati script, registri, telemetria e domande; nessun altro agente lanciato, quindi **manca il revisore esterno** (lo lancia chi coordina). Le correzioni sono raccomandazioni, non applicate.
Sigle: TM = `TABELLA-DI-MARCIA.md`, P4 = `PIANO-v4.md`, W = `lab/rtl-fpga/tabella-di-marcia/works.csv`.

## Rilievi

### A1. ALTO. Il numero della tappa 6 chiede un programma vero, ma nessun lavoro prima della tappa 6 lo rende possibile
- TM r. 51: lr10 "acceso dal reset con un programma vero".
- `lr10-fnxir/RISULTATI-LR10.md` r. 57: il chip convertito è "**senza la memoria del banco di prova**: la memoria esterna e il programma restano fuori"; r. 49: "deve stare nel motore o arrivare dall'host (fase 5)".
- `compilatore-v4/RISULTATI-compilatore-v4.md` r. 22: lr10 "è eseguito da stati e ingressi a caso, non dal reset con un software".
- W r. 19: F2 (il numero) aspetta solo `F1 X1`. Le memorie da file sono D1 (r. 26), che entra solo in D2 e poi in D3, dopo il numero. Nessuna riga di W parla della memoria di lr10.
- Se la memoria la serve l'host a ogni ciclo, si contraddice TM r. 55 ("senza un banco che interviene a ogni ciclo"). Se sta nel motore, il programma di lr10 cambia, e il cancello della tappa 4 (TM r. 23) si fa su un programma diverso da quello misurato.
- TM §7 dice "NON verificato: lr10 con un programma vero", ma non c'è né il lavoro né chi lo fa.

**Correzione:** nella tappa 3 un lavoro in più: memoria di lr10 (64 KiB bastano al programma di Parendi, `n4-memoria/N4-MEMORIA.md` r. 127-137) e programma dentro il motore, provati dal reset contro Verilator. L1, la misura di Verilator (V1) e F2 lo aspettano, e usano lo stesso programma. I giorni sono da stimare. Il solo D1 prima di F2 non sposta il 10/02 (calendario rifatto), ma D1 non nomina lr10.

### A2. ALTO. Si pagano le 30 sintesi senza aver misurato lo scambio fra le 8 FPGA, e il cancello non lo dice
- W r. 14: T1 (30 sintesi) aspetta `L2 V1`. X1 (scambio su 8 FPGA) serve solo a F2. TM r. 13 accetta la quota fino al 30/01, cioè dopo la fine delle 30 sintesi (18/01, `calendar.txt` r. 13).
- P4 r. 148-151 dice il contrario: lo scambio "è il dato mancante più grosso" e si misura "prima di pagare 30 sintesi".
- TM r. 10 elenca le condizioni del 7,8-10,5× (clock, 324 core, revisione) e non mette lo scambio, che è stimato: 2,74 e 6,38 µs (`compilatore-v4/PIANO-lotti-invii.md` r. 77).
- Controesempio, al clock proposto di 177 MHz, invii presto, programma × 1,07 (periodi 2.571 e 3.242 cicli dal log, 693 cicli dentro la macchina, retta fra i due punti; STIMATO):

| Scambio | Volte Verilator |
| --- | --- |
| 6,38 µs | 6,16 |
| 9,0 µs | 5,50 |
| 10 µs | **5,29** |

10 µs è il massimo dell'intervallo di P4 r. 150. Il cancello direbbe sì e la fase da 442 € (tetto 714 €) partirebbe lo stesso.

**Correzione:** aggiungere lo scambio alle condizioni di §1 e il suo massimo al cancello (circa 9,0 µs a 177 MHz, da rifare con i numeri veri). T1 aspetta X1. Se la quota non c'è, decide Mirco con questo rischio scritto accanto ai 442 €. Per non spostare niente la quota serve entro il **30/12**, non il 30/01. Se arriva il 30/01 e si aspetta, il numero va dal 10/02 al 13/03 (calendario rifatto con T1 dopo X1).

### M1. MEDIO. La misura di Verilator è in calendario prima del sì che le serve
W r. 13: V1 parte il giorno 0 (25/12) e dura 2 giorni. TM r. 78: il sì è chiesto "Primi di gennaio". Con il sì il 5/01 V1 finisce al giorno 13, non al 2, e il numero passa **dal 10/02 al 14/02**, il prodotto dal 26/02 al 02/03 (`calendar.py` con V1 = 13).

**Correzione:** chiedere il sì adesso, insieme alla sintesi del 25/12, oppure mettere l'attesa in W. Per non spostare niente V1 deve finire entro il giorno 9,5.

### M2. MEDIO. La macchina per Verilator occupa tutta la quota Standard
La quota approvata è 64 vCPU (`vivado-licenza/RISULTATI.md` r. 113). Una c7i.4xlarge ha 16 vCPU (`docs/memos/rtl-fpga-verifica-14-12.md` r. 86), quindi la c7i.16xlarge ne ha 64. Con una sintesi accesa (m7i.4xlarge, 16 vCPU) fanno 80 > 64: una delle due non parte. TM mette tutte e due nei "primi di gennaio" (r. 78-79) e non lo dice.

**Correzione:** scrivere che la misura si fa quando nessuna sintesi è accesa.

### M3. MEDIO. Il "se va male" della tappa 6 costa, e la tabella dei soldi non lo dice
TM r. 25: "si lavora sul compilatore e si rimisura". P4 r. 591-592: rimisurare costa 15 h di f2.48xlarge, **267,04 €**, nella riserva. P4 r. 868: ogni voce della riserva chiede un sì a parte. In TM §4 (r. 73-85) la voce non c'è, e W r. 19 conta 21 giorni di intoppo senza attesa del sì.

**Correzione:** una riga in §4: "se il numero è sotto 5,5×: sì alla nuova misura, 267 € a giro".

## Audit e Step 0
- **Storia di git e TODO:** non esaminati. Il documento sotto revisione è un piano, non una modifica al codice.
- **0A premessa:** giusta. Mette in fila i lavori verso un numero solo e dice che prima ci sono solo stime.
- **0B cosa c'è già:** riusa P4, i costi e il log del compilatore. Nessun lavoro rifatto.
- **0C a 12 mesi:** oggi stime → con questo piano un numero su FPGA vere → prodotto venduto. La direzione è giusta.
- **0D/0E:** modo HOLD SCOPE, chiesto da chi ha lanciato la revisione. Nessuna aggiunta di ambito: A1 è un requisito già scritto in TM r. 51.
- **0I, cosa sorprenderà chi lavora:** prima ora, manca la memoria di lr10 (A1); al cancello, manca lo scambio (A2); al numero, i soldi per rimisurare (M3).

REALITY (fatte a mano, `PLAN_REALITY` non eseguito):
- premise-table: finding, A2, TM r. 10
- already-done: pass, TM r. 96
- surface-check: finding, A1, TM r. 51
- binding-decisions: finding, A2, P4 r. 148-151
- numbers: pass, `calendar.py`, `calendar.awk` e `clock55.py` rilanciati: uscite identiche ai file salvati; 19,26 € per la c7i rifatti
- deferred-asks: pass, nessuna issue collegata
- pr-count: n/a, nessuna pull request

## Sezioni
1. **Architettura** (dipendenze): A1, A2.
```
oggi:      L2 + V1 --> T1 (30 sintesi) --> T2 --> T3 --> F1 --> F2 = NUMERO
           X1 (scambio) ---------------------------------------^
           D1 (memorie da file) --> D2 --> D3   (dopo il numero)
corretto:  memoria+programma lr10 --> L1 --> L2 --+
           memoria+programma lr10 --> V1 ---------+--> T1 --> ... --> F2
           X1 (o sì di Mirco con il rischio) -----+
```
2. **Errori e rimedi:** tabella sotto; 2 buchi.
3. **Sicurezza:** nessun rilievo. Spese, cose pubbliche e cancellazioni restano a Mirco (TM r. 71-89), come in `CLAUDE.md` r. 35-40.
4. **Flusso dei dati e casi limite:** la quota che arriva tardi è A2, il sì che arriva tardi è M1.
5. **Qualità:** nessun rilievo. I due calcoli del calendario coincidono.
6. **Prove:** ogni tappa ha una prova che la chiude; quella della 6 oggi non si può eseguire (A1).
7. **Prestazioni:** A2; quota di macchine, M2.
8. **Osservabilità:** nessun rilievo. TM §3 dice cosa prova e cosa no ogni momento.
9. **Messa in servizio:** non si applica qui: il lancio è la tappa 8 e parte solo con il numero e il "live" di Mirco (TM r. 27-30).
10. **Lungo termine:** reversibilità 4/5; l'unica parte che non torna indietro sono i soldi delle sintesi (A2).
11. **Design:** saltata, nessuna schermata in questo documento.

| Punto | Cosa va male | Rimedio scritto? | Si vede? |
| --- | --- | --- | --- |
| Programma vero su lr10 | manca la memoria | **no (A1)** | solo alla tappa 6 |
| Scambio lento | sotto 5,5× a clock buono | **no (A2)** | solo dopo le 30 sintesi |
| Clock basso | sotto 5,5× | sì, TM r. 21 e 23 | sì |
| Verilator più veloce | la soglia sale | sì, TM r. 57-58 | sì |
| Numero sotto 5,5× | si rimisura | sì, senza il costo (M3) | sì |

**Fuori ambito:** obiettivo 5,5×, corsia, pacchetti UVM, cocotb (TM §6). **TODO proposti:** 0.

## Lavori che nascono dai rilievi
- [ ] T1 (P1), A1: lavoro "memoria e programma di lr10" in W e nella tappa 3. Verifica: L1, V1 e F2 lo aspettano, i due calendari coincidono.
- [ ] T2 (P1), A2: condizione, massimo dello scambio e nuova data della quota. Verifica: T1 aspetta X1 in W, oppure la scelta di Mirco è scritta.
- [ ] T3 (P2), M1, M2, M3: tre righe in TM §4.

## GSTACK REVIEW REPORT
| Review | Trigger | Why | Runs | Status | Findings |
| --- | --- | --- | --- | --- | --- |
| CEO Review | `/plan-ceo-review` | Scope & strategy | 1 (non registrato) | ISSUES OPEN | HOLD SCOPE, 0/2/3/0 |
| Outside Review | nessuno | seconda opinione | 0 | non lanciato, per istruzione | nessuna revisione esterna |

- **OUTSIDE COVERAGE:** nessuna.
- **VERDICT:** NON PULITO; serve anche `plan-eng-review`.

**UNRESOLVED DECISIONS:**
- A1: quando e come la memoria e il programma entrano in lr10
- A2: aspettare la misura dello scambio, o sì di Mirco con il rischio scritto
- M1, M2, M3: correzioni da applicare
