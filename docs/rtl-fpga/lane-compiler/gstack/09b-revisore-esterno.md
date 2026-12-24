Esito: PULITO. 0 / 0 / 0 / 1

("Pulito": zero critici e zero alti. Ordine dei voti: critici / alti / medi / bassi.)

# Revisore esterno, giro 7 del codice, 24/12/2026

## Risposta alla domanda
1. **Può scrivere un programma che calcola una cosa diversa dal chip?** Non ho trovato nessun caso: 431 programmi, 0 diversi.
2. **I controlli possono accettare un programma sbagliato?** Non ho trovato nessun caso: 1.813 guasti, 284 accettati, tutti con gli stessi risultati del chip.
3. **Rifiuta un chip normale che potrebbe compilare, oltre ai limiti dichiarati?** Un caso solo, con un rimedio scritto nel messaggio (B1). La parte nuova (seconde copie degli ingressi) fa uscire i chip che il giro prima erano rifiutati.
4. **Il rapporto dice cose false?** Non ne ho trovate, nei campi che ho ricontato.

Non trovare un caso non prova che non ci sia: vale per le forme e le quantità qui sotto.

## Che cosa ho verificato
Script miei in `/tmp/rv7b`, con generatore e confronto miei. Il confronto è fra l'interprete del FNX-IR e `fast_run.py`, su uscite, registri e memorie. Dove è scritto "anche riferimento", i primi 1-3 cicli girano pure nella macchina di riferimento, con i registri liberi riempiti a caso. Ricerca sempre con le opzioni vere.

| Prova (MISURATO) | Quanto | Risultato |
| --- | --- | --- |
| Chip a blocchi (`run1.py`): contatori, FIFO e banchi di registri in memoria, ALU, somme larghe, mux, comparatori, spostamenti, prodotti, stato letto da molti; bus da 8 a 1.024 bit; tori da 1x1 a 8x8, 1-3 semi, memorie in 1 core su 1, 2, 4; anche riferimento sotto 4.000 istruzioni | 231 programmi, 10 cicli | 0 diversi; 3 rifiuti, tutti B1 |
| Molti bus larghi su tori piccoli (`run2.py`, `run3.py`), per la parte nuova di `graph.py`; anche riferimento sotto 3.000 istruzioni | 82 programmi, 6 cicli; 14 con parole mandate da un altro core (2.553 parole) | 0 diversi; 6 rifiuti, tutti con più parole di ingresso che posti |
| Stato fatto di registri (`run4.py`): banchi, CAM, trasposte, ordinamenti, somme di tutto; anche riferimento sotto 2.500 istruzioni | 27 programmi, 6 cicli | 0 diversi; 2 rifiuti su 1x1: 4.845 parole di programma, e 2.146 registri |
| Riga di comando (`cli.py`): file riletti dal disco, poi ricompilato il seme vincente con `--no-lane`; anche riferimento | 37 chip, 8 cicli | 0 diversi; testo stampato, rapporto e documento uguali; i due VCPL uguali nei due giri |
| Forme piccole (`edge.py`): senza stato, senza ingressi, senza uscite, scambio di registri, memoria mai scritta, costanti; anche riferimento | 38 programmi, 5 cicli | 0 diversi; 2 rifiuti: chip senza nessuna uscita e senza `--keep-dead-state` |
| Ingressi letti da molti core (`ch.py`), i chip del rilievo M1 di `08b` | 12 programmi, 5 cicli; fino a 1.408 parole mandate da un altro core | 0 diversi; 2 rifiuti per i registri, limite dichiarato |
| Limiti di `RISULTATI.md` (`last.py`) | 4 programmi usciti (uno è il chip di B1), 0 diversi. 8.000 bit su 2x2 e 12.800 su 8x8 con la corsia: escono. 10.880 su 2x2 e 12.800 senza corsia: rifiutati. Stessa parola in 3.900 uscite: esce; in 4.200: rifiutata | i limiti scritti sono veri |
| Programmi rovinati (`spoil.py`, `spoil2.py`): bit delle parole, campi della corsia, parole scambiate, valori iniziali, lotti, uscite, scadenze, tabelle, basi delle memorie, VCPL. Cinque programmi hanno parole di ingresso condivise fra due core | 1.813 guasti su 34 programmi; 284 accettati ed eseguiti 8 cicli, 3 anche nel riferimento | 0 sbagliati |
| Rapporto contro le parole del programma: `vcpl`, `isa`, `instructions`, `lane_instructions`, `carries`, `why_none`, `dead_state_removed`, la più corta delle due strade | i 231 programmi della prima riga | sempre vero |
| `sources.py check` | 71 file | tutti uguali |

- Nel primo giro di `run1.py` 21 righe "not the shortest" erano un errore del mio controllo: con `--no-lane` il programma scelto è per forza quello senza corsia. Corretto, non è più uscito.
- Per circa un minuto ho avuto due processi miei insieme, invece di uno: un comando è passato da solo in secondo piano.

**LETTO:** `graph.py`, `compile_lane.py`, `verify_program.py`, `emit_v5.py`, `lane_registers.py`, `search.py`, `schedule.py`, quasi tutto `fast_run.py`, parte di `proofs.py`, `README.md`, `RISULTATI.md`, `CORSIA-v4.md`, `PIANO.md` in parte.

## Che cosa NON ho verificato
- `ISA-v4.md` e `schedule.cpp`: non letti. Il contratto v4 l'ho visto solo attraverso i modelli.
- `tests.py`, `mutations.py` e P1-P9: non rilanciati, non ne giudico l'esito.
- PicoRV32, Rocket, firmware, Verilator: non rifatti. I numeri del §1 di `RISULTATI.md` non li ho ricontrollati.
- La macchina di riferimento sui chip grandi: lì solo `fast_run.py`.
- Divisioni e resti (`divu`, `divs`, `modu`, `mods`): il mio generatore non li fa.
- `seconds` e `carry_links_checked` nel rapporto: non ricontati.

## Rilievi

### B1. BASSO. Un chip con uscite che non dipendono dallo stato viene rifiutato, mentre senza registri esce
**Dove:** `compile_lane.py`, `front_end`, che ferma tutto su `morti.ErroreMorti`; la regola è in `compilatore-v4/morti.py`, `togli`: se il chip ha dello stato e nessuna uscita ne dipende, errore.
**Prova:** `last.py`, chip 4 del mio generatore (toro 2x2, memorie in 1 core su 4): `no output depends on a register or a memory: use --keep-dead-state`. Con `--keep-dead-state` esce giusto, 53 cicli. Un sommatore senza registri (`edge.py`, `comb`) esce anche senza opzione. Su 234 chip a caso è successo 3 volte.
Il messaggio è vero e il rimedio funziona, per questo è basso.
**Correzione:** se il chip ha almeno un'uscita, togliere tutto lo stato, compilare la parte che resta e scrivere i nomi in `dead_state_removed`. Fermarsi solo se non ci sono uscite. In alternativa, dirlo fra i limiti di `RISULTATI.md`.

## I rilievi del giro 6 (`08b`, letto dopo aver finito le prove a caso)
| Rilievo | Stato |
| --- | --- |
| M1: parole lette da più core che riempiono le cassette | **Risolto** (MISURATO). 300 parole con 2 lettori su 2x1, 600 con 3 su 2x2, 300 con 16 su 4x4, 300 con 64 su 8x8: escono giusti, 4.260, 8.460, 4.262 e 4.663 cicli senza corsia. 1.500 con 2 lettori su 3x3 esce come somma di controllo (21.142 cicli); come registro largo si rifiuta per i registri. 2.000 con 4 lettori su 4x4 si rifiuta per i registri di rete (287 su 256). Questi due sono nel limite dichiarato "un core che da solo legge molte centinaia di parole". 900 con 3 lettori non l'ho provato |
| M2: `lane_instructions` contava meno istruzioni | **Risolto** (MISURATO): uguale al mio conto sulle parole in 231 programmi. La riga della tabella in `RISULTATI.md` è ancora un segnaposto |
| B1: la stessa parola in tante uscite parte da un core solo | **Non cambiato, ma dichiarato** fra i limiti, e il numero (circa 4.000) è giusto |
