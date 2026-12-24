Esito: PULITO. 0 / 0 / 2 / 5

# gstack review completa, giro 7 del codice, su `lab/rtl-fpga/lane-compiler/` (24/12/2026)

Voti: critici / alti / medi / bassi. "Pulito" secondo la regola del progetto: zero critici e zero alti.
Skill `review` con tutti gli specialisti, applicati da me uno dopo l'altro (compito: nessun altro agente). Gli script di gstack non sono stati usati: niente telemetria, niente registro, niente `gstack-gate-diff`.
Letta la copia ferma `/tmp/fz12`. Eseguita la cartella viva: `diff -r` fra le due vuoto all'inizio, e file vivi uguali anche alla fine (`sha256sum`). Prove mie in `/tmp/rv7a/`, un processo alla volta. MISURATO = programma eseguito; LETTO = solo file e riga.

**Risposta alle domande**
- **Scrive un programma che calcola una cosa diversa dal chip?** Non ho trovato nessun caso in cui lo **scrive**. Però lo **costruisce**: in un caso nuovo il programma è sbagliato e lo ferma solo il controllo finale (rilievo 1).
- **I controlli dicono giusto un programma sbagliato?** Non ho trovato nessun caso.
- **Rifiuta un chip che potrebbe compilare?** **Sì** (rilievo 1). La correzione è di tre righe e l'ho provata.
- **Il rapporto o `RISULTATI.md` dicono qualcosa di falso?** Il rapporto no, nei casi provati. La bozza ha due motivi sbagliati (rilievi 4 e 5); i numeri accanto sono giusti.
- **Una prova può passare senza provare niente?** **Sì**, il test nuovo sulle copie degli ingressi (rilievo 2).

## Cosa ho verificato (MISURATO, salvo dove è scritto LETTO)
- **Letti:** tutte le differenze da `/tmp/fz-r5fixed` (7 file); per intero `graph.py`, `emit_v5.py`, `search.py`, `verify_program.py`, `mutations.py`; quasi tutto `compile_lane.py`; P9 in `proofs.py`; piano, bozza, i due rapporti del giro 6. `CORSIA-v4.md` e `ISA-v4.md` non li ho riaperti: il contratto l'ho visto attraverso i modelli.
- **`tests.py`:** 45 su 45. **`sources.py check`:** 71 file uguali.
- **PicoRV32** ricompilato (8 × 8, semi 1, 2, 3): i tre file del programma sono **identici byte per byte** a quelli di `/tmp/work11`. 187 / 708 cicli; istruzioni 1.250 / 2.972 con il conto nuovo.
- **Chip a caso** (`fuzz.py`, semi nuovi 7000-7057): 112 programmi, con e senza corsia, contro la macchina di riferimento e `fast_run.py`: 0 diversi. 4 rifiuti, tutti "nessuna uscita dipende dallo stato".
- **Chip con 257-900 parole di ingresso lette da 2-6 posti** (`bug.py`, `rel.py`): è il caso della correzione nuova. Tutti i programmi usciti sono giusti (66 in `rnd.py`, 23 in `rel.py`); il resto è il rilievo 1. In `rel.py` `lane_instructions` è uguale al conto rifatto da me sul file della corsia, in ogni programma.
- **Programmi rovinati** su quei chip: 1.563 guasti, 3 accettati, 0 sbagliati.
- **P9:** 38 casi della forma nuova (dal seme 900.008) e 24 di tutte le forme (dal 950.000): 0 falliti. Con il compilatore che rifiuta tutto (`p9all.py`) P9 lo dice in 319 casi su 450, forma nuova 34 su 50; se il motivo finto è "registri", forma nuova 12 su 30.
- **Il Rocket, seme 3,** solo la ricerca: 1.272 senza corsia e 546 con, come nella bozza.

## Cosa NON ho verificato
- P1, P2, P3, P5, P6, P7, P8 e P9 intera: non rilanciate. P4: ho letto i risultati a metà corsa dell'autore, non l'ho rifatta.
- Il numero nuovo di istruzioni nella corsia del Rocket; il Rocket fino al programma scritto; lr10; più di una FPGA; sintesi; circuito vero; i segnaposto fra @.

## Rilievi

### 1. MEDIO. Un ingresso che va anche in uscita perde il suo registro quando arriva da un altro core: il programma viene sbagliato e il chip si rifiuta (MISURATO)
- **Dove:** `graph.py`, `receive`. Quando i posti sono pochi, la parola non entra nella cassetta del core della sua uscita: ci arriva con un `SEND`. Allora il registro di uscita sta nella parte "rete", e `registri4.py`, `_vite`, tiene un arrivo solo **fino all'ultima lettura**, non fino alla fine del ciclo come fa per i risultati (`fine = INF if z.scrive in uscite`, solo per `op`). Dopo l'ultima lettura un altro arrivo ci scrive sopra.
- **Prova** (`python /tmp/rv7a/bug.py 100`: 492 parole, 5 lettori, 1 × 2, senza corsia):
  `the program does not compute the chip: {'output register without its value': [('straight', 20)]}`. La parola 21 arriva al core 1 nel registro 1792 al ciclo 122, si legge l'ultima volta al 593; al 1.897 nello stesso registro arriva la parola 646.
- **Quante volte** (chip a caso di `bug.py`, letti in ordine sparso, con parole di ingresso anche in uscita):

| Tori | Codice di oggi | Con la correzione |
| --- | --- | --- |
| da 2 × 1 a 3 × 2 | 25 su 105 si fermano così | 0 su 100, tutti eseguiti giusti (uno su cinque anche sulla macchina di riferimento) |
| 3 × 3 | 1 su 36 | non provato |
| 4 × 4 e 8 × 8 | 0 su 73 | non provato |

  I due casi con meno posti usati ne usano il 30% (semi 101 e 161): sotto il terzo, quindi P9 li chiamerebbe "rifiuto senza motivo". Con somme ordinate e il bus in uscita (`echo.py`, `echo2.py`, 20 chip) non succede mai.
- **Rispetto al giro 6:** sugli stessi 105 chip il codice vecchio ne compilava 43 e ne rifiutava 61, più 1 fermo per questo stesso difetto. Quello nuovo ne compila 80. Nessuno che prima usciva adesso si ferma: è un miglioramento lasciato a metà.
- **Perché medio e non di più:** niente viene scritto (uscita 1, `CheckFailed`), e lo stesso tipo di difetto era medio nel giro 1. Ma il messaggio dice "difetto del compilatore", e si ferma tutto: non si provano né un altro calendario né gli altri semi.
- **Perché le prove non lo vedono:** nella forma nuova di P9 e nel test nuovo nessuna parola del bus va in uscita.
- **Correzione provata** (`fix.py`), in `graph.py` prima di `P.ingr = {}`, senza toccare file di altri:
  ```
  for x in {x for _n, _w, words in W.uscite for x in words} & inputs:
      if x not in self.cassette[P.posto_uscita[x]]:
          P.posto_uscita[x] = min(c for c in received[x] if x in self.cassette[c])
  ```
  Il registro di uscita va in un core che ha l'`XRCV`, dove vive fino alla fine. Aggiungere in P9 `_shared` parole del bus in uscita e un ordine di lettura sparso, e un test con il seme 100 di `bug.py`.

### 2. MEDIO. Il test nuovo sulle copie degli ingressi passa anche se si toglie la correzione (MISURATO)
- **Dove:** `tests.py`, `test_input_words_that_many_cores_read`. È il test del rilievo 1 / M1 del giro 6.
- **Prova:** `python /tmp/rv7a/fault.py "2. no second copy" input_words_that_many_cores_read` mette il guasto della regola (`if spare and len(` diventa `if len(`) e risponde `passes`. Anche P4 dell'autore, in corso su questa stessa versione (`986d1c27`), lo segna come **non visto**.
- **Perché:** una delle due catene è di `xor`, che il compilatore stringe e divide fra i core. Restano 515 coppie parola-core su 512 posti, invece di 600, e il chip entra anche senza la regola (`copies.py`).
- **Correzione:** `('add', 'sub')` al posto di `('xor', 'add')`. Provato: 600 coppie; con il guasto il chip si rifiuta, `no core has room for one more input word`; senza, esce.
- P9 il guasto lo vede (4 casi su 38, `p9shared.py`), ma P9 non fa parte di quello che P4 lancia.

### 3. BASSO. P4 su questa versione non passa ancora: 20 guasti non visti e non dichiarati, a metà corsa (MISURATO)
- **Dove:** `/tmp/m12.jsonl`, corsa dell'autore, versione uguale a quella rivista. 360 guasti fatti alle 03:36: 26 non visti, di cui 20 non sono in `equal_changes.txt`.
- **Quali:** tre regole scritte a mano: "2. no second copy...", "2. the lane gets an input from a core that already has it", "8. the output batch in the order in which the words leave". Gli altri sono in `graph.py`, righe 79-143, cioè `receive`, `send` e `_place_free_outputs`: proprio il codice dei giri 5 e 6.
- **Quanto pesa:** è basso perché P4 lo dice da solo e la bozza ha ancora il segnaposto @P4@. Ma il piano chiede "tutti presi, o scritto in `equal_changes.txt`": finché non è così P4 non si può scrivere come passata.
- **Correzione:** il test del rilievo 2 e uno sui numeri di `_place_free_outputs`; per i cambi che allungano soltanto il programma, il motivo in `equal_changes.txt`.

### 4. BASSO. Nella bozza il motivo del rifiuto a 10.880 bit è sbagliato (MISURATO)
- **Dove:** `RISULTATI.md`, "Altri limiti": "perché i registri di un posto solo non bastano (su 2 × 2: compilata a 8.000 bit, rifiutata a 10.880...".
- **Prova** (`wide.py`): su 2 × 2 a 10.880 bit il messaggio è `no core has room for one more input word: each has 256 places`: sono 1.360 parole in 1.024 posti, il chip non ci sta. Su 4 × 4 la stessa somma esce, 2.767 cicli. Il rifiuto per i registri è quello **senza corsia**: 8.000 bit su 2 × 2 e 4.500 su 8 × 8. Gli altri numeri della frase sono giusti (12.800 su 8 × 8 con corsia: 3.299 cicli).
- **Correzione:** "con la corsia si ferma quando finiscono i posti per gli ingressi (256 per core: su 2 × 2, 8.000 bit sì e 10.880 no); senza, prima, per i registri (su 8 × 8, 4.096 bit sì e 4.500 no)".

### 5. BASSO. "Provarle tutte sui chip grandi costa minuti" non è vero per il Rocket (MISURATO)
- **Dove:** `RISULTATI.md`, "Non sempre il più corto possibile", e il commento di `shortest_that_fit`.
- **Prova** (`eighths.py`, Rocket, seme 3, opzioni normali): la ricerca dura 30,6 s; le sette corsie più piccole, tutte insieme, **2,9 s**. Danno 790, 936, 936, 936, 1.090, 1.272, 1.272 cicli contro 546: qui non aiutano. Il controllo del programma si fa solo per quelle più corte. Su lr10 non l'ho misurato.
- **Correzione:** provare sempre le sette parti (il guadagno visto nel giro 6 su chip piccoli era 122 cicli contro 147), oppure togliere "costa minuti".

### 6. BASSO. Le parole inoltrate partono sempre dal core con il numero più basso, che a volte le ha solo ricevute (MISURATO)
- **Dove:** `graph.py`, `send`: `via = min(room) if received[x]`. `received[x]` contiene anche i core che hanno la parola da un `SEND`: due salti invece di uno, e tutto il carico su un core.
- **Prova** (`via.py`, banchi di registri che leggono tutto il bus, senza corsia; "altro" = il meno carico fra i core con l'`XRCV`):

| Chip | Oggi | Altro |
| --- | --- | --- |
| 1.000 parole, 4 banchi, 3 × 3 | 2.093 cicli | 1.696 |
| 300 parole, 8 banchi, 2 × 2 | 1.780 | 1.711 |
| 600 parole, 8 banchi, 3 × 3 | 3.000 | rifiutato (261 registri di rete su 256) |

- **Effetto:** programmi giusti, fino al 23% più lunghi. L'altra scelta non è gratis, come dice l'ultima riga: provarle tutte e due, o scriverlo fra i limiti.

### 7. BASSO. Se P4 si interrompe, le sue copie possono girare per sempre (MISURATO)
- **Dove:** `mutations.py`, `attempt`: ogni copia sta in una sessione sua (`start_new_session=True`) e il limite di 240 s lo conta solo il padre. Se il padre muore, nessuno la ferma.
- **Prova:** `ps -o pid,ppid,etime,time -p 18387,28232`: due copie di `mutations.quick()` con padre 1, accese da 1 h 51 e 2 h 33, con 85 e 116 minuti di processore usati. Non le ho toccate. Occupano quasi due dei quattro core mentre girano le altre prove.
- **Effetto:** su una macchina più lenta un guasto innocuo può passare i 240 s ed essere contato "never ends", cioè visto.
- **Correzione:** in `preexec_fn` anche `RLIMIT_CPU` a 240 s.

## Rilievi del giro 6, uno per uno
| Rilievo | Stato |
| --- | --- |
| `08` 1 e `08b` M1: copie degli ingressi | **A metà:** i loro chip escono giusti (300 parole in 16 somme, 4 × 4: 4.228 cicli). Resta il rilievo 1, e il test non prova la correzione (rilievo 2) |
| `08` 2: limite delle somme larghe | **Risolto** nei numeri; il motivo è sbagliato per un caso (rilievo 4) |
| `08` 3: P4 non parte | **Risolto:** `mutations.changes` dà 1.281 guasti, nessuna riga orfana in `equal_changes.txt`. P4 però non passa ancora (rilievo 3) |
| `08` 4: la ricerca si ferma al primo | **Dichiarato** nella bozza e nel commento; il motivo "minuti" non regge (rilievo 5) |
| `08` 5 e `08b` B1: stessa parola in tante uscite | **Dichiarato** ("più di circa 4.000 uscite", "partono tutte da un core") |
| `08` 6: sei forme di P9 | **Risolto:** nove, in codice, piano e bozza |
| `08b` M2: `lane_instructions` | **Risolto:** PicoRV32 1.250 / 2.972, e uguale al mio conto sui chip a caso. Nella bozza c'è ancora il segnaposto |

## Piano contro codice
| Punto | Stato |
| --- | --- |
| §3 passi 0-9 | FATTO; punto 2 con il difetto del rilievo 1 |
| P4 | in corso, oggi non passa: rilievo 3 |
| P9 | FATTO, nove forme; manca il bus che va anche in uscita |
| P1, P2, P3, P5, P6, P7, P8 | FATTO nel codice; numeri finali non ancora scritti |
| §7, riga 8: "corretti tutti meno due" | da correggere: M1 è a metà |
| Fuori dal piano | niente |

## Specialisti
| Specialista | Esito |
| --- | --- |
| api-contract | niente: `lane_instructions` cambia significato, ma nella cartella nessuno usa quello vecchio |
| cross-cutting | rilievo 1. Nessun danno che non si annulla, niente rete, niente spese |
| data-migration | non applicabile |
| maintainability | rilievi 4 e 5 (testi) |
| performance | rilievo 6 |
| reliability | rilievi 1 e 7 |
| security | niente: nessun comando o percorso nuovo preso da fuori |
| simplification | niente |
| state-machines | non applicabile |
| targeted | "gate": rilievo 2. Soldi, accessi, segreti: niente |
| testing | rilievi 2 e 3; manca un bus letto da molti core e mandato in uscita |
| testing-reliability | rilievo 7 |

## Pre-Landing Review
PR type: application

Pre-Landing Review: 7 issues (0 critical, 7 informational)

- [INFORMATIONAL] (10/10) `graph.py`, `receive` - ingresso in uscita arrivato con un `SEND`: il suo registro viene riusato, il controllo finale ferma tutto
- [INFORMATIONAL] (10/10) `tests.py:422` - il test passa anche senza la correzione che deve provare
- [INFORMATIONAL] (10/10) `equal_changes.txt` - 20 guasti di P4 non visti e non dichiarati, a metà corsa
- [INFORMATIONAL] (10/10) `RISULTATI.md`, "Altri limiti" - motivo sbagliato a 10.880 bit
- [INFORMATIONAL] (9/10) `RISULTATI.md`, "Non sempre il più corto possibile" - "minuti": sul Rocket 2,9 s
- [INFORMATIONAL] (10/10) `graph.py:102` - inoltro sempre dal core più basso
- [INFORMATIONAL] (10/10) `mutations.py`, `attempt` - copie senza limite se il padre muore

**AUTO-FIXED:** niente, revisione in sola lettura.
**NEEDS INPUT:** niente di bloccante.
**Gate edits:** `gstack-gate-diff` non usato, letto a mano. Tre punti: `test_the_shorter_of_the_two_ways` prova 31 semi invece di 59 (passa, le sue condizioni si avverano ancora); P9 ha una scusa in più, "registri di rete", solo per due forme e solo oltre 341 parole, dichiarata nel piano; in un test `lane_instructions` è sostituito dal conto diretto, più severo. Nessuno nasconde un errore che ho trovato.
**Voce esterna:** non lanciata da qui (compito: nessun altro agente).
**VERDICT:** pulito, zero critici e zero alti. Prima di chiudere: correggere il rilievo 1 (tre righe già provate), rendere vero il test del rilievo 2, e finire P4 sulla versione corretta.
