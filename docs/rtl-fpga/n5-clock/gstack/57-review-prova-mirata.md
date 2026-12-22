# 57 — Revisione della prova mirata e della correzione preparata (gstack `review`, full review, `--all-specialists`)

Revisore indipendente, 22/12/2026. Ho ricevuto solo i file e la domanda. Non ho cambiato nessun file del repo tranne
questo rapporto; nessun commit, nessun push. Prove fatte in `/tmp/r57` (copie), al massimo 2 processi alla volta.

## Cosa ha verificato / cosa NON ha verificato

Verificato (con comandi eseguiti, risultati qui sotto):
- `/tmp/pm/fix` è esattamente il ramo (HEAD 7065644b, `git archive`) più `/tmp/pm/correzione.patch`: diff dei due
  `converti.py` uguale alla patch riga per riga; gli altri file in più sono solo quelli nuovi della prova.
- Punto 1 (memorie tenute intere): ho rifatto la conversione in MLIR di **tutti i 1000 casi** della famiglia `mem`
  (seme 1, gli stessi di `/tmp/pm/nuovo_mem`), accettati e fermati: **0 casi su 1000 hanno una `seq.firmem`**; 914
  hanno un registro-array, 86 nessuno dei due. Ho trovato la causa nel generatore e l'ho provata con due file
  (rilievo 1).
- 9 memorie che circt-verilog tiene come `seq.firmem` scritte a mano (una sola porta di lettura; indice al contrario,
  1 bit, `bit`, lettura registrata, lettura su un altro clock, costante scelta dall'indice, discesa): convertitore con
  la correzione contro Verilator, semi 1, 3, 5, modi v2 e v0, 200 tick: **8 accettate con 0 differenze, 1 fermata**
  (discesa, D2). Nessun valore sbagliato in silenzio.
- Correzione preparata (`_diviso_per_intero` e dintorni): letta riga per riga e provata con 21 design scritti a mano
  apposta per ingannarla (pezzo costante sotto un elemento intero, pezzi su due clock, pezzi in `if/else` con costante
  e dati, pezzi più scrittura con indice variabile, bit variabile, reset asincrono, scritture bloccanti, pezzo che
  tiene se stesso, pezzo preso da un altro elemento, discesa, `case` con pezzi, bit singoli, bit `[5:2]` con indici al
  contrario, typedef + `always_ff`, sotto-modulo con 2 copie, sotto-modulo con parametro che rende costante un pezzo,
  memoria grande `seq.firmem` più memoria piccola a pezzi con e senza pezzo costante, tre elementi con abilitazioni
  diverse): **10 accettati, tutti con 0 differenze contro Verilator (3 semi × 2 modi); 11 fermati con un messaggio**.
  Nessun design accettato con un valore diverso da Verilator.
- Chi chiama le funzioni cambiate: solo `mlir_da_verilog` chiama `memorie_tolte` e `_elementi_per_nome` (grep).
- `conta_firmem.py`: la sua espressione trova davvero `seq.firmem` nel MLIR generico (provato su
  `pm_mem_scritta_solo_costante.v`: firmem 1).
- I 7 file `pm_*.v` e `misura_prova_mirata.sh`: gli esiti scritti nel commento del programma coincidono con
  `/tmp/pm/oggi_mirata.txt` e `/tmp/pm/fix_mirata.txt`.
- La catena dei commit: c4d21662 è il genitore di 5b6af70b (il "convertitore di prima" del documento è giusto).

NON verificato:
- I numeri del documento `PROVA-MIRATA.md`: le sezioni 2, 3, 4 e 6 sono ancora segnaposto (`@@...@@`) e il file dei
  risultati `risultato_prova_mirata.txt` non esiste ancora. Ho controllato solo i file di esiti già in `/tmp/pm`.
- La corsa `bersaglio` (in corso in `/tmp/pm/nuovo_ber`) non l'ho guardata.
- Una mia prova a caso sui pezzi di bit (`r57_pezzi.py`, 400 casi in 4 corse, solo sulla copia `/tmp/r57/fix`) ha dato
  **400 fermati su 400** (forma `create` S3, `hw.bitcast` J2, memoria tolta, crash di circt-verilog): non dà
  informazione sui casi accettati. Conta solo come "nessun errore trovato", non come prova di correttezza.
- Memorie a più dimensioni, in una interface, scritte da task/funzioni, con `generate`: non provate (come dice il
  documento).
- Strumenti gstack (`gstack-review-log`, `gstack-gate-diff`, `gstack-review-precision`, ricerca dei precedenti, Aside):
  non installati su questa macchina, quindi quelle righe della skill sono "non disponibili". Gli specialisti e l'audit
  dei casi limite li ho fatti io in linea: in questa sessione non c'è lo strumento per lanciare altri agenti. Codex non
  è installato: nessuna seconda voce esterna in questo giro (questa revisione è già la voce esterna).

## Come ho applicato la skill

- PR type: **mixed** (Python, shell, Verilog, Markdown). Tutte le categorie della checklist eseguite.
- Base: ramo `claude/agenti` a 7065644b; diff = 12 file nuovi non tracciati + la patch fuori dal ramo.
- Gate scan: `gstack-gate-diff` non disponibile. A mano: nessun test esistente, soglia o controllo allentato dai file
  nuovi. La patch **allarga** un controllo di sicurezza (accetta più array divisi in registri): l'ho trattata come
  modifica di una porta di controllo e l'ho attaccata con i 21 design sopra. `Gate edits: UNAVAILABLE — gstack-gate-diff
  non installato; revisione a mano: 1 allargamento (patch, non nel ramo), nessun rilievo provato.`
- Specialisti (in linea, uno per uno): testing, testing-reliability, reliability, maintainability, simplification,
  targeted (gate), security, performance, api-contract, data-migration, state-machines, cross-cutting. Security,
  performance, api-contract, data-migration, state-machines: non applicabili (nessuna rete, segreto, query, schema,
  macchina a stati nei file). I rilievi trovati sono i 3 qui sotto.
- Audit dei casi limite (in linea, regola "defensive-security and chaos engineer"): sono i 21 design avversari e i 9
  `seq.firmem`, più i casi sui confini dell'espressione regolare (indici con macro, `+:`, letterali con base,
  commenti, intervalli negativi, `line`/`include`, `-D`): lettura del codice, nessun modo trovato per far passare un
  testo che non corrisponde all'elemento vero.

## Rilievi

### Rilievo 1 — ALTO — Punto 1: la famiglia `mem` non arriva mai a una memoria `seq.firmem`

Dove: `lab/rtl-fpga/n5-clock/fuzz/prova_mirata.py`, righe 6-7 (docstring: "memorie abbastanza grandi perché
circt-verilog le tenga intere (seq.firmem)") e righe 116-132 (`_letture_mem`).

Cosa succede: `_letture_mem` scrive sempre `o0 = m[r]` e `o2 = m[y] ^ m[x]` (righe 125 e 131), cioè almeno 3 letture
combinatorie con indice variabile. Con più di una porta di lettura circt-verilog 1.165 non fa una `seq.firmem` ma un
registro-array. Quindi nessun caso della famiglia `mem` (né nel top né nel sotto-modulo, che usa la stessa funzione)
mette alla prova la forma `seq.firmem`, che è la memoria "tenuta intera" delle memorie vere. Il punto 1 chiesto da
Mirco è coperto per i registri-array, non per le `seq.firmem`: lì c'è un solo caso scritto a mano
(`pm_mem_scritta_solo_costante.v`).

Prova A — misura su tutti i casi. Programma `/tmp/r57/firmem_tutti.py` (copia intera qui sotto), stesso testo dei casi
di `/tmp/pm/nuovo_mem` (seme 1, casi 0-999), MLIR dopo gli stessi passi del convertitore:

```
cd /tmp/r57; source /home/claude/strumenti/ambiente.sh; python3 -I firmem_tutti.py 1000
('accettato_uguale', 'array') 673 [0, 1, 2, 4, 5, 7, 8, 9, 10, 11]
('fermato', 'array') 241 [3, 6, 16, 20, 26, 27, 29, 31, 33, 41]
('fermato', 'niente') 86 [14, 23, 25, 34, 36, 44, 46, 50, 56, 77]
```

0 `seq.firmem` su 1000 casi. Anche `conta_firmem.py` dell'autore, sui primi 200 casi (132 accettati), dà
"registro-array 132" e firmem 0 per ogni scelta del generatore.

Prova B — la causa, con due file che differiscono solo per la riga `o2` (forma di `_letture_mem`):

`/tmp/r57/casi/f1_una_lettura.v`
```verilog
module q(input clka, input clkb, input rst, input rst_n, input we, input [3:0] x, input [3:0] y, input [3:0] r, input [7:0] a, input [7:0] b, output [7:0] o0, output [7:0] o1, output [7:0] o2);
  reg [7:0] m [0:15];
  always @(posedge clka) if (we) begin m[x] <= a[7:0]; end
  assign o0 = m[r];
  assign o1 = 8'd0;
  assign o2 = 8'd0;
endmodule
```

`/tmp/r57/casi/f3_tre_letture.v`
```verilog
module q(input clka, input clkb, input rst, input rst_n, input we, input [3:0] x, input [3:0] y, input [3:0] r, input [7:0] a, input [7:0] b, output [7:0] o0, output [7:0] o1, output [7:0] o2);
  reg [7:0] m [0:15];
  always @(posedge clka) if (we) begin m[x] <= a[7:0]; end
  assign o0 = m[r];
  assign o1 = 8'd0;
  assign o2 = m[y] ^ m[x];
endmodule
```

Programma `/tmp/r57/fm1.py`:
```python
import sys, re
sys.path.insert(0, "/home/user/fenvix/lab/rtl-fpga/fase1/fnxir")
import converti as C
for v in sys.argv[1:]:
    hw = C._esegui([C._strumento("circt-verilog"), "--ir-hw", "--top=q", *C._argomenti_circt_verilog([v], ())])
    pulito, _ = C.togli_coroutine_vuote(hw)
    out = C._esegui([C._strumento("circt-opt"), *C.PASSI_CIRCT_OPT], pulito)
    print(v.split("/")[-1], "firmem", len(re.findall(r"= seq\.firmem\b(?!\.)", out)), "array", len(re.findall(r"seq\.firreg[^\n]*: !hw\.array<", out)))
```

```
python3 -I /tmp/r57/fm1.py /tmp/r57/casi/f1_una_lettura.v /tmp/r57/casi/f3_tre_letture.v
f1_una_lettura.v firmem 1 array 0
f3_tre_letture.v firmem 0 array 1
```

Programma della prova A, `/tmp/r57/firmem_tutti.py`:
```python
# conta seq.firmem nel MLIR dopo i passi del convertitore per OGNI caso (accettato o fermato) della famiglia mem
import sys, os, re, json, random, tempfile, shutil, multiprocessing, collections
FUZZ = "/home/user/fenvix/lab/rtl-fpga/n5-clock/fuzz"
sys.path.insert(0, FUZZ)
import prova_mirata as M
import fuzz_n5  # noqa
def uno(k):
    import converti as C
    r = random.Random(1 * 1000003 + k)
    testo, _u, forma = M.FAMIGLIE["mem"](r)
    d = tempfile.mkdtemp(prefix="r57f_")
    try:
        v = os.path.join(d, "q.v"); open(v, "w").write(testo)
        hw = C._esegui([C._strumento("circt-verilog"), "--ir-hw", "--top=q", *C._argomenti_circt_verilog([v], ())])
        pulito, _ = C.togli_coroutine_vuote(hw)
        out = C._esegui([C._strumento("circt-opt"), *C.PASSI_CIRCT_OPT], pulito)
        fm = len(re.findall(r"= seq\.firmem\b(?!\.)", out))
        arr = len(re.findall(r"seq\.firreg[^\n]*: !hw\.array<", out))
        return k, fm, arr
    except Exception as e:
        return k, -1, str(e)[:80]
    finally:
        shutil.rmtree(d, ignore_errors=True)
if __name__ == "__main__":
    n = int(sys.argv[1])
    es = {d["caso"]: d for d in (json.loads(x) for x in open("/tmp/pm/nuovo_mem/esiti.jsonl") if x.strip())}
    c = collections.Counter(); ex = collections.defaultdict(list)
    with multiprocessing.Pool(2) as p:
        for k, fm, arr in p.imap_unordered(uno, range(n)):
            key = (es[k]["esito"], "firmem" if fm > 0 else ("errore" if fm < 0 else ("array" if arr else "niente")))
            c[key] += 1; ex[key].append(k)
    for k, v in sorted(c.items()): print(k, v, sorted(ex[k])[:10])
```

Perché ALTO e non CRITICO: non ho trovato un valore sbagliato. Ho provato 9 memorie `seq.firmem` scritte a mano
(`/tmp/r57/casi/g01_base.v`, `g12_un_bit.v`, `g13_bit_tipo.v`, `g14_giu.v`, `g15_lettura_registrata.v`,
`g17_xor_indice.v`, `g19_cost_per_indice.v`, `g20_due_clock_lettura.v`, `g11_negedge.v`; risultati in
`/tmp/r57/out_fm/`): 8 accettate con 0 differenze in 3 semi × 2 modi, `g11` fermata (D2). Ma la prova a caso, così
com'è, non può rispondere al punto 1 per le `seq.firmem`, e il suo commento dice il contrario.

Correzione proposta: in `_letture_mem` una scelta in più con **una sola** porta di lettura (per esempio solo
`o0 = m[r]`, oppure solo la lettura registrata `rd <= m[r]`, con `o1 = o2 = 0`), e scritture con una sola porta
(una sola istruzione con indice variabile: con due istruzioni nello stesso blocco circt-verilog si ferma con
"null operand", provato con `/tmp/r57/casi/f4_due_scritture.v`); poi contare con `conta_firmem.py` quanti casi
accettati sono davvero `seq.firmem`. Correggere il docstring delle righe 6-7.

### Rilievo 2 — BASSO — `conta_firmem.py` conta le scritture, non i casi, nella riga "per scelta del generatore"

Dove: `lab/rtl-fpga/n5-clock/fuzz/conta_firmem.py`, righe 55-56 (`for f in forme[k]: per_forma[f][tipo] += 1`) e riga
59 ("casi accettati con almeno una seq.firmem, per scelta del generatore").

La lista `forma` di un caso ha una voce per ogni istruzione generata, quindi ripete le scelte. Prova:

```
python3 -c "...": 673 accettati; 244 con scelte ripetute; esempio 8 ['d32', 'w8', 'reg', 'giu', 'xor', 'pezzo', 'pezzo', 'cost_cost', 'always_posedge', 'lettura_reg']
```

Il caso 8, se fosse `seq.firmem`, conterebbe 2 sotto "pezzo". Oggi l'effetto è zero (firmem è 0 ovunque, rilievo 1),
ma diventa sbagliato appena il rilievo 1 è corretto. `analisi_mirata.py` usa già `set(...)` (riga 47): fare lo stesso
(`for f in set(forme[k])`).

### Rilievo 3 — BASSO — Correzione preparata: docstring e commento di `memorie_tolte` non più veri

Dove (copia con la patch, `/tmp/r57/fix/lab/rtl-fpga/fase1/fnxir/converti.py`): righe 1524-1526 del docstring ("Un
array diviso in registri si accetta solo con esattamente un registro per elemento della larghezza dell'elemento") e
righe 1565-1567 del commento ("esattamente un registro per elemento"). Con la patch si accetta anche un elemento diviso
in pezzi di bit che coprono l'elemento (`_diviso_per_intero`). Da aggiornare nello stesso commit, insieme alle righe di
`RISULTATI-n5.md` §8 / `FNX-IR-v2.md` che descrivono la regola, se la patch entra nel ramo.

## Risposta alla domanda

**La prova copre i due punti?** Il punto 2 sì: le famiglie `vicine` e `bersaglio` contengono le forme esatte dei
revisori (`p_r55_*`, `p_c56_*`) e i loro vicini, e gli esiti già fatti (`/tmp/pm/nuovo_vic`, `fix_vic`) non hanno
nessun caso accettato e diverso. Il punto 1 solo a metà: i registri-array sì (673 casi accettati, 0 diversi), le
`seq.firmem` no (0 su 1000, rilievo 1). I conti che si possono già controllare sono giusti, tranne la riga "per scelta"
di `conta_firmem.py` (rilievo 2). I numeri del documento non ci sono ancora (segnaposto).

**La correzione preparata può accettare una forma con un valore diverso da Verilator senza fermarsi?** Non ho trovato
nessun caso: 21 design scritti per ingannarla (10 accettati, tutti con 0 differenze; 11 fermati con un messaggio), più
gli esiti dell'autore (`fix_vic` 1000 casi, `fix_mem` 300 casi: 0 diversi). Letta riga per riga, la regola accetta solo
se ogni registro si attribuisce dal testo a un elemento e a un intervallo di bit, e i registri coprono ogni bit di ogni
elemento una volta sola; un pezzo che circt-verilog sostituisce con una costante non ha registro e la regola si ferma
(provato con `pm_pezzo_costante.v`, `b02`, `b04`). Senza `line`/`include` e con indici decimali soltanto; ogni testo
diverso (macro, `+:`, letterali con base, commenti) fa fermare.

Esiti dei 21 design (convertitore con la patch, `/tmp/r57/corri.py`, semi 1, 3, 5, modi v2 e v0, 200 tick; risultati in
`/tmp/r57/out_fix/` e `/tmp/r57/out_b/`, file in `/tmp/r57/casi/a*.v`, `b*.v`):

| caso | esito |
|---|---|
| a01 intero + pezzo costante | accettato, 0 differenze |
| a02 pezzi su due clock | fermato (forma di array, S3) |
| a03 pezzo in if/else costante e dati | fermato (S3) |
| a04 pezzi + indice variabile costante | accettato (registro-array), 0 differenze |
| a05 pezzi + bit variabile | accettato, 0 differenze |
| a06 pezzi con reset asincrono | fermato (S8c-bis) |
| a07 pezzo costante solo nel reset | fermato (S8c-bis) |
| a08 pezzi con `=` | fermato (variabile scritta con `=` e nominata fuori dal blocco) |
| a09 pezzo che tiene se stesso | fermato (S3) |
| a10 pezzo preso da un altro elemento | fermato (S3) |
| a11 pezzi in discesa | fermato (D2) |
| a12 pezzo scritto due volte, costante dopo | accettato, 0 differenze |
| a13 bit singoli, uno costante | accettato, 0 differenze |
| a14 `reg [5:2] sm [1:0]` | fermato (hw.bitcast, J2) |
| a15 `case` con pezzi | accettato, 0 differenze |
| b01 sotto-modulo, 2 copie, pezzi | accettato, 0 differenze |
| b02 sotto-modulo, parametro rende costante un pezzo | fermato (memoria tolta) |
| b03 `seq.firmem` + memoria piccola a pezzi | accettato, 0 differenze |
| b04 `seq.firmem` + pezzo costante | fermato (memoria tolta) |
| b05 tre elementi, abilitazioni diverse per pezzo | accettato, 0 differenze |
| b06 typedef + `always_ff` + `sm [2]` | accettato, 0 differenze |

## Verdetto

Rilievi provati: **CRITICO 0, ALTO 1, MEDIO 0, BASSO 2.**

**Non pulito**, per il rilievo 1 (la prova non copre le memorie `seq.firmem` del punto 1). Sulla correzione preparata:
nessun rilievo critico o alto provato.

Pre-Landing Review: 3 issues (0 critical, 3 informational) — nella scala di gstack il rilievo 1 è INFORMATIONAL perché
non è un valore sbagliato del codice ma una copertura mancante della prova; nella scala di Mirco è ALTO perché la prova
non risponde a metà del punto 1.
Gate edits: UNAVAILABLE — gstack-gate-diff non installato; a mano: la patch allarga un controllo (non nel ramo), 21
attacchi, nessun rilievo provato.
