# Giro 3 di G3, gstack `review` completa ("full review", `--all-specialists`)

**Verdetto: PULITO.** 0 CRITICO, 0 ALTO, 1 MEDIO, 0 BASSO.

I casi sono in `/tmp/rev50/gstack/m` e `/tmp/rev50/gstack/z`. GENERA = `/home/claude/strumenti/venv/bin/python -I /home/claude/rev50/lab/rtl-fpga/g1-g2/genera.py --senza-confronto`. Nessun valore sbagliato in silenzio trovato.

## Cosa ha verificato / cosa NON ha verificato
**Verificato (eseguito):**
- **Chip e guscio con lo stesso banco, righe uguali:**
  - `flags` (contatore con 16 uscite: `|x`, `&x`, `^x`, `==`, `!=`, `<`, somma; ingressi con `<=` al fronte e con `=` fra due fronti), anche `--public-flat-rw`;
  - `regf` (banco di registri con scrittura a byte, bypass, 3 letture, tabella in `case`), solo opzioni di serie;
  - `ks` (package, enum, 10 costanti date in 5 modi, sotto-modulo con parametro, un ingresso usato solo da un'uscita), anche `--public-flat-rw`;
  - `z2` (13 uscite: `<1`, `>=1`, conto degli zeri con `casez`, codice Gray, mux, zero a 64 bit), anche `--public-flat-rw`.
- **`_released`:** 24 forme scritte a mano. Si fermano lì: valore di riposo e poi `if`, ciclo `for`, `generate`, vettore di fili, `inout` interno, parametro z, `initial` z, `<<` di z, `output tri1`.
  - Uscite pilotate solo in parte (3 forme), uscita di sotto-modulo mai pilotata, z che passa da un `task`, `wand`: `_released` le lascia passare, ma le ferma il convertitore.
  - Le 3 che arrivano al guscio (`latchz`, `latchz2`, `varz`: la z è letta dalla logica) danno righe uguali con `tri1` nel banco.
  - 5 forme non dicono niente: `highz1` non è accettato da Verilator, `weak1` e `pull1` hanno un errore mio nel nome del modulo, `incomplete`, `supp` e `undsub` non le ho portate oltre `_released`.
- **`fuzz_tristate.py --seeds 20000:20399`:** 245 viste e fermate, 0 sfuggite, 62 fermate senza bisogno, 25 rifiutate da Verilator.
- **`fuzz_comb.py --seeds 9101:9102 --variants 2 -j 1`:** 4 `same`.
- **`-Wall --lint-only`** sui gusci di `regf`, `ks`, `flags`: nessun avviso.
- **`github/jobs.txt`:** le tre espressioni `casi` coprono i 210 nomi, ognuno una volta sola (47 + 54 + 109).

**NON verificato:** il controllo nuovo del `force` sulle costanti (solo letto; nessun banco mio lo prova); PicoRV32; `prova_casi.sh`, `prova_cone.py`, `prova_comb_rotto.sh`, `rifai_g12.sh` (non lanciati); 2 FPGA; cocotb e UVM; altri simulatori; il costo per ciclo. `ks` e `z2` non sono stati provati con `--no-timing` in un banco vero.

**Giudizio su `fuzz_tristate.py`:** il generatore non fa: valore di riposo e poi `if`, `for`, `generate`, vettori di fili, parametri con z, `inout` interni, uscite pilotate a pezzi, `task`, uscita collegata direttamente al pin di un sotto-modulo. Le ho provate a mano (sopra), tranne l'ultima con una z: nessuna sfugge.

## 1. MEDIO: `genera.py` si ferma su un selettore a priorità con 4 o più rami
È il pezzo più comune di arbitri, controllori di interruzioni e codificatori.
```verilog
module pe(input clk, input [3:0] req, output [1:0] idx, output reg [1:0] last);
 initial last=0; assign idx = req[0]?2'd0:req[1]?2'd1:req[2]?2'd2:2'd3; always @(posedge clk) last<=idx;
endmodule
```
Comando: `cd /tmp/rev50/gstack/m; GENERA --top pe --verilog pe.v -o g_pe`: exit 1
```
computed outputs at time 0, chip / wrapper: initial idx 0 changes 1 / initial idx 0 changes 0; ... with --no-timing (form not proven)
```
Il guscio non nasce, quindi non ci sono righe del guscio. Il valore è uguale: cambia solo quante volte scatta un `always @(idx)` al tempo 0.

**Quanto è comune.** Dei 9 selettori a priorità con almeno 4 rami che ho provato, 7 fermano `genera.py`:

| Chip | Forma |
|---|---|
| `pe`, `z1` | `?:` in fila (4 e 8 scelte) |
| `pe2`, `s5` | `if / else if` in un `always @*` |
| `s1` | `casez` con `valid` |
| `s3` | arbitro, uscita con un bit acceso |
| `s4` | valore di riposo e poi quattro `if` |

Gli altri 2 passano: `s6` (`?:` a 4 rami con due valori uguali) e il conto degli zeri con `casez` dentro `z2` (`z1` senza `pe`). `s2` lo ferma il convertitore, per un altro motivo.

**Il chip da solo non ha un conto fisso.** Stesso banco di prova di `genera.py`, solo il chip `pe`:
```
di serie, -fno-gate:         constant changes 0   declared changes 0   initial changes 1
-fno-dfg, --public-flat-rw:  constant changes 1   declared changes 0   initial changes 0
guscio, di serie:            constant changes 0   declared changes 0   initial changes 0
```
Su `pe` ogni conto del guscio è uno di quelli che dà il chip. Per il contratto del piano (eccezione su `-fno-dfg`) il riferimento non è definito, quindi la fermata non serve. È la terza volta nello stesso punto: `d1`/`d2` nel giro 1, `~|req` nel giro 2.

**Causa:** `lab/rtl-fpga/g1-g2/genera.py` 1122, `if got == list(want)`. Chiede lo stesso conto del chip di serie, e le due riparazioni (`kept`, `reduced`) non arrivano a questa forma. Anche il limite 7 di `RISULTATI-g3.md` è incompleto: dice che ci si ferma con due forme sullo stesso segnale e che "una forma sola passa".

**Correzione più piccola, provata su una copia** (`/tmp/rev50/gstack/copy/rtl-fpga/g1-g2/genera.py`): cambiare metodo invece di aggiungere una terza riparazione. Si fa una costruzione in più del chip con `-fno-dfg`. Se nessun tentativo dà righe identiche, si prende il primo in cui ogni riga (valore e conto) è una di quelle che il chip dà in una delle sue costruzioni; un valore diverso ferma ancora.
```python
free = [x for x in (run('chip', [chip], '-fno-dfg'), *want) if x]
same = lambda got: all(b in {x[i] for x in (u, *free)} for u, v in zip(want, got) for i, b in enumerate(v))
# nel ciclo, dopo il return:   near = near or same(got) and [sorted(late), sorted(kept), sorted(reduced)]
# prima del raise:             if near: return near
```
- Con questa passano `pe2`, `s3`, `s4`, `s5`, `z1`. I gusci di `pe2` e `z1` danno le righe del chip con un banco vero (407 e 326 righe), con le opzioni di serie.
- `s1` si ferma ancora: con gli ingressi costanti il guscio cambia `v` una volta con `--no-timing`, il chip mai, né di serie né con `-fno-dfg`. Resta da sistemare a parte.
- `pe` non l'ho rilanciato con la versione finale della correzione. Non ho rilanciato i casi `g3_` né i semi a caso.
- La correzione allarga quello che si accetta: va scritta fra i limiti, vicino al 3. Servono casi fissi (`pe`, `s3`, `s4`, `s5`), e in `fuzz_comb.py` i selettori a priorità a 3 o più livelli, che oggi non ci sono come forma propria.

## Come è stata seguita la skill
`PR type: application`. `Pre-Landing Review: 1 issue`. Nella scala di gstack è un difetto di comportamento provato; il voto MEDIO viene dal brief ("a false stop on a common form").
- **Gate edits:** letti a mano, `none`: `jobs.txt` divide le stesse prove in altro modo e ha di nuovo `nomi-rotto`; `N` di `rifai_g12.sh` è 16. `gstack-gate-diff` e `gstack-review-precision gate` non lanciati (il primo scrive fuori dalla mia cartella).
- **Piano contro diff:** resta aperta la prova 6 (costo per ciclo), già nota. Niente fuori dal piano.
- **Lista principale:** SQL, LLM, interfaccia: non si applicano. Nei pezzi letti, comandi con liste di argomenti e nessun `shell=True`.
- **testing, testing-reliability, reliability, cross-cutting, EDGE-CASE AUDIT (inline):** rilievo 1, trovato cercando le forme sorelle della correzione `~|x`.
- **maintainability, simplification:** niente oltre alla causa del rilievo 1. **security, performance, api-contract, data-migration, state-machines, targeted:** NO FINDINGS.
- Gli specialisti li ho percorsi io, uno dopo l'altro: non sono pareri indipendenti. Dei file della skill l'uscita era tagliata: `SKILL.md` e `checklist.md` quasi interi, `full-workflow.md`, `gate-integrity.md` e `specialists/` in parte; la fine di `targeted`, `testing` e `testing-reliability` l'ho letta dopo i casi, `references/` no. `plan-completion`, `edge-case-audit`, `review-army`, `shared-code-reuse`, `greptile-triage` e `design-checklist` non aperti.
- **Non fatti:** preambolo, telemetria, registro delle revisioni, domande, correzioni nel codice, seconda opinione esterna, ricerca web.
- **Fuori dalla mia cartella:** due prove (`ks`, `regf`) sono finite per errore in `/tmp/run_case`, la cartella di serie di `run_case.sh`. Ho tolto solo quei file.
