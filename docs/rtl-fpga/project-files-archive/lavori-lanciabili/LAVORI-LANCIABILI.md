# Quali lavori del piano si possono lanciare adesso (22/12/2026, ramo `claude/agenti` al commit 42323d4a, 16:50 UTC)

**In breve: se ne può lanciare uno solo, N6a (Gemmini rimisurato, solo la parte che manca). Tutti gli altri devono aspettare.**
N6a non pesta i piedi a nessuno, ma non è urgente: se non si lancia oggi non si ferma niente.
Non ho lanciato nessun lavoro del piano, non ho scritto a nessun thread e non ho cambiato nessun file del repository.

Regola usata: "si può lanciare" solo se tutto quello che gli serve è finito **e** nessun altro sta cambiando i file che tocca o che
legge. Nel dubbio: aspetta.

## Chi sta lavorando adesso

| Lavoro in corso | File che cambia | Stato |
| --- | --- | --- |
| UVM (G1-G2 e banchi U5) | `lab/rtl-fpga/g1-g2/`, `lab/rtl-fpga/g0-u0/` e le stesse cartelle in `docs/` | al giro 5 c'erano 2 rilievi alti (`g1-g2/RISULTATI.md` r. 9-19, commit 41d8d3a8); alle 16:22 UTC il thread ha iniziato a correggerli per il giro 6 (RIPORTATO dalla sua lista dei passi e dalla sua scheda chiusa con la risposta; il file, scritto un minuto prima, dice ancora "fermo") |
| Core ISA v4 | `lab/rtl-fpga/core-v4/`, `docs/rtl-fpga/core-v4/` | revisione aperta: in `RISULTATI-core-v4.md` r. 49 e 65 guasti e revisione sono ancora da scrivere (commit 070f3d6f, 16:50) |
| Shell F2, comandi AWS (P10) | `lab/rtl-fpga/fase3/`, `docs/rtl-fpga/fase3/` | revisione aperta: correzioni del giro 3 alle 16:15 (commit 4dc1c3cf) |

Il lavoro A2 (opzione "pacchi") è finito alle 16:20 (commit fa1ccf40). I thread dei riscv-tests e di Lotus sono fermi per ordine
di Mirco delle 16:11 (scritto nella chat del progetto).

## SI PUÒ LANCIARE ADESSO

### N6a. Gemmini rimisurato col compilatore finito: solo la parte che manca

- **A cosa serve.** Gemmini (l'acceleratore IA aperto) il 17/12 si compilava solo da 42 core nella versione 8×8 e da 70 nella 16×16, e non
  sempre nemmeno sopra, perché un core superava 2.048 registri (MISURATO, `docs/rtl-fpga/gemmini/RISULTATI-GEMMINI.md` r. 117-118 e 126-128).
  Dopo, il compilatore ha imparato a sistemare quei casi. N6a dice da quanti core si parte adesso.
- **Una parte è già uscita durante la revisione.** Il revisore esterno del giro 3, per controllare la ricetta, ha fatto 26 delle 81 prove (26 delle 41
  del 16×16, nessuna dell'8×8) in una cartella temporanea (16:42-16:51 UTC, 0 €). Una corsa sola, non ancora rivista né salvata nel repository: script e uscite sono in
  `gemmini-16x16-revisore/`, accanto a questo file. Ricetta usata: codice di 924dc4a9 e `compila_v2.py` di 0d5084c4; FNX-IR con sha256 che comincia per
  `028ab908a756c89e`, uguale a `n4-memoria/risultati/rigenera.txt` (RIPORTATO dal revisore: la cartella con il codice non c'è più).

| 16×16 | Passa | Non passa |
| --- | --- | --- |
| Regole vecchie (2.048 registri insieme) | 58, 61, 64, 68, 69, 71-76, 78, 80 core (80: 3.969, uguale al 18/12) | 51, 54, 55: programma troppo lungo |
| Regole del core di oggi (1.792 per i calcoli, 256 per la rete, `contratti/ISA.md` §9) | 70, 96, 112, 128, 160 core | 69, 77, 79, 80, 88: troppi registri per i calcoli |

- **Cosa vuol dire.** Con le regole vecchie si scende da 70 a 58 core. Con le regole del core di oggi, sotto 70 è stato
  provato solo 69, che non passa: se si scende non si sa ancora. Un "non passa" qui vuol dire "non con lo strumento di prova di oggi", che non sa spostare
  i registri con le regole nuove: a 80 core un'altra prova ha trovato posto per tutti (`n4-memoria/BANCO-DIVISO.md` r. 20-22 e 57). La
  soluzione vera è il compilatore per il core scelto, che è fra i lavori che aspettano.
- **Cosa manca:** l'8×8, regole vecchie a 28-41 e 43 core; l'8×8, regole di oggi, agli stessi numeri più 42, 44, 48, 52, 56, 64, 72, 80, 96, 128; il
  16×16, regole di oggi a 58, 61-66, 68, 71-76, 78. Poi il risultato scritto nel repository e la revisione.
  Il 16×16 con regole vecchie a 62, 63, 65, 66 non serve: il minimo è già 58 e non cambia.
- **Cosa non si prova, perché non può riuscire:** ancora meno core. Il programma è di circa 120.000 istruzioni (8×8) e 217.000 (16×16), e un core
  ne tiene 4.096: servono almeno 30 e 53 core (istruzioni MISURATE in `gemmini/risultati/compilatore-1..5.json`; 28 e 29 sono il controllo).
- **Cosa non dà.** Decide solo la parte "registri" di N6c. Il limite delle memorie resta (`dividi.py` non è cambiato dal 16/12), e
  resta anche la velocità che non migliora con più core: a 96, 112, 128 e 160 core i numeri sono uguali a quelli del 17/12. Più FPGA non le misura.
- **Nel piano c'è, e per adesso.** `PIANO-v4.md` r. 809: "N6 | ora e fase 3 | Gemmini rimisurato col compilatore di fine fase 2";
  `docs/rtl-fpga/controllo-piano/CONTROLLO.md` r. 297: 0,5 giorni (STIMATO), 0 €. La prova con le regole di oggi è un'aggiunta mia.
- **Quello che gli serve è finito.** Fase 2 chiusa il 18/12 (924dc4a9). La correzione dei registri è del 17/12 alle 19:17 (9407c5bf), dopo la
  misura di Gemmini delle 17:25 (35211c7a).
- **File che tocca:** solo `lab/rtl-fpga/gemmini/` e `docs/rtl-fpga/gemmini/` (ultimo commit 35211c7a, 17/12). Nessun lavoro in corso li usa:
  cercato "gemmini" in core-v4, isa-v4, fase3, fase3a, g0-u0, g1-g2, n5-clock, compare solo nel testo di due rapporti di fase3 e del progetto N5.
- **File che legge e non cambia:** `lab/rtl-fpga/fase1/`, `lab/rtl-fpga/fase2/`, `lab/rtl-fpga/idee-fable/due_rocket.py` e `knockout.py` (solo come strumento: non è
  un nuovo lavoro su Fable), `lab/rtl-fpga/fase3/programmi/compila_v2.py` (fermo dal 21/12, commit 0d5084c4).
- **Dove ho cercato se era già fatta:** `gemmini/risultati`, `n4-memoria` (anche `banco-diviso`), `luce-giro4`, `luce-giro5-ia`, `fase2`, `fase3a`,
  `capacita`, `git log`. Nel repository, dopo il 17/12 alle 19:17, c'è solo il 16×16 a 80 core (`n4-memoria/risultati/rigenera.txt` r. 13-17).
- **Condizione per non pestare i piedi a N5:** convertitore e compilatore fermi al commit 924dc4a9 (il convertitore è cambiato oggi, 5b6af70b);
  `compila_v2.py` da 0d5084c4; il chip 16×16 salvato (`n4-memoria/generati/gemmini16.fir.xz`) dal ramo di oggi. L'8×8 si rigenera con
  `installa.sh`, `installa-rocket.sh` e `installa-gemmini.sh`, in quest'ordine.
- **Il mio consiglio: si può lanciare, ma conviene farlo una volta sola, col compilatore del core scelto.** Il resto della misura, fatto oggi, usa un
  compilatore che per il core vero va comunque cambiato, quindi dopo andrebbe rifatto. È un parere: decide Mirco.
- **Non è urgente:** dopo di lui viene solo N6c, che aspetta anche altro. Nessun lavoro in corso è fermo per questo.

## DEVONO ASPETTARE

### UVM e cocotb

| Lavoro | Cosa aspetta | File, e chi li usa | Prova |
| --- | --- | --- | --- |
| G3, poi G4 (con P0 e P1 sul guscio generato) | la chiusura di G1-G2 | il guscio, `lab/rtl-fpga/g1-g2/`: lo sta cambiando il thread UVM | `PIANO-v4.md` r. 113 (stesso thread), 114, 122; `g1-g2/RISULTATI.md` r. 9-19 |
| U3 | G1-G4 e una funzione nel motore che scrive le memorie | guscio (thread UVM) e motore della fase 2 | `PIANO-v4.md` r. 113; `g1-g2/RISULTATI.md` r. 243-247 |
| U4, U5 finale, U5b | il guscio finito (G1-G4); per i chip con più clock o reset asincrono anche la riga qui sotto | stessi file del thread UVM | `PIANO-v4.md` r. 113 |
| Guscio con più clock e reset asincrono (l'ultimo pezzo di N5) | G1-G4 | guscio: thread UVM | `CONTROLLO.md` r. 277; `n5-clock/RISULTATI-n5.md` r. 90-92 |
| Pacchetti UVM | la chiusura del lavoro UVM in corso, più G1-G4 e U3 | guscio e stessi file del thread UVM | `PIANO-v4.md` r. 116: "insieme si pesterebbero i piedi" |
| C6 | il runtime e la FPGA | runtime (non c'è ancora) | `PIANO-v4.md` r. 523 |
| G5, U5c parte 2 | G4, i pacchetti UVM, il sì alla correzione del convertitore | `fase1/fnxir/converti.py`, guscio | `PIANO-v4.md` r. 115, 117, 635, 764 |
| P2, P3 | G4, un banco di U5, i pacchetti UVM (che vengono prima) e il sì di Mirco (P3: anche la licenza) | guscio | `PIANO-v4.md` r. 118, 634-635, 762-766 |
| cocotb (K0-K2) e N2 | UVM finita, pacchetti UVM e prova finale della fase 5 | guscio | `PIANO-v4.md` r. 119, 634-635, 805 |

### FPGA e AWS

| Lavoro | Cosa aspetta | File, e chi li usa | Prova |
| --- | --- | --- | --- |
| Simulazione con il kit AWS e prima sintesi | la fine della revisione di P10, poi Mirco incolla il comando (il suo sì di massima è del 22/12 alle 10:30) | `lab/rtl-fpga/fase3/aws/`: thread shell F2 | commit 4dc1c3cf; `fase3/P10-kit-sintesi-piano.md` r. 3-6; `contratti/CL.md` r. 34-39 |
| Le 30 sintesi | la simulazione, la scelta di Mirco fra core di oggi e core v4, la forma O8 delle memorie, lo scambio fra FPGA nella shell (riga sotto) e il sì di Mirco alla spesa | `lab/rtl-fpga/fase3/`: thread shell F2 | `CONTROLLO.md` r. 361-363, 250-251; `PIANO-v4.md` r. 829; `ISA-v4.md` §10 |
| Scambio fra FPGA dentro la shell, abbastanza veloce per 8 FPGA; con il core v4 anche l'attacco del core alla shell (da stimare) | la chiusura di P10 (stessi file), la chiusura del core v4 e la scelta fra i due core | `lab/rtl-fpga/fase3/f2/`: thread shell F2 | `contratti/CL.md` r. 145, 154-156; `fase3/P9-shell-F2-piano.md` r. 41; `PROGETTO-core-v4.md` r. 12-13 |
| "Corri da solo", regola e parte 2 nel core | la stessa scelta: con il core v4 è già dentro e non serve | core della fase 3: thread shell F2 | `PIANO-v4.md` r. 445-447; `fase3/PROGETTO-fase3.md` r. 118-119; `ISA-v4.md` r. 283-284, 450 |
| Prove su 1 FPGA e N6b (Gemmini su FPGA) | le sintesi e il sì alla spesa | core della fase 3 | `PIANO-v4.md` r. 109; `CONTROLLO.md` r. 298 |
| Misura dello scambio su 8 FPGA (3a) | la quota AWS da 192 vCPU e il sì alla spesa | — | `PIANO-v4.md` r. 103; `lab/rtl-fpga/fase3a/RISULTATI.md` r. 10, 159 |
| Programma per 8 FPGA ("runtime host"), con "corri da solo" | la simulazione con il kit AWS, che non è mai stata fatta, la scelta fra i due core (il v4 cambia questo programma) e il sì alla fase 4 | `lab/rtl-fpga/fase3/host/`: thread shell F2 | `PIANO-v4.md` r. 107; `ISA-v4.md` r. 446-453; in `fase3/aws/risultati/` c'è solo `stima-yosys.txt` |
| Chip grande (lr10), sintesi e misura della fase 4 | le sintesi della fase 3 e il sì alla spesa. Su questa macchina lr10 (97 core) non ci sta: già 96 core non si elaborano | — | `PIANO-v4.md` r. 108-109, 811; `fase1/RISULTATI-fase1.md` r. 16-19 |
| N8 (tempo da una modifica a test finito) | la compilazione di lr10. La parte di ricerca (0,5 giorni, tempi pubblicati dagli altri) potrebbe partire, ma il piano la mette in fase 4 e i dati invecchiano: farla ora vuol dire rifarla | — | `PIANO-v4.md` r. 811; `CONTROLLO.md` r. 318-324 |
| N7 (Lotus) | la prova su FPGA aspetta la fase 4. Il thread Lotus dice che nel codice pubblico mancano i due chip da confrontare (RIPORTATO): restano i numeri pubblicati, oppure lr10 nel compilatore di Lotus, che chiede un nuovo sì di Mirco | — | `PIANO-v4.md` r. 810, 830; `CONTROLLO.md` r. 312-316 |

### Compilatore

| Lavoro | Cosa aspetta | File, e chi li usa | Prova |
| --- | --- | --- | --- |
| Compilatore per il core v4 (10 giorni, STIMATO) | la chiusura del core v4: parte dal codice che quel thread sta ancora cambiando. Serve solo se si sceglie il core v4 | `core-v4/` (thread core v4); legge `fase3/programmi/` | `PROGETTO-core-v4.md` r. 172-189 |
| Compilatore per il core di oggi su più FPGA | la scelta di Mirco fra i due core: serve solo se resta quello di oggi | `fase2/compilatore/`, `fase3/programmi/` | `contratti/ISA.md` r. 215-217; `fase3/PROGETTO-fase3.md` r. 120 |
| Due cicli insieme (V = 2, "scambio sovrapposto", leva R1): schedule e doppia copia 7 giorni, modello C++ 3, numeri 3 (STIMATI); i messaggi per valore sono già nel compilatore v4 | il compilatore v4; i numeri finali anche la misura dello scambio su 8 FPGA | compilatore e modello del core v4: thread core v4 | `PIANO-v4.md` r. 338-347; `ISA-v4.md` r. 429, 488; `PROGETTO-core-v4.md` r. 187 |
| O8 (memorie dati solo in alcuni core, 3-4 giorni) | il core v4 chiuso: cambia le regole del core mentre lo stanno provando. Poi la scelta fra i due core, perché regole e compilatore sono diversi. Va fatto prima delle 30 sintesi | regole del core, compilatore, modelli | `n4-memoria/N4-MEMORIA.md` r. 50-66 |
| "Pacchi" dentro il compilatore | la chiusura di G1-G2 e del core v4, che usano quel file, poi il sì di Mirco. Non è urgente: funziona già da fuori | `fase2/compilatore/compila_fpga.py`: lo usano il thread UVM (`g1-g2/programma.py` r. 17) e il core v4 (tramite `fase3/programmi/compila_v2.py` r. 27) | `fase3a/pacchi/RISULTATI-PACCHI.md` r. 50-51, 97-98 |
| N6c (limiti del compilatore su Gemmini) | il risultato di N6a, la scelta fra i due core, il compilatore di quel core e O8, che cambia lo stesso file | `fase2/compilatore/dividi.py` | `CONTROLLO.md` r. 299; `N4-MEMORIA.md` r. 286 |

### Riserva

| Lavoro | Cosa aspetta | File, e chi li usa | Prova |
| --- | --- | --- | --- |
| Leve di velocità R3-R6 e R8 | la misura dello scambio su 8 FPGA (R1 è la riga "due cicli insieme"; R2 e R7 sono fatte) | — | `CONTROLLO.md` r. 335 |
| Riga nuova sul cliente e sette pagine del sito | il sì di Mirco, non urgente | — | `CONTROLLO.md` r. 373-374 |

### Prove finali e prodotto

| Lavoro | Cosa aspetta | File, e chi li usa | Prova |
| --- | --- | --- | --- |
| riscv-tests e `$display`/`$finish` sul modello | il runtime host. In più Mirco ha fermato quel thread oggi | motore della fase 2, che il guscio UVM usa | `PIANO-v4.md` r. 110 |
| Prova finale della fase 5 | tutta la fase 4 | — | `PIANO-v4.md` r. 111 |
| Riga di comando e CI (fase 6), N9 | le sintesi della fase 4; per la CI anche il sì di Mirco ai minuti di GitHub Actions | — | `PIANO-v4.md` r. 120, 747-750, 812 |
| Prova di un estraneo e pagina con i numeri | la fine della fase 5 e il sì di Mirco a contattare l'estraneo e a pubblicare la pagina | — | `PIANO-v4.md` r. 121, 682, 747-750 |

## Già fatti: non vanno lanciati

N1 (commit dd33b9a7), N3 (parte gratis e 1 FPGA: `lab/rtl-fpga/fase3a/RISULTATI.md`; conto 8 × 8: `docs/rtl-fpga/fase3a/a2/RISULTATI-A2.md` r. 132), N4 (`n4-memoria/N4-MEMORIA.md`; i suoi punti
aperti A1, A3 e A5 aspettano O8, lr10 e la sintesi), P0 e P1 sul guscio a mano (`lab/rtl-fpga/g0-u0/RISULTATI.md` r. 209-213), N5 (chiuso, commit 5b6af70b, tranne il guscio: vedi sopra; le ultime correzioni non sono state rilette da un revisore, `n5-clock/RISULTATI-n5.md` r. 704), knock-out fine R2 (`CONTROLLO.md`, riga R2), A2 e pacchi (fa1ccf40), U5c
parte 1 (l'ultimo Verilator è ancora 5.054, controllato oggi: non si rifà), Verilator su più core
(`verilator-veloce/RISULTATI-MULTITHREAD.md`), scambio su 1 FPGA (`lab/rtl-fpga/fase3a/RISULTATI.md`).

## Cosa ha verificato / cosa NON ha verificato

- **Verificato:** le dipendenze sul piano, i file toccati sul `git log`, lo stato dei thread alle 16:51 UTC, e per ogni misura se esiste già.
- **NON verificato:** i file che gli altri thread stanno cambiando e non hanno ancora caricato; il lavoro fatto dall'altro account (la prova
  mirata di N5): per questo N6a usa il codice fermo al 18/12.
- Questa lista vale adesso. Quando si chiude G1-G2, il core v4 o P10 va riguardata.

## Revisione

Cinque giri, ognuno con gstack (`review` completa con tutti gli specialisti, applicati in linea dallo stesso revisore) e un revisore esterno nuovo
(un'altra istanza di Claude con solo i file e la domanda). La conclusione "solo N6a" non è mai cambiata.

| Giro | gstack (critici / alti / medi / bassi) | Revisore esterno |
| --- | --- | --- |
| 1 | 0 / 0 / 5 / 4 | 0 / 0 / 4 / 2 |
| 2 | 0 / 0 / 1 / 8 | 0 / 0 / 1 / 1 |
| 3 | 0 / 0 / 1 / 4 | 0 / 0 / 0 / 3 |
| 4 | 0 / 0 / 1 / 6 | 0 / 0 / 1 / 2 |
| 5 | 0 / 0 / 2 / 3 | 0 / 0 / 2 / 0 |

I due medi del giro 5 sono gli stessi per tutti e due: a tre righe del compilatore (O8, "pacchi", N6c) mancava una parte di quello che
aspettano. Corretti, ma **le ultime correzioni non sono state rilette da un revisore**: mi sono fermato ai 5 giri della regola.
