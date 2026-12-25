# Review del compilatore v4, prima parte (giro 11, 24/12/2026)

**Esito: NON PULITO. Critici 0, alti 4, medi 1, bassi 3.**

Skill gstack `review`, "full review" con `--all-specialists` (specialista `cross-cutting` fatto da chi scrive), su `git diff a5e90ee0 6863ab5a` di
`lab/rtl-fpga/compilatore-v4` e `docs/rtl-fpga/compilatore-v4`, senza `unfinished/`. Commit letto: `6863ab5a`.

In breve: nessun programma sbagliato. Restano tre modi in cui un chip che ci sta viene rifiutato (A1, A2, A3), e due regole nuove che si possono rompere senza che le prove lanciate se ne accorgano (A4).

## Cosa ha verificato / cosa NON ha verificato
- **Verificato, eseguendo (un processo alla volta):** `golden.py` (563 uguali), `coverage_check.py rules` (72 pezzi, tutto bene), `prove.py room` (200 su 200); chip scritti da me per ogni rilievo; 17 cambi a mano nel codice nuovo;
  quali casi di `golden` e di `room` passano dalle strade nuove. Ogni chip "OK" qui sotto è stato eseguito per 12 cicli e confrontato con l'interprete, tranne i 157 della ricerca di A1 (solo compilati).
- **NON verificato:** `prove.py` intero, `mano` intero (lanciate 6 delle sue prove: `memory_packing`, `level_memories`, `busy_cores`, `split_memories`, `limiti`, `rimedi`), `guasti`, `mutants`, `reasons` ed `errors` interi; chip veri (PicoRV32, Rocket, lr10). I log vecchi elencati nella richiesta non li ho giudicati.
- I programmi delle prove stanno in `/tmp/g11-w`. In `/tmp/g11` non ho cambiato niente.

## Rilievi

### A1 - ALTO - chip con tante memorie piccole rifiutato per i registri, anche se la sistemazione in parti uguali lo farebbe stare
`compila4.py:98-99` (`compila_una`); `LEGGIMI.md`, "Il programma può venire più lungo, ma il chip si compila" e l'elenco dei tre rifiuti.

La seconda sistemazione parte solo se il programma è troppo lungo. Se la prima fa finire troppi valori nella rete di un core, il seme si butta senza provarla. Il LEGGIMI non nomina questo rifiuto (il piano, §3.6, dice solo che un seme si scarta dopo i rimedi).

**Prova** (`t8.py`): code da 2 parole di 64 bit, ognuna col suo registro, più qualche memoria grande; R 2.048, Rn 256, semi 1 2 3.

| Chip | Riempimento | Oggi | Con `level=True` subito |
| --- | --- | --- | --- |
| 174 code + [20856, 8616, 1138, 21732], toro 8 × 1, N 4 | 9 % dei programmi, 53.734 parole su 65.536 | rifiutato, 3 semi su 3: `registri: nessun rimedio per i core [(0, (305, 270, 0)), ...]` | compila, VCPL 1.575, uguale all'interprete |
| 174 code + [9612, 18110, 909, 15022, 4737], 8 × 1, N 4 | 9 % | rifiutato, 3 su 3 | compila, 1.587, uguale |
| 252 code + [12780, 14005], 2 × 1, N 1 | 50 % | rifiutato, 3 su 3 | compila, 2.976, uguale |

Ricerca a caso (`t7.py`, un seme, 157 chip di questo tipo): 76 compilano, 81 sono rifiutati per i registri; 24 di questi 81 compilano con la seconda sistemazione. Degli altri 57 non so se una sistemazione esista.
`room` non lo vede perché le sue code usano tutte gli stessi 32 registri.

**Correzione:** provare la seconda sistemazione anche dopo `registri4.ErroreParti`; in `room`, un registro per ogni coda; scrivere nel LEGGIMI il rifiuto "registri" e il suo rimedio. Per i 57 che restano: o un rimedio che conti gli arrivi nella rete, o il limite scritto.

### A2 - ALTO - più FPGA: spostando le memorie non si contano le istruzioni, e un chip pieno al 55 % viene rifiutato
`fronte.py:119` (`spread_memories`); `LEGGIMI.md`, "programmi oltre" (circa 70 %).

I gruppi si spostano guardando solo le parole. Se ognuno porta con sé molta logica, le istruzioni finiscono tutte in una FPGA.

**Prova** (`t5.py`, caso 34): 12 memorie usate da 500-2.000 parole con circa 1.500 istruzioni l'una e 4 che nessuno usa (16383, 10536, 9580, 12492), F 2, toro 4 × 1, N 4, stato tenuto, semi 1 2 3.
```
divisione della fase 2 (istruzioni, parole):  (9051, 37108) (9055, 22383)
dopo lo spostamento:                          (0, 32608)    (18097, 26883)     media 55 % del programma
oggi:            FPGA 1: programmi oltre 4096 parole: {1: 4659, 2: 4462, 0: 4682, 3: 4471}   (3 semi su 3)
altra divisione, parole 31463 e 28028:  compila, VCPL 2739, uguale all'interprete
```
Il LEGGIMI dice che questo rifiuto può uscire sopra circa il 70 %. Su 16 chip a caso in cui le memorie andavano spostate (`t4.py`), in 9 una FPGA resta con almeno il doppio delle istruzioni dell'altra.

**Correzione:** come nel §3.4, un tetto alle istruzioni per FPGA che parte da 1,1 volte la media e sale finché una divisione si trova. In `room`, gruppi con molta logica.

### A3 - ALTO - N 1 e più FPGA: rifiutato un chip che ci sta, perché i gruppi si provano in un ordine sbagliato
`fronte.py:116` (ordine dei gruppi) e `dividi4.py:41-51` (`memories_fit`).

Con N 1 un core ha 16.384 parole, o 32.768 se nella sua FPGA c'è una memoria più grande. I gruppi si provano dal più grande **in totale**: un gruppo di tre memorie da 9.000 viene prima di una da 20.000, da solo non sta da nessuna parte, e la ricerca si ferma subito senza provare a metterli insieme.

**Prova** (`t10.py`), semi 1 2 3:
```
[9000 x 3 lette insieme] + [20000], F 2, toro 2x1, N 1
  oggi:                                     FPGA 0: le memorie (27000 parole) non stanno in 2 core da 16384 parole
  con F 1, o tutto in FPGA 0 a mano:        compila, VCPL 1474, uguale
  gruppi ordinati per memoria più grande:   compila, VCPL 1490, uguale
[9000 x 9] + [20000] + 2 da 100, F 4, toro 4x2, N 1:  rifiutato oggi, 1582 e uguale con la correzione
```
Le memorie lette insieme capitano quando l'indirizzo dipende da un ingresso del chip. Nessuna prova ne ha: in `golden` (senza riga di comando) e nei 200 di `room` nessun gruppo spostato ha due memorie (`cov.py`).

**Correzione:** ordinare per (memoria più grande, totale): chi arriva dopo in una FPGA non ne cambia più lo spazio. Più un caso fisso in `split_memories`.

### A4 - ALTO - due regole nuove si rompono e le prove restano verdi
`compila4.py:99` (§3.4, "lo stesso si fa quando il programma di un core esce troppo lungo") e `fronte.py:98` (§3.2, "ogni memoria, con quello che la legge").

**Prova.** Tutto verde con ognuno dei due cambi: le 6 prove di `mano` qui sopra, `golden` (tutti i casi tranne la riga di comando) e 45 chip di `room` con più FPGA o tante code. Per il primo anche 150 `caso`, 40 `uguale`, 30 `riparto`, 1 `divisione`, 8 `disco`.

| Regola rotta | Che cosa succede davvero |
| --- | --- |
| seconda prova solo con F 1 e N 1 (`if q.esterni or o.N > 1 or not W.memorie ...`) | 4 memorie [13458, 10068] × 2 e 1.016 code, F 2, toro 2 × 1, N 1: oggi compila (3.466, uguale); con il cambio `programmi oltre 4096 parole: {0: 5951}` |
| le scritture non legano due memorie (`sinks` delle memorie con `[]`) | B scritta con quello che si legge da A, più una memoria grande, F 2: oggi compila ed è uguale; con il cambio il compilatore muore, `ErroreDividiFpga: pozzi dello stesso vertice in due FPGA` |

In `golden` (senza riga di comando) e nei 200 di `room` la seconda prova parte in un caso solo, con N 1 e F 1.

**Correzione:** in `level_memories`, un chip con F 2 (quello qui sopra) e uno con N > 1; in `split_memories`, chip veri con memorie lette insieme e scritte una dall'altra; i due cambi in `GUASTI`.

### M1 - MEDIO - `coverage_check.py mutants` finisce per forza con `FAILED`
`mutants.txt:129-132`. Quattro righe citano le intestazioni di `dividi` e `prepara` di prima: ora hanno in più `level=False` e `fits=None`.

**Prova:** `python coverage_check.py mutants --modules fronte dividi4 --functions no_such_function` (nessun cambiamento da provare) dà quattro `listed but not in the code: ...` e `FAILED`.
La corsa lunga in corso darà lo stesso, se parte da questo commit. **Correzione:** aggiornare le quattro righe prima di rilanciarla.

### B1 - BASSO - il tetto "da 1,1 volte la media" non è provato verso il basso
`dividi4.py:156`. Con 1,0 al posto di 1,1 restano verdi le 6 prove, `golden` senza riga di comando e 45 `room`; con 1,3 e 2,0 `level_memories` fallisce. Lo stesso per `HIGHER` 1,05 (solo le 6 prove). Non ho visto un danno. **Correzione:** guardare il primo tetto chiesto a `_pack`.

### B2 - BASSO - "`dividi4`, l'unico modulo cambiato" non è più vero
`RISULTATI-compilatore-v4.md:36`. Da `a5e90ee0` sono cambiati anche `fronte.py`, `compila4.py` e `documento.py`, e i cambiamenti possibili su `dividi4` sono 464, non 352 (`m1.py`). **Correzione:** da riscrivere con la corsa nuova, che deve coprire i quattro moduli.

### B3 - BASSO - i "circa 48.000 casi" non si possono rifare
`RISULTATI-compilatore-v4.md:117`. Il numero non c'è in nessun programma né in un altro documento della cartella (`grep`); `CLAUDE.md` chiede un programma salvato per ogni calcolo. `level_memories` ne fa 500. **Correzione:** salvare il programma o togliere il numero.

## Che cosa è confermato
- **Nessun programma sbagliato:** ogni chip mio compilato ed eseguito è uguale all'interprete.
- **Prove:** 563 impronte uguali; `room` 200 su 200; le 6 prove di `mano` a 0 errori.
- **Cambi a mano visti:** tetto iniziale 1,3 e 2,0 e `HIGHER` 1,2 (`level_memories`); larghezza della memoria non contata (`golden rich 109`, `room 30`); spazio contato solo in totale (`room 5`).
- **Tempo:** con 2.028 gruppi e 8 FPGA da 96 core lo spostamento dura 4,7 s. Con 9.085 gruppi e 324 core non aveva finito dopo 120 s (48.970 controlli). Caso costruito, con le memorie piene: lento, non sbagliato.

## Scopo e piano
**Scopo: rispettato.** Il diff fa quello che dichiara: memorie sistemate da capo, spostate fra le FPGA, seconda prova, prove nuove. Dentro c'è anche `non-finito/`, il lavoro consegnato.

| Pezzo del piano | Stato |
| --- | --- |
| §3.2, spostare le memorie prima di rifiutare | fatto; manca un ordine giusto con N 1 (A3) e il conto delle istruzioni (A2, che il piano non chiede) |
| §3.2, fino a 1.000 volte; divisione data non toccata; se non si trova resta quella di prima | fatto e provato |
| §3.4, sistemazione da capo, dalla più grande, 100.000 scelte, l'errore lo dice | fatto e provato |
| §3.4, istruzioni in parti uguali | fatto (B1) |
| §3.4, lo stesso se il programma è troppo lungo | fatto; provato solo con N 1 e F 1 (A4); non copre i registri (A1, che il piano non chiede) |

## Specialista e formato della skill
Pre-Landing Review: 8 issues (4 critical, 4 informational), con i voti della skill (gli alti di qui sono i suoi `CRITICAL`). Danni che non si annullano (dati, segreti, soldi, invii): nessuno, è un compilatore locale.
Gate edits: none, letti a mano. `disco_ferma` non guarda più l'ordine delle FPGA nel messaggio (con due processi cambia da solo) e i guasti senza semi girano una volta: tutti e due giustificati.

**Saltato:** preambolo, telemetria, registro e programmi della skill (`gstack-review-log`, `gstack-gate-diff`, `gstack-review-precision`), Codex e secondo modello (il revisore esterno è a parte), altri agenti, rete, PR, correzioni del codice.
