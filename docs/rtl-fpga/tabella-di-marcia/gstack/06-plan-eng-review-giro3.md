# plan-eng-review, giro 3, su TABELLA-DI-MARCIA.md (24/12/2026)

**Esito: PULITO. 0 CRITICO, 0 ALTO, 2 MEDIO, 4 BASSO.** Fuori discussione: soglia 5,5× e condizione UVM di Mirco.
TM = `TABELLA-DI-MARCIA.md`, P4 = `PIANO-v4.md`, OB = `obiettivo-uvm/OBIETTIVO.md`, W = `works.csv`. Skill letta per intero (gstack 1.114.1.0, non installato): saltati script, telemetria, domande e revisore esterno. Correzioni raccomandate, non applicate.

## Cosa ha verificato / cosa NON ha verificato
- **Verificato:** `calendar.py`, `clock55.py`, `uvm55.py` ridanno i file salvati, byte per byte; `clock55.awk` e `uvm55.awk` pure; `calendar.awk` dà gli stessi inizi e fini. Date, clock, costi delle fasi, 19,26 € di Verilator e tetto 3.912 € di TM tornano.
- **NON verificato:** prezzi e quota AWS (niente rete), durate, clock, scambio vero.

## Rilievi

### M1. MEDIO. La colonna "senza pacchetti" conta un viaggio troppo corto
- `uvm55.py` r. 6: `TRIPS = (0, 2.5 / ...)` per tutte e due le colonne. OB r. 112: "2,5 µs vale con un agente, o con più agenti che mandano le transazioni insieme; molti agenti ciascuno per conto suo portano verso i 10 µs". Il 20% sono circa 4 agenti (OB r. 28), a segnali.
- Stessa formula con 10 µs, senza pacchetti (STIMATO): motore 5,5× dà **2,38×** al 20% e 1,57× al 50%; TM r. 82 dice 2,8-2,9 e 1,7. 7,8×: 2,65 e 1,64. 10,5×: 2,85 e 1,68.
- Conta perché 2,38 è sotto la soglia 2,45 della tappa 7, mentre 2,8 è sopra: TM fa sembrare che i pacchetti non servano.
- In più TM r. 11 non riporta una condizione del numero 7,8-10,5: "il banco di prova non interviene a ogni ciclo. Se lo fa, si scambia due volte per ciclo e si va più piano" (P4 r. 58).
- **Correzione:** viaggio 0-10 µs nella colonna senza pacchetti (nei due programmi e in TM r. 80-84); la condizione in TM r. 11.

### M2. MEDIO. Manca il lavoro che porta il guscio UVM sulla FPGA (C6)
- P4 r. 642: "C6: su FPGA, il guscio usa il giro 'corri da solo'", 10-20 h. P4 r. 656: con la v4 sul cammino critico "resta solo C6 (10-20 h, cioè 1,25-2,5 giorni)".
- `grep -E "C6|corri da solo"` su TM e W: 0 righe. D3 vale 7 giorni, la sola prova finale di P4 r. 602.
- Rifatto il calendario con D3 a 8,25 e 9,5 giorni: tappa 7 dal 19/02 al 21-22/02, prodotto dal 26/02 al **28/02-01/03**. Il numero del 10/02 non cambia.
- **Correzione:** una riga in W prima di D3, una nella tabella UVM di TM, date rifatte.

### B1. BASSO. Nel caso "intoppo" Verilator e la sintesi di lr10 si sovrappongono
- W r. 15: "never with a synthesis on". `calendar.txt` r. 51-52: L2 10,5-15,0 e V1 9,0-15,0. Quota 64, ne servono 64 + 16.
- Con L2 dopo V1 (il caso peggiore): numero 14/03 invece del 10/03, prodotto 31/03 invece del 27/03.
- **Correzione:** L2 aspetta V1, oppure scriverlo accanto alla data.

### B2. BASSO. Il lavoro D1-D2 (14 giorni) non è in TM
- W r. 28-29 e 35: D3 (tappa 7) aspetta `$display`, `$finish` e i riscv-tests. In TM `grep -Ei "display|riscv"`: 0 righe. `LAVORI-LANCIABILI-23-12.md` r. 151: "Mirco ha fermato quel thread il 22/12 e lo riapre solo lui".
- **Correzione:** una riga in §2 e il sì a riaprirlo in §4.

### B3. BASSO. La tappa 7 non mette in conto la corsa di Verilator
- Il confronto è su un test da 8 ore in Verilator (TM r. 27). 8 h di c7i.16xlarge: 8 × 2,856 / 1,0855 × 1,22 = **25,68 €** a corsa. In §4 c'è solo la misura del chip da solo (19 €).
- **Correzione:** aggiungerla alla riga "prova UVM sulle FPGA".

### B4. BASSO. Due numeri diversi per lo stesso caso
- TM r. 12: "circa 2,7 se pesa il 50%"; TM r. 82: "2,8-2,9×". Il valore è 2,747: 2,7. Il 2,8 viene da un doppio arrotondamento (anche nella cella 20% senza pacchetti).
- **Correzione:** 2,7-2,9 nella tabella.

## Le sezioni della skill
- **Ambito:** accettato. Nessun modulo nuovo: complessità e "due forme" non si applicano. **REALITY** (a mano): premise-table pass; already-done pass; surface-check M2; binding-decisions pass; numbers M1, B4; deferred-asks pass; pr-count n/a.
- **Architettura:** M2, B1, B2. **Qualità del codice:** M1 (i due modi hanno la stessa ipotesi, quindi non la vedono). **Prove:** B3; la prova della tappa 6 è giusta. **Prestazioni:** M1.

```
F3 ----------------------------> D3 (UVM su FPGA) -> P2 (lancio)
H1 -> D1 -> D2 (non in TM, B2) --^
U2 -> BR, RA, U5, PK, XS --------^   C6 manca (M2)
```
- **Guasti silenziosi critici:** 0. **Già esistente:** formula di `soglie.py`, metodo di `calendario.py`.
- **Lavoro parallelo:** come in TM. **Fuori ambito:** prezzo, vendita, pagine. **TODO:** nessuno.

## Lavori
- [ ] T1 (P2) M1. - [ ] T2 (P2) M2. - [ ] T3 (P3) B1-B4.

## GSTACK REVIEW REPORT

| Review | Trigger | Why | Runs | Status | Findings |
|--------|---------|-----|------|--------|----------|
| Eng Review | `/plan-eng-review` | Architecture & tests (required) | 2 (non registrato) | ISSUES OPEN | 0 CRITICO, 0 ALTO, 2 MEDIO, 4 BASSO |

- **OUTSIDE COVERAGE:** non lanciata qui, per istruzione.
- **VERDICT:** PULITO secondo la regola del progetto (zero critici e alti); medi e bassi da correggere.

**UNRESOLVED DECISIONS:**
- M1, M2, B1-B4: correzioni da applicare da chi ha scritto la tabella
