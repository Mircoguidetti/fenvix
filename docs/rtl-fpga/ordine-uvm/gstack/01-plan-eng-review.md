# plan-eng-review: ordine nuovo del banco del cliente (prima UVM, poi cocotb) in PIANO-v4 (17/12/2026)

## Cosa ha verificato / cosa NON ha verificato
- Verificato: il diff del commit f06a5ee su `docs/rtl-fpga/PIANO-v4.md` (sezioni 3, 4, 5, 6 fase 5 e 5b, 7, 9) contro
  `testbench-clienti/STIMA.md` §1, §3, §4, `aziende-ai-revisione/REVISIONE.md` §3.2, §3.3, §5 (S2),
  `contratti/FNX-IR.md` r. 19; numeri rifatti con i programmi (sotto).
- NON verificato: che Verilator accetti UVM con le `uvm_hdl_*` nostre (già NON VERIFICATO in STIMA.md, U3); il
  calendario della sezione 4 non è ricalcolato (come per le aggiunte del 17/12).

## Skill e modo
- gstack `plan-eng-review` 1.111.7.0 (commit c2a5f2a, installato in `~/.claude/skills/gstack`, non modificato).
  `gstack-skill-start`: SKILL_START_PROTO 1, UPGRADE_AVAILABLE 1.112.1.0 (aggiornamento saltato: versione fissa come
  nel resto del progetto, deciso da Claude, da rivedere). Scope gate: bersaglio C, il file `PIANO-v4.md` (diff f06a5ee),
  nominato dal compito. Codex non installato: voce esterna = altra istanza di Claude con solo i file e la domanda.

## Scope Challenge
- Cosa chiede il compito: solo l'ordine (UVM prima di cocotb) in PIANO-v4 e i riferimenti diretti, con il motivo.
- Complessità: 1 file del piano cambiato, 3 file nuovi di calcolo (`lab/rtl-fpga/ordine-uvm/`), 0 classi: sotto le
  soglie (8 file, 2 classi), domande B saltate. Scope accettato così.
- Minimo cambio che ottiene lo scopo: scambiare i due blocchi. Ma uno scambio a nomi fissi lascia due incoerenze, quindi
  tre cambi in più, ciascuno legato all'ordine:
  1. il guscio (G0-G4) è comune: con UVM prima, va costruito nella fase 5 per UVM; la prova G0 usa il banco UVM e la
     parte cocotb di G0 diventa K0 (2-3 h, stima nuova) nella 5b;
  2. il prerequisito "più clock" (U6) era della 5b UVM; il limite a un clock vale identico per cocotb (FNX-IR r. 19,
     STIMA §3 "solo chip a un clock"). Se restasse prerequisito di UVM, UVM prima vorrebbe dire aspettare un lavoro
     senza stima né padrone, e cocotb dietro di esso. Scelta: UVM si fa e si prova su chip con un clock come cocotb;
     U6 serve prima di offrire UVM o cocotb a un chip con più clock (sezione 9 voce 9). Deciso da Claude, da rivedere;
  3. il banco della prova finale su FPGA (C6) diventa il test UVM, per la stessa ragione per cui era cocotb (il primo
     banco pronto); le ore FPGA in più passano dalla 5b UVM alla 5b cocotb, stesse cifre.

## Reality rows
| Riga | Esito | Nota |
|---|---|---|
| premise-table | pass, unverified=1 | vedi tabella sotto |
| already-done | pass | `git log f06a5ee..origin/claude/agenti` vuoto dopo `git fetch` (nessun cambio di altri al piano) |
| surface-check | n/a nel diff (nessun comando nuovo); i nomi `UVM_NO_DPI`, `uvm_hdl_*`, cocotb 2.0 vengono da STIMA.md §4, invariati | STIMA.md r. 192-193 |
| binding-decisions | pass | decisione di Mirco del 17/12 (messaggio nel progetto): "va bene prima UVM e poi cocotb"; nessuna decisione vecchia ribaltata oltre a quella; il sì a cocotb del 17/12 resta (5b) |
| numbers | pass | tutti rifatti, sotto |
| deferred-asks | pass | compito: ordine + motivo (10 su 14, 1,4-2,1×): tutti e due nel testo (fase 5, "Ordine") |
| pr-count | pass | nessuna PR: push sul ramo `claude/agenti` come da piano, sezione 5 |

| Premessa | Ricevuta | Esito |
|---|---|---|
| UVM chiesto da 10 su 14 aziende N | `python3 -I conta_emu.py ../dati/*.csv` → "UVM chiesto: 10 su 14" (rifatto ora); `risultato_conta_emu_awk.txt` uguale | MISURATO, vero |
| UVM metodo principale 15 su 19 | `mappa.py`: principale UVM 14 + UVM+cocotb 1 = 15 su 19 | vero |
| cocotb 2 su 19, 3 su 92 | `risultato_mappa.txt` "cocotb nominato: 2 su 19"; REVISIONE.md r. 113 | vero |
| 1,4-2,1× con UVM a ogni ciclo | `velocita.py` e `velocita.awk`: 1,40-2,14 | STIMATO, vero |
| guscio 33-52, UVM 26-43, totale 59-95 | `ordine-uvm/margine.py` e `margine.awk`: stesse cifre di STIMA.md §4 | vero |
| margine fase 5: 13,5 g; prima 3,9-7,5 g restanti | `margine.py` "vecchio" = `risultato_calendario_tre_passi.txt` (6,00-9,62; 3,88-7,50) | vero, conferma che il programma nuovo conta come il vecchio |
| nuovo: 8,1-13,1 g, restano 0,4-5,4 g; ritmo fase 2 33-53 g | `margine.py`, `margine.awk` | STIMATO |
| un solo clock | FNX-IR.md r. 19 | vero |
| Fractile nomina Verilator | REVISIONE.md §3.3 | RIPORTATO dal file, non riletto l'annuncio (unverified) |

## Sezione 1, architettura
- Due forme: (A) scelta: UVM dentro la fase 5 al posto di cocotb, cocotb nella 5b dopo la prova finale; (B) fase 5
  invariata con G0-G4 e UVM come 5b subito dopo, cocotb come 5c. B tiene il guscio in fase 5 ma lascia UVM fuori dalla
  prova finale (banco della prova = nessuno finché la 5b non finisce) e aggiunge un thread. A nasconde di più dietro
  meno: un solo thread per guscio + primo banco. Scelta A.
- Rischio vero: margine. Nel caso alto restano 0,4 g (8 h/g); col ritmo della fase 2 non sta (come già per cocotb).
  Rimedio scritto nel piano: U4 e U5 oltre il primo banco passano nella 5b (fino a 3-5 h + 6-13 h fuori dal margine).
- Piano B se UVM non regge in Verilator: commerciale (invariato) e in più cocotb anticipata subito dopo G4, così il
  primo prodotto ha un banco del cliente comunque.

## Sezioni 2-4 (qualità, test, prestazioni)
- Qualità: nessun codice; i due programmi hanno l'intestazione "cosa conta" e l'uso; il secondo modo legge i dati da
  file separato. Test: le prove di UVM (U5 "per ogni caso di G3") prendono il posto di quelle di K1-K2 come prove del
  guscio; K1-K2 le rifanno per cocotb. Prestazioni: invariate (velocità da `velocita.py`).

## Esito
0 CRITICO, 0 ALTO; scelte segnate "deciso da Claude, da rivedere": U6 non più prerequisito di UVM su chip a un clock;
C6 con il test UVM; rimedio del margine; K0 2-3 h.
