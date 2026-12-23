# Giro 2, gstack: `plan-eng-review` sul piano (versione 2) e `review` sul codice di C3, 23/12/2026

**Cosa vendiamo e a chi** (`PIANO-v4.md` r. 40-42): ore di simulazione RTL più veloci di Verilator, dentro la CI, a startup di chip. Qui non ci sono numeri di mercato.

| Critici | Alti | Medi | Bassi | Esito |
| --- | --- | --- | --- | --- |
| 0 | 0 | 2 | 6 | **PULITO** |

**In breve:** non ho trovato nessun programma vietato che passa, nessun programma giusto rifiutato e nessun risultato sbagliato. I rilievi sono sulla memoria nelle corse lunghe, su quello che le prove non coprono e su alcune scritte. I rilievi del giro 1 sono chiusi; resta una differenza piccola in uno (B6).

Commit visto: `036f3ed6`. I miei programmi stanno in `/tmp/c3-gstack-2/`: sono temporanei, i risultati sono qui. Il codice non è stato toccato.
Percorsi corti: `modello`, `prove`, `guasti`, `genera` = i file `*_v5.py` in `lab/rtl-fpga/corsia-v4/`.

## Medi

### M1. Una corsa lunga riempie la memoria: i "200 cicli" di P7 in una corsa sola non ci stanno
`prove` r. 759-770: P7 gira 5 Vcycle e moltiplica il tempo per 200. La memoria non la guarda.
L'interprete non butta mai le annotazioni dei Vcycle passati: `colleg` (nasce in `modello_v4.py` r. 372) e, nuove di C3, `letti`, `xsend`, `caselle` (`modello` r. 178). Si svuotano solo quando parte una corsa.

Prova (`memoria.py`, lo stesso circuito di P7, una corsa sola):

| Vcycle | 0 | 5 | 10 | 20 | 30 |
| --- | --- | --- | --- | --- | --- |
| memoria, MB | 148 | 610 | 1.027 | 1.862 | 2.858 |

- Sono circa 90 MB per Vcycle. A 200 Vcycle fanno circa 18 GB (STIMATO, in linea retta; non l'ho lanciato per non bloccare la macchina): qui ce ne sono 15. Il piano (r. 69) dice "sotto 1 GB".
- Con 20 corse da 1 Vcycle la memoria resta ferma a 279 MB. Quindi C5a può usare l'interprete, ma con corse corte, e oggi non è scritto da nessuna parte. L'esempio in cima a `modello` usa `m.corsa(100)`.

**Correzione:** in `Fpga` di `modello`, a ogni Vcycle chiuso (`_chiudi`), buttare le voci di `colleg` con ciclo già passato e svuotare `letti`, `xsend`, `caselle`. Provato fuori dal repo su questo circuito: **287 MB fissi a 30 Vcycle**, circa lo stesso tempo (102 s contro 100). Poi P7 misura anche la memoria, e un guasto in P8 toglie la pulizia.

### M2. P8 dice "ogni regola", ma tre regole si possono rompere senza che nessuna prova se ne accorga
Piano r. 62: "ogni regola nuova di `modello_v5.py`, limiti compresi, tolta o sbagliata una alla volta". Ho provato altri 22 cambi con lo stesso programma di P8 (`_corri`): 11 presi, 11 sfuggiti. Di questi 11, tre cambiano davvero una risposta (`buchi.py`):

| Cambio sfuggito | Programma | Risposta giusta | Con il cambio |
| --- | --- | --- | --- |
| `modello` r. 204: `autore` tiene solo l'ultima scrittura | il posto 7 fa `GETC r` nel ciclo in cui il posto 0 riscrive `r` | riporto 1 | programma giusto rifiutato (K10) |
| `modello` r. 244: `x[0] < T` diventa `<=` | un temporaneo letto nel ciclo in cui nasce | rifiutato | accettato |
| `modello` r. 322: `di_corsia` vero solo sulla FPGA 0 | 60 `XSEND` di fila dalla corsia della FPGA 1 | 15 valori in coda | 5 |

- Causa dei primi due: `genera` r. 59 non riusa mai un registro ("mai riusati"). C2 invece dovrà riusarli. Causa del terzo: la prova della coda in P9 usa una FPGA sola.
- **Il codice di oggi è giusto.** Ho rinominato i registri di 400 circuiti fatti come in P2 (semi 0-199 e 1000-1199) perché si riusino appena liberi (27.469 riusi, 7.400 nella corsia, 2.577 nello stesso ciclo dell'ultima lettura o della fine della scrittura): 9.383 Vcycle, **0 differenze** dall'interprete RTL (`riuso.py`).
- Gli altri 8 non cambiano nessuna risposta che un programma permesso possa vedere, o si vedono solo in casi laterali: `strada` (vedi "Consigli"), `scritto` di prima, casella senza Vcycle, `p.isa`, `p.doc`, `letti` non azzerati, riporto iniziale, `SEND` da un registro oltre R (viene fermato lo stesso, ma più tardi).

**Correzione:** in P2 una parte dei circuiti riusa i registri appena liberi; in P6 i due casi a mano della tabella; in P9 la coda anche sulla FPGA 1. I tre cambi entrano in `guasti`.

## Bassi

### B1. I numeri di P7 in `RISULTATI.md` non sono quelli del file
`RISULTATI.md` r. 16: "2,2 s per Vcycle, 200 cicli in 7,4 minuti". `risultati/prove.txt`, riga P7: **2.29 s e 7.6 minuti**. Il mio rilancio: 2.50 s e 8.3 (macchina divisa con altri). Tutti gli altri numeri corrispondono.
**Correzione:** scrivere 2,3 s e 7,6 minuti.

### B2. `risultati/guasti.txt` non è l'uscita di una corsa sola
`guasti` stampa nell'ordine della lista (`imap`). Nel file due righe sono fuori posto: "isa non guardato" è la prima della lista e nel file sta alla riga 76; "K7 verso una corsia che non c'è" è la 54ª e sta alla 77. Quindi sono state aggiunte dopo, insieme al totale.
Il totale regge: i 77 nomi ci sono tutti, i 77 testi si trovano una volta sola nel codice, e quei due rilanciati con `--solo` sono presi.
**Correzione:** dopo le correzioni di questo giro rilanciare `guasti_v5.py` intero e salvare l'uscita così com'è.

### B3. `LEGGIMI.md`: l'esempio dai file non dà quello che serve a `Limiti`, e manca il registro 21
- `LEGGIMI.md` r. 23 usa `istruzioni`, ma `Programma.da_file` non le rende e `p` non le tiene (`sonde.py`: nessun attributo). Chi parte dai file non le ha.
- Con `{}` al loro posto il limite delle parole non scatta. Prova (`limiti.py`), core con 4.097 parole: con le parole vere `NonAdatto`; con `{}` **entra**.
- Metà del K1 (le misure del circuito) si chiama a parte, con `p.controlla_circuito(reg21)`. `LEGGIMI.md` non lo dice, e serve a C7.

**Correzione:** `Programma` tiene `self.istruzioni`, e `Limiti(p)` le prende da lì. Una riga in `LEGGIMI.md` per `controlla_circuito`.

### B4. Un `F` enorme nel file non viene rifiutato: il caricamento non finisce
`modello` r. 91 gira `for f in range(doc['F'])` prima che la v4 controlli `F` ≤ 8. Prova (`sonde.py`): `F` = 9 rifiutato subito; `F` = 1.000.000.000 ancora in corso dopo 20 s. Può succedere solo con un file rovinato.
**Correzione:** in `_leggi`, prima di `_controlli`, `MV.esige(1 <= doc['F'] <= 8, ...)`, e un caso in P3.

### B5. Un nome sbagliato fa passare le prove senza provare niente
`prove_v5.py P8` stampa solo le impronte ed **esce 0**. `guasti_v5.py --solo zzz` stampa "0 cambi visti su 0" ed **esce 0**.
**Correzione:** se la scelta è vuota, dirlo e uscire 1.

### B6. Il minimo dei riporti in P2 è sotto quello del piano
Piano r. 56: "50 con un riporto a 1". `prove` r. 243: `0.12 * n`, cioè 48 con 400 programmi. Oggi sono 139, quindi il risultato non cambia.
**Correzione:** `0.125 * n`.

## Consigli (non sono difetti, non contano)
- `modello` r. 153, `strada` riscritta per la corsia: nessuno la chiama con la corsia, perché `_statico` ed `_esegui` la deviano prima. Tolta, le prove passano. Si può togliere.

## Rilievi del giro 1
| Rilievo | Chiuso? | Come l'ho visto |
| --- | --- | --- |
| A1 (gstack), 2 (esterno): "se e solo se" di P4 | sì | confronto per numero, un Vcycle, ingressi fermi (`_due_modi`); 13.000 programmi d'accordo anche nel mio rilancio |
| M1, 1: P1 e K10 | sì | tre adattamenti scritti nel piano; con K10 acceso tutti e 20 rifiutati |
| M2: pochi riporti | sì | 286 programmi con catene nella corsia, 139 con riporto 1 (minimo: B6) |
| M3, 3: limiti senza prove | sì | P9 e i suoi due guasti; per le altre FPGA vedi M2 |
| M4, 5: casi speciali di P3 | sì | sette posti dà K13; registro 21 chiamato a parte |
| M5: punti da estendere, veleno | sì | tabella nel piano; veleno contato su 16 banchi |
| 4: `banco4.cpp` | sì | nel contratto la riga C3 lo toglie e la riga C7 (d) lo prende |
| B1, B2, 6: P7, scelta 3, fermata | sì | testo corretto; per P7 vedi M1 |

## Cosa ho controllato ed è giusto
- **Prove rilanciate tutte** (`prove_v5.py --processi 2`, 3 min 57 s): passano, e ogni conteggio è uguale a `risultati/prove.txt`; cambiano solo i tempi. Impronte dei file di fuori uguali.
- **Coda della raccolta:** `Limiti._riempimento` contro una mia simulazione di 60 periodi: 34.657 casi a caso con la corsia e 12.042 senza, 0 diversi.
- **Limiti del K1:** toro 2.047 × 1 e 1 × 2.047 accettati, 2.048 × 1 no; `Sc` 255 sì, 0 e 256 no; `Lf` 1 e `Lf` = L no; `Pc` 5.000 no.
- **FPGA con la sola corsia**, senza core normali: contatore, uscite e fermata al Vcycle giusto con ritardi fino a 200.
- **`XSEND` della corsia con s + L oltre la fine del periodo:** 12 Vcycle giusti con ritardi 1, 15 e 80 e i lotti che si completano nel periodo dopo.
- Ordine dei controlli (K13, K1-K12, v4) come dice il piano. `modello_v4.py` e gli altri file di fuori non sono cambiati nel commit.
- Le altre cifre di `RISULTATI.md` (P1-P6, P8, P9) corrispondono ai file.

## Sezioni delle skill
Copia usata: gstack 1.113.3.0 (`96a8f60`).

**`plan-eng-review`**
- Portata: accettata com'è, 4 programmi nuovi, meno di 8 file di codice. Architettura: scelta 1 (estendere da fuori) confermata; nessun rilievo. Qualità: B3, B4. Prove: M2, B5, B6. Velocità e memoria: M1.
- Cosa c'è già e cosa resta fuori (C2, C5, C7, V = 2, modello C++): come nel piano, giusto.

```
json + fnxp.bin + fnxc.bin -> K13 -> K1-K12 -> regole v4 -> Limiti
       [P3, B4]             [P3]  [P3, P4]    [P3]         [P9; FPGA 1: M2]
Macchina: core + corsia -> pausa -> lotti -> host -> corsa lunga
          [P1 P2 P4; riuso: M2] [P5]  [P2]   [P2 P6]  [NESSUNA PROVA: M1]
```

- Se va storto: memoria piena in una corsa lunga, il processo dovrebbe fermarsi, quindi si vede (non l'ho provato, per non bloccare la macchina); coda contata male sulla FPGA 1, in silenzio fino a C7 (oggi il conto è giusto). Buchi critici: 0.
- Lavori: T1 pulizia delle annotazioni e P7 (M1); T2 riuso, due casi, FPGA 1, tre guasti (M2); T3 i sei bassi; T4 rilanciare P8 intera. In fila, un modulo solo. TODOS: nessuno.
- REALITY: premise-table finding "sotto 1 GB" falso in una corsa lunga, unverified=0 docs/rtl-fpga/corsia-v4/interprete/PIANO.md:69
- REALITY: already-done pass nessun altro interprete isa 5 docs/rtl-fpga/corsia-v4/interprete/PIANO.md:24
- REALITY: surface-check finding `da_file` non rende le istruzioni lab/rtl-fpga/corsia-v4/LEGGIMI.md:23
- REALITY: binding-decisions pass solo C3, V = 1 docs/rtl-fpga/corsia-v4/CORSIA-v4.md:37
- REALITY: numbers finding P7 diverso dal file docs/rtl-fpga/corsia-v4/interprete/RISULTATI.md:16
- REALITY: deferred-asks pass `banco4.cpp` passa a C7 docs/rtl-fpga/corsia-v4/CORSIA-v4.md:159
- REALITY: pr-count pass nessuna PR docs/rtl-fpga/corsia-v4/interprete/PIANO.md:14

**`review`** ("full review", `--all-specialists`)
- `Pre-Landing Review: 8 issues (0 critical, 8 informational)`. Tipo: misto (codice e documenti). Portata: niente di estraneo al passo. Completamento del piano: fatti tutti i file e P1-P9; P8 in parte (M2).
- `Gate edits: none`: i file di prova sono tutti nuovi, nessuna prova tolta o allentata. K10 spento in P1 è scritto e controllato. Ho guardato il diff a mano, senza lo strumento di gstack, che scrive fuori dal repo.
- Specialisti: **non ho lo strumento per lanciare sottoagenti, li ho fatti io in fila** leggendo le schede: testing (M2, B5, B6), testing-reliability e reliability (M1, B4), performance (M1), maintainability (B1, B2, B3), simplification (il consiglio su `strada`), cross-cutting, security e targeted (niente: nessun segreto, nessuna rete, nessuna spesa). Non si applicano: api-contract, data-migration, state-machines, design.
- La versione di oggi della skill dice di fare un solo revisore trasversale: ho seguito la richiesta, che vuole tutti gli specialisti. Quindi il revisore trasversale **non è indipendente** da questo giro; il parere indipendente è quello del revisore esterno.
- Prove dal vivo: i programmi elencati sopra. Correzioni: nessuna, solo rapporto.

**Saltato, come chiesto:** telemetria, aggiornamenti, scritture fuori dal repo (registro delle revisioni, piano di prova, elenco lavori), web, voce esterna. Scelte: ho preso le raccomandazioni, **"deciso da Claude, da rivedere"**.

## GSTACK REVIEW REPORT
| Review | Trigger | Why | Runs | Status | Findings |
|--------|---------|-----|------|--------|----------|
| Eng Review | `/plan-eng-review` + `/review` | Piano e codice | 2 | ISSUES OPEN (non salvato nel registro) | 0 critici, 0 alti, 2 medi, 6 bassi |
| Outside Review | altro revisore | Secondo parere | — | skipped | la fa un altro revisore |

- **VERDICT:** PULITO per le regole del progetto (zero critici, zero alti). Medi e bassi si correggono o si scrivono con il motivo, poi un revisore nuovo li rilegge.

NO UNRESOLVED DECISIONS
