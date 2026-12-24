Esito: PULITO. 0 / 0 / 0 / 4

# gstack review completa, giro 9 del codice e dei risultati, su `lab/rtl-fpga/lane-compiler/` (24/12/2026)

Voti: critici / alti / medi / bassi. "Pulito" secondo la regola del progetto: zero critici e zero alti.
Skill `review` con tutti gli specialisti, applicati da me uno dopo l'altro (compito: nessun altro agente). Gli script di gstack non sono stati usati: niente telemetria, niente registro, niente `gstack-gate-diff`.
Rivisto `diff -r /tmp/fz-r8 /tmp/fz-r9` (4 file). La cartella viva è uguale a `/tmp/fz-r9` (`diff -rq` vuoto). Prove mie in `/tmp/rv9a/`. MISURATO = programma eseguito; LETTO = solo file e riga.

**Risposta alle domande**
- **Scrive un programma che calcola una cosa diversa dal chip?** Non ho trovato nessun caso.
- **I controlli dicono giusto un programma sbagliato?** Non ho trovato nessun caso: 1.362 programmi rovinati nuovi, 0 accettati sbagliati.
- **`RISULTATI.md` dice qualcosa di falso?** Sì, una cifra: le letture di riporto nella corsia del Rocket sono 6, non 7 (rilievo 1).
- **Nasconde qualcosa che serve?** Due cose piccole: rilievi 2 e 3.
- **Una prova può passare senza provare niente?** Non ne ho trovate fra quelle cambiate. P9 però non vede il medio del giro 8, e non è scritto (rilievo 3).

Non trovare un caso non prova che non ci sia: vale per le forme e le quantità qui sotto.

## Cosa ho verificato (MISURATO, salvo dove è scritto LETTO)
- **LETTO:** tutte le differenze; per intero `graph.py`, `compile_lane.py`, `mutations.py`, `RISULTATI.md`, `PIANO.md` e i due rapporti del giro 8; quasi tutto `verify_program.py`; in parte `proofs.py`, `tests.py`, `emit_v5.py`, `chips.py`; degli altri rapporti solo le righe che servivano.
- **`tests.py`:** 47 su 47. **`sources.py check`:** 71 file uguali.
- **P3 su semi nuovi** (700.000-700.054): 1.362 programmi rovinati, 155 accettati e giusti, 0 circuiti falliti. **P9 su semi nuovi** (900.000-900.023): 18 compilati e giusti, 6 rifiuti con il motivo, 0 falliti. Tutte e due stampano "DOES NOT PASS" solo perché con così pochi casi una situazione non capita mai ("never happened").
- **Tabella 1:** VCPL, seme e istruzioni uguali a `compile-pico.txt`, `compile-rocket.txt` e ai `program.report.json`. I numeri di P7 sono quelli di `p7-pico-13.txt` e di `/tmp/out/p7-rocket.txt` (corsa finale, 24.000 cicli, passa), tranne il rilievo 1. Il PicoRV32 eseguito (`work13`) e quello ricompilato alla fine (`work15`) sono uguali byte per byte; il Rocket è stato eseguito direttamente dalla cartella finale.
- **"PicoRV32 e Rocket piccolo sono lontanissimi" dai limiti dei registri: vero** (`far.py`): al più 37 e 301 registri usati in un core su 2.048, 10 e 42 parole di stato in un core, 2 e 1 `XRCV`.
- **"Sul Rocket provarle costa 3 secondi e non ne trova": vero anche sul programma di oggi** (`parts.py`, seme 1): le sette corsie più piccole danno 802-1.238 cicli contro 551, in circa 2 secondi.
- **C4 senza la regola, PicoRV32:** 528 legami guardati, "closing the chains changes nothing", come dice la bozza. Sul Rocket lo dice `p5-rocket.txt` (LETTO): 2.673 legami, guasto visto.
- **Limite di stato** (`state.py`, 1 × 1, quattro forme): 800 parole passano in tutte e quattro. 900 si rifiuta nelle tre in cui l'ho provato, sempre per i registri. "Circa 900" è giusto.
- **`near.py`:** rifatto, i numeri dell'autore sono giusti (91 e 1.181 oggi; 295 e rifiuto con la correzione di 10 n. 1).

## Cosa NON ho verificato
- P1, P2, P5, P6, P7, P8 e P9 intere: non rilanciate, ho letto le uscite che c'erano. P6 e P8 del Rocket non c'erano ancora. P4 è ancora in corsa: non la giudico. Fin qui nessun guasto scappato in `m14.txt`.
- lr10, più di una FPGA, sintesi, circuito vero. `schedule.cpp`, `search.py`, `schedule.py`: non cambiati, non riletti.
- Molti dei miei confronti usano la ricerca accorciata (`proofs.SHORT`) e solo `fast_run.py`.
- Una volta due miei processi sono andati insieme per circa due minuti (un comando era finito in secondo piano); non ho fermato niente.

## Rilievi

### 1. BASSO. Le letture di riporto nella corsia del Rocket sono 6, non 7 (MISURATO)
- **Dove:** `RISULTATI.md` §1, riga "Letture di riporto nella corsia, e volte in cui il riporto valeva 1": "7, e 8.804 volte". Non è un segnaposto, quindi rischia di restare.
- **Prova:** il 7 viene da `/tmp/p7-rocket-11.txt`, che è il programma vecchio da 546 cicli. La corsa sul programma finale è finita mentre scrivevo (`/tmp/out/p7-rocket.txt`): `"vcpl": 551 ... "carry_reads_in_the_lane": 6 ... "carry_1_in_the_lane": 8804`. Contando le istruzioni dei due programmi (`car.py`) viene lo stesso: 7 in `work11`, 6 in `work15`.
- **Quanto pesa:** poco. Tutti gli altri numeri della colonna Rocket sono uguali a quelli della corsa finale, 8.804 compreso, e C4 resta provato.
- **Correzione:** "6, e 8.804 volte".

### 2. BASSO. L'effetto del rilievo 10 n. 1 non è dichiarato, e una via di mezzo c'è (MISURATO)
- **Dove:** `PIANO.md` §7 riga 10 ("**non** si applica: riporterebbe il difetto medio del giro 5"). In `RISULTATI.md` non c'è niente.
- **Il rifiuto regge** per la correzione proposta nel giro 8: l'ho rifatta e il difetto torna. Ma tenere vicino ai lettori solo le parole che escono **una volta** (`if sent[x] < 2`) non lo riporta. Senza corsia (`hyb.py`; ogni programma eseguito e giusto):

| Chip | Oggi | Correzione del giro 8 | Solo se esce una volta |
| --- | --- | --- | --- |
| bus 64 bit, 64 copie, 4 × 4 | 91 | 295 | 91 |
| bus 512 bit, 130 copie, 2 × 2 | 1.181 | rifiuto | 1.181 |
| 44, banco 300 | 675 | 621 | 621 |
| 41, banco 300 | 342 | 320 | 320 |
| 29, banco 500 | 1.584 | 1.522 | 1.522 |
| 16, scelta fra 460 | 540 | 510 | 510 |
| 22, stato in uscita | 520 | 492 | 492 |

- **Non è gratis:** con la corsia a volte allunga un po' (`one2.py`: 79 → 84, 102 → 112, 416 → 426). Quindi non applicarla è una scelta difendibile. Però oggi, su chip così, il numero senza corsia è fino al 9% più lungo del possibile, e la corsia sembra più utile di quanto è: sul chip 22, 520 / 416 invece di 492 / 426.
- **I due chip veri:** il giro 8 ha misurato che nessuna loro parola di ingresso va dritta in uscita. Non li tocca.
- **Correzione:** basta una riga in `RISULTATI.md`, "Non sempre il più corto possibile": "se una parola di ingresso è letta e anche mandata in uscita, il programma senza corsia può essere fino al 9% più lungo del possibile: da guardare in C5b". In `PIANO.md`, dire che la via di mezzo esiste e che con la corsia a volte allunga.

### 3. BASSO. P9 è presentata come la prova che cerca da sola i rifiuti, ma non dice la sua soglia e non vede quello del giro 8 (LETTO)
- **Dove:** `RISULTATI.md` §2 riga P9 ("nessun rifiuto senza motivo") e §3 ("la prova P9 lo cerca da sola su nove forme di chip grandi"; "giri 2-7").
- **Prova:** `proofs.py`, `p9_case`: un rifiuto è scusato se il chip usa più di un terzo di un posto della macchina. 900 contatori su un core sono 900 / 2.048 = 44%: scusato. `10b` M1 lo dice già ("P9 non lo vede"). Il calendario che ci sta esiste (`10b`, 918 registri). La soglia è solo in `PIANO.md` §4.
- **Quanto pesa:** poco, perché il limite è dichiarato poche righe sopra. Ma chi legge solo i risultati pensa che P9 copra tutto.
- **Correzione:** nella riga P9: "un rifiuto è ammesso solo se il chip usa più di un terzo di un posto della macchina"; nel §3: "giri 2-8; quello del giro 8, le 900 parole di stato, P9 non lo vede ed è fra i limiti".

### 4. BASSO. Il motivo per non correggere il medio di 10b non è esatto (LETTO)
- **Dove:** `PIANO.md` §7 riga 10: "perché cambiare l'ordine delle scritture cambia tutti i calendari".
- **Prova:** la correzione proposta in `10b` M1 è un'altra: "quando un calendario non sta nei registri, rifarlo con le `scrivi` pronte davanti alle altre [...], prima di scartare il seme". È un ripiego: parte solo dove oggi c'è un rifiuto, quindi i calendari che oggi stanno restano uguali.
- **La decisione regge lo stesso:** il limite è dichiarato, il numero è giusto (800 sì, 900 no), il rifiuto dice il motivo, i due chip veri sono a 10 e 42 parole di stato per core, e la strada è scritta per C5b.
- **Correzione:** "perché serve un secondo tipo di calendario, con la sua prova contro il riferimento, e i due chip veri non ci arrivano".

## Da ricordare quando si riempiono i segnaposto (non sono rilievi)
- **@P2@:** `p2.txt` dice 2.400 circuiti **provati**, ma 37 sono rifiutati dalla prima parte e 209 programmi dal calendario, perché i banchi della corsia sono pieni. I programmi eseguiti sono 2.749 (2.050 con la corsia, 699 senza). "2.400 circuiti eseguiti giusti" sarebbe falso.
- **@P4@:** `m13` ha 5 guasti scappati. `m14` rifà solo 6 file su 9, da una copia (`/tmp/fz14`) con `tests.py`, `verify_program.py` e `equal_changes.txt` di prima. Per gli altri tre file resta `m13`, che è di una versione ancora più vecchia. `PIANO.md` §4 dice che i risultati "valgono solo per la stessa versione dei file": o si rifanno, o si scrive su quale versione sono.
- **Le altre prove** girano da `/tmp/final`, con il `verify_program.py` di prima della correzione. Quella riga cambia solo un errore interrotto in un errore detto, quindi i loro esiti restano validi. Basta dirlo.
- **`risultati/`** è ancora vuota, e la bozza rimanda lì.

## Rilievi del giro 8, uno per uno
| Rilievo | Stato |
| --- | --- |
| `10` 1: ingresso letto e in uscita, programma fino al 9% più lungo | **Rifiutato con una prova,** vera per la correzione proposta (MISURATO). L'effetto non è dichiarato: rilievo 2 |
| `10` 2: il limite comincia a circa 512 parole | **Risolto:** la bozza dice "più di circa 500 parole di ingresso (visto con 517)" |
| `10` 3: descrizione vecchia in `graph.py` | **Risolto** (LETTO), `graph.py:4-5` |
| `10b` M1: 900 parole di stato per core | **Dichiarato** con il numero giusto (MISURATO: 800 sì, 900 no). La decisione regge; il motivo scritto no: rilievo 4 |

## Piano contro codice
| Punto | Stato |
| --- | --- |
| §3 passi 0-9 | FATTO; il punto 2 dice quello che fa il codice |
| §4 P1, P2, P3, P5, P7, P9; P6 e P8 sul PicoRV32 | passate nelle uscite lette |
| §4 P4; P6 e P8 sul Rocket | in corso, non giudicate |
| §7 riga 10 | un motivo non esatto: rilievo 4 |
| Fuori dal piano | niente |

## Specialisti
| Specialista | Esito |
| --- | --- |
| api-contract | niente: opzioni, file e campi del rapporto uguali |
| cross-cutting | niente: la condizione tolta in `graph.py:101` era inutile, perché un ingresso non è mai fra le costanti |
| data-migration | non applicabile |
| maintainability | rilievo 4 |
| performance | rilievo 2 |
| reliability | niente: `verify_program.py:203` adesso risponde invece di fermarsi, e l'errore vero lo segna già `instructions` |
| security | niente: nessun comando o percorso nuovo preso da fuori |
| simplification | niente: una condizione in meno |
| state-machines | non applicabile |
| targeted | "gate": letti a mano i test cambiati, vedi sotto. Soldi, accessi, segreti: niente |
| testing | niente: il caso nuovo di `verify_program.py` ha il suo test, che chiede sia l'errore giusto sia che ce ne siano altri |
| testing-reliability | rilievo 3 |

## Pre-Landing Review
PR type: application

Pre-Landing Review: 4 issues (0 critical, 4 informational)

- [INFORMATIONAL] (10/10) `RISULTATI.md` §1 - letture di riporto del Rocket: 6, non 7
- [INFORMATIONAL] (9/10) `RISULTATI.md`, limiti - effetto di 10 n. 1 non dichiarato; esiste una via di mezzo
- [INFORMATIONAL] (9/10) `RISULTATI.md` §2-3 - soglia di P9 non detta
- [INFORMATIONAL] (9/10) `PIANO.md` §7 riga 10 - motivo non esatto

**AUTO-FIXED:** niente, revisione in sola lettura.
**NEEDS INPUT:** niente.
**Gate edits:** `gstack-gate-diff` non usato, letto a mano. I test cambiati chiedono di più, non di meno: `constants_that_are_outputs` gira anche con la corsia e vuole l'insieme esatto; `more_outputs_than_cycles` guarda l'ordine del lotto in tutti e due i casi. Le due righe nuove di `equal_changes.txt` hanno un motivo vero.
**Voce esterna:** non lanciata da qui (compito: nessun altro agente).
**VERDICT:** pulito, zero critici e zero alti. I quattro rilievi sono tutti correzioni di testo.
