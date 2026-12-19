# N5, revisore esterno del codice, giro 8 (19/12/2026)

## Chi sono e cosa ho letto

Sono un'altra istanza di Claude, revisore esterno indipendente. Ho ricevuto solo i file e la domanda. Non ho letto i
rapporti in `docs/rtl-fpga/n5-clock/gstack/` (solo i nomi dei file; c'è anche un `39-review-codice-giro8.md` non
tracciato da git, non letto) e nessuna cartella di altri in `/tmp`. Ho lavorato solo in `/tmp/rev11e8`
(TMPDIR lì); nel repo ho scritto solo questo file.

Letti: `RISULTATI-n5.md` (tutto), `contratti/FNX-IR-v2.md` (tutto); codice `fnxir2/converti2.py`, `abbassa.py`,
`interprete2.py`, `calendario.py`, `banco2.py`, `prova2.py`, `forme_negedge.py`, `guscio/guscio.py`,
`fuzz/fuzz_n5.py`, `fuzz/analisi.py`, parti di `q5/casi_q5.py`, `test_converti2.py`, `misura_t10.py`,
`controesempi/misura_q5_giro3.sh` e `misura_q5.sh`; la modifica a `fase1/fnxir/converti.py`
(`git diff db4cba6b HEAD`).

Domanda: il codice fa quello che dicono RISULTATI e contratto? Ci sono casi accettati e sbagliati in silenzio? Le
misure sono vere? I conteggi corrispondono? La prova a caso fa quello che dice?

## Prove rifatte

| # | Comando (dopo `source /home/claude/strumenti/ambiente.sh`, TMPDIR=/tmp/rev11e8) | Esito | Uguale al file? |
|---|---|---|---|
| 1 | `python3 -I fnxir2/test_converti2.py` | 35 su 35 come atteso (27 fermate, 8 accettate) | sì, `diff` vuoto con `risultato_test_converti2.txt` |
| 2 | `python3 -I fnxir2/test_fnx2.py` | FALLITI: 0 | sì, `diff` vuoto |
| 3 | `python3 -I fnxir2/test_guasti.py` | 36 su 36 (17 guasti visti, 19 corse giuste con 0 differenze) | sì, `diff` vuoto |
| 4 | copia di `misura_q5_giro3.sh` con solo `C=` fisso e `mktemp` in `/tmp/rev11e8` | 15 su 15 FERMATO (Q5) | sì, righe uguali a `risultato_q5_giro3.txt` (con i 14 di `risultato_q5_dopo_D7.txt` fanno i 29 del testo) |
| 5 | `python3 -I guscio/misura_t10.py /tmp/rev11e8/t10` | 25 forme SV e 5 C++ come in tabella §6 | sì, `diff` vuoto con `risultato_misura_t10.txt` (123 righe) |
| 6 | `python3 -I q5/casi_q5.py 300 1 4` | accettato_uguale 19, fermato_q5 281 | sì (§5 riga "oggi") |
| 7 | `python3 -I q5/casi_q5.py 300 1 4 <converti.py di 9c59ec4f>` | accettato_DIVERSO 3, uguale 20, fermato 277 | sì (§5 riga "giro 7") |
| 8 | `python3 -I fuzz/fuzz_n5.py 400 977 3 /tmp/rev11e8/fuzz977` (seme nuovo) | uguale 52, fermato 348, **DIVERSO 0**, errori 0 | — (seme nuovo) |
| 9 | `FNX_CONVERTI=<converti.py di 9c59ec4f> python3 -I fuzz/fuzz_n5.py 200 1 3 ...` | DIVERSO 5, uguale 26, fermato 169 | coerente con 43 su 2000 di §9 |
| 10 | `python3 -I fuzz/fuzz_n5.py 200 1 3 ...` (stessi casi, convertitore di oggi) | uguale 26, fermato 174, DIVERSO 0; i 5 DIVERSI del #9 ora fermati con "circt-verilog perde il `<=`" (controllato con `converti2.py` su ognuno) | coerente con §9 |
| 11 | Conteggi di §9 contro `fuzz/risultato_fuzz.txt` (48, 86, 245, 177, 78, 67, 165, 533, 3467) e di §2 contro `risultato_test_t6.txt` (108 corse, 322-952 stati), `risultato_test_forme.txt` (256 corse), `risultato_due_pico.txt` | tutti uguali | sì |
| 12 | 55 moduli miei con `fnxir2/prova2.py` (3 semi × modi v2 e v0, 300 tick attivi) | 20 accettati: 6 corse su 6 con 0 differenze ciascuno; 35 fermati con un messaggio | — |

Moduli miei (#12), per forma:
- accettati e uguali a Verilator: memoria scritta con `=` e letta nello stesso blocco (1 e 2 clock, discesa, reset
  attivo basso nell'altro dominio); reset `posedge rst` con `if (!rst)`; discesa con reset attivo alto e secondo
  clock; funzione che legge una variabile scritta con `=` poco prima nella stessa istruzione; `<=` sovrapposti su
  parti dello stesso registro; `v[2:1]++`, `v[3:2] += 1`, `v[0] ^= a`, `b += 1'b1`, `b ^= a`, `b -= 1'b1` su 1 bit,
  `v[1] += 1'b1`, `v <<= 1; v[0] |= a`; `case` con variabile locale; variabile scritta con `=` nei due rami di un
  blocco con reset asincrono attivo alto e basso; registro con valore iniziale e prossimo valore costante (1 e 2
  clock, con e senza reset);
- fermati: `++` su un bit di un vettore, su un elemento di un array di 1 bit, su `logic [0:0]`, su un campo di una
  struct, dentro una funzione, scritto con una macro, in `always @*`; valore di reset non costante (anche polarità
  sbagliata `negedge rst` con `if (rst)` e `posedge rst_n` con `if (!rst_n)`); memoria con reset asincrono; reset di
  una parte del registro; due reset nello stesso blocco; registro scritto per metà da due blocchi (clock diversi, o
  salita e discesa); `iff` nella lista di sensibilità (anche con un altro blocco sullo stesso clock); due clock
  nello stesso blocco; `posedge or negedge` dello stesso clock, `edge`; `for`/`while`/`repeat` con `break` e
  `continue`; task che legge e scrive con argomento output; `<=` e `=` con nome gerarchico `q.r`; sotto-modulo che
  scrive `q.t` del padre con `=`; variabile temporanea con reset asincrono.

Non rifatte (tempo): `test_forme.py`, `test_t6.py`, `test_cella.py` (scarica la cella da fuori), `due_pico`,
`misura_t7.py`, la prova a caso completa (2 × 2000 casi): per queste ho solo confrontato i conteggi del testo con i
file dei risultati (#11).

La prova a caso fa quello che dice §9: genera i costrutti elencati (letto in `genera()`), usa Verilator così com'è
(`prova2.prepara`/`corsa`, copia 0, confronto stretto di registri e memorie dopo ogni tick attivo e delle uscite
prima), nei modi v2 e v0, 200 tick attivi, 6 calendari, reset attivo alto e basso; conta come DIVERSO ogni
`Differenza`. Che veda i buchi l'ho rifatto (#9: 5 casi sbagliati in silenzio con il convertitore di prima, tutti
con `<=` e `=` sulla stessa variabile).

## Esito

**Pulito.** Rilievi provati: CRITICO 0, ALTO 0, MEDIO 0, BASSO 0.

Nessun caso trovato in cui convertitore o guscio accettano e il modello dà un risultato diverso da Verilator: 400
casi a caso nuovi (seme 977) e 20 forme mie accettate, tutti con 0 differenze; le altre 35 forme mie si fermano con
un messaggio. Tutte le misure rifatte (#1-#7, #10) danno lo stesso risultato dei file; i conteggi dei documenti che
ho controllato corrispondono ai file.

## Rilievi

Nessuno.

Nota (non un rilievo): le forme che il convertitore ferma (`++` su 1 bit, assegnamenti usati come espressione,
funzioni che scrivono variabili non loro, `<=` e `=` sulla stessa variabile) non hanno casi accettati nella prova a
caso; RISULTATI §9 lo scrive già come limite.
