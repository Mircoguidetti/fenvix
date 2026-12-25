# Review dei lotti e delle correzioni, giro 3 (commit 63b83e15)

**Verdetto: PULITO.** Critici 0, alti 0, medi 1, bassi 1.

Nessun programma sbagliato, nessun periodo più lungo, nessun rifiuto fuori dai limiti scritti. I rilievi del giro 2 (`gstack/36` e `36b`) sono chiusi.
Il medio è nuovo e viene dalla correzione delle 255 righe: su chip con tante parole fra due FPGA il compilatore usa molta più memoria di prima, anche senza `--exchange`.

Skill: gstack `review`, "full review" con `--all-specialists` (oggi c'è un solo specialista, `cross-cutting`, fatto da chi scrive). Script in `/tmp/g22-w/s/`, uscite in `/tmp/g22-w/out/`.

---

## M1 - MEDIO - Più di 8.160 parole fra due FPGA: la memoria cresce con il quadrato dei cicli, anche senza `--exchange`
`batches.py:43` (la scorciatoia vale solo se `longest <= ROW * MAX_ROWS`) e `batches.py:51-60` (tabelle `(n + 1) x (n + 1)`, con n = cicli diversi in cui parte un `XSEND`). `cut` si chiama per ogni candidato (`compila4.py:93`).

Prima, con costo 0 (il valore di serie), `cut` tornava subito. Ora, se una coppia supera 8.160 parole, fa la ricerca intera, anche con X = 0.

**Prova 1, solo i tagli** (`s/cutcost.py`, costo 0, K 2):
```
4080 cicli  8160 parole   0,0 s     29 MiB
4100 cicli  8200 parole   1,2 s    973 MiB
8200 cicli  8200 parole   4,2 s  3.737 MiB
```
**Prova 2, un chip intero senza nessuna opzione** (`s/chain.py`: 2 FPGA, somme in catena, tutte le parole mandate all'altra FPGA). Memoria del processo, commit 33cb4d88 contro 63b83e15:
```
 8.400 parole, toro 16x8, VCPL 20.010   prima: compila,   934 MiB    ora: compila, 3.168 MiB
12.000 parole, toro 8x4,  VCPL 42.138   prima: compila, 2.671 MiB    ora: MemoryError in batches.py:57
```
Nel secondo caso ho messo io un tetto di 4,5 GiB al processo, uguale per i due commit. Senza tetto su 16 GB non l'ho provato.

**Conseguenza:** `compila4.py` tiene più processi insieme (2 di serie), quindi la crescita si moltiplica.
**Perché medio e non alto:** servono insieme più di 8.160 parole verso una sola FPGA e migliaia di cicli diversi. I due chip di sopra sono costruiti da me, con catene lunghissime. Rocket e lr10 sono lontani (al più 4.480 parole, VCPL 2.556-3.603) e per loro non cambia niente. Un chip con 9.000 parole e catene corte (VCPL 1.311) usa la stessa memoria di prima (226 MiB). Con un VCPL sui 4.100 cicli i tagli da soli arrivano a circa 1 GB.
**Correzione:** con costo 0 la fine è sempre l'ultimo `XSEND`, quindi la ricerca non serve. Basta allungare ogni gruppo finché una coppia supera 8.160 parole, poi tagliare: una passata, senza tabelle. Se i gruppi sono più di K, un lotto solo come oggi. Dove restano pari merito sul numero di lotti si confronta con `cuts`. Oppure scrivere il limite nel LEGGIMI.

## B1 - BASSO - "Più di K × 8.160" non è il limite vero con K da 3 in su
`LEGGIMI.md:114`: "per le righe, con troppe parole in tutto (con K lotti fra due FPGA, più di K × 8.160)".

Con K 7 farebbe 57.120 parole. Ma prima arriva l'altro limite, 1.024 righe per verso con due copie: 512 righe, 16.384 parole.
**Prova** (`python s/rows255.py N 16x8 5000 0 7 /tmp/g22-w/clone`):
```
16.384 parole, K 7: compila, lotti da 256, 8.064 e 8.064
17.000 parole, K 7: REFUSED ... {'more than 1,024 rows in one direction': [('out', 0, 1064), ('in', 1, 1064)]}
```
**In difesa:** il limite delle 1.024 righe è scritto nella riga sopra, e con K di serie (2) i due numeri quasi coincidono (16.320 e 16.384).
**Correzione:** aggiungere "e in ogni caso più di 16.384 parole che escono da una FPGA o ci entrano".

---

## Rilievi del giro 2: chiusi, uno per uno
| Rilievo | Come l'ho provato |
| --- | --- |
| Il "solo" di §2.8 (`36` A1, `36b` M1) | ora è `only_v4`. I 57 cambiamenti a macchina di `only_v4`, `today_fits`, `make_batches`, `_cost` e `choose` sono tutti visti |
| Il programma di oggi del ripiego (`36b` A1) | la prova `roads` lo confronta con la regola riscritta. A mano: scelta con il periodo, spostamento con il periodo, ripiego senza spostamento: visti tutti e tre |
| Errori con X = 0 (`36b` A2) | `stopped` prova X = 0 e il guasto è preso |
| Più di 8.160 parole (`36` B1) | 9.000 parole, X 2.666: compila, periodo 2.821. Con K 1 rifiuto, e il consiglio "more --batches" è giusto. Resta M1 |
| 10 decimali (`36b` M1), esponenti (`36b` B1) | `command` li prova. `1e3`, `1e99999999`, `nan`, `inf`: rifiutati subito |
| Motivo falso in `mutants.txt` (`36` B2, `36b` B4) | tolto, e i pareggi ora sono in `roads` |
| Numeri e durata (`36` B3-B5, `36b` B2-B3) | contati dal codice: 4.855 cambiamenti e 294 righe. "Cinque alti" e "circa cinque minuti": a posto |

## Che cosa ho controllato e va bene
- **Senza `--exchange`:** `golden.py` 753 su 753; `--against` con la prima parte (5714919c) 563 su 563. I file della prima parte (`controlla4`, `dividi4`, `fronte`, `registri4`, `tempi`, `documento`, `processi`, `morti`) non sono cambiati. `prove.py mano`, `comando`, `uguale` 200, `caso` 200: tutto bene.
- **Prove dei lotti con semi nuovi (da 1.300.000):** `cuts` 3.000, `roads` 6.000, `programs` 400 (334 eseguiti e uguali), `stopped` 20, `check` 80, `disk` 60, `queues` 600: tutto bene. `cuts` con K da 4 a 7, che il progetto prova solo fino a 4: 4.000 su 4.000 i migliori.
- **Limiti del core abbassati apposta:** circa 1.500 circuiti in due giri (`s/fall.py`, `s/fall2.py`), anche con lotti al più di 1-3 righe e con `--sposta`. Mai un rifiuto dove il programma di oggi passa, mai un periodo più lungo. 22 ripieghi, sempre identici al programma di oggi. 183 confronti fra memoria e disco: stesso esito.
- **Motivi in `mutants.txt`:** le 26 righe di `cut`, comprese le quattro nuove e le tre riscritte, rifatte su 600 ingressi l'una con lotti corti e costo 0: nessuna differenza. Le righe di `compila4` e `check_batches` lette, non rieseguite: nessuna falsa trovata.
- **Cambiamenti a macchina di `cut`:** 184 provati, tutti visti.
- **Regole rotte a mano** (`s/hand.py`, `s/hand3.py`): 27, viste 20 con pochi semi. Due delle altre (il limite guardato su una coppia sola) le vede `cuts` con i suoi 3.000 semi, e una (seconda sistemazione per qualsiasi rifiuto) la vede `second try`. Le quattro che restano: due cambiano solo il testo del rifiuto, una cerca 6 gruppi invece di 7 (la prova dei tagli arriva a K 4, come scrive il piano), una lascia passare chi supera più limiti insieme. Sono rotture costruite da me, il codice di oggi è giusto: non sono rilievi.
- **Guasti:** `coverage_check.py rules` tutto bene; log con 86 guasti presi due volte. Rifatti con altri semi (da 40.000 e 45.000): 171 su 172. Sfugge una volta "trees are kept if the VCPL goes down", che anche nel log vuole 98 semi su 150. Con i semi del progetto è preso: non è un rilievo.
- **Comandi del LEGGIMI** con PicoRV32, 8 FPGA: compilazione, `esegui.py --a-caso 1`, `--exchange --batches --row-cost --sposta`, `memory_mask.py` (stesso valore scritto): tutto funziona, programmi uguali all'interprete.
- **Documenti contro i log:** le 20 righe della misura, 0 differenze; L1-L8, 86 guasti, 52 e 41 pezzi, 1.882 passi e 60 valori, strada B: giusti.

## Che cosa NON ho controllato
- La corsa intera di guasti e cambiamenti a macchina: gira su GitHub Actions. Per `ferma_se_sbagliato`, `compila` e `compila_su_disco` (208 cambiamenti) ho provato, ma il tempo è finito prima della fine: fino a lì nessun `NOT SEEN`.
- Rocket a 64 core e lr10 non ricompilati: numeri solo contro i log.
- M1 senza tetto di memoria e dalla riga di comando con più processi.
- L'installazione da zero di `venv-v4`.

## Formato della skill
Pre-Landing Review: 2 rilievi (0 CRITICAL, 2 INFORMATIONAL nei termini della skill; i voti sono quelli chiesti per questo giro).
**Cross-cutting, danni che non si annullano:** nessuno. Nessun segreto trovato nel diff.
**Gate edits:** none. Letti a mano i cambiamenti alle prove: `stopped`, `roads`, `cuts` e `command` sono più severe; `cuts` confronta meno casi "coppia per coppia" (1.005 invece di 1.395) perché un caso su quattro ora prova i lotti corti, ed è scritto. `gstack-gate-diff 33cb4d88` guarda 15 punti, 0 segnati.
**Saltato:** preambolo, telemetria e registro; Codex e secondo modello; altri agenti; aggiornamento della base, PR e rete; correzioni (sola lettura). `/tmp/g22` non è cambiato; ci sono due copie di lavoro in `/tmp/g22-w` (`clone`, `old`).
