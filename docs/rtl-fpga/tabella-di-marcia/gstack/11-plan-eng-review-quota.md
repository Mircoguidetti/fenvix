# plan-eng-review, giro 7, sulla strada della quota AWS (24/12/2026)

**Esito: NON PULITO. 0 CRITICO, 1 ALTO, 5 MEDIO, 3 BASSO.** La strada è fattibile e utile, e la data del 10/02 regge. Va corretta una frase che fa decidere 299 €, e vanno scritti lavori, permessi e limiti che oggi non ci sono.

QA = `QUOTA-AWS.md`, TM = `TABELLA-DI-MARCIA.md`, SI = `SINTESI.md`, W = `works.csv`, P4 = `PIANO-v4.md`. Oggetto fisso: modifiche non salvate in git di `/home/claude/fenvix`. Correzioni raccomandate, non applicate: ognuna è "deciso da Claude, da rivedere".

## Cosa ha verificato / cosa NON ha verificato
- **Verificato:** `calendar.py` ridà `calendar.txt` e, con `works-late-use.csv`, `calendar-late-use.txt`, byte per byte. `calendar.awk` dà gli stessi inizi e fini nei due casi. `quota32.py` e `quota32.awk` ridanno tutti e due `quota32.txt`. Le date e i costi di QA, TM e SI sono quelli dei programmi. Letti i file dello scambio, dell'innesto, della shell v4, della fase 3a e del programma host.
- **NON verificato (niente rete, o non è nel repo):** le email di AWS e i 4,2 giorni, la frase della documentazione sulle quote, i prezzi di oggi, quanto uso basta ad AWS.

## Rilievi

### A1. ALTO (confidenza 9/10). Quando lo scambio è misurato, le 30 sintesi sono già quasi tutte pagate
- TM §3: "i primi blocchi da 5 partono con lo scambio stimato. Quando lo scambio è misurato (verso il 17/01) si decide se pagare gli altri."
- `calendar.txt`: T1 (30 sintesi) va dal giorno 9,5 al 23,5. X1 (misura su 8 FPGA) finisce al giorno 23,0.
- Conto: (23,0 − 9,5) / 14 = **96%** del lavoro, cioè circa 29 sintesi su 30 e 288 € su 299. Con gli intoppi T1 finisce al giorno 34 e X1 al 47: tutte pagate 13 giorni prima.
- Quindi la scelta promessa a Mirco non esiste. Il rischio che il piano voleva evitare resta intero.
- **Correzione:** scrivere che con queste date le 299 € si spendono con lo scambio a 8 FPGA stimato. Il controllo che arriva in tempo è Q2: finisce al giorno 12,0, quando è passato il (12 − 9,5) / 14 = 18% di T1. Regola proposta: dopo il primo blocco ci si ferma se Q2 trova lo scambio sbagliato o molto più lento. Q2 però non misura 8 FPGA insieme. Se Mirco vuole la misura vera prima di pagare, dopo 10 sintesi si aspetta X1: T1 finisce al giorno 23,0 + 9,3 = 32,3 invece di 23,5, circa 9 giorni dopo.

### M1. MEDIO (9/10). Manca il passo che trasforma la sintesi in un'immagine caricabile
- QA: "Una sintesi, poi circa 20 ore su una FPGA". Fra le due serve l'immagine FPGA nostra (AFI).
- `grep -rniE 'create.?fpga.?image' lab/rtl-fpga docs/rtl-fpga`: 0 righe. I comandi di sintesi (`core-v4-shell/aws`, `fase3/aws`) danno solo rapporti. La corsa del 21/12 usava l'immagine pubblica.
- `PIANO-3a.md`, catena C2: per un'immagine nostra serve "un bucket S3 (risorsa nuova nell'account: dentro il sì di C2)". Nel sì chiesto da QA non c'è.
- **Correzione:** in QK (QA e W) aggiungere salvataggio del risultato, bucket S3, creazione dell'AFI e attesa. Nel sì a Mirco: bucket S3 e permesso per la macchina.

### M2. MEDIO (9/10). Q2 usa pezzi che il calendario dà pronti dopo, o che non aspetta
- W: `QK,3,2,E2` e `Q2,4,3,QK V1`. Il programma host v4 (H1) finisce al giorno 13,0, il 07/01. Q2 finisce al 12,0, il 06/01.
- `runtime-host/DOPO-parte-v4.md`: "Non si costruisce adesso"; lì stanno il caricatore in C e i lotti.
- Il finto "resto delle FPGA" è codice nuovo: `fnxs_host.h` firma ogni messaggio come host (`255u << 24`), e SCAMBIO.md regola 6 dice "Me stesso non è un partecipante".
- QK non aspetta nemmeno E3 (clock più lento). Se il circuito non regge 250 MHz, senza E3 non gira. Il core di oggi ha dato 112,9 MHz.
- Rifatto il calendario: QK dopo E3 dà Q2 all'08/01. QK dopo H1 dà Q2 al 14/01 e risposta al 21/01. In tutti e due i casi il numero resta al **10/02**. Con H1 il margine sul 23/01 scende da 10 a 2 giorni, e con intoppi il numero va al 24/03 e il prodotto al 12/04.
- **Correzione:** scrivere che Q2 usa l'host della fase 3 (`fnx_host.c`, già provato con la CL v4 in Verilator, `banco_cl4.cpp`) e non H1. Far aspettare E3 a QK. Prima prova: lo scambio fra FPGA e host, che `fnxs_host.h` fa già. Le altre FPGA finte vengono dopo.

### M3. MEDIO (9/10). "Oltre i 4 mesi" non vale per il numero
- TM §1: "usandole solo nella tappa 5 si va al 19 febbraio, e con gli intoppi oltre i 4 mesi". Il 19 febbraio è il numero. Con gli intoppi il numero è il **06/04** (`calendar-late-use.txt`), prima del 16/04.
- P4 §8 misura la regola sul numero: "il numero vero arrivava il 26/02/2027, 7 settimane prima della scadenza". Oltre va solo il prodotto, il 25/04. QA scrive "si va oltre" senza dire che cosa.
- **Correzione**, in QA e TM: "con gli intoppi il numero arriva il 6/04, 10 giorni prima del limite; il prodotto il 25/04, dopo".

### M4. MEDIO (8/10). Il confronto con l'uso tardi è gonfiato
- `works-late-use.csv`: `QR,7,14,T2`, cioè si richiedono le 192 solo dopo tutte le 60 ore. L'uso presto le chiede dopo 20 ore.
- A pari uso (domanda dopo 20 ore delle 60, a 7/3 giorni dall'inizio di T2): numero al **14/02**, con intoppi 01/04; prodotto 05/03, con intoppi 21/04.
- Il vantaggio vero è circa **4 giorni, non 9** (14 invece di 19 con intoppi). La strada resta consigliata: prova anche il nostro circuito sulla scheda circa due settimane prima (06/01 invece di T2, che comincia il 18/01).
- **Correzione:** cambiare la riga QR del confronto, o aggiungere questo caso nella tabella di QA.

### M5. MEDIO (9/10). "Sintesi già approvata" vale solo se tutto va bene
- P4: "il sì di Mirco copre 5 sintesi e circa 75 € in tutto [...]; se finiscono le 5 o i 75 €, serve un altro sì". Al massimo costano 19,90 + 3 × 17,40 + 20 = **92,10 €**.
- W conta una seconda sintesi negli intoppi sia di S1 sia di L2. Con quella di Q2: core vecchio 1, S1 2, L2 2, Q2 1 = **6**, più delle 5.
- QA dice che non resta riserva, ma non che cosa succede dopo. TM §4 lo dice per lr10, non per Q2.
- **Correzione:** in QA e TM: "se una sintesi va rifatta, o se si superano i 75 €, serve un altro sì (9-20 €)". La precedenza va a lr10.

### B1. BASSO (9/10). Gli strumenti di Q1 non sono pronti
- W: "active barrier and repeatability (tools ready; review and yes)". `lancia.sh` della 3a manda sulla macchina 6 file, e `banco/barriera.c` non c'è. `misura.c` usa solo `pthread_barrier`.
- **Correzione:** "manca aggiungere `barriera.c` ai comandi, con prova e revisione". I 2 giorni bastano.

### B2. BASSO (9/10). Q1 non è nei totali
- QA: "In più c'è solo Q1". TM e SI restano a 1.956 € e 4.022 €. Con Q1: circa **1.958 €**, tetto circa **4.027 €**.
- **Correzione:** aggiornarli, o scrivere che Q1 è fuori.

### B3. BASSO (8/10). Ordine e costo delle alternative
- P4 mette prima l'Oregon (0 €) e poi 48 vCPU (17,80 €), "dalla meno cara alla più cara". QA e TM fanno il contrario senza dire perché. TM §4 scrive "0 €, il supporto 33 €" e non i 17,80 € della misura con due FPGA.
- **Correzione:** una riga con il motivo (48 è più facile da ottenere e fa crescere l'uso) e i 17,80 € in TM §4.

## Le sezioni della skill
- **Step 0, ambito:** accettato com'è. Esistono già scambio, innesto, shell v4 e comandi della 3a. Mancano AFI, circuito unito e altre FPGA finte. 15 file cambiati, quasi tutti testo e dati: struttura tenuta (deciso da Claude, da rivedere).
- **Righe REALITY** (a mano):
  - REALITY: premise-table finding A1, M3, unverified=4 TM §3
  - REALITY: already-done pass nessun doppione, l'immagine pubblica si riusa QA Q1
  - REALITY: surface-check finding M1, B1 `fase3a/aws/lancia.sh:22`
  - REALITY: binding-decisions pass 5,5×, UVM e risposta chiusa di AWS rispettati QA §1
  - REALITY: numbers finding A1, M4, B2 `calendar.txt`
  - REALITY: deferred-asks pass nessuna richiesta collegata QA
  - REALITY: pr-count pass nessuna pull request QA
- **1. Architettura:** A1, M1, M2. Due forme per Q2: (a) FPGA e host soli, con codice che c'è; (b) altre FPGA finte, codice nuovo. Scelta: (a) poi (b).
- **2. Qualità del codice:** M4. `calendar.py` con un argomento è semplice e giusto. I due modi hanno gli stessi dati, quindi non vedono A1, M2 e M4.
- **3. Prove:** Q2 non dice quando è passato. Proposta: stato finale uguale al modello, 0 errori nei registri dello scambio, riletture contate.
- **4. Prestazioni:** nessun rilievo. Una FPGA non dice il tempo con 8, e QA non lo promette.

```
E2 -> QK (circuito, AFI: M1) -> Q2 06/01 -> QR 13/01 -> X1 17/01 -> F1 -> F2 10/02
E3, H1 ....(non aspettati: M2)..^
L2 04/01 -> T1, 30 sintesi ---------------------- 96% fatto ^ al 17/01 (A1)
```

- **Come può rompersi:** AFI non creata (nessun passo: M1); clock sotto 250 MHz (E3: M2); macchina che resta accesa (i freni della 3a hanno un tetto di 120 minuti: per 20 ore va rifatto); AWS dice no (catena in QA). Guasti silenziosi critici: 0.
- **Lavoro parallelo:** corsia A: B1 e Q1. Corsia B: M1 e M2, dopo E2. Indipendenti.
- **Fuori ambito:** velocità con 8 FPGA, altri fornitori, prezzo. **TODO:** nessuno. **Rilievi scartati:** nessuno.
- **Consiglio, non un rilievo:** la domanda ad AWS è gratis, quindi si può mandare già dopo Q1 e ripetere dopo Q2.

## Implementation Tasks
- [ ] **T1 (P1, Claude: ~5 min)**: A1, frase e regola di fermata in TM §3. Verifica: `calendar.txt`, righe T1, X1, Q2.
- [ ] **T2 (P2, ~10 min)**: M1 e M2, in QA e W. Verifica: i due programmi del calendario.
- [ ] **T3 (P2, ~10 min)**: M3 e M4, in QA, TM e `works-late-use.csv`. Verifica: come T2.
- [ ] **T4 (P2, ~5 min)**: M5, in QA e TM.
- [ ] **T5 (P3, ~5 min)**: B1, B2, B3.

## Completion summary
Ambito accettato. REALITY 7 su 7 a mano, 4 premesse non verificate. Architettura 3, codice 1, prove 1 lacuna (criterio di Q2), prestazioni 0; M3, M5, B1-B3 vengono dallo Step 0. Guasti critici 0. Decisioni prese con la raccomandazione, "decise da Claude, da rivedere".

gstack non è installato in `~/.claude/skills`: skill letta e seguita a mano. Saltati script di avvio, telemetria, domande, ricerca web e registro delle revisioni (non salvato). Revisore esterno non lanciato: l'incarico vietava altri agenti. Va fatto a parte.

## GSTACK REVIEW REPORT

| Review | Trigger | Why | Runs | Status | Findings |
|--------|---------|-----|------|--------|----------|
| CEO Review | `/plan-ceo-review` | Scope & strategy | 2 | non rifatta sulla quota | `gstack/01`, `04` |
| Outside Review | altra istanza di Claude | Independent 2nd opinion | 6 | da fare sulla quota | `gstack/03`, `05`, `07`-`10` |
| Eng Review | `/plan-eng-review` | Architecture & tests (required) | 3 | ISSUES OPEN (not persisted) | 0 / 1 / 5 / 3, 0 critical gaps |
| Design Review | `/plan-design-review` | UI/UX gaps | 0 | – | – |
| DX Review | `/plan-devex-review` | Developer experience gaps | 0 | – | – |

- **OUTSIDE COVERAGE:** saltata in questo giro (niente agenti).
- **VERDICT:** NON PULITO per A1. Si corregge e si rilegge; eng review required.

NO UNRESOLVED DECISIONS
