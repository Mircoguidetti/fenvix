Esito: PULITO. 0 / 0 / 1 / 0

("Pulito": zero critici e zero alti. Ordine dei voti: critici / alti / medi / bassi.)

# Revisore esterno, giro 8 del codice, 24/12/2026

## Risposta alla domanda
1. **Può scrivere un programma che calcola una cosa diversa dal chip, o farne uno che solo il controllo finale ferma?** Non ho trovato nessun caso: 0 programmi diversi, 0 `CheckFailed`, 0 errori imprevisti.
2. **I controlli possono accettare un programma sbagliato?** Non ho trovato nessun caso: 4.407 programmi rovinati a caso, 58 accettati, tutti con i risultati del chip.
3. **Rifiuta un chip normale che potrebbe compilare?** Sì, un caso (M1): tanto stato per core, da circa 900 parole su 2.048 registri. Ho fatto io un calendario che ci sta.
4. **Il rapporto dice cose false?** Non ne ho trovate, nei campi che ho ricontato.

Non trovare un caso non prova che non ci sia: vale per le forme e le quantità qui sotto.

## Che cosa ho verificato
Script miei in `/tmp/rv8b`, con generatori, guasti e confronto miei: l'interprete del FNX-IR contro la macchina di riferimento (registri liberi riempiti a caso) e contro `fast_run.py`, su uscite, registri e memorie.
Dove non dico altro: ricerca accorciata (4 passi invece di 30), 2 cicli del chip per programma.

| Prova (MISURATO) | Quanto | Risultato |
| --- | --- | --- |
| Bus di ingresso da 200 a 956 parole su 1x1, 2x1, 2x2, 3x2 (`a.py`): letti in più posti, solo da una catena lunga, o tutti e due; in parte anche in uscita, anche due volte; costanti in uscita | 67 programmi | 0 diversi, 0 rifiuti |
| Bus vicini al limite dei posti (`a2.py`): comparatori, mux ad albero, somme di controllo, registri con abilitazione, accumulatori larghi, parole che escono anche dritte | 32 programmi | 0 diversi, 0 rifiuti |
| La parte nuova è stata usata davvero? (`cnt.py`, sulla divisione del seme 1, senza corsia) | 56 di quei chip | 25 hanno parole mandate da un altro core (10.948 parole); in 33 almeno una cassetta è piena, 256 su 256 |
| Chip con registri, memorie, comparatori, somme larghe, mux, prodotti, spostamenti (`b.py`); 1-3 semi, memorie in 1 core su 1, 2, 4 | 206 programmi | 0 diversi; rifiuti solo con motivo vero: nessun core con memoria, o uscite che non dipendono dallo stato |
| Chip piccoli e strani (`c.py`): senza ingressi, senza registri, scambi, memorie profonde 1, costanti | 403 programmi | 0 diversi; 53 rifiuti, tutti "nessuna uscita dipende dallo stato" (limite dichiarato) |
| Riga di comando con le opzioni vere (`cli.py`), con file vecchi già presenti; file riletti dal disco | 97 programmi e 18 rifiuti, solo `fast_run.py` | 0 diversi; dopo un rifiuto non resta nessun file; testo stampato uguale al rapporto; su 30 ho rifatto le due strade, con e senza corsia: stessi VCPL |
| Programmi rovinati (`fz.py`): da 1 a 3 guasti insieme in campi, codici, parole scambiate, valori iniziali, posti di stato e uscite, voci dei lotti | 4.407 su al più 235 chip; 2.649 fermati dal contratto, 1.700 da `verify_program.py`, 58 accettati ed eseguiti 3 cicli | 0 sbagliati |
| Guasti a mano nel documento (`m.py`): due uscite sulla stessa casella, condizioni, valore iniziale doppio, copia di un altro registro, scadenza, VCPL, L | 13, su 2 programmi | 0 accettati con risultati sbagliati |
| Rapporto contro il programma: `vcpl`, `isa`, seme, la strada più corta, `why_none` presente, `instructions`, `lane_instructions`, `dead_state_removed` | tutti i programmi delle righe 1, 2, 4 e 5 | sempre vero |
| `sources.py check` | 71 file | tutti uguali |

- Una riga "not the shorter" del mio primo giro era un errore del mio controllo: con `--no-lane` esce per forza il programma senza corsia.
- Dovevo usare un processo alla volta. Alcuni comandi li ho lanciati a coppie: può darsi che per qualche minuto ne siano girati due insieme.

**LETTO:** `graph.py`, `compile_lane.py`, `verify_program.py`, `search.py`, `emit_v5.py`, `lane_registers.py`, `schedule.cpp`, `schedule.py`, `fast_run.py`, `circuits.py`, `RISULTATI.md`, `PIANO.md`, `CORSIA-v4.md`; in parte `proofs.py` e `ISA-v4.md` (il §5), `modello_v4.py`, `modello_v5.py`, `carica4.py`.

## Che cosa NON ho verificato
- PicoRV32, Rocket, firmware, Verilator, e i numeri della tabella 1 di `RISULTATI.md`.
- `tests.py`, `mutations.py` e P1-P9: non rilanciati.
- La ricerca con le opzioni vere sui bus grandi: lì solo quella accorciata.
- Divisioni e resti: il mio generatore non li fa. Tori più grandi di 4x4: non provati.
- Nel rapporto: `carries`, `seconds`, `carry_links_checked`, `do_not_fit`.

## Rilievi

### M1. MEDIO. Con tanto stato in un core il chip si rifiuta per i registri, anche se ci starebbe
**Dove:** `schedule.cpp` sceglie solo per priorità e non guarda i registri dei core normali. Un'istruzione che calcola un valore futuro parte prima delle scritture di stato (`scrivi`), perché la sua catena è più lunga. Così tutti i valori futuri aspettano insieme, e ogni parola di stato occupa due registri invece di uno. `from_best` prova altri calendari, ma tutti con la stessa regola.

**Prova 1, riga di comando con le opzioni vere** (N contatori da 16 bit con abilitazione, `mk.py`):
- `compile_lane.py c900.fnx --torus 1x1 --no-lane --seeds 1 2 3 --keep-dead-state` → `registers: core 0 needs (1803, 0, 0)`, uguale per i tre semi. Lo stato è 900 parole su 2.048 registri (44%).
- `compile_lane.py c1200.fnx --torus 1x1 --seeds 1 --keep-dead-state`, con la corsia → `core 0 needs (2346, 0, 0)`.
- Ricerca accorciata: 3.900 contatori su 2x2 con la corsia → `needs (1951, 1, 0)`. Un registro a scorrimento su 1x1 senza corsia esce con 800 parole e si rifiuta con 900.

**Prova 2, il programma esiste** (`alt.py`). Stesso grafo, un calendario mio con una regola sola in più: la scrittura di stato pronta passa davanti. Passa `finish` e `check`, e in 2 cicli dà gli stessi risultati dell'interprete:

| Chip su 1x1 senza corsia | Cicli del loro calendario (rifiutato) | Cicli del mio | Registri con il mio |
| --- | --- | --- | --- |
| 900 contatori | 2.730 | 2.750 | 918 |
| 1.300 contatori | 3.930 | 3.934 | 1.318 |
| scorrimento da 1.700 parole | 3.415 | 3.422 | 1.715 |

**Perché medio:** contatori e registri a scorrimento sono forme normali, e il limite scritto in `RISULTATI.md` ("Registri dei core normali") fa solo l'esempio delle parole di ingresso. **Che cosa lo rende meno grave:** il messaggio è vero, un toro più grande lo evita, e con 64 core servirebbero circa 57.000 parole di stato. Anche `registri4.sistema` del compilatore v4 rifiuta i 900 contatori su 1x1.
**P9 non lo vede:** scusa ogni rifiuto sopra un terzo dei registri, e 900 parole sono il 44%.
**Correzione:** quando un calendario non sta nei registri, rifarlo con le `scrivi` pronte davanti alle altre nei core normali, prima di scartare il seme. Poi alzare la soglia dei registri in P9. In alternativa, scrivere fra i limiti: "circa 900 parole di stato per core".

## Il rilievo del giro prima (`09b`, letto dopo aver finito le mie prove a caso)
**B1, uscite che non dipendono dallo stato: chiuso perché dichiarato.** Il comportamento è lo stesso, ma ora è fra i limiti di `RISULTATI.md`. Il rimedio del messaggio funziona: l'unico caso che ho riprovato con `--keep-dead-state` esce giusto (`ref.py`).
