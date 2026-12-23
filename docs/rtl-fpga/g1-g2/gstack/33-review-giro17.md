# G1-G2, revisione gstack, giro 17 (23/12/2026)

Skill: gstack `review`, modalità full con `--all-specialists` (strumento Skill, router gstack → `review`).
Bersaglio: `git diff 6b5f067c a17a73bb -- lab/rtl-fpga/g1-g2` (18 file, 262 righe in più e 95 in meno: `programma.py`,
`genera.py`, `confronto_casuale.py`, `prova_vecchio.sh`, `rifai_g12.sh`, `RISULTATI.md`, `risultati/risultato-rifai.txt`,
i chip nuovi `stella_spazio.v`, `unita_dentro.sv`, `attributo_include/` con il banco `tb_stella_spazio.sv`, e i commenti
dei chip dei reset). Ho controllato che il diff letto sia questo (`git diff --stat`). HEAD è `2b0e4269`, un merge dopo
`a17a73bb` che in `lab/rtl-fpga/g1-g2` non cambia niente (`git diff --stat a17a73bb HEAD -- lab/rtl-fpga/g1-g2` è vuoto).

Prove in `/home/claude/agw/rev-g16-gstack17/`: chip in `c/` (i miei in `c/n/`), banchi in `b/`, script in `s/`
(`s/riproduci.sh` rifà tutto in circa 8 minuti), uscite in `p/`. Il codice di prima (`6b5f067c`) è in `vecchio/`
(`git archive` di `fase1`, `fase2`, `g1-g2` e `docs/rtl-fpga/contratti`), per provare gli stessi chip con il codice di
prima e di oggi. Opzioni di Verilator come in `prova_vecchio.sh` (`--binary -Wno-fatal -Wno-lint -Wno-style
--x-initial 0 --x-assign 0`), `genera.py` di serie (confronto a ingressi a caso da 8000 cicli). Non ho cambiato nessun
file del repository tranne questo. Le cartelle `obj-*` sono cancellate. Non ho rifatto `rifai_g12.sh` intero: ho letto
la corsa in `/home/claude/agw/g16r1`.

Come è andata la skill:
- `gstack-review-precision select --all-specialists`: "Dispatching 10 specialists: security, data-migration,
  api-contract, design, performance, state-machines, testing, maintainability, simplification, cross-cutting."
  **Qui non c'è lo strumento Agent, quindi gli specialisti non sono partiti come agenti separati.** Ho fatto io i loro
  controlli (sezione 5), e anche l'edge-case audit, nella stessa sessione.
- Il diff della skill (dalla base `6b5f067c` a HEAD) contiene anche il lavoro di `core-v4`, `corsia-lr10` e
  `riporti-corsia` arrivato con i merge: fuori dal bersaglio, non l'ho rivisto.
- Gate scan (`gstack-gate-diff 6b5f067c`): `listed=14`; 13 `RH-13` fuori dal bersaglio, 1 `RH-16` in
  `programma.py` (il ramo `except OSError` della copia). Letto: il ripiego è quello di prima, nessuna prova allentata.
  Le prove di `prova_vecchio.sh` cambiate in questo giro sono solo aggiunte (sezione 4).
- Voce esterna della skill (`gstack-codex-probe preflight`): `CODEX_MODE: not_installed`. Il revisore esterno lo
  lancia a parte chi mi ha lanciato (regola del progetto).
- `gstack-review-precision gate` sui rilievi (`p/gate.txt`): "3 issues (1 critical, 2 informational)". Il critical è
  M1 (nella scala di gstack un difetto provato che dà valori sbagliati è sempre CRITICAL; i voti del progetto sono
  sotto).
- I messaggi della skill su aggiornamento e telemetria non li ho seguiti: sono domande al proprietario della macchina.

## Esito: PULITO (0 CRITICO, 0 ALTO, 1 MEDIO, 2 BASSO)

| Voto | Rilievi |
|---|---|
| CRITICO | 0 |
| ALTO | 0 |
| MEDIO | 1 (M1) |
| BASSO | 2 (B1, B2) |

In breve:
- I rilievi del giro 16 erano veri (rifatti con il codice di `6b5f067c`), e con il codice di oggi sono sistemati tutti
  (sezione 1).
- **M1 (MEDIO, ritorno indietro).** Il nuovo modo di togliere i nomi lascia una virgola in coda quando gli ultimi due
  nomi sono tutti e due da togliere e prima c'è un altro attributo: `(* keep, parallel_case, full_case = 1 *)` diventa
  `(* keep, *)`. Il convertitore si ferma, G1 torna al file vero e il guscio dà `22` dove il chip dà `00`, con una riga
  ATTENZIONE che dà la colpa al convertitore. Il codice di prima dava "2 tolti" e `00`.
- **B1 (BASSO).** Dopo un ritorno al file vero il messaggio nomina la copia (`.fnx_senza_case_24634_0_picorv32.v`),
  un file che non c'è più, invece del file vero. Con il codice di `6b5f067c` c'era il file vero.
- **B2 (BASSO).** Se `genera.py` viene fermato con SIGTERM (un `timeout`, un `kill`), la copia resta nella cartella
  del chip. `RISULTATI.md` dice "cancellata alla fine".
- I chip normali che ho provato non si fermano (sezione 3). I numeri di `RISULTATI.md` tornano con i file dei
  risultati (sezione 4).

## 1. I rilievi del giro 16 erano corretti? (rifatti)

Stessi chip e banchi dei revisori del giro 16, con il codice di prima (`vecchio/`, `p/vecchio16.txt`) e con quello di
oggi (`p/riproduci16.txt`, `p/riproduci16b.txt`). Il chip è lo stesso nelle due colonne.

| rilievo | chip | chip in Verilator | guscio con `6b5f067c` | guscio di oggi |
|---|---|---|---|---|
| ALTO esterno: `always @(* )` | `e_rc.v` | `q 5a p 3c` | `q 00 p 00` | `q 5a p 3c`, "2 tolti" |
| ALTO esterno, `(* full_case *)` | `e_rb5.v` | `04 q 00` | (giro 16: `q 22`, "0 tolti") | `04 q 00`, "1 tolti" |
| ALTO esterno, 2 nomi | `e_rb3.v` | `04 q 00` | (giro 16: `q 22`, "1 tolti") | `04 q 00`, "2 tolti" |
| ALTO gstack: `timeunit` dentro il modulo | `tin.sv` | `a 120ns d 41 q 42` | `12000 Vcycle`, `d bd q be` | `12 Vcycle`, `d 41 q 42` |
| stesso, forma corta `1ns/1ps` | `tin2.sv` | `d 41 q 42` | - | `12 Vcycle`, `d 41 q 42` |
| stesso, banco con `#120` | `tin.sv` + `tb_tu2.sv` | `t=120000` | - | `t=120000` |
| MEDIO gstack: `full_case` solo dall'include | `t2/rbi.v` | `04 q 00` | uscita 0, `q 22` | uscita 1, "viene da un include o da una macro" |
| stesso, dalla macro di un header | `t2/rbm.v` | `04 q 00` | (giro 16: `q 22`) | uscita 1, stesso messaggio |
| BASSO gstack: `include "../"` | `t1/sub/rbp.v` | `04 q 00` | ATTENZIONE, il guscio non si costruisce | "2 tolti", `04 q 00` |
| BASSO gstack: motivo su più righe | `latch.v`, `--senza-confronto` | - | - | ATTENZIONE su una riga, il guscio si costruisce |

Anche i casi del giro 15 (`tu.sv`, `regblk.v`, `ud.v`) danno ancora le righe del chip. Senza `timeunit` (`tnone.sv`)
chip e guscio fanno tutti e due 12000 cicli, come deve essere. I rilievi del giro 16 erano veri e sono sistemati.

## 2. Rilievi nuovi (con la prova)

### M1 (MEDIO). Due nomi da togliere in coda dopo un altro attributo: resta `(* keep, *)`, e il guscio dà 22 invece di 00

`programma.py` r. 66-73 cambia in spazi ogni nome da togliere, con la virgola dopo; per l'ultima voce, la virgola prima:

```
        for k in via_:
            a, b, _v = pezzi[k]
            # la virgola dopo, o se è l'ultima voce quella prima
            if k + 1 < len(pezzi):
                b += 1
            else:
                a -= 1
```

Con `(* keep, parallel_case, full_case = 1 *)` la voce 1 (`parallel_case`) toglie la virgola dopo di sé, e la voce 2
(l'ultima) toglie "quella prima", che è la stessa virgola, già tolta. La virgola dopo `keep` resta:

```
'(* keep, parallel_case, full_case = 1 *)' -> ('(* keep,                              *)', 2)
'(* a, full_case, parallel_case *)'        -> ('(* a,                          *)', 2)
```

circt-verilog non accetta la virgola in coda, quindi `programma.py` torna al file vero con gli attributi. Prova
(`c/rb_keep.v`, il chip del giro 16 con `(* keep, parallel_case, full_case = 1 *)` dietro un indirizzo fisso a 32 bit;
banco `b/tb_rb.sv`, uguale a `banco/tb_registro.sv`; `p/keep.txt`):

| | `genera.py` | resoconto | chip | guscio |
|---|---|---|---|---|
| codice di oggi | uscita 0 | "0 tolti"; "ATTENZIONE: 2 ... tenuti ..., perché senza il convertitore si ferma (circt-verilog è fallito (1): ... error: misplaced trailing ',' ... (* keep, *)" | scrittura di 04: `q 00` | `q 22` |
| codice di `6b5f067c` | uscita 0 | "2 tolti" | `q 00` | `q 00` |

Prova a tappeto (`s/fuzz_attr.py`): tutte le liste da 1 a 4 voci fatte con `keep`, `full_case`, `parallel_case`,
`mark_debug = "true"` e `full_case = 1`. Con il codice di oggi **162 su 780** danno un attributo sbagliato, tutte con
la stessa forma (una voce tenuta, poi due o più voci tolte in fondo). Con il codice di `6b5f067c` 0 su 780.

Perché MEDIO e non ALTO: il guscio dà un valore diverso dal chip, ma non in silenzio: resoconto e modulo hanno la riga
ATTENZIONE, che dice che la differenza è possibile (il motivo che dà però è sbagliato: la colpa non è del
convertitore, è della copia). La forma è poco comune: di solito si scrive `(* full_case, parallel_case *)` da solo,
e quello va bene (provato, sezione 3). Ma è un ritorno indietro su un chip che il giro 16 aveva provato e che andava.

Come si sistema: dopo aver cambiato in spazi le voci, togliere la prima virgola dopo l'ultima voce tenuta (oppure
togliere la virgola prima di ogni voce tolta che non è la prima, e quella dopo per la prima). Da aggiungere a
`prova_vecchio.sh`: un chip con `(* keep, parallel_case, full_case *)` che deve dare "2 tolti".

### B1 (BASSO). Dopo un ritorno al file vero, il messaggio nomina la copia, non il file vero

`programma.py` r. 147-148 cambia nel messaggio il nome della copia con quello del file vero:

```
                for c, v in copie.items():     # i messaggi con il nome del file vero, non della copia
                    m = m.replace(c, v)
```

`c` è il percorso assoluto della copia. Ora la copia sta accanto al file vero, e circt-verilog scrive il percorso
relativo alla cartella da cui si lancia, quindi la sostituzione non trova niente. In `risultati/risultato-rifai.txt`
(e in `/home/claude/agw/g16r1/pico/gen/guscio_picorv32.sv` r. 8) la riga ATTENZIONE di PicoRV32 dice:

```
("../../../../strumenti/src-picorv32/.fnx_senza_case_24634_0_picorv32.v":401:2)
```

Con il codice di `6b5f067c` (corsa `/home/claude/agw/g15r2`) la stessa riga diceva `.../home/claude/strumenti/src-picorv32/picorv32.v`. Lo
stesso con `c/latch.v`: oggi `"c/.fnx_senza_case_31132_0_latch.v":8:3`, al giro 16 `.../c/latch.v":8:3`. Il file
nominato non esiste più (è cancellato alla fine), e con il numero del processo nel nome il guscio di PicoRV32 cambia da
una corsa all'altra (lo sha256 del `.fnxm` no). La riga e la cartella sono giuste, quindi si trova lo stesso il punto:
BASSO. Come si sistema: sostituire anche il percorso relativo (`os.path.relpath(c)`), o almeno il nome del file.

### B2 (BASSO). Con SIGTERM la copia resta nella cartella del chip

La copia ora si scrive nella cartella del chip (`programma.py` r. 115) e si cancella nel `finally` (r. 153-158). Con
SIGTERM Python esce senza passare dal `finally`. Prova (`p/sig.txt`): `genera.py` su `c/n/sig/rb.v`, `kill -TERM`
appena la copia c'è: uscita 143, e nella cartella del chip resta `.fnx_senza_case_11377_0_rb.v`. È il caso di un
`timeout` (`rifai_g12.sh` dice che un limite di 30 minuti lo ferma in PicoRV32, che ha la copia in
`/home/claude/strumenti/src-picorv32/`). Prima la copia stava in una cartella temporanea fuori dal progetto. Il file
resta nascosto e definisce lo stesso modulo con gli stessi valori nel simulatore, quindi non cambia nessun numero:
BASSO. `RISULTATI.md` r. 193-194 dice "cancellata alla fine": vero solo se il programma finisce da solo o con Ctrl-C.
Come si sistema: scriverlo nel testo, o cancellare anche su SIGTERM (`signal.signal(SIGTERM, ...)` che alza
un'eccezione).

## 3. Le correzioni rompono qualcosa? Fermano chip normali? (`p/nuove.txt`)

| prova | esito |
|---|---|
| `always @( * )`, `@ (*)`, `@(*` con `)` sulla riga dopo, `@(  *  )`, prima del `full_case` (`c/n/a1.v`-`a6.v`, con anche `(* mark_debug = "true", keep = "true" *)` e `(* ASYNC_REG = "TRUE" *)` sui registri) | tutte uscita 0, "1 tolti" o "2 tolti" giusti, guscio `04 q 00` come il chip |
| `(*full_case,parallel_case*)` senza spazi, `(* full_case = 1 *)`, `(* full_case *) (* parallel_case *)`, attributo su tre righe, `(* synthesis, full_case, keep = "a,b" *)` | come sopra |
| header incluso con `(* full_case *)` solo in commenti e in una stringa, e `(* keep = "true" *)` (`c/n/hc/`) | non si ferma, "2 tolti" (gli attributi del file), guscio `04 q 00` |
| `timeunit 1ns; timeprecision 1ps;` sulla stessa riga, modulo ANSI con parametro (`c/n/tansi.sv`) | guscio con le due righe dentro il modulo, `12 Vcycle`, come il chip |
| `` `timescale 1ps/1ps `` in testa e `timeunit 1ns` dentro (`c/n/tboth.sv`) | chip e guscio uguali (`d bd q be`: il banco prende il `timescale` che segue) |
| `timeunit` solo in un sotto-modulo (`c/n/tsub.sv`) o in un package (`c/n/tpkg.sv`) | `genera.py` si ferma: il convertitore dice "design element does not have a time scale defined but others in the design do". Il limite scritto ("quelli dentro gli altri moduli non si copiano") non dà valori sbagliati |
| i chip di prova del repository e PicoRV32 | 8 su 8 nella corsa `g16r1` |

## 4. I numeri di `RISULTATI.md` tornano?

- `risultati/risultato-rifai.txt` è uguale a `/home/claude/agw/g16r1/risultato.txt` (a parte il nome della cartella):
  `diff` vuoto.
- 256 + 228 + 61 + 103 + 46 + 56 + 656 + 687 = 2.093 s. Ore dei file di `g16r1`: `nomi.log` alle 07:42:45 (256 s,
  quindi partenza 07:38), `pico.log` alle 08:13:22. Torna con "07:38-08:13 UTC".
- Ore di lavoro: 1.057 + 65 = 1.122 min, 1.122 / 660 = 170%, 1.122 - 1.020 = 102 min fuori da 17 h ("circa 1 h 40
  min"), 18 h 42 min ("circa 18 h 40 min"). Tornano.
- Riga del giro 16 nella tabella dei giri: 0/1/1/2 e 0/1/0/0, come i rapporti 31 e 32.
- PicoRV32: sha256 `924658ef...`, uguale al giro 15.
- Le prove nuove di `prova_vecchio.sh` si fermano se si torna indietro: con il codice di `6b5f067c` `e_rc` dà
  `q 00 p 00` (la prova chiede `tb_rc: q 5a p 3c` e "2 tolti"), `tin` dà 12000 Vcycle (la prova chiede 12), `rbi`
  dà uscita 0 (la prova chiede uscita diversa da 0 e il messaggio).

Note senza voto (non cambiano numeri né conclusioni): `rifai_g12.sh` r. 5 dice "circa 28-44 minuti", ma la corsa più
lunga scritta è 2.461 s (41 min). `RISULTATI.md` dice che un `timeunit` dentro il modulo vale per i moduli "compilati
dopo": in `V3LinkLevel.cpp` vale per tutti i moduli senza tempo loro, anche quelli compilati prima; la correzione va
bene lo stesso.

## 5. Specialisti (fatti da me, senza agenti)

- **testing**: le tre prove nuove di `prova_vecchio.sh` prendono i tre ritorni indietro del giro 16 (sezione 4). Manca
  una prova per una lista con un attributo tenuto e due tolti in fondo: è il buco di M1.
- **security**: la copia si apre con `'x'` (non sovrascrive un file che c'è già); i comandi non passano da una shell.
  Nuovo: il programma scrive nella cartella del chip (B2).
- **performance**: una corsa di `verilator -E` in più per ogni chip (il controllo che ora parte sempre). Piccola.
- **maintainability**, **simplification** (solo consigli): `_cartelle` di `genera.py` e le cartelle di
  `_ancora_attributi` in `programma.py` fanno la stessa cosa di `converti._argomenti_circt_verilog`; si potrebbe usare
  una funzione sola.
- **state-machines**, **api-contract**, **data-migration**, **design**: non c'entrano con questo diff. Niente.
- **cross-cutting**: M1 e B1 vengono tutti e due dal cambio del modo di fare la copia.
- **edge-case audit**: le prove della sezione 3, la prova a tappeto di M1, SIGTERM (B2).

## 6. Aperti (non contati)

- Un attributo con `*)` dentro una stringa (`(* nota = "a*)b", full_case *)`) e un attributo con un commento in mezzo
  (`(* full_case /* x, y */ *)`) li ho solo letti nel codice: il `full_case` non si toglie. Sono forme molto rare.
- `$timeunit` (funzione di sistema) dentro il modulo del chip verrebbe presa per un `timeunit` e il guscio non si
  costruirebbe (letto nel codice, `PEZZO_TEMPO` r. 388, non provato). Forma molto rara in un chip.
- Non ho provato altri simulatori.
