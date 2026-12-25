# Review del compilatore v4, prima parte (giro 14, 24/12/2026)

**Esito: NON PULITO. Critici 0, alti 1, medi 0, bassi 2.**

Skill gstack `review`, "full review" con `--all-specialists` (la skill oggi ha un solo specialista, `cross-cutting`, fatto da chi scrive). Commit letto: `f562dccb`. Diff del giro: `06a689a6..f562dccb`, nel contesto di `a5e90ee0..f562dccb`, senza `unfinished/`.

In breve: nessun programma sbagliato e nessun chip valido rifiutato fuori dai limiti scritti. I sei rilievi del giro 13 sono chiusi. L'alto è di nuovo una regola del §3.2 che si può cambiare con tutte le prove verdi. È alto per la definizione data ("una regola del §3 non provata"): **non ho visto un danno**, il codice di oggi fa quello che dice il piano.

## Cosa ha verificato / cosa NON ha verificato
- **Verificato, eseguendo sul commit:** `golden.py` (563 uguali), `coverage_check.py rules` ed `errors` (uguali ai log salvati), `prove.py mano` (uguale al log), `room --quanti 1600` (160 su 160).
- **Verificato con chip e casi nuovi:**
  - `caso --quanti 2400 --da 300000`: 2.096 eseguiti, 0 sbagliati.
  - 256 chip miei con 2-8 FPGA, banchi di memorie, N 1, 3 e 4, con e senza `--sposta` (`moves.py`): 256 uguali all'interprete, 0 rifiutati; in 86 le memorie si sono spostate davvero fra le FPGA.
  - 10.384 divisioni di forme mie, da 50 a 90 % di pieno (`shapes.py`), e 5.481 delle forme di `sure_split` con semi nuovi (`splits.py`).
  - 6.600 casi di `_level` con e senza il pezzo tolto in questo giro.
  - 10 cambi miei nel codice delle memorie, uno alla volta, in una copia.
- **Verificato in parte:** `memory_limits.py`: rifatte 4 righe su 12 della prima tabella (60 e 80 memorie, N 1 e 4), la riga delle 400 memorie e le righe 50, 80, 90 e 92 % della divisione. Tutte uguali al log.
- **NON verificato:** `guasti`, `mutants` e `reasons` interi (in coda su GitHub, già noto); le corse su GitHub, quindi "3.595 righe" e "sfuggiti 38"; i chip veri (PicoRV32, Rocket, lr10, 64 core); "i 4 chip rifiutati compilano" (nel repo ne ho trovato uno, dentro `split_memories`, e passa). I rapporti "b" non li ho letti.
- I programmi delle prove stanno in `/tmp/g14-w`. In `/tmp/g14` e nel repo non ho cambiato niente.

## Rilievi

### A1 - ALTO - §3.2: l'ordine e il modo delle tre ricerche si possono cambiare e le prove restano verdi
`fronte.py`, `SEARCHES` (riga 27), `spread_memories` e `choices` in `_spread`. `rules.txt`, i due pezzi "Se in una FPGA le memorie non ci stanno..." e "Se così non si trova si cerca altre due volte...".

Il piano dice: prima dal gruppo con la **memoria** più grande; **se così non si trova**, dal gruppo con più parole in tutto; poi "mettendo ogni gruppo dove ci sono più parole".

**Prova 1, ordine.** In una copia ho scambiato la prima e la seconda ricerca. Restano verdi, interi: `mano`, `room --quanti 1600`, `disco --quanti 2400`, `comando`, `caso --quanti 2400`, `uguale` e `riparto --quanti 1600`, `divisione`, `morti`, `golden` (563 uguali). Mancano solo `guasti`, `mutants`, `reasons` e i chip veri.
Il cambio si vede da fuori (`swap_chip.py`, 2 FPGA, toro 8 × 1, N 4, un seme), con programmi giusti in tutti e due i casi:

| Chip | VCPL oggi | VCPL con lo scambio |
| --- | --- | --- |
| seme 9 (20000, 20000, 12000, 12000 e quattro banchi) | 138 | 133 |
| seme 112 (20000 × 4, 12000 × 2 e tre banchi) | 135 | 137 |

**Prova 2, terza ricerca.** Mettendo prima la FPGA di partenza (`p != home` davanti a `-sum(there[p])`) restano verdi, interi, `mano` (con le nove prove delle memorie), `room --quanti 1600`, `disco --quanti 2400`, `comando` e `golden`; le altre non le ho lanciate. Qui la ricerca peggiora: al 94 % di pieno non trova 7 divisioni su 200 invece di 4 (`cmp3.py`).

**Prova 3, tetto delle operazioni.** Quando la divisione la trova la terza ricerca, il giro con il tetto può usare sempre il modo delle prime due (`_spread(..., ceiling, False)`): restano verdi `golden` e le nove prove delle memorie (le altre non le ho lanciate). Sul caso 1109 di `sure_split` la FPGA più carica passa da 1,14 a 1,26 volte la media.

**Da dove viene.** In questo giro l'ordine è passato da `memory_groups` a `SEARCHES`. È stato tolto il controllo "the biggest memory first" di `together`, e il guasto "the biggest group first, not the biggest memory" ora **toglie** la prima ricerca invece di cambiarne l'ordine. Il nome è rimasto, ma quello che dice il nome non lo prova più nessuno. La classe `Mutant` non scambia elementi, quindi la corsa in coda non può trovare lo scambio.

**Quanto pesa:** poco. Le ricerche sono le stesse tre, quindi con lo scambio non si rifiuta niente in più; cambia quale divisione esce.

**Correzione:** una prova diretta che registra che cosa `spread_memories` chiede a `_spread`. `fix.py` lo fa già in 12 righe con tre gruppi, e distingue:
- oggi: `[a b c] False`, `[b a c] False`, `[b a c] True`, poi il tetto con `True`;
- con lo scambio: `[b a c] False`, `[a b c] False`, ...

Per la prova 2 serve un caso di `_spread(..., fullest=True)` con un gruppo che sta sia nella sua FPGA sia in una più piena. Poi tre guasti in `GUASTI` e `rules.txt`, e il chip 9 o 112 fra i casi fissi di `golden.py`.

### B1 - BASSO - "fino al 92 % ... l'ha sempre trovata" vale per quei 200 casi, non in generale
`LEGGIMI.md:41`, e la stessa frase nei RISULTATI ("Dopo il giro 13").
**Prova** (`splits.py`): con i 200 semi del log esce 200 su 200, come scritto. Con semi nuovi delle stesse forme, al 92 % ne mancano **3 su 981** (20145, 20337, 20533). Con le mie forme ne manca 1 su 64 al 90 % (seme 63: 8 FPGA, 8 core con memoria l'una). All'80 % e sotto: 0 mancate su 13.029.
La frase dice "200 casi per riga", quindi non è falsa. Però la riga sulle memorie piccole dice "non una garanzia" e questa no.
**Correzione:** aggiungere "non una garanzia" anche qui.

### B2 - BASSO - con una memoria oltre 32.768 parole il messaggio propone rimedi che non servono
`fronte.py`, `prepara`. Con più FPGA e una memoria da 40.000 parole escono, uno dopo l'altro (`big.py`): "no partition found ...: more cores with memory, or --divisione" e poi il rifiuto giusto, "40000 × 1 parole, più di 32.768". Il LEGGIMI dice che per quel caso "nessuna opzione rimedia". Con una FPGA sola esce solo il motivo giusto.
**Correzione:** non cercare un'altra divisione se una memoria da sola supera 32.768 parole.

## I rilievi del giro 13
| Rilievo | Esito | Come l'ho controllato |
| --- | --- | --- |
| A1, "(o da quello che serve comunque)" nel §3.4 | chiuso, tolto da codice, piano e `rules.txt` | 6.600 casi di `_level`, vecchio contro nuovo (`lev_unit.py`, `lev_unit2.py`): il core più carico è migliore in 1.712, peggiore in 362, uguale negli altri. Nessun caso passa oltre 4.096 istruzioni per colpa del cambio, 24 rientrano. Più 6 chip interi: stesso esito |
| M1, `room` più facile e non scritto | chiuso | scritto nel LEGGIMI e nei RISULTATI, con il motivo |
| B1, "88 %" e "94 %" non rifacibili | chiuso | ora escono da `memory_limits.py`; rifatte 50, 80, 90 e 92 %, uguali. Resta il mio B1 sul modo di dirlo |
| B2, "there may be one" dove non può esistere | chiuso | con 3 memorie da 30.000 e una da 40.000 il testo nuovo dice solo che non si è trovata |
| B3, numeri di P2 vecchi | chiuso | 2.061, 339, 290, 139, 67, 114, 510, 30.133 e 894 sono quelli dei log |
| B4, il PIANO dice "non su GitHub" | chiuso | paragrafo aggiornato, d'accordo con `compiler-v4.yml` |

## I 10 cambi miei
| Cambio | Visto da |
| --- | --- |
| ricerche 1 e 2 scambiate | **nessuna prova** |
| terza ricerca: prima la FPGA di partenza | **nessuna prova** fra quelle lanciate |
| giro con il tetto mai nel modo della terza ricerca | **nessuna prova** fra quelle lanciate |
| ricerche 2 e 3 scambiate | `sure_splits` |
| §3.2, primo tetto: solo 1,1 volte la media; senza le operazioni di nessun gruppo; senza il gruppo più grande | `split_memories`, tutti e tre |
| §3.4: media sui soli core con memoria | `golden` |
| §3.4: 10 scelte cambiate invece di 1.000 | `split_memories` |
| §3.4: il core con meno istruzioni invece di quello con meno parole | `level_memories` |

## Specialista e formato della skill
Pre-Landing Review: 3 issues (1 critical, 2 informational), con i voti della skill (l'alto di qui è il suo `CRITICAL`, confidenza 9/10).
Cross-cutting, danni che non si annullano: nessuno. Il workflow ha solo `contents: read` e un tetto di 150 minuti per lavoro. La ricerca fra le FPGA finisce sempre: nel caso più duro provato (9.600 memorie, 99 % di pieno) 184 s, con altre prove in corso; il LEGGIMI dice "un minuto o più".
Gate edits: il controllo "the biggest memory first" tolto da `together` e il guasto con lo stesso nome indebolito (A1). Gli altri cambi alle prove sono uguali o più severi.

**Saltato:** preambolo, telemetria, registro e programmi della skill (`gstack-review-log`, `gstack-gate-diff`, `gstack-review-precision`), Codex e secondo modello (il revisore esterno è a parte), altri agenti, rete, aggiornamento della base da `origin`, PR, correzioni del codice. Dove la skill chiede che fare del controllo allentato (A1), con nessuno a cui chiedere resta "aperto", come dice lei.
**Due cose non rispettate:** all'inizio ho lanciato `golden.py` ed `errors` con i loro 4 processi di serie, e a tratti ho avuto 3 processi insieme invece di 2; una volta ho usato `ps aux`, che la skill vieta (nessun segreto è uscito).
