# plan-ceo-review: quanto costa un test UVM al cliente e la condizione di lancio a 4× (24/12/2026)

Skill gstack `plan-ceo-review` 1.114.1.0, modo HOLD SCOPE. Oggetto: `COSTO-CLIENTE.md` e i suoi programmi, in stage sopra `4d063931`. Nessun file cambiato tranne questo.

**Verdetto: NON PULITO. 0 CRITICO, 2 ALTO, 5 MEDIO, 2 BASSO.**

**Il numero di lancio è fondato? Solo in parte.**
- **Il conto è giusto:** 3,98× esce uguale dai due programmi, e la spesa alle 9 torna anche a mano.
- **Vale solo in un caso stretto:** cliente con Verilator, test da circa 5 a 8 ore, chip grande, 23 $/h, un quarto dell'attesa perso.
- **Non è fondato come condizione per vendere a "chi usa UVM":** con un simulatore a pagamento, a 4× la regola del documento non è rispettata per nessuna durata provata (da 1 a 24 ore).
- **Raccomandazione:** tenere 4× come minimo contro Verilator, con quei limiti scritti accanto, e mettere una seconda condizione per chi paga il simulatore: almeno 4,8×, misurata (P3). Decide Mirco.

## Cosa ha verificato / cosa NON ha verificato
- **Verificato:** i due programmi rifatti in una cartella a parte, uscite uguali fra loro e ai file salvati; conti nuovi con le funzioni di `customer_cost.py` (durate, ore di lancio, prezzo, licenza); gli ingressi 645 + 1.850 s e 423 + 966 s riletti nei loro file; i numeri di §5 uguali a `uvm55.txt`, tranne gli arrotondamenti (B1).
- **Riletto sul web, con lo strumento che riassume le pagine:** AWS (3-5 volte, 500 e 400 licenze) e tre articoli DVCon (i due Samsung e Mentor). L'originale è bloccato da qui.
- **NON verificato:** le altre fonti web (deepchip, Snyder, ITQlick, i bandi, Crutchfield); la velocità di un simulatore a pagamento; se qualcuno compra. Il mio programma di prova non è salvato nel repository.

## Rilievi

### A1. ALTO. Il 4× contro Verilator non basta per il cliente che paga il simulatore, e il §1 non lo dice
Il documento dice che il cliente UVM paga "VCS, Xcelium, Questa, oppure Verilator", poi propone la condizione solo contro Verilator.

Prova 1, `customer_cost.txt`, 8 ore, velocità 4 contro il simulatore a pagamento:
```
paid, low license, speed 4: at 9 219 -> 153 $ (30 %), average 125 -> 145 $ (-16 %)
paid, high license, speed 4: at 9 236 -> 157 $ (33 %), average 142 -> 149 $ (-5 %)
```
In media il cliente **spende di più**. La tabella del §1 mostra solo il lancio alle 9 (219-236 → 153-157 $).

Prova 2, durate da 1 a 24 ore, ogni 3 minuti: con licenza bassa o alta **nessuna** durata rispetta la regola a 4×.

Prova 3: 4× Verilator non si traduce in un numero contro il simulatore a pagamento. Solo chip, 4 × G / q1 con i valori di `MERCATO.md` §4 e §6:

| G (Verilator migliore / 1 thread) | q1 = 3,20 | q1 = 12,05 | q1 = 24,26 |
| --- | --- | --- | --- |
| 20,6 (lr10) | 25,75× | 6,84× | 3,40× |
| 2,30 (chip come quelli di GEM) | 2,87× | 0,76× | 0,38× |

Si può passare il 4× ed essere più lenti del simulatore del cliente. In più, il banco UVM di OpenTitan non gira su Verilator (`MERCATO.md` §5): quel cliente sta proprio qui. Il documento ammette il "buco" nel §3, ma non lo porta nella proposta.

**Correzione:** nel §1 aggiungere la spesa media accanto a quella delle 9, e due condizioni separate: "contro Verilator 4×: si vende a chi usa Verilator" e "contro il simulatore a pagamento almeno 4,8×, misurata in P3: prima non si vende a chi lo usa".

### A2. ALTO. Il 4× vale solo per test da circa 5 a 8 ore: è quasi il punto migliore della curva
Regola del documento, chip grande, contro Verilator:

| Durata | 2 h | 4 h | 5 h | 6 h | 7 h | 8 h | 9 h | 10 h | 12 h | 16 h | 24 h |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| Soglia | 5,95 | 4,25 | 4,02 | 3,88 | 3,78 | 3,98 | 4,37 | 4,75 | 5,45 | 6,83 | 9,18 |

A 4× la regola è rispettata da 5,15 a 8,0 ore. A 4,8× da 2,9 a 10,1 ore. Il documento critica il 2,45× perché era "il caso migliore", ma il test da 8 ore sta sul bordo della finestra: con un'ora in più il 4× non basta.

La fonte Samsung citata nel §3 per le 4 ore dà anche durate molto più lunghe, che il documento non riporta: "SoCs with average 6000 test cases each running with an average of 24hrs" e, dopo l'ottimizzazione, 12 ore. A quelle durate servono 9,18× e 5,45×.

**Correzione:** scrivere la finestra "da 5 a 8 ore" nella proposta del §1; aggiungere le 24 e 12 ore di Samsung al §3. Se si vuole coprire da 3 a 10 ore, la soglia è 4,8×.

### M1. MEDIO. A 4× il cliente in media non risparmia niente
`average 145 -> 144 $ (0 %)`. La condizione che decide (la seconda) è un pareggio, come il 2,45× che il documento scarta. Per ora di lancio, a 4×:

| Lancio | 9 | 10 | 11 | 12 | 13 | 14 | 15 | 16 |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| Risparmio | 36% | 28% | 18% | 4% | −16% | −46% | −73% | −112% |

Dalle 13 in poi il cliente perde. Il §4 dice "zero in media", il §1 no. Per risparmiare in media il 10% servono 4,53×, il 20% 5,27×.

**Correzione:** scriverlo nel §1, con la regola d'uso "conviene se si lancia entro mezzogiorno".

### M2. MEDIO. "Solo questi fatti possono cambiare il 4×" (§7) è falso
Mancano cose che lo spostano:
- **costo dell'ingegnere:** con i 42,34 $/h di Payscale, già in `PREZZI.md` §3.1, la soglia è 6,31×;
- **corse per compilazione:** con 3, come nel test di riferimento del piano, è 3,66×;
- **durata del test:** vedi A2;
- **la regola stessa** ("un terzo", "in media non di più"), che il §2 dà come decisa da Claude, da rivedere.

**Correzione:** aggiungerli al §7, e l'ingegnere e le corse al §6. Dire nel §1 che il test di riferimento passa da 3 corse a 1.

### M3. MEDIO. Le durate vengono da regressioni, ma il conto vale per un test che qualcuno aspetta
Le 4 ore di Samsung sono in una regressione da 6.000 test su 100 licenze (§VIII dell'articolo); le "2-10 hours" sono la parte di un test dopo il riavvio, dentro uno studio sulle regressioni. Nessuna delle due fonti parla di un ingegnere che aspetta un test. Se nessuno aspetta, con 8 ore il solo pareggio chiede 14,59×, e un terzo in meno 22,95×.

**Correzione:** scrivere nel §3 "durate di regressione; che qualcuno le aspetti è STIMATO" e chiederlo nel primo pilot.

### M4. MEDIO. Una fonte già citata ha un prezzo di licenza che il documento non riporta
L'articolo Samsung (§V) dice che servono 10-12 licenze diverse per regressione "with an average cost $25 each". L'unità non è scritta, e sembrano licenze per i vari IP, non per forza il simulatore. Il documento dice che non si trova nessun prezzo e mette il massimo a 2,40 $/h. Se fossero 25 $ l'ora, la soglia contro il simulatore a pagamento scenderebbe da 4,3-4,8× a 2,82×.

**Correzione:** aggiungere la riga al §3 con "unità non detta, non usato", e il caso 25 $/h al §6.

### M5. MEDIO. Il motore a 5,5× arriva a 4× solo nel caso buono, e i banchi pubblici non lo sono
`engine 5.5, packets 4 times: bench 20 % gives 3.97-4.35, 50 % gives 2.75-2.89; 4 is reached up to a bench of 19-27 %`. Con i viaggi lenti e il banco al 20%, il 5,5× **non** arriva a 3,98×. Il §3 scrive che "i casi pubblici stanno intorno al 50% o sopra": lì nemmeno 10,5× basta (3,39-3,62×). Quindi "un motore da 5,5× è quello che serve" è vero solo senza viaggi. Il rischio è passare la tappa 6, pagare la 7 e fermarsi lì.

**Correzione:** dirlo nel §1 in una riga, e misurare il peso del banco di un cliente prima della tappa 7.

### B1. BASSO. Due arrotondamenti diversi dello stesso conto
Il §5 scrive 4,0-4,4× e 2,8-2,9×; `TABELLA-DI-MARCIA.md` §3 scrive 4,0-4,3× e 2,7-2,9×. I programmi danno 3,97-4,35 e 2,75-2,89. È il tipo di differenza che fa dire a Mirco "ogni volta cambi numero". **Correzione:** due decimali in tutti e due.

### B2. BASSO. Il prezzo di 23 $/h è nato per 3×, non per 4×
In `PREZZI.md` è metà del valore netto a 3× (23,4 $/h). Con la stessa regola a 4× sarebbe 38,4 $/h, e a quel prezzo la soglia sale a 5,02×. **Correzione:** scrivere nel §2 che i 23 $/h restano fissi anche se andiamo più veloci.

## Che cosa regge
- Le uscite dei due programmi; le "11-17 volte" del §5 (rifatte: 11,0 e 16,7); 36% alle 9 e zero in media; 2,45× = 2% alle 9 e −49% in media.
- La compilazione: 2.495 s sono misurati su lr10. Con 377 o 652 s per Verilator, invece di 544, la soglia resta 3,98-3,99×.
- Le tre fonti DVCon e AWS dicono i numeri citati, con i limiti di A2, M3 e M4.
- La scelta di non usare come prezzo di licenza Vendr e ITQlick.

## Come è stata eseguita la skill
- **Letti:** `SKILL.md`, `sections/preamble.md`, `sections/checklist.md`, `sections/review-sections.md`. Di quest'ultimo non ho letto la parte finale (catena delle skill, learnings, uscita dal plan mode) e ho visto troncate alcune righe lunghe della parte sulla voce esterna.
- **Saltati per incarico:** `gstack-skill-start` (telemetria e aggiornamenti), registri, learnings, brain, JSONL (**non persistiti**); domande (scelta la raccomandazione: "deciso da Claude, da rivedere"); `/office-hours`; `git fetch`.
- **Voce esterna:** non eseguita. Codex non è installato e altri agenti sono vietati dall'incarico. Durante il lavoro è comparso `10-revisore-esterno-costo-cliente.md`, di un altro: non l'ho letto e non ne tengo conto qui.
- **Profondità:** una sola decisione, il numero di lancio.

## Step 0
**0A, premessa.** Il problema vero è "a che velocità un cliente UVM compra". Il piano risponde a "a che velocità chi usa Verilator non perde" (A1, M1). Senza fare niente resta 2,45×, che è peggio: 4× è un passo avanti.

| Premessa | Dove | Esito |
| --- | --- | --- |
| Compilazione di lr10 2.495 s | `docs/rtl-fpga/lr10-program/RISULTATI.md:63` | confermata |
| Verilator 423 + 966 s con 4 CPU | `docs/rtl-fpga/verilator-lr10/RISULTATI-KIT.md:15` | confermata; la divisione per 8 è una stima |
| 2,45× è un pareggio | `lab/rtl-fpga/obiettivo-uvm/customer_cost.txt:1` | confermata |
| Il cliente UVM si misura con Verilator | `docs/rtl-fpga/mercato/MERCATO.md:211` | smentita per un banco come OpenTitan (A1) |
| Un ingegnere aspetta test da 8 ore | `docs/rtl-fpga/obiettivo-uvm/COSTO-CLIENTE.md` §3 | non provata (M3) |

**0B, cosa si riusa.** `PREZZI.md` (prezzo, ingegnere), `soglie.py` (stessa formula del banco), `MERCATO.md` (fonti di velocità). Niente rifatto senza motivo.

**0C.**
```
OGGI                      QUESTO DOCUMENTO             FRA 12 MESI
2,45×, un pareggio  --->  4× contro Verilator,   --->  soglia dai registri di un cliente vero,
                          5-8 ore, 23 $/h              contro il simulatore che usa davvero
```
**0D-0E.** Modo HOLD SCOPE dato dall'incarico. Nessuna nuova scelta di approccio. **0F, 0H:** non previsti in questo modo.
**0G.** Cinque file nuovi di conto e un documento: dimensione giusta. Nessun taglio proposto.
**0I.** Prima cosa che serve a chi continua: quale condizione vale per quale cliente (A1) e per quale durata (A2). Sorpresa più probabile: il peso del banco (M5).

## Sezioni 1-11
1. **Architettura:** ingressi in un file solo, due programmi. Nessun problema.
```
customer_inputs.txt --> customer_cost.py  --> customer_cost.txt      --\
                    \-> customer_cost.awk --> customer_cost_awk.txt ----> COSTO-CLIENTE.md --> TABELLA-DI-MARCIA (tappa 7)
```
2. **Errori:** un ingresso mancante ferma il Python (`KeyError`) ma in awk vale 0; il confronto delle due uscite lo fa vedere. Accettabile.
3. **Sicurezza:** nessun segreto trovato nel diff in stage, nessuna superficie nuova.
4. **Dati e casi limite:** le soglie per 1 ora esplodono (29,6× contro Verilator, nessuna soluzione con il simulatore a pagamento): coerente con "piccolo non si vende".
5. **Qualità:** codice corto e leggibile. I due programmi hanno le stesse ipotesi: il secondo controlla il conto, non il modello.
6. **Prove:** il confronto fra le due uscite copre l'aritmetica. Non copre la finestra delle durate (A2).
7. **Prestazioni:** niente da segnalare.
8. **Osservabilità:** il §7 è il punto giusto dove registrare i fatti nuovi, ma è incompleto (M2).
9. **Rilascio:** se Mirco dice sì vanno aggiornati insieme `PIANO-v4.md` §2 e `TABELLA-DI-MARCIA.md` (tappa 7 e §3), che oggi dicono 2,45×.
10. **Lungo periodo:** reversibilità 5/5, è un documento.
11. **Interfaccia:** SKIPPED (no UI scope).

## Registro degli errori e dei guasti
| Capacità | Che cosa va storto | Oggi si vede? | Rimedio |
| --- | --- | --- | --- |
| Condizione di lancio | passa contro Verilator, il cliente con VCS perde | solo nel §3 | A1 |
| Test di riferimento | il cliente ha test da 12-24 ore | solo nel §6 | A2 |
| Ingressi | un nome mancante vale 0 in awk | sì, le uscite differiscono | basta così |

Buchi critici: 0. Avvisi: 2 (A1, A2).

## NOT in scope
Nessun lavoro rinviato o tagliato. La scelta del prezzo e quella della soglia restano a Mirco.

## Diagrammi
Il flusso dei dati è nella sezione 1. Macchina a stati, rilascio e ritorno indietro: non servono per un documento. Diagrammi vecchi nei file toccati: nessuno trovato.

## Implementation Tasks
- [ ] **T1 (P1)** — `COSTO-CLIENTE.md` §1: due condizioni e colonna della spesa media (A1, M1). Verifica: ogni cifra è in `customer_cost.txt`.
- [ ] **T2 (P1)** — programmi e §1, §3: finestra di durata, 12 e 24 ore di Samsung (A2, M3). Verifica: uscite uguali nei due programmi.
- [ ] **T3 (P2)** — §3, §6, §7: ingegnere, corse, licenza a 25 $, fatti mancanti (M2, M4).
- [ ] **T4 (P2)** — §5 e `TABELLA-DI-MARCIA.md` §3: limite del 5,5×, stessi decimali (M5, B1); nota sul prezzo nel §2 (B2).

Lista non salvata in JSONL: non persistita.

## Righe di realtà
REALITY: premise-table finding una premessa smentita e una non provata, unverified=1 docs/rtl-fpga/mercato/MERCATO.md:211
REALITY: already-done pass i file sono solo in stage, git fetch non fatto docs/rtl-fpga/obiettivo-uvm/COSTO-CLIENTE.md:1
REALITY: surface-check pass i due comandi del paragrafo 8 girano lab/rtl-fpga/obiettivo-uvm/customer_cost.py:1
REALITY: binding-decisions finding cambia il 2,45 deciso da Mirco il 24/12, il documento lo lascia decidere a lui docs/rtl-fpga/tabella-di-marcia/TABELLA-DI-MARCIA.md:97
REALITY: numbers finding conti giusti ma validi in una finestra non dichiarata docs/rtl-fpga/obiettivo-uvm/COSTO-CLIENTE.md:1
REALITY: deferred-asks pass nessuna issue collegata docs/rtl-fpga/obiettivo-uvm/COSTO-CLIENTE.md:1
REALITY: pr-count pass nessuna pull request docs/rtl-fpga/obiettivo-uvm/COSTO-CLIENTE.md:1

## Completion Summary
| Voce | Esito |
| --- | --- |
| Modo | HOLD SCOPE |
| Rilievi | 0 CRITICO, 2 ALTO, 5 MEDIO, 2 BASSO |
| Sezioni 1-10 | valutate; 11 SKIPPED (no UI scope) |
| Guasti mappati | 3, buchi critici 0 |
| Proposte di ampliamento, TODO | 0, 0 |
| Voce esterna | non eseguita |
| Lake Score | N/A (nessuna domanda) |
| Registri gstack | non persistiti |

## GSTACK REVIEW REPORT

| Review | Trigger | Why | Runs | Status | Findings |
|--------|---------|-----|------|--------|----------|
| CEO Review | `/plan-ceo-review` | Scope & strategy | 1 su questo documento | ISSUES OPEN (not persisted) | mode: HOLD_SCOPE, 0 critical gaps, 2 ALTO |
| Outside Review | non lanciata | Independent 2nd opinion | 0 | unavailable | no completed external review |
| Eng Review | `/plan-eng-review` | Architecture & tests (required) | non letto | non letto | registro gstack non consultato |
| Design Review | `/plan-design-review` | UI/UX gaps | 0 | non serve | nessuna interfaccia |
| DX Review | `/plan-devex-review` | Developer experience gaps | 0 | non serve | nessuna interfaccia |

- **OUTSIDE COVERAGE:** nessuna; Codex non installato, altri agenti vietati dall'incarico.
- **VERDICT:** NON PULITO per la regola del progetto (due alti provati); eng review required.

**UNRESOLVED DECISIONS:**
- La soglia di lancio e il cliente a cui si applica (A1, A2): decide Mirco
- M1-M5, B1, B2: correzioni raccomandate, da applicare o da motivare
