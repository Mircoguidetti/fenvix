# Review del compilatore v4, prima parte (giro 15, 24/12/2026)

**Esito: NON PULITO. Critici 0, alti 1, medi 0, bassi 2.**

Skill gstack `review`, "full review" con `--all-specialists` (la skill oggi ha un solo specialista, `cross-cutting`, fatto da chi scrive). Commit letto: `4a5e933b`. Diff del giro: `f562dccb..4a5e933b`, nel contesto di `a5e90ee0..4a5e933b`, senza `unfinished/` e `non-finito/`.

In breve: nessun programma sbagliato e nessun chip valido rifiutato dal codice di oggi fuori dai limiti scritti. I tre rilievi del giro 14 sono chiusi. L'alto è una frase nuova del §3.2 (la quarta ricerca) che si può rompere con le prove verdi. È alto per la definizione data ("una regola del §3 non provata"): il codice di oggi fa quello che dice il piano.

## Cosa ha verificato / cosa NON ha verificato
- **Verificato, eseguendo sul commit:** `golden.py` (563 uguali), `coverage_check.py rules` (78 pezzi, 68 con guasti, 10 no) ed `errors` (uguale al log), `prove.py mano`, `room --quanti 1600` (160 chip compilati e uguali, 1.600 posti trovati).
- **Verificato con casi nuovi:**
  - `caso --quanti 2400 --da 500000`: 2.097 eseguiti, 0 sbagliati.
  - 1.200 divisioni di forme mie (2-4 gruppi grandi che restano insieme in ogni FPGA, con N 1 anche memorie oltre 16.384 parole, 2-8 FPGA), da 60 a 94 % di pieno: 1.200 trovate (`shapes.py`).
  - PicoRV32 ricompilato con 2 FPGA: VCPL 616, programma e documento con lo stesso sha256 di P3.
- **Verificato con guasti:** 30 cambi miei, uno alla volta; 24 guasti di `GUASTI` (quelli sulle memorie spostate fra le FPGA e il nuovo del §3.4): tutti presi.
- **Numeri controllati:** 234 guasti; 43 scambi a macchina e 3 in `mutants.txt`; 97 % di pieno: 294 su 300; al 97 % e nei 1.600 di `room` le ricerche dopo la prima servono davvero; "circa uno su sei, quasi tutti con N 1" per l'ordine di sole parole: 149 su 844, di cui 148 con N 1.
- **NON verificato:** `guasti`, `mutants` e `reasons` interi (in corso su GitHub, già noto); Rocket, 3x3, lr10 e 64 core; PicoRV32 non l'ho eseguito fino in fondo (vale lo sha256 uguale); le righe 80-94 % di `memory-limits.txt` non le ho rifatte; "7.405 casi", "443 su 1.509" e "sette ricerche" non hanno un programma nel repo e non li ho rifatti interi. I rapporti "b" non li ho letti.
- Programmi delle prove in `/tmp/g15-w/s`. In `/tmp/g15` e nel repo non ho cambiato niente.

## Rilievi

### A1 - ALTO - §3.2: "la seconda mette ogni gruppo dove ci sono più parole" non la prova nessuno
`fronte.py:138` e `fronte.py:145` (l'argomento `wide` di `_spread`); `prove.py:1131`, dentro `sure_splits`; `rules.txt`, il pezzo "Se ancora non si trova si rifanno le due ricerche...".

Il piano dice che nella quarta ricerca **ogni** gruppo va dove ci sono più parole, anche quelli con una memoria oltre 16.384. Nel codice lo fa `wide = math.inf` passato a `_spread`.

**Prova 1, le prove restano verdi.** In una copia (`/tmp/g15-w/m`) ho messo `WIDE` al posto di `wide` nelle due chiamate: così la quarta ricerca sparge le memorie grandi, il contrario del piano. Danno "TUTTO BENE", intere: `golden`, `comando`, `disco --quanti 2400`, `divisione`, `caso --quanti 2400`, `uguale` e `riparto --quanti 1600`, `morti`, `mano`, `room --quanti 1600`. (Nella stessa copia c'era anche il cambio di B1. Da solo, il cambio di A1 passa `golden` e dieci prove di `mano` e `disco` sulle memorie.) Mancano solo `guasti`, `mutants`, `reasons` e i chip veri.

**Prova 2, il cambio fa danno.** Caso 3298 di `sure_split` al 97 % di pieno (8 FPGA, 8 core, N 4, 30 gruppi, 508.530 parole su 524.288): oggi il posto si trova, con la quarta ricerca; con il cambio **non si trova più**, cioè un chip che ci sta si rifiuta. È uno dei 300 casi di `memory_limits.py`, che però è una misura e non fa fallire niente.

**Perché sfugge.** La prova nuova sull'ordine delle ricerche sostituisce `_spread` con una finta che riceve `_wide` e **non lo guarda**: registra solo l'ordine dei gruppi e `stay`. La prova diretta di `_spread` usa solo `wide = 16384`. E in `room` la quarta ricerca non serve mai: su 1.600 casi 1.596 li trova la prima, 3 la seconda, 1 la terza (`fourth.py`). I due guasti scritti accanto alla regola tolgono le ricerche intere, non cambiano dove mettono i gruppi. `Mutant` non sostituisce un nome con un altro, quindi la corsa in coda non lo può trovare.

**Stessa causa, seconda frase.** "I gruppi con **una memoria** oltre 16.384 parole dove ci sono meno parole": con `sum(words) > wide` al posto di `max(words) > wide` (`fronte.py`, `choices` in `_spread`) restano verdi `golden` e le stesse dieci prove, e i 1.600 casi di `room` si trovano ancora tutti (3 con una divisione diversa). Le altre prove con questo cambio non le ho lanciate.
Anche `>=` al posto di `>` passa `golden` e quelle dieci: questo è un cambio che `Mutant` fa, quindi può uscire dalla corsa in coda.

**Correzione, già provata** (`fix.py`): registrare anche `wide`, e guardare due sistemazioni in più.
- quello che chiede ogni ricerca: `(True, 16384)`, `(False, 16384)`, `(True, inf)`, `(False, inf)`, e i tetti come l'ultima;
- `_spread` senza `stay`, `wide` 16384, gruppi `[20000] [20000] [9000, 9000] [16384] [100]`: deve dare `[0, 1, 0, 0, 0]`;
- lo stesso con `wide` infinito, gruppi `[20000] [20000] [100]`: `[0, 0, 0]`.

Il codice di oggi passa; i cinque cambi (una chiamata, l'altra, tutte e due, la somma, `>=`) falliscono tutti. Poi due guasti in `GUASTI` e `rules.txt`, e il caso `(3298, .97)` fra quelli fissi.

### B1 - BASSO - dalla riga di comando, la seconda prova con `--anche-un-passo` non la guarda nessuno
`compila4.py:298`. In questo giro la prova in memoria ha avuto un caso "with both ways to split"; quella su disco no.
**Prova:** con `(o.passi[:1] if level else o.passi)` nella strada su disco restano verdi tutte le prove dell'elenco di A1. L'effetto si vede (`disk.py`, memorie da 13.458 e 10.068 parole, 508 registri, 2 core, N 1): in memoria i candidati della seconda prova sono due (un passo e due passi), su disco ne resta uno.
È basso perché il §3.4 dice "con tutti i semi" e non parla dei passi; il codice di oggi li prova tutti e due.
**Correzione:** in `disk_again` un caso con passi `(2, 1)` che confronta l'elenco dei candidati delle due strade.

### B2 - BASSO - tre log salvati non sono quelli dei numeri scritti nei RISULTATI
Il LEGGIMI dice che i numeri vengono dai log di `risultati/`. Questi tre sono di un giro prima, e non sono fra quelli che si stanno rifacendo:

| Log | Dice | I RISULTATI dicono | Rifatto da me |
| --- | --- | --- | --- |
| `prove-room.txt` | solo i 160 chip | "in più 1.600 casi" | 1.600 trovati |
| `prove-mano.txt` | 6 chip spostati, 7 in parti uguali, 402 casi | 7 chip spostati | 7, 8 e 11 |
| `coverage-rules.txt` | 74 pezzi, 64 con guasti | 78 e 68 | 78 e 68 |

I numeri dei RISULTATI sono giusti: sono vecchi i log.
**Correzione:** salvare le tre uscite nuove.

## I rilievi del giro 14
| Rilievo | Esito | Come l'ho controllato |
| --- | --- | --- |
| A1, ordine e modo delle ricerche | chiuso per com'era scritto | tolta la terza o la quarta ricerca, tetti nel modo sbagliato, tetti solo per le prime due, ordine cambiato nei tetti: tutti visti da `sure_splits`. Lo stesso difetto resta nella parte aggiunta dopo (A1 di qui) |
| B1, "l'ha sempre trovata" | chiuso | il LEGGIMI dice "casi a caso, non una garanzia" |
| B2, rimedi inutili con una memoria oltre 32.768 parole | chiuso | togliendo la condizione nuova, `split_memories` fallisce |

## I 30 cambi miei
- **Sfuggiti a `golden` e alle dieci prove (6):** `wide` fisso nella ricerca, nei tetti, in tutte e due; somma invece della memoria più grande; `>=`; seconda prova su disco con un passo solo. Sono A1 e B1.
- **Visti (24):** passo dei tetti 1,05, 1,12 e 1,2; le cinque varianti delle ricerche dette sopra; pareggi verso l'ultima FPGA; ricerca inutile con una memoria troppo grande; in `dividi4` posti uguali solo per parole, core con memoria presi in ordine, core più pieno per primo, tetto che non trova, passo 1,2, tolleranze di KaHyPar 0,05 (tutte e due), istruzioni contate due volte, messaggio "there may be one"; in `compila4` pareggio fra passi, seconda prova con un passo solo in memoria, motivi della seconda prova nel rifiuto, i due modi di decidere chi la riceve.

## Specialista e formato della skill
Pre-Landing Review: 3 issues (1 critical, 2 informational), con i voti della skill (l'alto di qui è il suo `CRITICAL`, confidenza 9/10).
Cross-cutting, danni che non si annullano: nessuno. Il diff non cambia il workflow, non cancella file nuovi e non tocca la rete.
Gate edits: i 402 casi di `sure_splits` sono diventati 11, più 1.600 in `room` (di più, ma ora `mano` da sola ne guarda meno): giustificato e scritto. I 4 guasti tolti hanno sostituti. Nessun controllo allentato senza motivo.

**Saltato:** preambolo, telemetria, registro e programmi della skill (`gstack-review-log`, `gstack-gate-diff`, `gstack-review-precision`), Codex e secondo modello (il revisore esterno è a parte), altri agenti, rete, aggiornamento della base da `origin`, PR, correzioni del codice.
**Scelte dove la skill chiede:** nessuna domanda è servita; revisione in sola lettura.
**Altro:** durata circa un'ora invece di 45 minuti. Ho provato anche `coverage_check.py mutants` sulla sola `_spread`: fermato dopo 8 minuti senza un risultato, quindi non conta.
