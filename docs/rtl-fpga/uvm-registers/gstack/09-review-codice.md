# gstack `review` completo sul codice (U3, U4, U5b) — 25/12/2026

Skill: gstack `review`, "full review" con `--all-specialists`, seguita a mano da un solo revisore: tutti i fogli degli specialisti letti e applicati uno per uno. Diff: `git diff origin/claude/agenti -- lab/rtl-fpga/g1-g2 lab/rtl-fpga/uvm-registers` al commit `cbe4fddc` (45 file, +3177 −17). Nessun file corretto.

## Cosa ha verificato / cosa NON ha verificato
- **Letto:** il codice del guscio e della tabella dei nomi (`genera.py`, solo il diff; `guscio_comune.cpp`, `uvm_hdl_fnx.cpp`, `fnx_uvm.sv`, `deposit_check.py`, `deposit_check.cpp`, `programma.py`, `list_binds.py`) e le prove di `uvm-registers`. Impronte md5: `genera.py` `fe42199d`, `deposit_check.py` `8e226a51`, `list_binds.py` `dcb2e36a`, `guscio_comune.cpp` `0ebc276a`, `rifai_uvm.sh` `1ce2d919`.
- **Eseguito, stesso banco su chip (funzioni C vere di UVM 2020.3.2) e guscio, con `mini_uvm.sv`:** 4 chip scritti per questa lettura e `chips/dev.v`, in `/tmp/rev-gstack-c1`:
  - due copie dello stesso chip nello stesso banco, una dentro un `generate`, con scritture al tempo 0: stesse righe;
  - `unique case` senza ramo dietro una chiave di 32 bit, registri gemelli, bit sempre a 0, un valore mai raggiunto: stesse righe. Con 2 FPGA il guscio dà le stesse righe che con 1;
  - indice fuori misura di una memoria: l'avviso esce. Di un bit o di una lista di valori: **non esce** (rilievo 1).
- **Eseguito, `genera.py` senza `--backdoor`,** versione di prima e di adesso, su `dev`, `c1` e `early` (2 FPGA): `.sv`, `.cpp` e `.fnxm` identici byte per byte. Cambia solo il resoconto `guscio_TOP.txt`, con una riga in più che dice che i nomi non ci sono. Queste corse sono con `--senza-confronto`.
- **Eseguito, `list_binds.py`:** `bind` in un file incluso, `interface` e `checker` legati al chip: tutti nell'elenco, con le loro asserzioni e l'esito giusto. Un `bind` su un'istanza (`bind tb.dut ...`) si ferma con un messaggio.
- **Eseguito, `rifai_uvm.sh`** con un Python finto che dice sempre sì, solo per vedere quali passi lancia (rilievo 2).
- **NON verificato:** UVM intero, `uvm_reg` e le prove di G3 (solo letti, perché non si dovevano costruire); PicoRV32 e Rocket (solo i resoconti già pronti); la corsa intera di `prova_faults.py`, `prova_errors.py`, `prova_rules.py`, `prova_binds.py`; P0, P1 e `rifai_g12.sh`; un simulatore a quattro stati.
- `keyx` con la memoria letta senza orologio non ha finito di generare il guscio in 110 s. Il punto dove stava (`comb_at_zero`) non è in questo diff: non è contato come rilievo. La prova è stata rifatta con la lettura a orologio.
- **Seconda opinione della skill:** Codex non c'è, e per incarico non ho lanciato altre istanze. Il revisore esterno è un lavoro a parte; il suo rapporto non l'ho letto.

## Risposta alle tre domande
1. **Un banco può avere un valore sbagliato senza messaggio? Sì, in un caso** (rilievo 1). Non ho trovato scritture perse né asserzioni perse.
2. **Una prova può passare con la cosa rotta? Sì, in un caso:** `rifai_uvm.sh` finisce bene anche se il Rocket non è stato provato (rilievo 2). Inoltre nessuna prova guarda il caso del rilievo 1.
3. **`genera.py` senza `--backdoor` è come prima? Sì** sui 3 chip provati, tranne una riga in più nel resoconto.

## 1. ALTO: indice fuori misura di un bit o di una lista di valori, valore diverso e nessun messaggio
**Dove:** `lab/rtl-fpga/g1-g2/deposit_check.py`, `indexes()`, riga 185:
```
m = re.match(r'memoria (.+?): .*\(H6\)', x)
```
L'avviso alla prima scrittura (punto 1.3 (c) del piano) nasce solo dagli avvisi sulle **memorie** (H6). Lo stesso problema ha altre due forme, che `genera.py` conosce e scrive nel resoconto, ma che qui si saltano senza dire niente:
- `bit o pezzo scelto con un indice che può uscire` (viene dal sorgente, `genera.py` riga 874, e non arriva a `indexes()`);
- `array di N elementi letto con un indice ... (H6-ter)` (viene dal convertitore, ma la riga 185 non la riconosce).

**Controesempio A (`vbit.v`).** `c` conta da 0 a 7, quindi da solo il chip non esce mai:
```
reg [3:0] c; reg [7:0] v8;
c <= c >= 4'd7 ? 0 : c + 1; v8 <= {v8[6:0], v8[7]};
q <= key == 32'hC0DE1234 ? v8[c] : 1'b0;
```
`genera.py --top vbit --verilog vbit.v --backdoor --accetta-rapporto --senza-confronto` dice:
```
4 registers ... only to read: none; with a warning at the first write, an index can go out of its memory: 0
```
Il banco scrive `v8 = ff` e poi `c`, lontano dal fronte, con la chiave data:

| `c` scritto | ritorno delle scritture | `q` chip | `q` guscio | messaggi |
| --- | --- | --- | --- | --- |
| 3 (controprova) | fatte | 1 | 1 | 0 |
| 8 | fatte | **1** | **0** | 0 |
| 13 | fatte | **1** | **0** | 0 |

Il chip dà 1 sia con `--x-assign 0` sia con `--x-assign 1`: in Verilator non è un valore a caso.

**Controesempio B (`vsel.v`), senza chiave sull'uscita `y`.** `wire [7:0] tab [0:4]`, `assign y = tab[p]`, `p` conta da 0 a 4. Con `p = 5`, `6` o `7` scritto dal banco: chip `y` = 00 (`--x-assign 0`) o ff (`--x-assign 1`), guscio `y` = **14**, zero messaggi. Con `p = 3` e `4` sono uguali.

**Perché la prova a caso non lo vede:** in A serve la chiave di 32 bit; in B i due chip di confronto danno valori diversi, quindi quei bit non si confrontano mai.

**Quanto pesa.** Serve `--accetta-rapporto`, e il resoconto della generazione ha la riga: senza quell'opzione `genera.py` si ferma. Per lo standard il valore letto lì è X, quindi nessuno dei due è "quello giusto". Resta ALTO perché è la stessa situazione della regola (c), che per le memorie dà un avviso al banco, e l'obiettivo scritto è "mai un valore sbagliato in silenzio". Nei resoconti già pronti di PicoRV32 (1 e 2 FPGA) e del Rocket piccolo queste due forme non ci sono.

**Correzione consigliata (deciso da Claude, da rivedere):** dare l'avviso anche ai registri dietro un indice di queste due forme. Se non si sa quale registro è, dare l'avviso alla prima scrittura di qualsiasi registro del chip. Mettere `vbit.v` e `vsel.v` in `chips/rules/`, con una riga in `prova_rules.py` e un guasto in `prova_faults.py`.

## 2. MEDIO: `rifai_uvm.sh` senza `SRC` salta il Rocket, non lo dice ed esce con 0
**Dove:** `lab/rtl-fpga/uvm-registers/rifai_uvm.sh`, righe 30, 33 e 56 (`[ -z "$SRC" ] || random rocket ...`).

**Prova:** tutte le parti lanciate senza `SRC`, con un Python finto che riesce sempre:
```
random-pico1: exit 0 ...
random-pico2: exit 0 ...
part random exit 0
```
Nessuna riga con `rocket`, né a video né in `result.txt`, ed esito 0 in tutte le parti. La testata dice "all the tests" e "exit 1 if one fails". Il confronto sul Rocket piccolo è una delle prove che chiudono il lavoro (prova 1 dell'incarico): chi rifà tutto e dimentica `SRC` legge "tutto bene" senza averlo provato.

**Correzione consigliata (deciso da Claude, da rivedere):** senza `SRC`, scrivere in `result.txt` "rocket: NOT RUN" e uscire con 1 nelle parti `gen` e `random`, oppure chiedere un'opzione esplicita per saltarlo.

## 3. BASSO: un interruttore di prova rimasto nel codice vero
**Dove:** `lab/rtl-fpga/g1-g2/guscio_comune.cpp`, riga 357, `#ifndef FNXG_NO_REFRESH`. **Prova:** `grep -rn FNXG_NO_REFRESH lab/rtl-fpga` dà solo quella riga: nessuna prova lo usa più, perché `prova_faults.py` cambia il testo di una copia. Chi costruisse con quella macro avrebbe uscite vecchie dopo una scrittura, senza messaggio. **Correzione:** toglierlo, insieme all'opzione `-D` di `random_backdoor.py` se non serve ad altro.

## Specialisti
| Foglio | Esito |
| --- | --- |
| testing, testing-reliability, targeted (cancelli) | rilievo 2; al rilievo 1 mancano prova e guasto |
| reliability, cross-cutting | rilievo 1 |
| maintainability, simplification | rilievo 3 |
| security | niente: comandi passati come liste, nessuna chiave trovata nel diff |
| performance | niente di provato |
| api-contract | niente: senza `--backdoor` i file generati sono uguali |
| data-migration, design | non riguardano questo diff |
| state-machines | nessuna macchina di proposte o approvazioni nel diff |

Controllo dei cancelli (`gstack-gate-diff`): 9 righe segnalate, tutte guardate. Cinque sono `# noqa: E402` per l'ordine degli import, quattro sono commit con `[skip ci]`, che servono a non usare GitHub Actions. Nessuna spegne una prova. Controllo di precisione (`gstack-review-precision gate`): il rilievo 1 resta bloccante.

**Rispetto al piano:** il codice dei punti 1-6 c'è. Il punto 7 (P0, P1, `rifai_g12.sh`, revisori puliti) è ancora aperto, e non c'è ancora un documento dei risultati.

## Conto
CRITICO 0, ALTO 1, MEDIO 1, BASSO 1.

**Verdetto: NON PULITO.**
