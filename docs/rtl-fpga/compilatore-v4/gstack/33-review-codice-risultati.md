# Review del compilatore v4, prima parte (giro 18, 24/12/2026)

**Esito: NON PULITO. Critici 0, alti 2, medi 0, bassi 3.**

Skill gstack `review`, "full review" con `--all-specialists` (oggi la skill ha un solo specialista, `cross-cutting`, fatto da chi scrive). Commit letto: `c6c5abfc`. Diff del giro: `7d0ce96c..c6c5abfc`, nel contesto di `a5e90ee0..c6c5abfc`, senza `unfinished/` e `non-finito/`.

In breve: nessun programma sbagliato, e il codice fa quello che dice il §3. Restano una frase nuova del LEGGIMI che è falsa (A1: "quel chip con quei core non può starci", e invece ci sta) e un pezzo della regola del §3.2 sulla seconda divisione che si può rompere con le prove verdi (A2). Per A2 basta una prova; per A1 una frase, e conviene cambiare anche il messaggio.

## Cosa ha verificato / cosa NON ha verificato
- **Verificato, eseguendo sul commit:** `golden.py` (563 uguali), `coverage_check.py rules` (80 pezzi, 70 con guasti, 254 guasti diversi) ed `errors` (20.130 programmi rovinati, 48 errori su 48), `prove.py mano` (stesse righe del log), 257 guasti in `GUASTI`.
- **Semi nuovi:** `caso --quanti 500 --da 1800000` (422 eseguiti), `room --quanti 800 --da 180000`, `disco --quanti 150 --da 1800000`: tutto bene.
- **Dove il posto è certo:** `certain_chip` sui semi 0-1.499 dà 1.492 su 1.492 (8 troppo piccoli), come scritto. In più 500 chip a caso miei con i gruppi contati a parte e il posto ristretto fino al limite: 0 rifiutati; i 5 con la seconda divisione girano come l'interprete.
- **Quanto spesso manca oltre il limite:** rifatte quattro righe di `full_cores` (due e tre per core, 0 e 1 core libero): 40 su 100, 0 su 100, 22 su 40, 0 su 40, come scritto. Con semi nuovi: 19 su 40 e 20 su 40 a posti pieni, 0 su 40 e 0 su 40 con un core libero.
- **Chip vero:** PicoRV32 con 2 FPGA ricompilato: VCPL 616, stesso sha256 del log per programma e documento.
- **NON verificato:** `guasti`, `mutants` e `reasons` interi (in corso su GitHub, già noto); Rocket, 3x3, lr10 e 64 core; le altre righe di `memory-limits.txt`, compresi gli 80.000 casi (964, 846, 8). PicoRV32 non eseguito (vale lo sha256). I rapporti "b" non li ho letti.
- Programmi delle prove in `/tmp/g18-w`. In `/tmp/g18` e nel repo non ho cambiato niente.

## Rilievi

### A1 - ALTO - LEGGIMI: "se supera `C × S`, quel chip con quei core non può starci" è falso
`LEGGIMI.md:43`, e il messaggio in `fronte.py:258-259` ("the biggest group of memories that must stay together has ... words").

Il numero scritto è il gruppo più grande della **seconda** divisione, quella con meno letture anticipate. Lì tornano legate anche memorie che, anticipando le loro letture, si separano. Quindi quel gruppo non "deve" stare insieme.

**Prova 1, il chip compila con il rimedio scritto nello stesso messaggio** (`nostar.py`). 4 FPGA, toro 8x1, N 4, 19 memorie (95 % del posto), tre lette insieme a indirizzi presi ognuno da una sua tabella piccola:
```
REFUSED ... C x S = 65536 | ... the biggest group of memories that must stay together has 90058 words
with --divisione: VCPL 171 equal to the interpreter: True
```
Per il LEGGIMI 90.058 > 65.536 vuol dire "non può starci". Con `--divisione` ci sta e gira giusto.

**Prova 2, succede anche con le memorie mezze vuote** (`freq.py`). 60 chip a caso, 2-8 FPGA: un banco letto insieme (ogni indirizzo da una sua tabella) e un banco letto separato (indirizzi da una tabella sola). 22 scartati perché sopra l'80 % di pieno. Gli altri **38 su 38** sono rifiutati con un gruppo scritto oltre `C × S`, e **tutti e 38 ci stanno**: anticipando solo le letture del primo banco compilano e sono uguali all'interprete. Il più vuoto fra quelli stampati è al 27 % (8 FPGA, un core con memoria: gruppo 36.720, `C × S` 32.768).

**Perché alto.** È un'affermazione di impossibilità, nuova di questo giro, e chi la legge smette di cercare o compra più core. Contraddice anche `LEGGIMI.md:62` ("un chip può aver bisogno di anticipare certe letture e non altre"). Che questi chip possano essere rifiutati è scritto, ed è giusto: è falso solo il "non può starci".

**Correzione.** Nel LEGGIMI: "se supera `C × S`, il compilatore non lo fa stare con quella scelta di letture; il chip può starci lo stesso, con più core o a volte con `--divisione`". Nel messaggio: scrivere il più piccolo fra i due gruppi più grandi (prima e seconda divisione) e togliere "must". Per il chip della prova 1 non supererebbe più `C × S`; per quelli della prova 2 sì, quindi la frase va corretta comunque.

### A2 - ALTO - §3.2: la seconda divisione può non anticipare **nessuna** lettura, e le prove restano verdi
`fronte.py:251`, `h, some = ANT.anticipa(f, solo=few)`.

Il piano dice: "si rifà tutto senza anticipare **le letture che** [...] legherebbero una memoria ad altre". Le altre letture si anticipano ancora.

**Prova 1, le prove restano verdi.** In una copia ho messo `solo=()` al posto di `solo=few`. Danno "TUTTO BENE": `golden`, `mano`, `disco --quanti 300`, `comando`, `divisione`, `morti`, `room --quanti 400`, `caso --quanti 600`, `uguale --quanti 200`, `riparto --quanti 200`. `guasti` e `coverage_check.py` non li ho lanciati sulla copia.

**Prova 2, il cambio fa danno** (`harm.py`). Un banco letto insieme a un registro, e un banco letto separato con gli indirizzi da una tabella:

| FPGA, toro, N | Memorie | Pieno | Letture tenute | Oggi | Con il cambio |
| --- | --- | --- | --- | --- | --- |
| 4, 2x1, 1 | 10 + 10 da 4.000 | 61 % | 10 su 20 | compila, VCPL 145, uguale | **rifiutato** (40.016 parole) |
| 4, 8x1, 4 | 3 + 3 da 30.000 | 69 % | 3 su 6 | compila, VCPL 187, uguale | **rifiutato** (90.016) |
| 8, 8x1, 4 | 4 + 4 da 20.000 | 31 % | 4 su 8 | compila, VCPL 185, uguale | **rifiutato** (80.016) |

**Perché sfugge.** I chip di `second_partition` vengono tutti da `table_of_addresses`, dove le letture tenute sono 0 su 12, 0 su 14, 0 su 12 e 0 su 10: lì "quelle giuste" e "nessuna" sono la stessa cosa. `own_memories` prova la funzione `separate_reads`, non che `prepara` la usi.

**Correzione, già provata.** Aggiungere a `second_partition` un chip come quelli di `harm.py` (basta il primo: 4 FPGA, toro 2x1, N 1): oggi compila, con il cambio è rifiutato. Più un guasto `solo=few` -> `solo=()` in `GUASTI` e in `rules.txt`.

### B1 - BASSO - Il numero del gruppo più grande non ha una prova che lo distingua dalla memoria più grande
`fronte.py:259`. In una copia ho scritto la **memoria** più grande al posto del **gruppo** (`max(max(x[0]) ...)`). Restano verdi `golden`, `mano`, `disco --quanti 200`, `room --quanti 300`, `caso --quanti 300`, `comando`. Nei chip di `second_partition` ogni gruppo ha una memoria sola, da 4.000 parole. Non è una regola del §3, ed è solo un messaggio: per questo è basso.
**Correzione:** un caso con due memorie legate, insieme a quella di A1.

### B2 - BASSO - LEGGIMI: "anche con le parole al 50-85 %" non vale per le memorie da tre per core
`LEGGIMI.md:46`. **Prova** (`fill.py`), pieno dei casi misurati con tutti i posti occupati: una per core 67-76 %, due 82-84 %, tre **87-88 %**. I "22 su 40" sono quindi fuori da "50-85 %", e il 50 % non è stato misurato.
**Correzione:** "al 67-88 %".

### B3 - BASSO - LEGGIMI: una memoria `anticipa/...` di solito non ferma il compilatore
`LEGGIMI.md:62`: "sono riservati: il compilatore si ferma". **Prova** (`names.py`, 2 FPGA): una memoria `anticipa/zz` o `anticipa/9` compila ed è uguale all'interprete; si ferma solo `anticipa/10`, che è il numero di una lettura di quel chip ("nome anticipa/10 ripetuto"). Nessun danno.
**Correzione:** "può fermarsi".

## I rilievi del giro 17
| Rilievo | Esito | Come l'ho controllato |
| --- | --- | --- |
| A1, "dove il posto è certo" | chiuso | la definizione nuova conta scritture e catene; 1.492 chip su 1.492 e i miei 500. La frase aggiunta accanto è però falsa (A1 di qui) |
| A2, quando parte la seconda divisione | chiuso per il "quando" e per "resta la divisione di prima" | i guasti nuovi rilanciati, presi. Resta scoperto **su quali letture** (A2 di qui) |
| M1, memorie sotto mezzo core | chiuso | testo e misure per una, due e tre; quattro righe rifatte. Resta la percentuale (B2) |
| B1, due memorie oltre 8.192 con `--memorie-ogni 1` | chiuso | la frase non c'è più |
| B2, le due forme insieme | chiuso | è scritto (riga 62) |

## Provato e non rotto
- **Guasti di `GUASTI` rilanciati:** i nove sulla seconda divisione e sulle memorie legate, compresi i cinque nuovi: tutti presi.
- **Cambiamenti miei che non contano:** "nella seconda divisione solo la prima ricerca" è stato preso da `mano`, ma aggirava la funzione che la prova guarda, quindi non dimostra niente. "Restano le letture anticipate che non servono, solo nella seconda divisione" è rimasto verde in `golden`, `mano` e `disco`: stessa causa di A2, nessun danno mostrato. Un quarto, su `_level`, l'ho fermato prima della fine.
- **Parole delle memorie:** su 325 chip a caso quelle contate dal fronte sono uguali a quelle dopo la legalizzazione.
- **Nomi:** ingresso `x:...` con 2 FPGA rifiutato; memorie e registri `x:...` compilano e sono uguali all'interprete.

## Specialista e formato della skill
Pre-Landing Review: 5 issues (2 critical, 3 informational), con i voti della skill (i due alti di qui sono i suoi `CRITICAL`, confidenza 9/10).
Cross-cutting, danni che non si annullano: nessuno. Il diff non tocca la rete e non cancella file; `github/run.txt` cambia solo la riga che fa partire le prove.
Gate edits: none. Due soglie di `own_memories` e `three_ways` sono più severe, nessuna più larga; le tre righe nuove di `mutants.txt` hanno il motivo, che si misura con `reasons` (in corso).

**Saltato:** preambolo, telemetria, registro e programmi della skill (`gstack-review-log`, `gstack-gate-diff`, `gstack-review-precision`), quindi i cambi ai controlli li ho letti a mano; Codex e secondo modello (il revisore esterno è a parte); altri agenti; rete e aggiornamento della base da `origin`; PR; correzioni del codice.
**Scelte dove la skill chiede:** nessuna domanda è servita; revisione in sola lettura.
