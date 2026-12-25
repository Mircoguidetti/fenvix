# Review del compilatore v4, prima parte (giro 12, 24/12/2026)

**Esito: NON PULITO. Critici 0, alti 2, medi 1, bassi 3.**

Skill gstack `review`, "full review" con `--all-specialists` (specialista `cross-cutting` fatto da chi scrive), su `git diff 6863ab5a 9dfee42e` di
`lab/rtl-fpga/compilatore-v4` e `docs/rtl-fpga/compilatore-v4`, nel contesto di `a5e90ee0..9dfee42e`, senza `unfinished/`. Commit letto: `9dfee42e`.

In breve: nessun programma sbagliato. Le correzioni del giro 11 funzionano. Restano un numero falso nel LEGGIMI, sul limite delle memorie piccole (A1), e una regola nuova che si può rompere con le prove verdi (A2).

## Cosa ha verificato / cosa NON ha verificato
- **Verificato, eseguendo (un processo alla volta):** `golden.py` (563 uguali), `coverage_check.py rules` (74 pezzi, tutto bene), `prove.py mano` (tutto bene), `prove.py disco --quanti 1000` (solo sulla copia con la regola di A2 rotta), 316 chip di `room` mai provati prima (semi 160-475),
  circa 240 chip con tante memorie piccole, 6.000 casi nuovi di `level_against_best`, i 14 guasti nuovi, 6 cambi a mano nel codice nuovo (in una copia), il tempo dello spostamento fra le FPGA.
- **NON verificato:** `prove.py` intero; `guasti`, `mutants`, `reasons` ed `errors` interi; i chip veri (PicoRV32, Rocket, lr10). I log vecchi elencati nella richiesta non li ho giudicati. I rapporti "b" non li ho letti, quindi la frase
  "4 dei chip del revisore esterno sono ancora rifiutati" non è controllata.
- I programmi delle prove stanno in `/tmp/g12-w`. In `/tmp/g12` non ho cambiato niente.

## Rilievi

### A1 - ALTO - "compilano tutte fino a 60 (N 4) e fino a 120 (N 1)" è falso: basta avere accanto qualche memoria grande in più
`LEGGIMI.md:44`; `RISULTATI-compilatore-v4.md`, "Dopo il giro 11", punto "Misurato"; `memory_limits.py:18-19`.

`memory_limits.py` mette al più **una** memoria grande per core con memoria. Con 1-4 grandi per core, dentro i numeri promessi escono rifiuti. Il testo non dice questa condizione: chi lo legge crede di starci.

**Prova 1** (`lim3.py`): stesse memorie piccole, stesse opzioni (semi 1 2 3, L 14), 1-4 memorie grandi a caso per core, parole piene al 50-90 %, 2 o 4 core con memoria.

| N | Piccole per core con memoria | Compilano | Rifiutati (registri) |
| --- | --- | --- | --- |
| 1 | 120 | 17 | **9** |
| 1 | 100 | 29 | **1** |
| 4 | 60 / 50 / 40 | 22 / 31 / 29 | 0 |

Esempio valido: 240 piccole + [2322, 6921, 2046, 2307, 7302], toro 2 × 1, N 1. Semi 1 2 3: `registri: dopo 8 giri non stanno i core [(0, (1299, 558, 0))]`. Con i semi 4-15 compila, VCPL 3.391, uguale all'interprete.
Per gli altri rifiuti della tabella non so se una divisione che ci sta esista: il numero del LEGGIMI però è falso lo stesso.

**Prova 2:** anche con N 4, e dentro la prova `room`, che per LEGGIMI e RISULTATI non può rifiutare niente.
```
python prove.py room --da 200 --quanti 1000 --processi 1
        1  SBAGLIATO
       99  compiled and equal
        seme 205: refused, FPGA 1: ... registri: nessun rimedio per i core [(8, (309, 265, 0))]
NON PASSA: ['room']
```
È un chip con 2 FPGA, toro 16 × 1, N 4, 432 piccole (54 per core con memoria; 51,5 nella FPGA rifiutata) e 19 grandi. Rifiutato anche con i semi 1 2 3 e con 1-6.
Il chip è valido: con il seme 19 compila, VCPL 1.220, uguale all'interprete (`v2.py`). Sulla FPGA 1, 5 semi su 46 ci stanno.

**Correzione:** in `memory_limits.py` aggiungere chip con più memorie grandi per core e con più FPGA, poi scrivere nel LEGGIMI e nei RISULTATI i numeri che escono, con la condizione ("con al più una grande per core"). Scrivere che altri semi (`--semi 4 5 6 ...`) possono bastare:
qui è servito, e oggi il LEGGIMI propone solo più core. Per `room`: il seme 205 o entra fra i rifiuti ammessi con il motivo, o la frase "nessuno si può rifiutare" va cambiata, perché `room` garantisce il posto per le parole, non per i registri.

### A2 - ALTO - "Lo stesso si prova, **con tutti i semi**": si può usare un seme solo e le prove restano verdi
`compila4.py:216` (in memoria) e `compila4.py:298` (su disco); `rules.txt:107`; §3.4.

**Prova.** Nella seconda prova, in tutte e due le strade, ho messo `o.semi[:1] if level else o.semi` (`mut.py`). Restano verdi: 13 prove di `mano`, `disco` e `comando` (fra cui `level_memories`, `second_try`, `disk_again`, `limiti`, `opzioni`), `golden` (563 uguali), e `prove.py disco --quanti 1000`.
Lo stesso cambiando una strada sola. Il motivo: tutti i chip che fanno partire la seconda prova hanno un seme solo, `(1,)`, e `second_try` usa una funzione finta al posto dei semi. `room` ha un seme solo; `caso` conta un rifiuto per i registri come normale.

Il danno è vero: su 51 chip in cui serve la seconda prova, in 3 il seme 1 non basta e il 2 o il 3 sì (`seed.py`).

| Chip (toro 2 × 1, N 1, semi 1 2 3) | Oggi | Con la regola rotta |
| --- | --- | --- |
| 256 piccole + [12892, 13967] | compila, 3.758, uguale all'interprete | rifiutato: `registri: nessun rimedio per i core [(0, (1700, 541, 0))]` |

Gli altri due, stesso toro e N: 276 + [11471, 2243, 5376] (ci sta solo il seme 3) e 278 + [11762, 4669] (i semi 2 e 3).

**Correzione:** mettere questo chip, con i semi 1 2 3, in `level_memories` e in `DISK_CASES`; due guasti nuovi in `GUASTI` (memoria e disco) e in `rules.txt`.

### M1 - MEDIO - due dei 14 guasti nuovi risultano "presi" anche senza guasto
`prove.py:1709` (`disk_again()`), usata da `GUASTI` per "second try: not on the command line" e "memories not moved between FPGAs, on the command line".

`guasto_uno` chiama la prova con un seme, `prova[0](s)`, ma `disk_again` non accetta argomenti. L'errore di Python viene contato come "preso".

**Prova** (`nul.py`): gli stessi due guasti, sostituiti con uno che non cambia niente.
```
second try: not on the command line [NESSUN GUASTO]                       {'si ferma (TypeError)': 1, 'presi': 1, 'prove': 1}
memories not moved between FPGAs, on the command line [NESSUN GUASTO]     {'si ferma (TypeError)': 1, 'presi': 1, 'prove': 1}
too many registers: no second arrangement [NESSUN GUASTO]                 {'presi': 0, 'prove': 1}
TypeError: disk_again() takes 0 positional arguments but 1 was given
```
Quindi "221 su 221 presi" vale per 219. Non è alto perché la prova, chiamata bene, i due guasti li prende davvero (`nul2.py`: 2 `SBAGLIATO` ciascuno, 0 senza guasto). Ma se domani `disk_again` smette di guardare, `guasti` resta verde.
**Correzione:** `def disk_again(_s=0)`, come le altre; e in `guasti` far girare prima ogni prova senza guasto, o non contare come preso un `TypeError` della chiamata. La corsa in corso va rifatta per questi due.

### B1 - BASSO - "resta la divisione di prima" è segnata come "non è una regola", ma lo è
`rules.txt:59-60`; `fronte.py`, `if other:`; §3.2.

**Prova:** se quando non si trova niente il compilatore si ferma con un errore suo (`raise ErroreFronte("no")`), le 13 prove e `golden` restano verdi. Effetto visto: cambia solo il messaggio, che non dice più quale FPGA e perché. Non ho trovato un chip che compila in un caso e non nell'altro.
**Correzione:** un caso in `split_memories` con troppe parole per tutte le FPGA, che controlli il motivo, e il suo guasto.

### B2 - BASSO - l'esempio "400 memorie piccole, pieno in media al 31 %" non si può rifare
`LEGGIMI.md:43`. Il numero non è in nessun programma né log della cartella (`grep`).
**Prova** (`pct.py`, `lim2.py`): con le memorie di `memory_limits.py` e 4 core, 400 piccole danno 8.049 istruzioni, cioè il 49 % (un registro ciascuna), o 4.145, il 25 % (registri in comune). Il rifiuto c'è in tutti e due i casi; la percentuale no.
**Correzione:** aggiungere la riga a `memory_limits.py`, o scrivere 49 % e 25 % con il tipo di chip.

### B3 - BASSO - nei RISULTATI ci sono numeri di prima, scritti come di adesso
`RISULTATI-compilatore-v4.md`, tabella P6. "`dividi4`, l'unico modulo cambiato" è falso, ed era già il rilievo B2 del giro 11: da `a5e90ee0` sono cambiati anche `fronte.py`, `compila4.py` e `documento.py`. I cambiamenti possibili oggi sono 3.599 e non 3.255; su `dividi4` 464 e non 352 (contati con `coverage_check.mutations`).
"221 su 221 presi" è scritto, ma il log citato, `prove-guasti.txt`, è di prima e ne ha 181. Le corse sono in corso.
**Correzione:** riscrivere la riga quando finiscono; fino ad allora dire "in corso".

## Che cosa è confermato
- **Nessun programma sbagliato.** `room` nuovi: 315 compilati e uguali all'interprete, 1 rifiutato (il 205, A1). Ogni chip mio eseguito è uguale all'interprete.
- **Il limite vale nel caso misurato:** senza memorie grandi, 60 per core con N 4 (1, 2, 3, 4, 6 e 24 core con memoria, 1, 2 e 4 FPGA) e 120 con N 1 (1, 2, 4, 6, 8 e 16 core) compilano tutti. Rifatta la riga N 1 / 120 di `memory-limits.txt`: 12 su 12.
- **Istruzioni in parti uguali:** 6.000 casi con semi nuovi (7.000-12.999): 5.993 entro 1,11 volte il migliore, 7 senza una sistemazione, 0 sbagliati. La frase dei 5.992 casi regge.
- **Rilievi del giro 11 corretti:** registri nella seconda prova, istruzioni contate fra le FPGA, ordine per memoria più grande, righe di `mutants.txt` (0 righe che non corrispondono al codice, su tutti i 9 moduli).
- **Guasti nuovi:** 12 su 14 presi davvero; gli altri due sono M1.
- **Cambi a mano visti:** operazioni di una memoria contate due volte (`golden`, `rich 109`); memorie spostate anche quando ci stanno (`golden` e tre prove).
- **Tempo dello spostamento:** 2.000 memorie, 8 FPGA da 96 core piene al 94 %: 1,0 s.

## Scopo e piano
**Scopo: rispettato.** Il diff fa quello che dichiara: seconda prova con tutti i semi anche per i registri, operazioni contate nello spostamento, limite scritto e misurato, prove nuove. Fuori scopo solo una riga dentro `unfinished/`.

| Pezzo del piano | Stato |
| --- | --- |
| §3.2, spostamento dal gruppo con la memoria più grande, con chi legge e chi scrive | fatto e provato |
| §3.2, resta dov'è se ci sta, se no dove ci sono meno parole; 1.000 volte | fatto e provato |
| §3.2, operazioni in parti uguali, da 1,1, il 10 % alla volta | fatto e provato |
| §3.2, `--divisione` non si tocca | fatto e provato |
| §3.2, se non si trova niente resta quella di prima | fatto, non provato (B1) |
| §3.4, sistemazione da capo, 100.000 scelte, l'errore lo dice | fatto e provato |
| §3.4, istruzioni in parti uguali, core più vuoto | fatto e provato |
| §3.4, seconda prova nelle FPGA dove nessun seme ci sta | fatto e provato |
| §3.4, seconda prova **con tutti i semi** | fatto, non provato (A2) |
| §3.4, un rifiuto non dice che il chip non ci sta | scritto nel LEGGIMI; il numero misurato accanto è falso (A1) |

## Specialista e formato della skill
Pre-Landing Review: 6 issues (2 critical, 4 informational), con i voti della skill (gli alti di qui sono i suoi `CRITICAL`). Danni che non si annullano (dati, segreti, soldi, invii): nessuno, è un compilatore locale.
Gate edits, letti a mano: `level_memories` ammette ancora fino a 5 casi "meno in parti uguali" su 500, come prima; `split_memories` ora è più severo. Nessun controllo allentato.

**Saltato:** preambolo, telemetria, registro e programmi della skill (`gstack-review-log`, `gstack-gate-diff`, `gstack-review-precision`), Codex e secondo modello (il revisore esterno è a parte), altri agenti, rete, aggiornamento della base da `origin`, PR, correzioni del codice.
