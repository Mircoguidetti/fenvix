> **Quarantasettesima lettura del giro 12 (30/12/2026): NON pulita per questo lettore.** Rapporto salvato così come l'ha scritto il lettore, sul codice `e06e5c23`. I rilievi sono corretti dopo questa lettura (`CONSEGNA.md`, cause 364-367).

NON PULITO: 0 CRITICO, 2 ALTO, 1 MEDIO, 1 BASSO, 0 AVVISO

Lettura 47, revisore A. Versione guardata: `e06e5c23`, contro la base `b9720075`.

**Prima il buono.** Non ho trovato nessun valore sbagliato, nessun avviso mancante e nessuno sbaglio scusato dal giudice. Le correzioni nuove hanno retto a tutte le prove sui valori. I due ALTO sono di tempo e memoria, sulla stessa forma: un array scritto con `=` in un processo **con clock**. Non sono nati con le ultime correzioni: la versione base è lenta uguale o di più (misurata su `rr_16` 15,4 s contro 6, `wave_16` 24,9 contro 11,5, `h_32_32_1` 41,5 contro 20, `acc_64` 72,7 contro 72,5; `rr_32` e `wave_32` sulla base non li ho misurati). Ognuno si toglie con una riga; le ho provate tutte e due in una mia copia.

| n. | voto | cosa | misura | con la correzione |
|---|---|---|---|---|
| 1 | ALTO | array scritti con `=` in un processo con clock: il grafo si ripercorre da capo per ogni elemento | arbitro 32x32: 118 s e 210 s | 20 s e 22 s |
| 2 | ALTO | array scritto con `=` a posti fissi e poi letto a un posto che cambia nello stesso processo: ogni lettura guarda tutte le scritture | 64x64: 73 s e 2,9 GB; 128x64: finisce 3 GB | 13 s e 160 MB; 25 s e 282 MB |
| 3 | MEDIO | allocatore "a onda" 64x64 con array di bit in un `always_comb`: più lento e più grosso di quello che scrive il PIANO | 140 s e 3,6 GB | non provata |
| 4 | BASSO | avviso falso su `y[k++] = ...` | - | non provata |

I tempi sono di processore (traduzione + avvisi). La macchina era divisa con altri due revisori. Comando di misura: `tools/tr.sh FILE` (`-b` = base, `-f` = mia copia corretta in `repo/lab/rtl-fpga/fix/front`). Il codice sotto esame non l'ho toccato.

## 1. ALTO - il grafo si ripercorre per ogni elemento

Circuiti: `findings/big9/rr_32.sv` (incrocio 32x32 con un puntatore a turno per uscita) e `findings/big9/wave_32.sv` (allocatore a onda), tutti e due in un solo `always_ff` con variabili di lavoro `gr[i][j] = 1; busy[i] = 1`.

```
codice sotto esame
rr_32.sv: translate 81.0 s, notes 37.4 s, 645 MB
wave_32.sv: translate 137.8 s, notes 71.9 s, 569 MB
copia con la riga corretta (-f)
rr_32.sv: translate 13.4 s, notes 6.4 s, 692 MB
wave_32.sv: translate 17.2 s, notes 5.0 s, 581 MB
```

Il tempo cresce molto più del numero delle celle: `rr_8` 0,8 s, `rr_16` 6 s, `rr_32` 118 s. Altri due casi:
- `big6/h_32_32_1.sv` (32 corsie che sommano in una tabella 32x32): 20 s, corretto 4,8. La stessa cosa in `always_comb`: 2,1 s. A 32x64 e 64x32 non finisce in 80-100 s.
- `big8/s_2048_4_b.sv` (4 corsie, 2.048 somme): 20,5 s, corretto 2,8.

Riga: `netlist.py` 1628, in `direct()`:
```python
g, out = self.g, {}; leaves = {i for x in self.nodes_of(p) for i in g.support(x, sampled=False)}
```
Ogni elemento chiama `support` senza la memoria di quello già visto. Nel profilo di un caso simile sono 56 secondi su 63.

Correzione provata:
```python
g, out, known = self.g, {}, set(); leaves = {i for x in self.nodes_of(p) for i in g.support(x, known, sampled=False)}
```
L'insieme finale è lo stesso, perché serve solo l'unione. Lo stesso modo è già usato alla riga 806.

I valori sono giusti: `rr_3`, `rr_4`, `wave_3`, `wave_4` danno 0 differenze, dimostrati per tutti gli stati. `rr_4` anche con la copia corretta, con le stesse 1.072 operazioni.

Il PIANO (sezione 3) scrive tra le cose lente "un processo che scrive a un posto fra molti possibili", per le griglie da 64x64. Qui bastano 32x32, e il tempo non viene da quello ma dalla visita ripetuta: per questo lo conto. Conviene aggiungere una famiglia a `scale.py`: array di lavoro con `=` in un `always_ff`.

## 2. ALTO - lettura a un posto che cambia dopo tante scritture a posti fissi

Circuito: `findings/big10/acc_64.sv` (le celle di un prodotto di vettori; `acc_128x64.sv` è uguale con 128 righe).
```systemverilog
always_ff @(posedge clk) begin
  for (int i = 0; i < 64; i++) for (int j = 0; j < 64; j++) begin
    if (clr) acc[i][j] = 0; if (en) acc[i][j] = acc[i][j] + a[i] * b[j]; if (rst) acc[i][j] = 0; end
  for (int j = 0; j < 64; j++) q[j] <= acc[r][j]; end
```
```
acc_32.sv:     translate 2.4 s, notes 0.8 s, 49 MB
acc_64.sv:     translate 51.8 s, notes 20.7 s, 2873 MB      (base: 54.4 + 18.3 s, 2874 MB)
acc_128x64.sv: MemoryError after 96 s                       (tetto di 3.000 MB, come il giudice)
```
La causa è la lettura: con la lettura spostata in un altro processo (`acc2_64.sv`) sono 10,7 s e 109 MB; con `<=` (`acc3_64.sv`) 9,2 s e 92 MB.

Riga: `execute.py` 423, in `element()`: `return after(g, out, address, log) if items is None ...`. Le scritture sono sotto condizione, quindi `all_written` e `folded` non le raccolgono. Restano tutte nella lista, e ognuna delle 64 letture `acc[r][j]` le mette in fila tutte, anche quelle di altre colonne che non può toccare.

Correzione provata, prima della riga 420: si tolgono le scritture a un posto fisso che l'indirizzo non può avere.
```python
if v is None and len(log) >= 64: some = g.values_of(address); n, r = g.steady(address); log = [x for x in log if (k := g.value(x.address)) is None or (k % n == r if n else k == r) and (some is None or k in some)]
```
```
acc_64.sv:     translate 10.2 s, notes 3.0 s, 160 MB
acc_128x64.sv: translate 18.4 s, notes 6.4 s, 282 MB
```
`acc_8.sv`: 0 differenze e dimostrato con tutte e due le versioni, stesse 789 operazioni. La mia copia ha tutte e due le correzioni insieme e **non ha passato i casi noti**: vanno rifatti dopo la correzione.

## 3. MEDIO - allocatore a onda 64x64: il PIANO dice meno

Circuito: `findings/big5/wave_64.sv`; `waverow_64.sv` è la stessa cosa scritta per righe.
```
wave_64.sv:    translate 96.4 s, notes 43.5 s, 3604 MB
waverow_64.sv: translate 61.4 s, notes 41.1 s, 3061 MB
```
A 32x32: 20-25 s e 570 MB. La base, a 16 e 32, è più lenta. La sezione 3 del PIANO scrive, per un allocatore 64x64 in un solo `always_comb`, da 35 a 74 s e al massimo 1,1 GB. Questa forma, con `gr`, `rb` e `cb` come array di bit, passa i 3 GB. Do MEDIO e non ALTO perché il limite è già dichiarato per questo tipo di circuito e misura: sono i numeri a non valere.
Correzione minima: scrivere questi numeri nella sezione 3 e mettere la forma in `scale.py`. La causa nel codice non l'ho isolata.

## 4. BASSO - avviso falso con `y[k++]`

Circuito: `findings/j/k1.sv` (anche `k4.sv`). Otto giri e otto posti: non si può scrivere oltre la fine.
```systemverilog
int k = 0; pk = 0; for (int i = 0; i < 8; i++) if (x[i]) pk[k++] = b[i];
```
```
k1.sv | 0 differenze (... proved for all the states ...; NOTE an index with more bits than it needs: a write past the end goes to another element ...)
k3.sv | 0 differenze (... proved for all the states ...)        <- la stessa cosa con `y[k] <= ..; k++`: nessun avviso
```
Anche la base lo dà. Riga: `execute.py`, `wraps`, `if index["type"] == "SEL" and not any(y["type"] in ("CCALL", "EXPRSTMT", "SAMPLED") ...)`: con `k++` dentro l'indice l'intervallo non si guarda.
Correzione: passare a `wraps` l'indirizzo già calcolato, invece di rifare l'espressione.
Stesso avviso falso, più raro, in `findings/f/f02.sv`: `if (we && k >= 0) m[k] <= d` con `k` dato da una funzione "primo libero" attraverso un filo.

## Cosa ho controllato e trovato giusto

- **Lettura**: tutto il diff nuovo, più le parti che usa in `graph.py`, `execute.py`, `netlist.py`, `standard.py`, `turns.py`, `cxx.py`.
- **Prove del progetto con altri semi**: `test_folded.py` (anche con soglie 1, 2 e 4), `test_values.py`, `test_log.py`, `test_lanes.py`: tutte giuste.
- **Prove mie**: `tools/gfuzz.py`, 31.129 grafi e 373.548 valori sulle funzioni dei posti; una versione più dura di `test_folded.py`, circa 128.000 scritture e 52.000 letture. Nessuno sbaglio.
- **Fuzz contro Verilator** con le soglie abbassate, così la strada nuova si accende sempre (`zg_*`, `ya_arr`, `m_rows`, `grid`, `lanes`, 12 circuiti per tipo e per giro): 0 valori sbagliati, 0 avvisi mancanti, 2 fermate con motivo.
- **Avvisi persi rispetto alla base**: circa 940 circuiti. Una quarantina ha perso un avviso o l'ha cambiato: giudicati tutti, nessun avviso che serviva è sparito.
- **Circuiti a mano**: circa 45 (liste collegate, struct larghe, latch, tre clock, tristate, `$past`): valori giusti.
- **15 pezzi da chip per AI** in piccolo (code, istogrammi, compattatori, crossbar, router, ordinamento, sistolico): 0 differenze.
- **Tempi buoni** in grande: ROB 256, freelist 512, issue queue 64, router a 9 porte, ordinamento 64, cache 256, moltiplicazione 16x16 sotto 8 s; incrocio 64 e sistolico 32 tra 15 e 20 s.
- **Documenti**: righe dei file nel PIANO giuste; 40.717 casi noti giusti. Gli esiti cambiati nella lista non nascondono nulla: ho rifatto quello passato da "same" a "partial", e dà "partial" in tutte e due le versioni.

## Cosa NON ho controllato

- La lista intera dei casi noti e le corse lunghe (vietate dal compito).
- I file di ChiBench dal numero 4.000 in poi (vietati).
- Le due correzioni sui casi noti; la causa precisa del n. 3.
- I circuiti da 32x32 in su: solo tradotti, non giudicati contro Verilator.

## Skill gstack

`review` in modo "full review" con tutti gli specialisti, un passaggio dopo l'altro, fatti tutti da me: nessun altro agente era permesso, quindi non sono pareri indipendenti fra loro.
Non eseguibili: `gstack-skill-start`/`end`, `gstack-review-log`, `gstack-gate-diff` e il filtro di precisione (manca `~/.claude/skills/gstack`, e scriverebbero fuori dalla mia cartella); Codex (non installato). Saltati come da compito: commit, push, domande.
