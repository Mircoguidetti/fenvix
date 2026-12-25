# Review del compilatore v4, prima parte (giro 13, 24/12/2026)

**Esito: NON PULITO. Critici 0, alti 1, medi 1, bassi 4.**

Skill gstack `review`, "full review" con `--all-specialists` (la skill oggi ha un solo specialista, `cross-cutting`, fatto da chi scrive). Commit letto: `06a689a6`. Diff del giro: `9dfee42e..06a689a6`, più `.github/workflows/compiler-v4.yml`, nel contesto di `a5e90ee0..06a689a6`, senza `unfinished/`.

In breve: nessun programma sbagliato e nessun chip rifiutato fuori dal limite scritto. I rilievi del giro 12 sono chiusi. L'alto è un pezzo di regola scritto in questo giro nel §3.4 che nessuna prova guarda: è alto per la definizione data ("una regola del §3 non provata"), ma non ho visto un danno.

## Cosa ha verificato / cosa NON ha verificato
- **Verificato, eseguendo:** `golden.py` (563 uguali), `coverage_check.py rules`, `prove.py mano` (uguale al log salvato), `caso --quanti 2400` (stessi numeri del log salvato), `room --da 3000` (100 chip nuovi, tutti uguali all'interprete), 24 guasti di `prove.py` uno per uno (tutti presi), 7 cambi a mano nel codice delle memorie, 480 chip nuovi per la ricerca fra le FPGA, 340 chip nuovi con tante memorie piccole.
- **NON verificato:** `guasti`, `mutants`, `reasons` ed `errors` interi; la corsa su GitHub; i chip veri (PicoRV32, Rocket, lr10); `memory_limits.py` rifatto da capo (ho controllato solo che le somme del LEGGIMI tornino con il log: 96, 2 su 32, 3, 12). I rapporti "b" non li ho letti, quindi "448 chip confrontati", "da 184 a 13 secondi" e "i 4 chip rimasti" non sono controllati.
- I programmi delle prove stanno in `/tmp/g13-w`. In `/tmp/g13` non ho cambiato niente.

## Rilievi

### A1 - ALTO - §3.4, "(o da quello che serve comunque)": si può togliere e le prove restano verdi
`dividi4.py`, `_level`: `ceiling = max(average, (sum(busy) + sum(weights)) / len(places), max(weights))`; `rules.txt`, pezzo "Le istruzioni si tengono in parti uguali".

La frase è entrata nel piano in questo giro. `rules.txt` la dà per provata con 6 guasti, ma nessuno dei 6 la tocca. `ceilings` guarda il primo tetto solo in un caso dove vale 1,1 volte la media.

**Prova.** In una copia ho tolto il termine della media che serve (`max(average, max(weights))`): la ricerca parte da un tetto sotto il quale non ci può stare niente. Restano verdi, interi: `mano`, `comando`, `morti`, `golden` (563 uguali), `caso --quanti 2400`, `uguale` e `riparto --quanti 1600`, `divisione`, `disco --quanti 2400`, `room --quanti 1600`. Mancano solo `guasti` e le corse sui chip veri.
Togliendo solo `max(weights)` restano verdi `golden`, `limiti`, `room` e le 9 prove delle memorie. Togliendo tutti e due, `level_memories` non finisce più: lì una prova se ne accorge, ma solo perché parte da un tetto di 0.

Il cambio ha effetto: con N 4 il primo tetto scende da circa 2.656 a 900. Su 3.000 casi a caso di `_level` cambia la sistemazione in 2.338 (`lev.py`). Su 340 chip nuovi (toro 8 × 1, N 4, un seme) cambia il risultato in 20 (`lev3.py`).

**Quanto pesa, detto chiaro:** nessuno dei 340 chip compila solo grazie alla regola. Tre compilano solo **senza**, con un seme; con i semi 1 2 3 due di questi compilano anche oggi, il terzo no: 611 piccole + [2043, 5765, 18200, 2174, 8531, 2419, 7081, 10151], rifiutato anche con 4 5 6 7. È dentro il limite scritto nel LEGGIMI ("può esistere"). Il core più carico non peggiora mai oltre 1,09 volte.
Nel §3.2 la stessa frase invece è provata: togliendo l'uno o l'altro termine, `split_memories` fallisce.

**Correzione:** in `ceilings` un caso con le memorie in 1 core su 4, che controlli il primo tetto chiesto, e il suo guasto in `GUASTI` e `rules.txt`. Oppure togliere il pezzo da codice e piano: nei 3.000 casi il core più carico è migliore senza in 1.672 e peggiore in 436. `max(weights)` da solo non cambia niente in 3.000 casi. La corsa dei cambiamenti a macchina in corso può segnalare la stessa riga.

### M1 - MEDIO - `room` è stata resa più facile e non è scritto da nessuna parte
`prove.py`, `room_case`: le memorie piccole con il loro registro passano da 40-60 a 30-45 per core. RISULTATI, riga P2: "tutti compilati e uguali all'interprete, nessuno rifiutato".

**Prova** (`r205.py`): rimettendo 40-60, il seme 205 (rilievo A1 del giro 12) è ancora rifiutato: `registri: nessun rimedio per i core`. Con 30-45 compila, perché è un altro chip. Con 40-60 i 16 semi dello stesso tipo fra 0 e 159 compilano tutti.
Il cambio è ragionevole, perché il LEGGIMI ora dice che lì un rifiuto può capitare. Ma chi legge "nessuno rifiutato" non sa che la prova si ferma a 45.
**Correzione:** scrivere nei RISULTATI e nel LEGGIMI che `room` arriva a 45 per core, e perché.

### B1 - BASSO - "fino all'88 % l'ha sempre trovata (36 chip su 36), al 94 % metà delle volte" non si può rifare
`LEGGIMI.md:41`. Il numero non è in nessun programma né log della cartella (`git grep`, rapporti "b" esclusi).
**Prova** (`fill.py`, 2-8 FPGA, memorie sole o legate a gruppi di 1-3): quando serviva un'altra divisione, all'88 % trovata 144 volte su 144, al 94 % **138 su 138**, non metà. Il numero dipende dal tipo di chip, che non è scritto.
**Correzione:** aggiungere la misura a `memory_limits.py`, con il tipo di chip, o togliere i numeri.

### B2 - BASSO - il messaggio dice "there may be one" anche quando non può esistere
`fronte.py`, `prepara`. **Prova** (`say.py`): 3 memorie da 30.000 parole in 2 FPGA con un core con memoria l'una (ce ne stanno 2), e una memoria da 40.000 (il massimo è 32.768): in tutti e due i casi esce `no partition found with 1000 changed choices, there may be one`. Non ha cambiato 1.000 scelte e un'altra divisione non esiste.
**Correzione:** far dire a `_spread` se ha finito le scelte o i passi, come fa già `_pack`.

### B3 - BASSO - nei RISULTATI le righe P2 hanno i numeri di prima
| | RISULTATI | Log salvato, e rifatto qui per `caso` |
| --- | --- | --- |
| eseguiti / rifiutati / per i registri | 2.059 / 341 / 292 | 2.061 / 339 / 290 |
| rimedio (a), indispensabile, (b), parole tolte | 138, 70, 113, 509 | 139, 67, 114, 510 |
| `SEND` ritardati controllati | 19.504 | 30.133 |
| riparti | 642 | 894 |

**Correzione:** copiarli dai log.

### B4 - BASSO - il PIANO dice che le prove non girano su GitHub
`PIANO-compilatore-v4.md`, "Dove girano le prove": "su questa macchina, 4 core e 16 GB, non su GitHub ... portarli altrove costerebbe più di quello che si guadagna". Dal commit `0103f129` le prove lunghe girano su GitHub Actions (`compiler-v4.yml`), come dicono i RISULTATI. **Correzione:** aggiornare il paragrafo.

## I rilievi del giro 12
| Rilievo | Esito | Come l'ho controllato |
| --- | --- | --- |
| A1, limite falso nel LEGGIMI | chiuso | testo nuovo con la condizione e "non una garanzia"; le somme tornano con `memory-limits.txt` |
| A2, seconda prova con un seme solo | chiuso | i due guasti nuovi sono presi, in memoria e su disco; sul chip nuovo compila solo il seme 2 (3.758), i semi 1 e 3 no |
| M1, guasti presi per un errore della prova | chiuso | `disk_again` accetta il seme; con la firma vecchia il controllo nuovo dà `TypeError` e `guasti` non passa |
| B1, "resta la divisione di prima" | chiuso | il guasto nuovo è preso |
| B2, "400 memorie piccole" al 31 % | chiuso | ora 25 %, da `memory_limits.py` (4.145 istruzioni) |
| B3, numeri vecchi nei RISULTATI | in parte | i guasti sono 224 su 224 e il log ne ha 224; la riga dei cambiamenti a macchina aspetta la corsa (già noto); restano i numeri di B3 qui sopra |

## Specialista e formato della skill
Pre-Landing Review: 6 issues (1 critical, 5 informational), con i voti della skill (l'alto di qui è il suo `CRITICAL`).
Danni che non si annullano: nessuno. Il workflow ha solo `contents: read`, versioni fissate, il file di KaHyPar controllato con sha256, 150 minuti al massimo per lavoro, e parte solo quando cambia `run.txt` sul suo ramo.
Gate edits: `room_case` reso più facile (M1). Gli altri cambi alle prove sono più severi.

**Saltato:** preambolo, telemetria, registro e programmi della skill (`gstack-review-log`, `gstack-gate-diff`, `gstack-review-precision`), Codex e secondo modello (il revisore esterno è a parte), altri agenti, rete, aggiornamento della base da `origin`, PR, correzioni del codice. Dove la skill chiede che fare del controllo allentato (M1), con nessuno a cui chiedere resta "aperto", come dice lei.
