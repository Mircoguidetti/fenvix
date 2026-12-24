# plan-eng-review della tabella di marcia (24/12/2026)

**Esito: NON PULITO. 0 CRITICO, 2 ALTO, 3 MEDIO, 2 BASSO.**
Oggetto: `TABELLA-DI-MARCIA.md` ("TdM") e `lab/rtl-fpga/tabella-di-marcia/`, contro `PIANO-v4.md` ("PIANO"). Skill gstack `plan-eng-review`, letta per intero. gstack non è installato: saltati script, telemetria, domande e revisore esterno (chi ha chiesto la revisione ha detto di non lanciare altre istanze). Le correzioni sono raccomandazioni: nessuna è applicata.

## Cosa ha verificato / cosa NON ha verificato
- **Verificato:** `calendar.py` e `clock55.py` rilanciati danno i file salvati; le due versioni awk danno le stesse date e gli stessi clock. Le date di TdM §2 sono quelle di `calendar.txt`. I costi di TdM §4 sono quelli di PIANO §7. Rifatti: 8,43 € e 17,40 € (`costo.py`), 19,26 € per Verilator, ore limite 11:35 e 13:35 (1.055 minuti dal lancio).
- **Verificato:** usare il periodo in cicli contati a 250 MHz per un clock più basso è prudente (a clock più basso il trasporto prende meno cicli).
- **NON verificato:** prezzi AWS di oggi (niente rete), clock e scambio veri, stato attuale delle quote. Le compilazioni di lr10 non sono state rifatte.

## Rilievi

### 1. ALTO. La misura dello scambio su 8 FPGA può arrivare dopo le 20 sintesi della fase 4, e la data della quota è tardi di 7 giorni
- `works.csv` r. 18-19: `F1,7,0.5,T3,20 syntheses` e `F2,7,21,F1 X1`. X1 blocca solo la misura finale.
- PIANO r. 265 (catena se la quota tarda): il passaggio fra i due socket "si misura **prima della fase 4** con la quota piena". Le 20 sintesi sono fase 4 (r. 581).
- TdM r. 13: quota "entro il **30 gennaio**". `calendar.txt`: X1 dura 4 giorni, F1 va dal giorno 33 al 40. Quota il 30/01 = X1 finita il 03/02, lo stesso giorno in cui finiscono le 20 sintesi (circa 199 €, 20 × 9,97).
- Conto rifatto con X1 prima di F1, in Python e in awk: con la quota il 30/01 il numero va al **17/02** e il prodotto al 05/03. Per tenere il 10/02 la quota serve entro il **23/01**.
- Lo scambio è il dato che pesa di più: a parità di programma, con gli invii presto, il clock per 5,5× va da 131 a 165 MHz solo cambiando lo scambio stimato (`clock55.txt` r. 9 e 13).
- **Correzione:** `F1` aspetta `T3 X1`; in `calendar.py` la data della quota si calcola da F1; in TdM "23 gennaio". Se la quota arriva prima, fare X1 prima delle 30 sintesi (PIANO r. 148-151). Il cancello della tappa 4 deve dire che lo scambio è ancora STIMATO.

### 2. ALTO. Il confronto con il solo Verilator "misurato da noi" può dire 5,5× quando non lo è
- TdM r. 23 e r. 54: il confronto è con il Verilator "misurato da noi, non con quello letto in un articolo".
- `dati/parendi_tab3.csv` r. 24: stesso chip, stesso articolo, **9,27** kHz su uno Xeon e **6,27** kHz su un EPYC. CONTROLLO r. 160: l'EPYC è il più nuovo dei due.
- Controesempio: se la nostra macchina facesse 6,27 kHz, il cancello passerebbe a 34,5 kHz, cioè **3,7 volte** i 9,27 già pubblicati. Si andrebbe live sotto l'obiettivo.
- **Correzione:** il termine è il **più alto** fra 9,27 kHz e il nostro. Scrivere prima della misura: versione e opzioni di Verilator, prova di più numeri di thread, stesso programma e stessi cicli del motore, tracce spente. TdM r. 57 deve citare anche il 6,27.

### 3. MEDIO. Manca un lavoro prima della sintesi di lr10: la coda degli `XSEND` nelle LUT, e la maschera delle memorie
- PIANO r. 473: "A 331 core la v4 vuole 1.743 BRAM su 1.680: prima si sposta la coda degli `XSEND` nelle LUT". Con la stessa formula (5 per core + 88) i 324 core di TdM ne vogliono **1.708**: non ci stanno.
- `works.csv` r. 8 (E2) dice solo "exchange joined to the CL; memories in URAM". Una ricerca di coda, queue, LUT, mask e O8 in `works.csv` e in TdM non trova questo lavoro.
- `compilatore-v4/non-finito/CONSEGNA.md` r. 35: la maschera delle memorie nei comandi "oggi è tutta a 1".
- **Correzione:** aggiungere i due lavori prima di L2, con la loro durata.

### 4. MEDIO. La misura di Verilator non può girare insieme a una sintesi, e la sua data non torna
- La c7i.16xlarge ha 64 vCPU. La quota Standard è 64 (FASE0 r. 3; approvata, `fase3a/PIANO-3a.md` r. 232) e conta anche la famiglia C (PIANO r. 237-238). Con una m7i.4xlarge da 16 fanno 80.
- `works.csv` r. 13: `V1,2,0,,` parte il giorno 0, insieme a S1. TdM r. 78-79 mette V1 e la sintesi di lr10 tutte e due ai "primi di gennaio".
- Se il sì arriva il 2 gennaio (V1 finita il giorno 10), V1 entra nel cammino critico e il numero va all'11/02.
- **Correzione:** V1 aspetta S1, non si accende durante L2, e il sì si chiede subito dopo la raccolta del 26/12.

### 5. MEDIO. La corsia decisa dopo la sintesi di lr10 obbliga a rifarla, e il calendario non lo conta
- TdM r. 109: "si costruisce solo se nella tappa 4 manca poco". PIANO r. 129: "deciderla dopo vuol dire **rifare questa sintesi**, o le 30".
- Il circuito è 8 giorni (PIANO r. 509). Con 8 giorni più una sintesi da 1,5 il numero va dal 10/02 al **20/02**, senza contare la corsia su più FPGA, che non ha una stima (PIANO r. 506).
- La proposta resta valida (evita lavoro forse inutile), ma il prezzo va detto.
- **Correzione:** scrivere accanto alla proposta "+10 giorni almeno, un'altra sintesi da 9-20 € e un altro sì".

### 6. BASSO. "Dalla 4 in poi vanno in fila" non è quello che fa il calendario
- TdM r. 29 lo dice, ma la tappa 3 finisce il 07/01 e la 4 il 04/01; le 30 sintesi partono il giorno 9,5, prima che il programma host (H1) finisca, il giorno 13.
- Tecnicamente va bene: le sintesi non usano il programma host.
- **Correzione:** scrivere che le 30 sintesi aspettano lr10 compilato e il cancello, non il programma host. Se invece si vuole la fila, il numero va al 14/02.

### 7. BASSO. N8 e N9 del piano non sono in nessun posto
- PIANO r. 937-938: N8, "numero da modifica dell'RTL a test finito" (1 giorno), e N9, "nessuna chiamata a noi; pacchetto chiuso" (1-2 giorni). Non sono in `works.csv` né in TdM §6.
- **Correzione:** metterli in F2 e P1, o in §6 con il motivo.

## Le sezioni della skill
- **Ambito:** accettato com'è. Il documento non aggiunge moduli; il controllo di complessità e "due forme prima di una" non si applicano.
- **Architettura (dipendenze):** rilievi 1, 3, 4, 5, 6, 7. Le altre dipendenze di `works.csv` concordano con PIANO §3.
- **Qualità del codice:** nessun rilievo provato. Il doppio conto è vero: ricorsione contro rilassamento, microsecondi contro kHz. I programmi vecchi in `clock55.py` hanno un modo solo, ma TdM non usa quei numeri.
- **Prove:** rilievo 2. Il confronto a ogni ciclo e la mediana di 3 corse sono giusti.
- **Prestazioni:** la formula del cancello è giusta; il suo limite è nel rilievo 1.

```
S1 -> S2 -> A3 -> L1 -> L2 (cancello) -> T1 (30) -> T2 -> T3 -> F1 (20) -> F2 (IL NUMERO)
      S2 -> E2 -> E3 ----^   V1 --^                             ^
            E2: manca la coda nelle LUT (3)           X1 -------+  oggi arriva solo a F2 (1)
```
- **Guasti silenziosi:** uno, il rilievo 2 (il cancello direbbe "sì" con un termine troppo basso).
- **Già esistente:** `calendar.py` riusa il metodo di PIANO; il confronto a ogni ciclo c'è già.
- **Lavoro parallelo:** compilatore, scambio, UVM e traduttore in parallelo, come in TdM.
- **Fuori ambito:** prezzo, vendita, pagine del sito. `TODOS.md`: nessuna voce.
- **Registri di gstack, file per `/qa`, cruscotto:** saltati, gstack non è installato.

## Lavori
- [ ] **T1 (P1)** `works.csv`, `calendar.py`, TdM: X1 prima di F1, quota entro il 23/01 (rilievo 1).
- [ ] **T2 (P1)** TdM §2 e §3: termine = il più alto fra 9,27 e il nostro (rilievo 2).
- [ ] **T3 (P2)** `works.csv` e TdM: rilievi 3, 4, 5; poi rifare il calendario nei due modi.
- [ ] **T4 (P3)** rilievi 6 e 7.

## GSTACK REVIEW REPORT

| Review | Trigger | Why | Runs | Status | Findings |
|--------|---------|-----|------|--------|----------|
| Eng Review | `/plan-eng-review` | Architecture & tests (required) | 1 (non registrata) | ISSUES OPEN | 7 rilievi: 0 CRITICO, 2 ALTO, 3 MEDIO, 2 BASSO |

- **OUTSIDE COVERAGE:** non eseguita qui, per richiesta.
- **VERDICT:** NON PULITO, eng review required dopo le correzioni.

**UNRESOLVED DECISIONS:**
- Le correzioni dei rilievi 1-7 aspettano chi ha scritto la tabella.
