# Review del compilatore v4, prima parte (giro 16, 24/12/2026)

**Esito: NON PULITO. Critici 0, alti 2, medi 1, bassi 1.**

Skill gstack `review`, "full review" con `--all-specialists` (la skill oggi ha un solo specialista, `cross-cutting`, fatto da chi scrive). Commit letto: `8928ffd1`. Diff del giro: `4a5e933b..8928ffd1`, nel contesto di `a5e90ee0..8928ffd1`, senza `unfinished/` e `non-finito/`.

In breve: nessun programma sbagliato. La regola "dove il posto è certo" è giusta anche proprio al limite. I tre rilievi del giro 15 sono chiusi. Restano: una frase del LEGGIMI smentita da chip veri (A1), un numero del §3.4 che si può cambiare con le prove verdi (A2), e lo stesso per il conto che dice se le memorie stanno in una FPGA (M1).

## Cosa ha verificato / cosa NON ha verificato
- **Verificato, eseguendo sul commit:** `golden.py` (563 uguali), `coverage_check.py rules` (79 pezzi, 69 con guasti, 10 no) ed `errors` (20.130 rovinati, 1.278 accettati, 48 tipi su 48), `prove.py mano` (tutto bene). 245 guasti in `GUASTI`.
- **"Dove il posto è certo":** 3.771 casi portati al limite scritto, o quasi, con 1-8 FPGA, 1-30 core con memoria, N 1, 2, 3, 4 e 8, gruppi fino a 8 memorie. Posto trovato in tutti (`certain.py`).
- **"Quanto spesso" oltre il limite:** rifatte tutte le righe `same_mix` e le due `sure_split` al 94 e 97 %: stessi numeri del log. Con altri 300 semi: 300, 300, 298, 294, 273 e 300, 294. I numeri sono giusti; è falsa la frase accanto (A1).
- **Una FPGA sola:** circa 1,5 milioni di casi con misti a caso: sotto l'85 % di pieno il posto è stato trovato sempre (`one.py`). I tre modi nuovi del §3.4 sono molto robusti.
- **Circuiti nuovi:** `caso --quanti 500 --da 700000`: 435 eseguiti, 0 sbagliati. `room --quanti 1600 --da 50000`: 1.600 e 400 posti trovati, 159 chip su 160 compilati e uguali (B1).
- **Chip vero:** PicoRV32 con 2 FPGA ricompilato: VCPL 616, stesso sha256 di P3 per programma e documento.
- **NON verificato:** `guasti`, `mutants` e `reasons` interi (in corso su GitHub, già noto); Rocket, 3x3, lr10 e 64 core; PicoRV32 non eseguito fino in fondo (vale lo sha256); la prima tabella di `memory-limits.txt` (memorie piccole) e le righe `sure_split` 80-92 %. "80.000 casi, 964, 846, 8" (RISULTATI §4) non ha un programma nel repo e non l'ho rifatto. I rapporti "b" non li ho letti.
- Programmi delle prove in `/tmp/g16-w/s`. In `/tmp/g16` e nel repo non ho cambiato niente.

## Rilievi

### A1 - ALTO - LEGGIMI: "la forma più difficile, 300 al 70 %" è falso: chip veri rifiutati fra il 66 e il 78 % di pieno
`LEGGIMI.md:44` ("con lo stesso misto di misure in tutti i core [...], che è la forma più difficile, 300 al 70 %"); lo stesso in `memory_limits.py:8` ("the hardest"). Il codice è `fronte.py`, `spread_memories` e `_spread`.

**La forma.** Banchi di memorie che devono restare insieme, ognuna oltre mezzo core (più di 16.384 parole). Ogni memoria vuole un core suo, quindi contano i core e non le parole. La ricerca fra le FPGA ordina e sceglie per parole.

**Prova 1, chip veri** (`e2e.py`). 8 FPGA, toro 12x8, N 4: i valori d'esempio del LEGGIMI. 24 banchi letti a un indirizzo che arriva da un ingresso, memorie da 16.400, 20.480, 24.576 e 32.768 parole, tagliati da FPGA dove ci stanno.

| Toro | Chip | Pieno | Rifiutati per il posto |
| --- | --- | --- | --- |
| 12x8, misure miste | 150 | 66-78 % nei rifiutati | **16** |
| 12x8, tutte da 20.480 | 150 | 62 % | **10** |
| 18x18 (quello di lr10), misure miste | 10 | | **5** |
| 18x18, tutte da 17.000 | 20 | 52 % | **9** |

Qui si è chiamata la ricerca del compilatore sul chip vero, senza compilare fino in fondo.

**Prova 2, un chip fino in fondo** (seme 76, 192 memorie, 66 % di pieno, `e2e_run.py`):
- `compila4.py c76.fnx --F 8 --toro 12x8 --memorie-ogni 4 --semi 1 2 3` stampa "no partition found" e poi `NON COMPILATO: FPGA 1: [...] le memorie (569632 parole) non stanno in 24 core`;
- lo stesso comando con `--divisione d76.json` (la divisione da cui è nato): compila, VCPL 10.309, 0 errori del controllo, uguale all'interprete per 200 cicli (192 memorie confrontate, 130 cambiano).

**Prova 3, la stessa misura di `memory_limits.py`** (`split_found`, 3 banchi per FPGA, misure miste, `spare.py`):

| FPGA x core con memoria | Core usati | Pieno medio | Non trovati |
| --- | --- | --- | --- |
| 8 x 24 | 24 | 72 % | **32 su 300** |
| 8 x 24 | 23 | 69 % | 0 su 300 |
| 8 x 81 | 81 | 71 % | **70 su 100** |
| 8 x 81 | 80 | 70 % | 5 su 100 |
| 8 x 81 | 79 | 69 % | 0 su 100 |
| 4 x 24 | 24 | 71 % | 0 su 300 |

Il LEGGIMI per il 70 % dice 0 su 300. Il limite vero di questa prova: succede quando i core con memoria sono usati tutti o quasi. Con uno o due core liberi per FPGA il posto si trova.

**Perché alto.** Che oltre il limite certo la ricerca possa sbagliare è scritto, quindi il rifiuto in sé non è una sorpresa. È falso quanto spesso: chi legge pensa di essere tranquillo fino al 70 %.

**Correzione.** Due parti:
1. LEGGIMI e `memory_limits.py`: togliere "la più difficile", aggiungere questa forma alla misura, e scrivere che le memorie oltre mezzo core si contano in core, non in parole.
2. Ricerca: una quinta, **una FPGA alla volta, riempita il più possibile** (l'idea di `_core_by_core`, con i gruppi). Provata (`fix2.py`), solo dove le quattro di oggi non trovano, sugli stessi 60 casi per riga:

| | Oggi | 5.000 scelte invece di 1.000 | Con la quinta ricerca |
| --- | --- | --- | --- |
| 8 x 24 | 56 | 58 | **60** |
| 8 x 81 | 17 | 37 | **41** |

La correzione del testo e della misura chiude il rilievo; la ricerca toglie anche i rifiuti sul toro 12x8.

### A2 - ALTO - §3.4: "i primi due cambiano al più 100.000 scelte ciascuno" si può rompere con le prove verdi
`dividi4.py:198` (`_anywhere(sizes, places, room)` in `_repack`) e `dividi4.py:166` (il ciclo di `_anywhere`).

**Prova 1, le prove restano verdi.** In una copia (`/tmp/g16-w/M`) ho passato `FEW_STEPS`: 1.000 scelte invece di 100.000, in `_repack`. Danno "TUTTO BENE": `golden`, `mano`, `comando`, `disco --quanti 1000`, `divisione`, `morti`, `caso --quanti 2400`, `uguale` e `riparto --quanti 800`, `room --quanti 1600`. `guasti` e `coverage_check.py` non li ho lanciati sulla copia.
Anche con 10.000 scelte solo nel secondo modo restano verdi `golden`, `limiti`, le prove sulle memorie e una parte di `room` (l'elenco è in `mut.py`).

**Prova 2, il cambio fa danno.** Su 750 casi pieni che con 1.000 scelte non si trovano, 593 si trovano con 100.000 (`find.py`). Due chip compilati (`a2.py`): 19 memorie in 5 core (seme 0) e 22 memorie in 6 core (seme 29), una FPGA, N 4. Oggi compilano e sono uguali all'interprete; con il cambio sono **rifiutati**, e il messaggio dice "two searches of 100000 steps", che non è vero.

**Perché sfugge.** Il guasto "second arrangement: ten times the steps" cambia solo la costante `PACK_STEPS` e guarda il massimo. Che la ricerca la usi davvero, e in tutti e due i modi, non lo guarda nessuno: tutti i 12 chip di `memory_packing` si trovano già con 1.000. `Mutant` non aggiunge un argomento, quindi la corsa in coda non lo vede.

**Correzione, già provata** (`newtests.py`): i due chip di sopra fra quelli di `memory_packing`. Oggi passano; con 1.000 scelte falliscono, e con 10.000 nel solo secondo modo pure. Poi due guasti in `GUASTI` e in `rules.txt`.

### M1 - MEDIO - §3.2: il conto veloce "ci stanno di sicuro" può essere sbagliato con le prove verdi
`dividi4.py:51`, in `memories_fit`: `if sum(words) <= places * (room - max(words))`. È la formula del posto certo, e decide se una FPGA va ridivisa.

**Prova 1.** Copia `/tmp/g16-w/M2` con un errore facile da fare, `places * room - max(words)`: "TUTTO BENE" per le stesse dieci prove di A2, con gli stessi numeri di casi. Con `max // 2` al posto di `max` ho lanciato solo `golden`, `limiti`, le prove sulle memorie e una parte di `room`: verdi anche loro.
**Prova 2, il cambio fa danno** (`a2b.py`). 2 FPGA con 3 core con memoria, 6 memorie da 17.000 parole, tre lette insieme (`tied_memories([[17000]*3, [17000], [17000], [17000]])`): oggi le memorie si spostano, il chip compila ed è uguale all'interprete. Con il cambio la FPGA con quattro memorie risulta a posto e il chip è **rifiutato**.

**Perché sfugge.** `rooms` confronta `fits` con tutte le sistemazioni possibili, ma i suoi casi piccoli non fanno mai sbagliare quella riga. `certain` guarda solo casi dove il posto c'è, quindi un conto troppo largo lo passa.
È medio e non alto perché la frase del §3.2 ha i suoi guasti ("memories not moved between FPGAs"): manca solo questo ramo.

**Correzione, già provata** (`newtests.py`): con 3 core con memoria e N 4, `fits([17000] * 4)` deve dire no e `fits([17000] * 3)` sì. Oggi passa; con `places * room - max` e con `max // 2` fallisce. Più un guasto.

### B1 - BASSO - `room` con altri semi può fallire anche se il compilatore è sano
`prove.py:671` (un seme solo) e `LEGGIMI.md:90`: "il posto per le parole c'è di sicuro, e un rifiuto è un errore".
**Prova:** `prove.py room --quanti 1600 --da 50000` finisce con `NON PASSA`: il seme 50080 è rifiutato per "programmi oltre 4096 parole: {3: 4547, 0: 5404}". Sono 1.008 memorie piccole in 8 core con memoria (126 per core), 2 FPGA. La prova usa un seme solo: con quelli di serie (1, 2, 3) lo stesso chip compila (`r80.py`).
Il numero dei RISULTATI (160 su 160) è vero per i semi da 0. Il rifiuto è del tipo già scritto nel LEGGIMI ("programmi oltre").
**Correzione:** in `room` i semi di serie, oppure scrivere che la garanzia è sulle parole e non sulle istruzioni.

## I rilievi del giro 15
| Rilievo | Esito | Come l'ho controllato |
| --- | --- | --- |
| A1, dove mette i gruppi la quarta ricerca | chiuso | `WIDE` nei tetti e `>=`: visti da `sure_splits`. `WIDE` nella ricerca e la somma al posto della memoria più grande sono guasti di `GUASTI`: rilanciati, presi |
| B1, seconda prova su disco con un passo solo | chiuso | lo stesso cambio è visto da `disk_again` |
| B2, tre log vecchi | chiuso | `prove-room.txt`, `prove-mano.txt` e `coverage-rules.txt` danno i numeri scritti nei RISULTATI; rifatti `mano` e `rules`, uguali al log (`room` l'ho rifatto con altri semi) |

## I miei cambi al codice, uno alla volta
- **Sfuggiti (4):** i due di A2 e i due di M1.
- **Visti (17):** un core riempito a metà, dalla memoria più piccola, una sola per misura, 299 prove; messaggio "there may be one" quando non esiste o quando le parole sono troppe; `_anywhere` che dice "non esiste" quando si è fermata; rifiuto se nessun tetto basta; posto di N 1 sempre doppio; ricordo delle domande con una chiave troppo povera; i due pezzi del primo tetto fra le FPGA; tetti cercati in un altro modo; ricerca inutile con una memoria troppo grande; i tre del giro 15. Log: `mut.log` e `mut2.log`.
- **Guasti di `GUASTI` rilanciati:** dieci, quelli sui modi nuovi del §3.4 e sulla quarta ricerca: tutti presi.
- **Senza risposta in 200 secondi (2), non contano:** la scorciatoia tolta, un core in più quando k non è multiplo di N.

## Specialista e formato della skill
Pre-Landing Review: 4 issues (2 critical, 2 informational), con i voti della skill (i due alti di qui sono i suoi `CRITICAL`, confidenza 9/10).
Cross-cutting, danni che non si annullano: nessuno. Il diff non tocca la rete, non cancella file e del workflow cambia solo la riga che lo fa partire.
Gate edits: `memory_packing` usa memorie di 32 parole più grandi perché i tre modi nuovi trovavano il posto; il caso "the limit arrives" è passato da `rooms` a `three_ways`. Tutti e due giustificati, nessun controllo allentato.

**Saltato:** preambolo, telemetria, registro e programmi della skill (`gstack-review-log`, `gstack-gate-diff`, `gstack-review-precision`), Codex e secondo modello (il revisore esterno è a parte), altri agenti, rete, aggiornamento della base da `origin`, PR, correzioni del codice.
**Scelte dove la skill chiede:** nessuna domanda è servita; revisione in sola lettura.

**Durata:** circa un'ora invece di 45 minuti.
