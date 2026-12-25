# Review del compilatore v4, prima parte (giro 17, 24/12/2026)

**Esito: NON PULITO. Critici 0, alti 2, medi 1, bassi 2.**

Skill gstack `review`, "full review" con `--all-specialists` (oggi la skill ha un solo specialista, `cross-cutting`, fatto da chi scrive). Commit letto: `7d0ce96c`. Diff del giro: `8928ffd1..7d0ce96c`, nel contesto di `a5e90ee0..7d0ce96c`, senza `unfinished/` e `non-finito/`.

In breve: nessun programma sbagliato. Il codice nuovo (`separate_reads`) fa quello che dice il piano. Restano: la regola "dove il posto è certo" del LEGGIMI è scritta in modo che un chip dentro il limite viene rifiutato (A1), e una parte della frase nuova del §3.2 si può rompere con le prove verdi (A2). Il codice del compilatore non va cambiato per nessuno dei due: servono una frase e una prova.

## Cosa ha verificato / cosa NON ha verificato
- **Verificato, eseguendo sul commit:** `golden.py` (563 uguali), `coverage_check.py rules` (80 pezzi, 70 con guasti, 10 no) ed `errors` (ALL GOOD), `prove.py mano` (tutto bene, stessi numeri del log), 252 guasti in `GUASTI`.
- **Semi nuovi:** `caso --quanti 500 --da 1700000` e `room --quanti 1000 --da 170000`: tutto bene (100 chip compilati e uguali, 1.000 e 250 posti trovati).
- **Chip vero:** PicoRV32 con 2 FPGA ricompilato: VCPL 616, stesso sha256 del log per programma e documento.
- **Memorie legate solo come nel chip:** 6.000 chip a caso miei, con un conto dei gruppi scritto a parte (`ties.py`): 0 legami in più. Con tutte le letture anticipate i legami in più ci sono in 2.885.
- **Il limite del LEGGIMI con i gruppi veri** (scritture e catene comprese): 1.500 chip, con il posto di un core ristretto fino a stare appena dentro il limite: 0 rifiutati per il posto; i 25 che usano la seconda divisione girano come l'interprete (`fuzz.py`).
- **Quanto spesso, `full_cores`:** rifatte tre righe del log (24 core con 0 liberi, 81 con 0 e con 1): stessi numeri. Con altri semi: 33 su 300 e 0 su 300 (24 core, 0 e 1 libero), 2 su 100 e 0 su 200 (81 core, 1 e 2 liberi). Coerenti con il testo.
- **NON verificato:** `guasti`, `mutants` e `reasons` interi (in corso su GitHub, già noto); Rocket, 3x3, lr10 e 64 core; le altre righe di `memory-limits.txt`; "80.000 casi, 964, 846, 8" (RISULTATI §4), che non ha un programma nel repo. PicoRV32 non eseguito (vale lo sha256). I rapporti "b" non li ho letti.
- Programmi delle prove in `/tmp/g17-w/s`. In `/tmp/g17` e nel repo non ho cambiato niente.

## Rilievi

### A1 - ALTO - LEGGIMI: "dove il posto è certo" non conta le memorie legate da una scrittura o in catena
`LEGGIMI.md:42`. Il testo dice che `g` è il gruppo più grande di memorie che devono stare insieme: "quelle che uno stesso registro, uscita o scrittura **legge** nello stesso ciclo".

Per il compilatore (`fronte.py`, `memory_groups`) il gruppo è più grande in due casi:
1. **La memoria scritta** sta con quelle che la sua scrittura legge. Il testo nomina solo quelle lette.
2. **I legami si sommano:** se un registro legge A e B e un altro B e C, stanno insieme A, B e C.

**Prova** (`chain.py`). Memorie da 4.000 parole, lette a un indirizzo che dipende da un ingresso. In "write" ogni registro e ogni scrittura legge **una** memoria sola, e il dato scritto in ognuna viene dalla successiva: per il testo `g` = 4.000. In "pairs" ogni registro ne legge due: `g` = 8.000.

| Chip | F, toro, N | Parole | Limite del LEGGIMI | Esito |
| --- | --- | --- | --- | --- |
| 9 memorie senza legami | 2, 2x1, 1 | 36.000 | 41.536 | compila, uguale all'interprete |
| 9 memorie, "write" | 2, 2x1, 1 | 36.000 | 41.536 | **rifiutato**: "le memorie (36000 parole) non stanno in 2 core" |
| 20 memorie, "write" | 8, 8x1, 4 | 80.000 | 428.288 | **rifiutato** |
| 20 memorie, "pairs" | 8, 8x1, 4 | 80.000 | 396.288 | **rifiutato** |

**Perché alto.** È un rifiuto dentro la zona dove il documento dice che il posto è certo, anche a un quinto del limite. Copiare da una memoria all'altra è una cosa normale in un chip. Il compilatore fa bene a tenerle insieme: è sbagliata la frase. La versione di prima diceva "lette o scritte insieme".

**Perché sfugge.** `certain` in `prove.py` parte da gruppi già fatti, quindi prova il conto ma non la definizione di `g`.

**Correzione.** Nel LEGGIMI: "quelle lette nello stesso ciclo da uno stesso registro, uscita o scrittura, insieme alla memoria che quella scrittura scrive; e se due gruppi hanno una memoria in comune sono un gruppo solo". Con questa definizione i miei 1.500 chip al limite passano tutti. Conviene una prova che calcoli `g` dal chip con la definizione scritta (come `groups` in `fuzz.py`).

### A2 - ALTO - §3.2: "Se nessuna ricerca trova posto si rifà tutto..." si può rompere con le prove verdi
`fronte.py:248-250`, in `prepara`, le righe da `other = spread_memories(g, d, fits)` a `if not other and len(few) < len(letture)`.

**Prova 1, le prove restano verdi.** In una copia ho tolto il "se nessuna ricerca trova posto": quando `separate_reads` lascia fuori qualche lettura, si usa subito la seconda divisione e le quattro ricerche con tutte le letture non si fanno. Danno "TUTTO BENE": `golden`, `mano`, `comando`, `divisione`, `morti`, `disco --quanti 300`, `caso --quanti 2400`, `room --quanti 1600`, `uguale` e `riparto --quanti 400`. `guasti` e `coverage_check.py` non li ho lanciati sulla copia.

**Prova 2, il cambio fa danno** (`order2.py`, chip a caso con 2 e 4 FPGA, toro 2x1, N 1). Su 169 chip dove le memorie si spostano, 49 danno un programma diverso, e **2 che oggi compilano vengono rifiutati**: seme 92 con 2 FPGA (oggi VCPL 465) e seme 99 con 4 FPGA (oggi VCPL 523, uguale all'interprete; con il cambio "le memorie (36395 parole) non stanno in 2 core"). Il motivo: anticipare meno letture lascia legate memorie che prima si separavano.

**Perché sfugge.** I quattro guasti della frase guardano quali letture restano fuori e che la seconda divisione si faccia. Nessuno guarda **quando**.

**La frase dopo ha lo stesso buco, senza danno.** "Se non si trova niente resta la divisione di prima, e il rifiuto vale per quella": tenendo invece la divisione della seconda ricerca le sette prove di `mut.py` restano verdi. Cambia solo il messaggio (`keep.py`: "FPGA 1 [...] 80000 parole" invece di "FPGA 0 [...] 80016 parole").

**Correzione, già provata** (`order_test.py`): con `table_of_addresses(4, 100)`, un `fits` che rifiuta la prima divisione e uno `spread_memories` che registra quello che riceve e trova subito, la ricerca deve partire una volta sola e con tutte e 4 le letture anticipate. Oggi passa (`[4]`), con il cambio fallisce (`[0]`). Più un guasto in `GUASTI` e in `rules.txt`. Per la seconda frase basta controllare i numeri del rifiuto di `table_of_addresses(20, 4000)`.

### M1 - MEDIO - LEGGIMI: non solo le memorie oltre mezzo core si contano a posti
`LEGGIMI.md:45`: "Le memorie oltre mezzo core si contano in core, non in parole", con il posto che manca 28 volte su 300. Lo stesso succede con memorie più piccole quando in un core ce ne sta un numero fisso: due se sono fra un terzo e mezzo core, tre se sono fra un quarto e un terzo. E lì si manca più spesso.

**Prova** (`shapes.py`, `shapes2.py`: 8 FPGA, 24 core con memoria, N 4, tre banchi per FPGA, tutti i posti occupati, stessa funzione `split_found` di `memory_limits.py`):

| Memorie | Per core | Pieno | Non trovati |
| --- | --- | --- | --- |
| tutte da 11.000 parole | 2 | 67 % | **31 su 60** |
| da 11.000 o 13.000 | 2 | 72-74 % | **29 su 60** |
| fra 11.000 e 16.384 | 2 | 82-85 % | **43 su 100** |
| fra 8.200 e 9.000 | 3 | 79 % | **17 su 20** |
| fra 11.000 e 12.500, un core libero | 2 | 68-69 % | 0 su 60 |
| fra 11.000 e 16.384, un core libero | 2 | 79-81 % | 0 su 100 |

Con chip veri (`e2e.py`, toro 12x8, 384 memorie da 11.000 parole): 9 su 20 senza posto. Il seme 1, con un seme solo di divisione, è rifiutato; con la divisione da cui è nato compila, VCPL 317, uguale all'interprete.

**Perché medio e non alto.** Che oltre il limite certo si possa rifiutare è scritto, e il rimedio scritto (un core libero) funziona anche qui. Ma chi ha due memorie uguali per core legge "stesso misto in tutti i core, 300 su 300 al 70 %" e al 67 % ne perde la metà.

**Correzione.** Allargare la frase: "conta quante ne stanno in un core: una se sono oltre metà, due se sono oltre un terzo, e così via; quando tutti i posti sono occupati il posto può mancare anche una volta su due o più". E una riga in `memory_limits.py`.

### B1 - BASSO - LEGGIMI: con `--memorie-ogni 1` due memorie oltre 8.192 parole a volte stanno nello stesso core
`LEGGIMI.md:45`: "due da più di 16.384 parole (8.192 con `--memorie-ogni 1`) non stanno **mai** nello stesso core".
**Prova** (`mix.py`): `Opzioni(2, 1, 1).fits([17000, 9000, 9000])` dà `True`: tre memorie oltre 8.192 in 2 core. Con una memoria oltre 16.384 parole i core di quella FPGA hanno il doppio del posto, come il LEGGIMI stesso dice più sotto.
**Correzione:** aggiungere "se nella FPGA nessuna memoria supera 16.384 parole".

### B2 - BASSO - La seconda divisione è tutto o niente: un chip con le due forme insieme si rifiuta
`fronte.py`, `prepara`: prima si anticipano tutte le letture, poi solo quelle di `separate_reads`. Se una parte del chip ha bisogno della prima scelta e un'altra della seconda, non va bene nessuna delle due.
**Prova** (`mix.py`): 4 FPGA, toro 8x1, N 4, 6 memorie da 30.000 parole negli 8 core con memoria. Tre sono lette insieme, ognuna con l'indirizzo da una sua tabella piccola; tre sono lette da sole, con gli indirizzi da una tabella sola. Oggi è rifiutato ("90016 parole non stanno in 2 core"). Anticipando solo le letture delle prime tre compila ed è uguale all'interprete.
È basso perché il codice fa quello che dice il §3.2, e per il LEGGIMI quelle tre memorie "devono stare insieme", quindi il chip è fuori dal limite certo.
**Correzione:** scriverlo nel LEGGIMI. Cambiare la ricerca non è necessario.

## I rilievi del giro 16
| Rilievo | Esito | Come l'ho controllato |
| --- | --- | --- |
| A1, "la forma più difficile" | chiuso per la forma di allora | la frase è tolta dal LEGGIMI, la misura `full_cores` c'è e i numeri tornano. Il testo nuovo non copre le memorie sotto mezzo core (M1). Nei RISULTATI, sezione "Dopo il giro 15", resta "anche sulla forma più difficile che conosciamo": è il racconto di quel giro |
| A2, le 100.000 scelte | chiuso | i due guasti nuovi rilanciati: presi |
| M1, il conto veloce "ci stanno" | chiuso | il guasto nuovo rilanciato: preso; `split_found` non usa più `o.fits` |
| B1, `room` con altri semi | chiuso | `room_uno` riprova con i semi di serie; con 1.000 semi nuovi tutto bene |

## Provato e non rotto
- **Guasti di `GUASTI` rilanciati:** dieci (i sette nuovi e tre sulle memorie fra le FPGA), tutti presi.
- **Cambi miei:** quello di A2 e quello sulla divisione che resta sono sfuggiti; "con N 1 una URAM sola anche con una memoria grande" è preso da `golden`. Altri tre preparati in `mut.py` non hanno finito in tempo: non contano.
- **Divisione salvata e ridata** (`--divisione`) dalla seconda divisione: stesso programma (prova di `mano`), e il guasto che la rompe è preso.
- **Tempo di `separate_reads`:** 0,2 secondi con 4.000 memorie e 134.000 operazioni, su un chip dove nessuna lettura si può tenere. Non misurato su lr10.

## Specialista e formato della skill
Pre-Landing Review: 5 issues (2 critical, 3 informational), con i voti della skill (i due alti di qui sono i suoi `CRITICAL`, confidenza 9/10).
Cross-cutting, danni che non si annullano: nessuno. Il diff non tocca la rete e non cancella file; `github/run.txt` cambia solo la riga che fa partire le prove.
Gate edits: `room_uno` ora accetta un chip rifiutato con un seme se compila con i tre di serie. È un controllo allentato, giustificato: era la correzione del B1 del giro 16, ed è scritto nel LEGGIMI. I testi di due guasti sono più lunghi solo perché la riga cercata non era più unica.

**Saltato:** preambolo, telemetria, registro e programmi della skill (`gstack-review-log`, `gstack-gate-diff`, `gstack-review-precision`), quindi i cambi ai controlli li ho letti a mano; Codex e secondo modello (il revisore esterno è a parte); altri agenti; rete e aggiornamento della base da `origin`; PR; correzioni del codice.
**Scelte dove la skill chiede:** nessuna domanda è servita; revisione in sola lettura.
