Esito: PULITO. 0 / 0 / 2 / 4

# gstack review completa, giro 5 del codice, su `lab/rtl-fpga/lane-compiler/` (24/12/2026)

Voti: critici / alti / medi / bassi. "Pulito" secondo la regola del progetto: zero critici e zero alti. I due medi vanno corretti o motivati, e la correzione va riletta.
Skill `review` con tutti gli specialisti, applicati da me uno dopo l'altro (compito: nessun altro agente). Gli script di gstack non sono stati usati: niente telemetria, niente registro, niente `gstack-gate-diff`.
Prove mie in `/tmp/rv5a/`, un processo alla volta. MISURATO = programma eseguito; LETTO = solo file e riga.

**Risposta alle domande**
- **Scrive un programma che calcola una cosa diversa dal chip?** Non ho trovato nessun caso.
- **I controlli dicono giusto un programma sbagliato?** Non ho trovato nessun caso. In questo giro ho rifatto poche prove su questo punto: `verify_program.py` non è cambiato dal giro 4.
- **Rifiuta un chip ordinario che potrebbe compilare?** Ordinario, non ne ho trovati. Rifiuta con la corsia somme e confronti molto larghi che si possono compilare (rilievo 1), e le costanti in uscita quando sono più di 4.000 parole (rilievo 3).
- **Il rapporto dice qualcosa di falso?** Sì, in due punti: un limite scritto nella bozza (rilievo 1) e "corretti tutti" nel piano (rilievo 2). I numeri nel rapporto del compilatore sono veri nei casi provati.
- **Una prova può passare senza provare niente?** P9 no, nel complesso: vede uno dei due difetti del giro 4 rimesso apposta. Ma ha due buchi (rilievo 4).

## Cosa ho verificato (MISURATO, salvo dove è scritto LETTO)
- **Letti:** tutte le differenze da `/tmp/fz-r4`; per intero `compile_lane.py`, `emit_v5.py`, `lane_registers.py`, `equal_changes.txt`, `carica4.py`, il piano, la bozza, i due rapporti del giro 4. Di `graph.py`, `search.py`, `fast_run.py`, `schedule.cpp`, `proofs.py`, `mutations.py` e `tests.py` le parti cambiate e quelle che le usano.
- **`tests.py`:** 42 su 42. **`sources.py check`:** 71 file uguali.
- **I due chip ricompilati** (8 × 8, semi 1 2 3). Rocket: i tre file uguali byte per byte a `/tmp/work`, 87 s e 246 MB. PicoRV32: parole e corsia uguali; il documento cambia solo nell'ordine del lotto di uscita (stesse voci) ed è uguale a quello che l'autore sta provando in `/tmp/work9`. 11 s e 73 MB. VCPL 187 / 708 e 546 / 1.272, come nella bozza.
- **Chip a caso con molte uscite** (`fz.py`, tre generatori, con e senza corsia): 100 programmi, 0 diversi, 0 rifiutati, rapporti giusti. Sono pochi: la macchina era occupata.
- **I chip rifiutati nel giro 4** (`big.py`, eseguiti contro l'interprete):

| Chip | Giro 4 | Adesso |
| --- | --- | --- |
| 257 parole dritte in uscita, 8 × 8 | rifiutato | 33 cicli |
| `multi3000`, 2 × 2, senza / con corsia | rifiutato | 813 / 821 cicli, coda 6 / 16 |
| `gap` (3.800 uscite), 2 × 2 | rifiutato | 2.795 cicli, coda 6 |
| `shuf3000`, 8 × 8, senza corsia | 699 | 375 cicli, coda 42 |

- **Ai bordi:** 512 parole dritte su 2 × 1 stanno, 513 no (è il massimo delle due cassette). 8.160 parole di uscita su 8 × 8 stanno (coda 113, solo compilato, non eseguito); 8.161 no, con il motivo.
- **I cambi di `schedule.cpp` sull'attesa dichiarati uguali** (`idle.py`): i cinque di questo giro, su 2.812 grafi (574 bloccati), 0 diversi.
- **P9 con un difetto rimesso apposta** (`p9old.py`): con gli ingressi tutti nel primo core, 2 casi falliti su 8. Senza difetto, 9 casi, 0 falliti.
- **P1** 12 circuiti, **P2** 40, **P3** 8, **P5** 10, **P6** 10, da 950.000: 0 falliti. P2, P3 e P5 scrivono "non passa" solo perché con così pochi circuiti alcune situazioni non capitano.
- **`-O0` in `fast_run.py`** (LETTO): P6 e la prova a mano usano ancora `-O1` (`proofs.py` r. 643 e 700), come P7 e P8 (`chips.py` r. 83 e 184). Quindi quello che gira su P7 è quello che P6 prova.

## Cosa NON ho verificato
- P9 intera (300 casi), P4, P7 e P8: non rilanciate. P4 e la corsa del PicoRV32 dell'autore erano in corso, non giudico il loro esito.
- Programmi rovinati apposta: solo gli 8 circuiti di P3.
- Più di una FPGA, lr10, sintesi, circuito vero, i segnaposto fra @ nella bozza.

## Rilievi

### 1. MEDIO. Il limite sulle somme larghe nella bozza è falso: vale già da metà larghezza, e vale anche con la corsia (MISURATO)
- **Dove:** `RISULTATI.md`, "Altri limiti": "una somma sola oltre 4.096 bit letta tutta dagli ingressi, senza corsia". Codice: `compile_lane.py`, in `compile_chip`, `plain = s.without_lane()` viene prima di tutto; se il calendario senza corsia non si può fare, il seme si scarta e la corsia non si prova.
- **Prova 1** (`wide.py`, 4 × 4): `s = a + b` con `a` e `b` ingressi da **2.240 bit**: `core 0 reads more than 256 input words`, con e senza corsia. Lo stesso per il confronto `a < b` da 2.240 bit. Se tutti e due gli operandi sono ingressi, il limite è 2.048 bit (calcolato: 256 parole in due; provati 1.920 bit, che si compila, e 2.240).
- **Prova 2** (`wide2.py`, semi 1 2 3, corsia chiesta): il compilatore rifiuta, ma il programma con la corsia c'è. L'ho fatto a mano con le stesse funzioni (`attempt`, `finish`, `check`) ed eseguito contro l'interprete:

| Chip, 4 × 4 | `compile_chip` con la corsia | A mano, catena nella corsia |
| --- | --- | --- |
| `a + b`, 2.240 bit | rifiutato | 607 cicli, giusto |
| `a < b`, 2.240 bit | rifiutato | 601 cicli, giusto |
| `a + b`, 4.000 bit | rifiutato | 1.047 cicli, giusto |
| registro + ingresso, 4.320 bit | rifiutato | 1.117 cicli, giusto |

- **Quanto pesa:** poco. Il rifiuto dice il motivo e non sono chip ordinari. È medio perché la scala dice "rapporto falso".
- **Correzione minima:** scrivere "una catena di riporto (somma, sottrazione, confronto) che legge più di 256 parole di ingresso, contando tutti e due gli operandi, si rifiuta anche con la corsia". **Correzione piena:** se il calendario senza corsia dà `GraphError`, provare con quella catena nella corsia.

### 2. MEDIO. Il rilievo 3 del giro 4 non è risolto, e il piano dice "corretti tutti": si prende un programma più lungo di uno già a portata di mano (MISURATO)
- **Dove:** `PIANO.md` §7, riga del giro 6; `compile_lane.py`, `shortest_that_fits`. Gli altri calendari si provano solo se il programma aspetta la raccolta (`waits`). Il giro 4 chiedeva anche il caso "la corsia non batte il programma senza". Con le uscite in ordine di partenza adesso i chip di allora non aspettano più, quindi ci si ferma al primo.
- **Prova** (`list.py`, opzioni normali: tutti i calendari della stessa lista finiti, controllati, e il più corto eseguito giusto):

| Chip | Preso, semi 1 / 2 | Il più corto con la corsia nella stessa lista | Senza corsia |
| --- | --- | --- | --- |
| 200 registri, 2 × 2 | 147 / 148 | **122 / 122** | 214 |
| 300 registri, 4 × 4 | 118 / 118 | **84 / 82** | 90 |
| 400 registri, 4 × 4 | 139 / 139 | **106 / 100** | 114 |

- **Perché succede:** `from_best` prova anche parti più piccole della corsia, che la ricerca non aveva mai guardato, e qui sono più corte.
- **Effetto:** il programma è giusto, ma il rapporto avvisa "with the lane this program is longer than without" e la bozza consiglia `--no-lane` (90 cicli), quando con la corsia se ne fanno 82-84. Su 80 chip di questa forma l'avviso esce 31 volte (`self.py`); non ho contato in quanti c'era un programma più corto. PicoRV32 e Rocket con la corsia sono molto più corti che senza: l'avviso lì non esce.
- **Correzione:** in `compile_chip`, se il programma con la corsia non batte quello senza, finire anche gli altri della lista e tenere il più corto. Se no, scrivere il limite nella bozza e cambiare "corretti tutti" nel piano. Un test con il chip da 300 registri.

### 3. BASSO. Le costanti in uscita vanno ancora tutte in un core solo, come facevano gli ingressi (MISURATO)
- **Dove:** `graph.py` r. 81-96: il posto nuovo si sceglie solo per le parole di ingresso. Le costanti restano nel core che dà `pianifica` (`calendario.py` r. 162).
- **Prova** (`const.py`, 8 × 8, senza corsia):

| Uscita larga | Costante | La stessa larghezza, ingresso dritto |
| --- | --- | --- |
| 300 parole | 317 cicli | 44 cicli |
| 4.100 parole | rifiutato: `a program of 4104 words, more than the 4096 of a core` | 514 cicli |

  Con 2.100 parole costanti tutte diverse, con la corsia: rifiutato per i registri (`wide.py`). Lo stesso valore mandato su 5.000 uscite: rifiutato, 5.003 parole di programma (`big.py`).
- **Effetto:** poche costanti in uscita sono normali e costano poco. Centinaia di parole sono rare. Il limite "al più 8.160 parole in uscita" della bozza però qui non basta a spiegare il rifiuto.
- **Correzione:** dare anche alle costanti il core con meno lavoro (la costante va messa in `plan.cost` di quel core). Se no, una riga fra i limiti.

### 4. BASSO. P9 ha due buchi: non arriva alla grandezza di uno dei due difetti che l'hanno fatta nascere, e una forma su sei non può mai fallire per un rifiuto (MISURATO)
- **Dove:** `proofs.py`, `p9_case`; `PIANO.md` §4 (P9) e §7 ("ora lo cerca una prova automatica").
- **Prova 1:** nei 300 casi normali le uscite sono al più 1.663 (`miniP9.py`). Il difetto M2 del giro 4 ne voleva circa 3.000. Ho rimesso l'ordine vecchio delle uscite (`p9peak.py`): con 1.200 parole la coda arriva al massimo a 228 posti su 512, quindi niente rifiuto. Oggi quel difetto lo vede solo l'ultimo controllo di `test_more_outputs_than_cycles`.
- **Prova 2** (`widefault.py`): ho fatto rifiutare **tutto** al compilatore. In 196 casi su 300 P9 lo dice. Per le somme larghe mai, 0 su 50: partono da 100 parole, e la scusa vale già da 86. Inoltre hanno un solo operando in ingresso, quindi non incontrano il rilievo 1.
- **Quanto pesa:** poco. P9 può fallire e lo ha fatto con l'altro difetto; e se nessuna somma larga si compilasse, la prova non passerebbe.
- **Correzione:** qualche caso con 2.000-6.000 uscite; somme larghe da 10 parole, anche con due ingressi.

### 5. BASSO. Il piano dice che il compilatore "non sceglie da solo quello senza corsia", ma ora può farlo (MISURATO)
- **Dove:** `PIANO.md` §3 punto 8; `compile_lane.py`, `shortest_that_fits`: quando il programma aspetta la raccolta si prova tutta la lista, e l'ultimo è quello senza corsia.
- **Prova** (`self.py`: 294 registri, 300 parole dritte in uscita, 8 × 8, corsia chiesta): esce `isa` 4, 75 cicli, con `vcpl_with_lane: null` e `the search found no shorter program with the lane`. Ma quattro o più programmi con la corsia erano finiti e controllati, da 76 cicli. Capita 1 volta su 80.
- **Effetto:** la scelta è buona e il motivo scritto è vero. È falsa solo la frase del piano, e si perde il numero 76.
- **Correzione:** cambiare la frase. Se si vuole, tenere nel rapporto anche il migliore dell'altra parte.

### 6. BASSO. Due testi sono rimasti vecchi dopo i cambi di questo giro
- **`equal_changes.txt`:** la riga di `fast_run.py` con `'-O1'` e `check=False` non corrisponde più a nessun cambio, perché ora nel codice c'è `optimize` (MISURATO, `orphans.py`: unica riga orfana). Il cambio vero, uguale per lo stesso motivo, non è dichiarato: P4 lo può segnare come non visto.
- **`lane_registers.py` r. 4-5 e `PIANO.md` §3 punto 5:** dicono che un'uscita nella corsia può essere una parola di ingresso mandata da un core. Adesso queste uscite stanno sempre in un core normale (LETTO, `graph.py` r. 86-93; `test_inputs_that_are_outputs_and_the_lane_reads` lo controlla).
- **Correzione:** aggiornare le tre righe.

## Rilievi del giro 4, uno per uno
| Rilievo | Stato |
| --- | --- |
| `06` 1, `06b` B1: il vuoto nel rapporto | **Risolto:** c'è `why_none`, con il motivo giusto nei casi provati. Resta una frase del piano: rilievo 5 |
| `06` 2: `load` prima del controllo sulle parole | **Risolto.** Righe scambiate, test nuovo; con 5.000 uscite sullo stesso registro il motivo è quello giusto |
| `06` 3: preso il primo e non il più corto | **Non risolto** sui chip di allora: rilievo 2 |
| `06` 4, `06b` B3: motivi su `idle` | **Risolto:** `idle + 2` tolto, motivi nuovi veri su 2.812 grafi |
| `06b` M1: più di 256 parole dritte in uscita | **Risolto.** Resta il caso delle costanti: rilievo 3 |
| `06b` M2: circa 3.000 uscite | **Risolto:** `multi3000`, `gap` e 8.160 parole si compilano |
| `06b` B2: "senza lo stato morto non resta niente" | **Risolto** nel messaggio (LETTO) |
| `06b` B4: tori lunghissimi lenti | **Dichiarato** fra i limiti in `RISULTATI.md` |

## Piano contro codice
| Punto | Stato |
| --- | --- |
| §3 passi 0-9 | FATTO; punto 5 con un testo vecchio (rilievo 6), punto 7 con il limite del rilievo 2, punto 8 con la frase del rilievo 5 |
| P1, P2, P3, P5, P6 | FATTO nel codice; numeri finali non ancora scritti |
| P4 | A METÀ: corsa in corso, rilievo 6 |
| P7, P8 | FATTO nel codice; il programma del PicoRV32 ha un ordine nuovo delle uscite e l'autore sta rifacendo la corsa |
| P9 | FATTO nel codice, con i buchi del rilievo 4 |
| Fuori dal piano | niente |

## Specialisti
| Specialista | Esito |
| --- | --- |
| api-contract | rilievo 5; `why_none` è un campo in più, non rompe chi legge il rapporto |
| cross-cutting | rilievo 1. Nessun danno che non si annulla, niente rete, niente spese |
| data-migration | non applicabile |
| maintainability | rilievo 6 |
| performance | rilievo 2 e rilievo 3 (programmi più lunghi del necessario). Quando si prova tutta la lista il tempo resta accettabile: 1.000 registri su 8 × 8, 20 programmi controllati, 24 s |
| reliability | rilievo 1: un errore nel calendario senza corsia scarta anche quello con la corsia |
| security | nessun rilievo: `optimize` è scritto nel codice e mai preso da fuori, niente `shell=True` |
| simplification | niente |
| state-machines | non applicabile |
| targeted | "gate": rilievi 4 e 6. Soldi, accessi, segreti: niente |
| testing | mancano i casi dei rilievi 1, 2 e 3 |
| testing-reliability | rilievo 4 |

## Pre-Landing Review
PR type: application

Pre-Landing Review: 6 issues (0 critical, 6 informational)

- [INFORMATIONAL] (10/10) `RISULTATI.md`, "Altri limiti" - limite delle somme larghe falso: metà larghezza, e anche con la corsia
- [INFORMATIONAL] (10/10) `compile_lane.py`, `shortest_that_fits` - rilievo 3 del giro 4 ancora lì, il piano lo dà per corretto
- [INFORMATIONAL] (10/10) `graph.py:88` - le costanti in uscita restano tutte in un core
- [INFORMATIONAL] (9/10) `proofs.py`, `p9_case` - non arriva a 3.000 uscite; i rifiuti delle somme larghe sono sempre scusati
- [INFORMATIONAL] (10/10) `PIANO.md` §3 punto 8 - il compilatore può scegliere da solo il programma senza corsia
- [INFORMATIONAL] (9/10) `equal_changes.txt`, `lane_registers.py:4` - testi vecchi

**AUTO-FIXED:** niente, revisione in sola lettura.
**NEEDS INPUT:** niente di bloccante.
**Gate edits:** `gstack-gate-diff` non usato, letto a mano. Una riga di `equal_changes.txt` è orfana (rilievo 6).
**Voce esterna:** non lanciata da qui (compito: nessun altro agente).
**VERDICT:** pulito, zero critici e zero alti. Prima di chiudere: correggere il limite scritto nella bozza (rilievo 1) e il caso "la corsia non batte il programma senza", o dichiararlo (rilievo 2).
