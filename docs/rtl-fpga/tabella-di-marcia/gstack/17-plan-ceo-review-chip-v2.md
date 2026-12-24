# plan-ceo-review (HOLD SCOPE), prova sui chip, seconda versione, 24/12/2026

**Esito: NON PULITO. 0 CRITICO, 1 ALTO, 8 MEDIO, 1 BASSO.** Le decisioni di Mirco non sono in discussione.

P3 = `PROVA-300-CHIP.md`, W = `lab/rtl-fpga/tabella-di-marcia/works.csv`, TM = `TABELLA-DI-MARCIA.md`, L = `LAVORI-24-12.md`.

## Cosa ha verificato / cosa NON ha verificato
- **Verificato:** `calendar.py` rifatto, uguale a `calendar.txt`; `calendar.awk` dà gli stessi inizi e fini; `campaign.py` e `campaign.awk` danno gli stessi numeri; le somme (210, 270, 205 medi, 45 grandi) tornano; HighTide e MHRC-Bench letti sul web (con uno strumento che riassume); documenti citati.
- **NON verificato:** la taglia dei 13 medi già scelti (Yosys qui non c'è e potevo scrivere solo questo file); se i chip grandi si compilano; prezzi AWS; pagina di Google; lo stato di oggi degli altri thread; le durate, che sono stime.
- **Skill:** gstack letto e seguito a mano, tutte le sezioni. Saltati: script di avvio, registri, telemetria, domande e voce esterna, come chiesto. Il revisore esterno va lanciato a parte. Le correzioni sono proposte, non applicate.

## Risposte
- **Rispetta le decisioni di Mirco? Sì, nell'ordine e nella scelta:** 25 chip dopo il traduttore pulito (W: C1 dopo R1); gli altri dopo il controllo di gennaio (CL e CU dopo L2); FPGA ed esame dopo il 5,5× misurato (C4 dopo F3, C5 dopo C4); 0 piccoli e 15 grandi su 60 nell'esame; zero sbagliati.
- **È fattibile?** I primi 25 e il primo esame sì, se i chip grandi reggono. Il secondo esame, con i numeri di P3, no (A1). Quindi il 6 marzo sta in piedi se si passa al primo colpo; il 21 aprile no.
- **Percentuali:** giuste (5, 6, 8, 18 su 100; 88, 66, 19 e 74 volte su 100).
- **Che cosa può partire adesso: solo C0**, gratis, con il sì di Mirco. La cartella `lab/rtl-fpga/chip-campaign/` non esiste e nessun controllo automatico di GitHub guarda lì. Prima di scaricare i chip si scrivono: il comando esatto di Yosys, la regola del reset (M7), i cicli per i grandi (M6). C1 aspetta il traduttore pulito. CL, CP, CQ, CU, CV aspettano il controllo di gennaio.

## Rilievi

### A1. ALTO. Il secondo esame non può valere: mancano i chip grandi
- P3 r. 77: l'esame vale solo con 15 grandi. P3 r. 47: per nome ce ne sono circa 30. P3 r. 57: 4 si usano nei primi 25.
- Conto: 30 − 4 − 15 (primo esame) = **11 per la riserva, ne servono 15.** Questo anche se non ne cade nessuno.
- I nomi veri sono meno. lr10 è un Rocket con più core (`BigRocket10x10CoreMeshConfig`, L r. 145) e Rocket è già nei primi 25; Vortex è già fra i medi dei primi 25 (r. 56) e "Vortex con più core" è contato di nuovo; Eyeriss v2 ha 300.000 celle e la regola dice "oltre 300.000". Restano 27: 27 − 4 − 15 = **8**.
- La data del 21 aprile suppone il secondo esame passato (r. 12 e W, C5). P3 dice che i grandi finiscono solo al **terzo** esame (r. 100).

**Correzione:** scrivere subito che oggi il secondo esame ha solo 8-11 grandi e che il 21 aprile vale solo se se ne trovano altri. In C0, gratis, contare le celle di tutti i nomi grandi. Se dopo il conto la riserva non arriva a 15, dirlo a Mirco **prima di aprire il primo esame**: decide lui. La soglia non si abbassa da sola.

### M1. MEDIO. Il cancello prima dell'esame può non avere nessun chip grande
- P3 r. 88: CG guarda i chip 101-150, senza dire quanti grandi. P3 r. 48: se i grandi mancano, il lavoro è l'ultimo a riceverne. `campaign.py` r. 29: nell'onda liscia i grandi fermi al cancello sono 0.
- Controesempio: i medi non si fermano mai, i grandi 1 volta su 10. Il cancello con 50 medi passa sempre; l'esame con 15 grandi passa solo 55 volte su 100 (0,9^15 + 15 × 0,1 × 0,9^14). Si bruciano 15 grandi che non si ricomprano (A1).

**Correzione:** fissare la composizione del cancello, per esempio almeno 5 grandi alla prima corsa. Se non ci sono, scrivere che il cancello non dice niente sui grandi.

### M2. MEDIO. Il 3 gennaio per i primi 25 contraddice i giorni di correzione del piano
- `campaign.py` r. 29: nei primi 25 se ne fermano 8, di cui 2 grandi. Con la sua regola: 6 × 0,5 + 2 × 2 = **7 giorni**. W dà a C1 **4 giorni**, "causes fixed" compreso.
- Rifatto `calendar.py` con C1 7 e C2 9 (lì il conto dà 9, W dice 8): C1 finisce il **06/01**, CL l'08/01, CG il 28/01. Esame 27/02 e prodotto 06/03 non cambiano.

**Correzione:** C1 a 7 giorni e C2 a 9 in tutti e due i file dei lavori; in P3 06/01 al posto di 03/01. Oppure dire che il 03/01 è la fine della **prima corsa**, non delle correzioni.

### M3. MEDIO. Per le ondate in più del cancello mancano 50 chip
- W, CG: con intoppi "two more waves of 50 new chips" = **100 chip**. P3 r. 62: la scorta è **50**, e deve anche sostituire chi non si può contare.

**Correzione:** lista con almeno 150 di scorta (anche solo medi), oppure una sola ondata nel caso con intoppi. Aggiungere la preparazione: 100 medi × 30 minuti = 50 ore, circa 3 giorni con due thread.

### M4. MEDIO. 40 banchi UVM in 20 giorni non tornano con l'altra stima del piano
- W: CU e CV danno 20 banchi in 10 giorni, cioè **mezzo giorno l'uno**. W, BR: **un** banco, scelto o scritto, 6 giorni (quello è grande). P3 r. 49 dice che i banchi mancanti li scriviamo noi. Dei 3 pubblici provati uno solo passa il convertitore.
- Se ogni banco chiede un giorno e mezzo, `calendar.py` dà CV al 09/03, esame al 14/03 e prodotto al **21/03** invece del 06/03. Il margine è 25 giorni.

**Correzione:** cercare i banchi pubblici per primi e contarli; stimare a parte quelli da scrivere; scrivere in P3 da quanti in su il lancio si sposta.

### M5. MEDIO. "20 minuti" per i chip grandi vale per lr10, non per gli altri: i 313 € sono bassi
- P3 r. 42: 2 ore di Verilator = 20 minuti da noi "a 5,5×". Il 5,5× è su lr10, circa 20 milioni di porte (`CAPACITA.md` r. 24).
- Sul Rocket grande, un core, i nostri file danno **171 kHz contro 170 di Verilator**, cioè 1 volta (`fase2/NUMERI.md` r. 76: noi STIMATO, Verilator MISURATO su un thread). Più il chip è piccolo, più Verilator è veloce.
- Stesso conto di `campaign.py`, cambiando solo i minuti dei 15 grandi dell'esame:

| Quante volte Verilator | Minuti | Un esame | Con il secondo |
| --- | --- | --- | --- |
| 5,5 | 22 | 321 € | 502 € |
| 2,4 | 50 | 446 € | 753 € |
| 1,3 | 92 | 635 € | **1.130 €** |
| 1 | 120 | 758 € | **1.376 €** |

Il tetto è 777 €. In più TM r. 77 dice che confrontare a ogni ciclo rallenta il motore, e P3 r. 67 lo chiede.

**Correzione:** fissare un tempo massimo per chip sulla FPGA (per esempio 20 minuti) e scrivere quanti cicli copre, oppure rifare il conto per taglia. Un chip che sta in una FPGA può girare su una (2,27 € l'ora invece di 17,80), ma allora non prova lo scambio: va scritto. Il sì ai soldi si chiede con il conto rifatto.

### M6. MEDIO. Sul modello un chip grande non può fare "il suo programma fino alla fine"
- P3 r. 67 lo chiede per ogni chip, e fino a CV tutto gira sul modello. L r. 38: sul 64 core il modello, con il confronto, fa 3,7-4,1 cicli al secondo; 451.524 cicli di lr10 intero vogliono fino a circa **10 giorni**.
- Anche alla velocità del 64 core, 451.524 cicli sono 31-34 ore per una corsa, su un chip solo. C1 dura 4 giorni e ha 4 grandi.

**Correzione:** sul modello, per i grandi: N cicli dal reset, scritto prima (almeno 2.000 × 3), più finestre da stati salvati. Il programma intero solo in C4 e C5. Scrivere quanti cicli sono coperti.

### M7. MEDIO. Manca la regola sul reset, e così un valore iniziale sbagliato non si vede
- `PIANO-v1-due-lettori.md` §5.3: in una delle 3 corse il reset parte **spento**, "perché un reset attivo dal primo istante riscrive i registri e nasconde proprio i valori iniziali sbagliati". P3 r. 67 dice solo "ingressi a caso, 3 volte, almeno 2.000 cicli".
- Un chip con un valore iniziale tradotto male, reset subito attivo, esce "Uguale". Tocca la regola "zero sbagliati".

**Correzione:** richiamare in P3 le regole di §5.3 (tre semi, reset spento all'inizio in uno, istruzioni valide per i processori) e i limiti di sicurezza di §5.4 per il codice di sconosciuti.

### M8. MEDIO. La frase per il cliente è falsa se un chip si ferma
- L'esame passa con 59 uguali e 1 fermo. P3 r. 111 fa dire "Su 60 chip mai visti, zero risultati diversi": ma quello fermo non ha dato un risultato. E dopo la correzione non è più "mai visto". La frase non dice neanche se è servito il secondo esame.

**Correzione:** "Su 60 chip mai visti: 59 uguali a Verilator, 1 non è partito ed è stato corretto dopo, zero risultati sbagliati." Se è il secondo esame, dirlo.

### B1. BASSO. L'elenco citato non contiene tutti i 24 nomi
P3 r. 47 dà un solo link per i 24. Letta la pagina, BOOM, MemPool, OpenC910 e Tenstorrent non risultano. **Correzione:** un indirizzo per nome, che C0 deve comunque scrivere.

## Le sezioni della skill
**0A.** Problema giusto: senza questa prova si venderebbe con un solo chip intero provato. **0B.** Da riusare: banco di confronto e 22 chip del traduttore, letti a un commit fissato; compilatore, modello, guscio UVM. **0C.** Oggi 1 chip → 150 più un esame → fra 12 mesi chip nuovi ogni mese. **0D-0E.** HOLD SCOPE, chiesto da chi ha lanciato la revisione; nessuna scelta nuova di strada. **0G.** Nessun taglio e nessuna aggiunta di prodotto. **0I.** Prima ora: regole. Ore 2-3: Yosys e file di ogni chip. Dopo: i grandi, che sono la sorpresa più probabile.

- REALITY: premise-table finding, unverified=2 (chip grandi disponibili, banchi UVM), P3 r. 47-49
- REALITY: already-done pass, un solo chip intero, `CONSEGNA.md` r. 22
- REALITY: surface-check finding, programma intero sul modello, L r. 38
- REALITY: binding-decisions pass, ordine rispettato, W righe C0-C5
- REALITY: numbers finding, C1, scorta e costo, `campaign.py` r. 29 e W
- REALITY: deferred-asks pass, nessuna issue collegata
- REALITY: pr-count n/a

**1, architettura.**
```
traduttore pulito -> C1 (25) -+
controllo di gennaio (L2) ----+-> CL -> CP -> C2 -> CG [M1, M3] -----+
                              |        \-> CQ (esame, riserva) [A1] -+
controllo di gennaio -> CU -> CV [M4] -------------------------------+-> C5 esame -> lancio
5,5x misurato (F3) --------------------> C4 [M5] --------------------+      | no
                                                          riserva [A1] <----+
```
**2, errori e guasti.**

| Cosa va male | Coperto? | Che cosa si vede |
| --- | --- | --- |
| valore diverso | sì | esame non passato |
| valore iniziale sbagliato | **no** (M7) | niente |
| chip fermo o lento | sì | "fermo" |
| pochi bit mossi, Verilator con due risposte | sì | chip sostituito |
| grandi finiti | in parte (A1) | secondo esame non valido |
| errore nel circuito del motore | dichiarato, fuori dal conto | altro sì di Mirco |

**3, sicurezza:** codice di sconosciuti, vedi M7. **4, casi limite:** M8. **5, qualità:** i due modi di calcolo hanno le stesse ipotesi, quindi non vedono M2 e M5. **6, prove:** il test più cattivo è un grande con più clock e programma lungo; prima di C4 non c'è (M1, M6). **7, tempi:** M5, M6. **8, cosa si vede:** salvare sempre l'esito della prima corsa di ogni lotto. **9, lancio:** ordine giusto. **10, lungo periodo:** si torna indietro facilmente (5 su 5), tranne i chip d'esame, che si aprono una volta sola. **11:** SKIPPED (no UI scope).

**Non in ambito:** soglie e ordine decisi da Mirco; TM, che descrive ancora la versione di prima.
**Scelte aperte:** una, di Mirco, solo se i grandi per la riserva non bastano (A1).
**Riassunto:** Step 0 e sezioni 1-10 fatte, 11 saltata; 1 vuoto grave (A1); voce esterna non lanciata qui.
