# plan-ceo-review (HOLD SCOPE), giro 2, su TABELLA-DI-MARCIA.md, 24/12/2026

**Esito: NON PULITO. 0 CRITICO, 2 ALTO, 1 MEDIO, 1 BASSO.** Fuori discussione: soglia 5,5× e condizione UVM di Mirco.
TM = `TABELLA-DI-MARCIA.md`, P4 = `PIANO-v4.md`, OB = `obiettivo-uvm/OBIETTIVO.md`, W = `works.csv`. gstack non installato: saltati script, registri, telemetria, domande e revisore esterno. Le correzioni sono raccomandazioni, non applicate.

## Rilievi

### A1. ALTO. I numeri "con pacchetti" sono sbagliati, e su quelli si chiede a Mirco di decidere
- `uvm55.py` r. 5 ricava il peso del banco da 2,5-2,7× con `1 / t - .8 / 3`, come se il tempo di Verilator fosse 1.
- Ma quel 2,5-2,7× è contro Verilator **con gli stessi pacchetti** (OB §4), dove il tempo di Verilator è `b/R + 1-b`: 0,85 con banco al 20% e R = 4, 0,625 al 50% (`soglie.py`, formula b). In più il 2,54 conta già 2,5 µs di viaggio: "non conta i viaggi" (TM r. 73) non è vero per quel numero.
- Con la formula giusta il motore al 3× ridà i numeri di OB (2,54-2,68 e 2,06-2,14). Con gli altri motori (STIMATO; il caso al 20% rifatto anche in awk):

| Motore | Banco 20%: TM / giusto | Banco 50%: TM / giusto |
| --- | --- | --- |
| 5,5× | 3,6-4,0 / **3,97-4,35** | 2,5 / **2,75-2,89** |
| 7,8× | – / **4,97-5,57** | – / **3,11-3,31** |
| 10,5× | 4,8-5,6 / **5,87-6,74** | 2,8 / **3,39-3,62** |

- Con banco al 20% il 5,5× si raggiunge da un motore a 7,65× (senza viaggi) o 9,30× (2,5 µs): dentro il 7,8-10,5× di TM r. 11. Quindi TM r. 80 ("non arrivarci quasi mai") è falso al 20%; resta vero al 50%.
- `uvm55.awk` non lo vede: usa la stessa ipotesi (`100 / t3 - chip / 3`).

**Correzione:** `S = (b/4 + 1-b) / (b/4 + (1-b)/k + viaggio)` nei due programmi, con il controllo che k = 3 ridia i numeri di OB; rifare TM r. 12 e r. 73-80, scrivere contro quale Verilator, e solo dopo fare la domanda a Mirco.

### A2. ALTO. La prova UVM del lancio (tappa 7) lascia fuori l'obiettivo 2, già approvato, senza scriverlo
- P4 r. 65-66 e 91-93 (sì di Mirco, 22/12): con un banco UVM vero battere Verilator in tempo e costo, circa 2,45× sul test di riferimento.
- TM r. 27: basta "stesso esito", e la velocità "scritta accanto". In TM non compaiono "obiettivo 2" né 2,45 (grep: 0 righe). TM r. 6 promette: "Non cambia il piano: dove propone qualcosa di diverso c'è scritto **proposta**".
- Controesempio (STIMATO): motore a 5,5×, senza pacchetti, 10 µs di viaggio a ogni ciclo: 2,38× con banco al 20%, 1,57× al 50%. La tappa 7 passa e l'obiettivo 2 è mancato.
- P4 r. 764-768 dice che chip e banco di riferimento sono da scegliere o da scrivere, perché i banchi di U5 sono su blocchi. W r. 32 dice solo "real benches": nessun lavoro li sceglie. Così un banco su un blocco piccolo chiude la tappa.

**Correzione:** nella tappa 7 scrivere chip, banco, 2,45× e costo; in W il lavoro che sceglie o scrive il banco. Sotto 2,45× decide Mirco se si va live. Se si vuole togliere l'obiettivo 2 dal lancio: "**proposta**", in §4.

### M1. MEDIO. Il guscio con più clock e reset asincrono non è in nessuna tappa
- P4 r. 670-673: serve "prima di offrire UVM o cocotb su un chip del cliente con più clock". N5 è fatto "tranne il guscio" (`project-files-archive/lavori-lanciabili/LAVORI-LANCIABILI-23-12.md` r. 163).
- In TM e W il lavoro non c'è, nemmeno in §6 o nel "NON verificato" di §7 (grep "clock": solo la frequenza).

**Correzione:** una riga in W (0,5-1,5 g, `CONTROLLO.md`, tabella N5) prima della tappa 8, oppure il limite "un clock solo" scritto nella tappa 8.

### B1. BASSO. Il massimo dello scambio non è quello del programma citato
TM r. 61 dice "circa 9 µs"; `clock55.txt` r. 19 dice 9,9 a 177 MHz. L'errore è dal lato prudente. **Correzione:** 9,9, o la fonte del 9.

## Controllato e giusto
`calendar.py`, `clock55.py`, `uvm55.py` ridanno i file salvati; `calendar.awk` e `clock55.awk` coincidono. Tetto: 3.818 + 75 + 19 = 3.912 €. I rilievi del giro 1 di questa skill sono corretti nel testo (memoria di lr10, scambio, quota, misura di Verilator, 267 €).
**Non verificato:** prezzi e quota AWS (niente rete), durate, clock, scambio vero.

## Step 0 e sezioni
- **0A** premessa giusta. **0B** riusa P4 e i conti già fatti, tranne la formula di `soglie.py` (A1). **0C** stime → numero su FPGA → prodotto. **0D/0E** HOLD SCOPE, chiesto; nessuna aggiunta: A2 e M1 sono già nel piano. **0I** la sorpresa arriva alla tappa 7: quale banco, su quale chip (A2).
- **REALITY** (a mano): premise-table pass, TM r. 9; already-done pass, TM r. 122; surface-check finding, M1; binding-decisions finding, A2, P4 r. 65; numbers finding, A1, `uvm55.py` r. 5; deferred-asks pass; pr-count n/a.
- **1 Architettura:** A2, M1. `F3 + D2 + PK + XS → D3 (UVM) → P2 (lancio)`: a D3 mancano il banco di riferimento e il guscio con più clock.
- **2 Errori:** due guasti silenziosi: tappa 7 che passa piano (A2), decisione su numeri sbagliati (A1).
- **3 Sicurezza:** nessun rilievo. **4 Casi limite:** M1. **5 Qualità:** A1. **6 Prove:** A2; il secondo modo di `uvm55` non è indipendente (A1). **7 Prestazioni:** A1. **8 Osservabilità:** nessun rilievo.
- **9 Lancio:** A2. **10 Lungo termine:** reversibilità 4/5. **11 Design:** saltata, nessuna schermata.
- **Fuori ambito:** soglia 5,5×, condizione UVM, corsia, cocotb. TODO proposti: 0.

## Lavori
- [ ] T1 (P1), A1: formula, tabella e domanda a Mirco. Verifica: k = 3 dà 2,54-2,68 e 2,06-2,14.
- [ ] T2 (P1), A2: prova della tappa 7 e lavoro del banco in W; calendario rifatto nei due modi.
- [ ] T3 (P2), M1. T4 (P3), B1.

## GSTACK REVIEW REPORT
| Review | Trigger | Why | Runs | Status | Findings |
| --- | --- | --- | --- | --- | --- |
| CEO Review | `/plan-ceo-review` | Scope & strategy | 2 (non registrato) | ISSUES OPEN | HOLD SCOPE, 0/2/1/1 |

- **OUTSIDE COVERAGE:** non lanciata qui, per istruzione.
- **VERDICT:** NON PULITO; eng review required dopo le correzioni.

**UNRESOLVED DECISIONS:**
- A1, M1, B1: correzioni da applicare
- A2: 2,45× come condizione del lancio, o proposta a Mirco di toglierlo
