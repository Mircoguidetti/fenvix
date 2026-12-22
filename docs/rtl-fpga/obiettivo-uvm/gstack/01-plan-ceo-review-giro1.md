# plan-ceo-review, giro 1: obiettivo 2 (banco UVM vero) in PIANO-v4 (22/12/2026)

Skill gstack `plan-ceo-review`, modo HOLD SCOPE, `SKILL.md` e `sections/review-sections.md` letti per intero. Oggetto: `git diff` di
`docs/rtl-fpga/PIANO-v4.md` sopra il commit e8f31180, `lab/rtl-fpga/obiettivo-uvm/`, `obiettivo-uvm/REVISIONI.md`.
L'obiettivo è deciso da Mirco e non si ridiscute. Nessun file cambiato tranne questo.

**Verdetto: NON PULITO. 0 CRITICO, 3 ALTO, 4 MEDIO, 3 BASSO.**

## Cosa ha verificato / cosa NON ha verificato

- **Verificato:** `soglie.py` e `soglie.awk` rifatti, uscite uguali ai file salvati; i numeri citati, uno per uno, su REVISIONE.md C6,
  RISULTATI.md degli agenti, MERCATO.md §4 e §6, PREZZI.md, STIMA.md §2 e §4; le cinque fonti web.
- **Limite sulle fonti web:** le ho lette con lo strumento che riassume le pagine, come l'autore. Non è una lettura dell'originale.
- **NON verificato:** la velocità di VCS con UVM (serve una licenza); quanto rendono i pacchetti (non esistono ancora).

## Come è stata eseguita la skill

- `gstack-skill-start` NON lanciato: fa il controllo degli aggiornamenti in rete e scrive in `~/.gstack`, vietati dall'incarico. Usata la modalità
  degradata. Niente telemetria, registri, learnings, brain, JSONL dei compiti: **non persistiti**, per lo stesso motivo.
- Nessun design doc cercato con gli script; offerta di `/office-hours` saltata: non si può chiedere e l'obiettivo è già deciso.
- Aside non provato; ricerca fatta leggendo le 5 fonti citate (Landscape: basta il precedente del repo, STIMA.md §4).
- Domande: nessuna. A ogni punto scelta la raccomandazione, "deciso da Claude, da rivedere". Le correzioni sono **proposte**, non applicate.

## Rilievi

### A1. ALTO. La frase in neretto sul terzo conto è smentita dal programma e dalla fonte che cita
**Dove:** PIANO-v4 r. 77-79: "Il terzo, con il motore al 3×, non si raggiunge nemmeno con pacchetti perfetti [...] Per vincere anche lì serve un motore oltre 5,55×".
**Prova 1:** `risultato_soglie.txt` r. 15, banco al 50%: "R per S 5.546: contro il banco di oggi **36.67**". Quindi si raggiunge. Conto: con
pacchetti perfetti S = 3/(1−b); con b = 0,5 fa 6,00, sopra 5,55; vale da b = 45,9% in su. È impossibile solo se il banco pesa meno, o se Verilator usa gli stessi pacchetti.
**Prova 2:** il testo applica 5,55 alle regressioni. PREZZI.md r. 229-239 lo dà per **un test** non aspettato, contro Verilator a più thread. Per le
**regressioni** (1 thread per core, hpc7a) il pareggio a prezzo 0 è **16,86** (8,62 con la c7i); lo ripete MERCATO.md r. 252. Un motore a 5,6× perderebbe ancora.
**Correzione:** "Contro Verilator con gli stessi pacchetti il terzo non si raggiunge con il motore al 3×. Contro il banco di oggi si raggiunge solo se il
banco pesa almeno il 46% (al 50% servono pacchetti 37 volte più leggeri). Nelle regressioni con tanti test in parallelo la soglia è più alta: 16,86× a prezzo 0 (PREZZI.md §3.3)."

### A2. ALTO. "Quando è raggiunto" dà due risposte opposte sulla stessa misura
**Dove:** r. 87-88 ("stesso banco [...] tempo minore di tutti e due e secondo conto a nostro favore") e r. 60-63 (avversario con lo stesso banco, e "si misura anche" Verilator con gli stessi pacchetti).
**Prova (controesempio, formule di `soglie.py`):** b = 0,5, motore 3×, pacchetti R = 2. Contro Verilator con il banco di oggi S = 1/(0,25+0,1667) = **2,40**, sopra 2,20:
raggiunto. Contro Verilator con gli stessi pacchetti S = 0,75/0,4167 = **1,80**, sotto 2,20: non raggiunto. Il testo non dice quale vale. In più "stesso
banco" non può essere letterale: con i pacchetti il nostro banco è diviso in due. Per VCS il "secondo conto" non è definito (la tabella è "contro Verilator").
**Correzione:** "Raggiunto = stesso chip, stesse transazioni e stesso esito; battuto il più veloce fra Verilator con il banco di oggi e Verilator con gli stessi
pacchetti, e VCS su più core, in tempo e nel secondo conto (per VCS con le licenze, formula di MERCATO.md §6). Se si batte solo il banco di oggi, si scrive così." Deciso da Claude, da rivedere.

### A3. ALTO. La prima misura, come è scritta, confronta numeri non confrontabili
**Dove:** r. 646-648: "sul modello C++ [...] con e senza pacchetti, con 1, 4 e 8 agenti (quello senza pacchetti è già misurato [...] non si rifà)".
È la misura che decide se spendere 80-160 h, e la soglia più bassa da vedere è 1,07.
**Prova 1, macchina diversa:** RISULTATI.md r. 208-209: la prima CPU "dopo il riavvio non c'è più"; r. 246-248: fra le due CPU il banco cambia del 43-58%, e fino al
14% fra due sessioni sulla stessa CPU. Con 4 agenti la misura esiste **solo** sulla prima CPU (sulla seconda ci sono 1 e 8). `lscpu` di oggi: Xeon a 2,3 GHz, diversa da tutte e due (2,1 e 2,8).
**Prova 2, modello C++ accanto al banco:** r. 79: così il banco costa fino a 2,25 volte di più; r. 155: il costo a coppie va da −7,81 a 175,68 µs. Il numero buono viene dal modo 3 (uscite rilette da un file), che il piano non nomina.
**Correzione:** "Con e senza pacchetti si misurano insieme, sulla stessa macchina e nella stessa sessione, a ordine alternato e bilanciato (`alterna_agenti.sh`), con il
modo 3 dal nostro lato e il modo 1 per Verilator. I numeri già misurati servono da controllo, non da termine di confronto."

### M1. MEDIO. Le soglie dei pacchetti valgono solo a viaggio 0, e con il viaggio cambiano molto
**Dove:** r. 81-83. Il "viaggio a 0" è dichiarato, ma il repo dà sempre 0 / 2 / 10 µs (STIMA.md §2) e qui manca. Manca anche l'altra ipotesi, "costo dei pacchetti nel chip a 0", scritta solo in `soglie.py` r. 9.
**Prova (R per arrivare a 2,20×; T_VER = 1/9,27 kHz, T_NOI = 1/27,8 kHz):** x = (T_VER+B)/S − T_NOI − RT, R = B/x; con gli stessi pacchetti x = (T_VER − S·(T_NOI+RT))/(S−1).

| Viaggio medio per ciclo | b 20%: banco di oggi / stessi pacchetti | b 50%: banco di oggi / stessi pacchetti |
| --- | --- | --- |
| 0 µs (testo) | 1,07 / 1,13 | 1,74 / 4,53 |
| 2,5 µs (10 µs, una transazione ogni 4 cicli) | 1,19 / 1,40 | 1,81 / 5,61 |
| 10 µs (un viaggio a ogni ciclo) | 1,77 / 4,92 | 2,08 / 19,67 |

**Correzione:** aggiungere il viaggio a `soglie.py` e `soglie.awk`, scrivere le tre righe e la seconda ipotesi nel piano.

### M2. MEDIO. "Velocità minima per costare meno" non conta la compilazione
**Dove:** r. 70-75. La formula è per ora di corsa; la nostra compilazione (2.202-2.711 s contro 377 s, REVISIONE.md C6) resta fuori e la tabella non lo dice.
**Prova:** a 2,20× esatti il margine per ora è zero, quindi la compilazione non si ripaga mai. A 3×, contando macchina (c7i) e attesa a w = 0,25 anche per la compilazione, il pareggio in costo arriva a
1,9-2,4 ore di Verilator, non a 46-58 minuti; a 2,5× a 4,3-5,5 ore. (Contando la sola macchina: 0,2 e 0,4-0,5 ore.) Il cliente parte da test di "ore".
**Correzione:** scrivere sotto la tabella "senza la compilazione; con la compilazione, a 3× servono circa 2 ore di Verilator per compilazione", con il conto nei due programmi.

### M3. MEDIO. Manca N5 fra le cose che i pacchetti aspettano
**Dove:** r. 129: i pacchetti aspettano la chiusura di "G1-G4, U3-U5b".
**Prova:** `g0-u0/u5/RICOGNIZIONE.md` r. 44: "U5 dipende da N5 oltre che da G1-G4"; `u5/banchi/RISULTATI.md` r. 49: nel convertitore di N5 "passa solo l'adder" dei tre banchi pubblici. Quindi il lavoro
con la precedenza resta fermo dietro N5 e le correzioni del convertitore, e il piano non lo dice.
**Correzione:** aggiungere N5 alla riga, e far partire i pacchetti dopo G1-G4 e U3 senza aspettare U5 (la misura di A3 usa il nostro banco su PicoRV32, che c'è già). Deciso da Claude, da rivedere.

### M4. MEDIO. La prova dei pacchetti su FPGA costa, ma non è né nei soldi né nei sì da chiedere
**Dove:** r. 652 "0 € fino alla prova su FPGA". **Prova:** cercando "pacchetti" e "obiettivo 2" nelle sezioni 7 e 9 esce solo la voce 8 (obiettivo già deciso); ogni altra spesa fuori tetto (P2, P3, C6, 5b) è elencata
in tutte e due. La f2.48xlarge costa 17,80 €/h (fase 5, C6).
**Correzione:** aggiungere in sezione 7 "prova dei pacchetti su FPGA (22/12), da stimare nel loro piano" e in sezione 9 il sì di Mirco a quella spesa.

### B1. BASSO. "Precedenza sugli altri lavori UVM" (r. 28) dice più di quello che è deciso sotto
**Prova:** r. 129 e 644-645: i pacchetti aspettano G1-G4 e U3-U5b e passano davanti solo a G5, U5c parte 2, P2 e cocotb.
**Correzione:** "con la precedenza su G5, U5c parte 2, P2 e cocotb, dopo il lavoro UVM in corso".

### B2. BASSO. "Circa 4 agenti" e "circa 21-22" valgono solo per la prima CPU
**Prova:** RISULTATI.md r. 66 lo dice ("sulla prima CPU"); il piano no. Con i dati della seconda (17,86 e 63,04 µs; 20,57 e 68,40) e il tempo di Verilator fisso escono circa 2 e circa 14-15 agenti.
**Correzione:** aggiungere "sulla prima CPU; sulla seconda circa 2 e 14-15, con il tempo di Verilator tenuto fisso".

### B3. BASSO. Gli esempi di "test così lunghi" non sono detti UVM, e nella fonte già citata ce ne sono di migliori
**Prova:** r. 50-54 parla di test UVM; l'articolo su Questa a più core, letto oggi, non dice UVM per quei chip (nomina solo un banco OVM, da 1 ora), e quello da 4,5 giorni è in VHDL, che noi non leggiamo.
La tabella dell'altro articolo Mentor (UVM ed emulazione) dà tempi di simulazione pura di 151, 86,5 e 53 ore.
**Correzione:** usare quei tre come esempio principale, dopo averli riletti sull'originale.

## Step 0

- **0A Premessa.** Problema vero: il cliente aspetta il lavoro intero, non il chip. Il testo lo dice bene. Se non si fa niente, con un banco che tocca il chip a ogni ciclo si resta a 1,4-2,1×.
- **0C Dove porta.** `solo chip, 3× (traguardo) → banco UVM con pacchetti, misurato contro Verilator → battuti Verilator e VCS su FPGA vera, con licenza`.
- **0D Alternative.** Nessuna scelta di strada da fare: la strada B è decisa. **0E** HOLD SCOPE, dato dall'incarico; frase dell'helper: "Mode: HOLD SCOPE; approved decisions: obiettivo 2 (sì di Mirco, 22/12)."
- **0F e 0H** non si applicano (solo per i modi di espansione). **0G:** un solo file di piano, due programmi piccoli: niente da togliere.
- **0I Prime ore.** Ora 1: quale chip e quale avversario (A2). Ore 2-3: come si misura (A3). Ore 4-5: il viaggio (M1). Dopo: N5 e la spesa (M3, M4).

| Affermazione | Riga di prova | Esito |
| --- | --- | --- |
| 46-58 e 91-117 minuti | `aziende-ai-revisione/REVISIONE.md` r. 170 | giusto |
| 2,14× e 1,50× | `lab/rtl-fpga/obiettivo-uvm/risultato_soglie.txt` r. 4 e 12 | giusto |
| 1,43 / 2,20 / 5,55 | `risultato_soglie.txt` r. 1-3 | conto giusto, uso sbagliato (A1) |
| 1,07 / 1,74 / 1,13 / 4,53 | `risultato_soglie.txt` r. 6 e 14 | giusto a viaggio 0 (M1) |
| circa 4 e 21-22 agenti | RISULTATI.md r. 66 | giusto, manca la CPU (B2) |
| 60-491 volte; 47% e 2 volte; "more than 50%"; HyperSim 4, 8, 12, 16 core senza velocità | pagine web lette oggi | uguali al testo |
| fonti in disaccordo di 10 volte e più | `mercato/MERCATO.md` §4 | giusto |

## Sezioni 1-11

**1. Architettura.** Rilievo M3. Rischio unico: il guscio; il ritorno indietro è tenere il driver sulla CPU (piano B, r. 654).
```
 OGGI   banco UVM (CPU) --ogni ciclo--> guscio --DPI--> motore [chip]
 DOPO   banco UVM (CPU) --ogni transazione--> guscio --> motore [driver+monitor | chip]
 ATTESE N5 -> G1-G4 -> U3-U5b -> pacchetti (modello C++) -> fase 4 -> prova su FPGA -> P3 (licenza) -> "battuto VCS"
```
**2. Errori e rimedi.** Tabella sotto. **3. Sicurezza.** Nessun rilievo: nessun servizio, dato di clienti o chiave nuovi; le licenze del cliente nel cloud sono già NON VERIFICATE nel piano.
**4. Flusso dei dati.** Transazione vuota, persa o in ritardo: le copre "stesso esito"; il protocollo si scrive nel piano dei pacchetti. Nessuna interfaccia utente. Nessun rilievo provato.
**5. Qualità.** Programmi piccoli, stessi risultati nei due modi; usano lo stesso modello, quindi controllano i conti e non le ipotesi (M1, M2).
**6. Prove.** A2 e A3. Prova decisiva: con e senza pacchetti, stesso esito e tempi alternati; prova rotta: un driver nel motore in ritardo di un ciclo deve far fallire il banco (come `prove_rotte_agenti.sh`).
**7. Prestazioni.** A1, M1, M2, B2. **8. Osservabilità.** Bene la regola "senza licenza mai 'battuto VCS'"; il criterio va reso univoco (A2).
**9. Messa in uso.** M4; nessuna migrazione. **10. Lungo termine.** Reversibilità 4/5: è un testo di piano e i pacchetti hanno un piano B. **11. Design.** SKIPPED (no UI scope).

| Cosa può andare storto | Rimedio nel piano | Chi se ne accorge | Stato |
| --- | --- | --- | --- |
| driver non sintetizzabile | resta sulla CPU (r. 654) | chi costruisce | OK |
| il banco non compila in Verilator | banco nel simulatore del cliente (r. 60-62) | compilazione | OK |
| guadagno falso per CPU o modello C++ diversi | nessuno | nessuno, in silenzio | **buco: A3** |
| obiettivo dichiarato raggiunto contro l'avversario debole | nessuno | nessuno, in silenzio | **buco: A2** |
| licenza senza HyperSim | si chiede prima (r. 624) | prima dell'acquisto | OK |

## Voce esterna, registro e uscite

**Voce esterna:** non eseguita. Codex non è installato e l'incarico vieta di lanciare altri agenti. Il revisore esterno del giro resta da fare.

| ID e sezione | Prova | Oggi | Proposto | Stato | Approvazione |
| --- | --- | --- | --- | --- | --- |
| A1 (7), A2 (6), A3 (6) | sopra | testo del diff | correzioni sopra | proposte | raccomandate, "deciso da Claude, da rivedere" |
| M1, M2 (7), M3 (1), M4 (9) | sopra | testo del diff | correzioni sopra | proposte | idem |
| B1 (1), B2 (7), B3 (0A) | sopra | testo del diff | correzioni sopra | proposte | idem |

Approval readiness: PASS come revisione (nessuna correzione è scritta come già accettata; righe A1-A3, M1-M4, B1-B3).

**Fuori da questa revisione:** l'obiettivo in sé (deciso da Mirco); il resto di PIANO-v4 non toccato dal diff; il piano dei pacchetti (non ancora scritto).
**Cosa c'è già:** banco UVM a N agenti, modo 3 e corse alternate (`g0-u0/agenti/`), formula dei costi (PREZZI.md), modello dei tempi (STIMA.md §2). Il testo riusa gli ultimi due; deve riusare anche i primi (A3).
**Distanza dall'ideale:** mancano la misura dei pacchetti, la prova su FPGA e la licenza VCS. **TODO:** zero proposti. **Diagrammi vecchi:** nessuno in PIANO-v4.

## Implementation Tasks

- [ ] **T1 (P1, CC: ~5 min)** riscrivere r. 77-79 (A1). Verifica: coincide con `risultato_soglie.txt` r. 15 e PREZZI.md r. 238.
- [ ] **T2 (P1, CC: ~5 min)** criterio univoco a r. 60-63 e 87-88 (A2). Verifica: il controesempio dà una sola risposta.
- [ ] **T3 (P1, CC: ~5 min)** metodo di misura a r. 646-648 (A3).
- [ ] **T4 (P2, CC: ~15 min)** viaggio e compilazione in `soglie.py` e `soglie.awk`, tabella nel piano (M1, M2). Verifica: uscite uguali.
- [ ] **T5 (P2, CC: ~5 min)** N5 in sezione 3, spesa in sezioni 7 e 9 (M3, M4).
- [ ] **T6 (P2, CC: ~5 min)** B1, B2, B3.

## Reality rows

REALITY: premise-table finding tabella in Step 0, unverified=0, una frase falsa (A1) lab/rtl-fpga/obiettivo-uvm/risultato_soglie.txt:15
REALITY: already-done pass obiettivo e soglie non erano nel ramo, la strada B era solo stimata docs/rtl-fpga/testbench-clienti/STIMA.md:1
REALITY: surface-check pass i due programmi citati esistono e girano lab/rtl-fpga/obiettivo-uvm/soglie.py:1
REALITY: binding-decisions pass rispettato l'ordine UVM poi cocotb docs/rtl-fpga/PIANO-v4.md:132
REALITY: numbers finding soglia delle regressioni diversa dalla fonte (A1) studi/prezzi/PREZZI.md:238
REALITY: deferred-asks pass nessuna issue collegata docs/rtl-fpga/obiettivo-uvm/REVISIONI.md:1
REALITY: pr-count pass nessuna pull request, un solo ramo docs/rtl-fpga/PIANO-v4.md:1

## Completion Summary

| Voce | Esito |
| --- | --- |
| Modo | HOLD SCOPE |
| Rilievi | 0 CRITICO, 3 ALTO, 4 MEDIO, 3 BASSO |
| Sezioni 1-10 | tutte valutate; 11 SKIPPED (no UI scope) |
| Errori mappati | 5, buchi 2 (A2, A3) |
| Proposte di ampliamento, TODO | 0, 0 |
| Voce esterna | non eseguita |
| Lake Score | N/A (nessuna domanda) |
| Registri gstack | non persistiti (vietato dall'incarico) |

## GSTACK REVIEW REPORT

| Review | Trigger | Why | Runs | Status | Findings |
|--------|---------|-----|------|--------|----------|
| CEO Review | `/plan-ceo-review` | Scope & strategy | 1 | ISSUES OPEN (not persisted) | mode: HOLD_SCOPE, 2 critical gaps (A2, A3) |
| Outside Review | non lanciata | Independent 2nd opinion | 0 | unavailable | no completed external review |
| Eng Review | `/plan-eng-review` | Architecture & tests (required) | 0 | non letta | registro gstack non consultato |
| Design Review | `/plan-design-review` | UI/UX gaps | 0 | non serve | nessuna interfaccia |
| DX Review | `/plan-devex-review` | Developer experience gaps | 0 | non serve | nessuna interfaccia |

- **OUTSIDE COVERAGE:** nessuna; Codex non installato, altri agenti vietati dall'incarico.
- **VERDICT:** NON PULITO (3 ALTO); eng review required.

**UNRESOLVED DECISIONS:**
- A1, A2, A3: correzioni raccomandate, da applicare e da far rileggere
- M1, M2, M3, M4, B1, B2, B3: da correggere o da motivare
