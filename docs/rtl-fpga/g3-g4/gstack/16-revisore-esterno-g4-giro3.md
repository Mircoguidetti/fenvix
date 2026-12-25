# G4, revisore esterno, giro 3 (25/12/2026, commit 386db497)

## Verdetto: NON PULITO. 0 CRITICO, 1 ALTO, 2 MEDIO, 3 BASSO
Il risultato di G4 è vero: sul Rocket piccolo l'ho rifatto e regge anche con un banco che manda burst FIXED. L'ALTO non è in G4: è nella classe nuova `race` di `fuzz_comb.py` (domanda 5), che può nascondere un guscio sbagliato.

## Cosa ha verificato / cosa NON ha verificato
**Verificato (comandi eseguiti, file in `/tmp/rev54/ext`):**
- **Rocket piccolo rifatto** con `prova_g4.sh` su una copia di `r3-small` (`s.out`): exit 0. I 6 file `.cycles` sono identici a quelli consegnati, e lo sono anche i numeri di `prova_ingressi.py` (31 su 39).
- **Banco con burst FIXED o INCR a caso** (`t/b/tb.sv`): chip con gli `assert` attivi e guscio danno file identici, 21.533 cicli, programma giusto 2 volte.
- **Chip grande, un ingresso alla volta fermo a metà ciclo** (`t/bigp.py`): `mem_r_valid` 23.681 righe diverse; `mem_r_bits_id`, `mem_b_valid`, `mem_b_bits_id` 0. La frase del documento è vera.
- **Copie in `risultati/`:** `piccolo.txt` e `grande.txt` uguali alle uscite delle corse; `pico.txt` è `prova_pico.txt` più P0 e P1. Giusti anche 111/10.346 e 1.139/28.422 operazioni, 72/288 e 127/488 bit fermi, 75 e 370 `assert`.
- **Il guscio piccolo consegnato viene dal codice finale:** il suo `gen.made-from` si ottiene uguale dai file di oggi, tranne `fuzz_comb.py`, cambiato alle 04:01 (non entra nel guscio).
- **`prova_fnx.sh`:** exit 0. **`effects()`:** provata su 27 chip piccoli (rilievo 2).
- **Casi veri `race` e `order`:** per i semi 193 v1, 203 v1, 337 v0 ho rifatto il banco con le stesse costanti e solo `<=` al fronte: chip e guscio uguali, quindi sono davvero corse. Nei 5 casi `order` visti (334, 514, 516, 280 due volte) l'ultimo valore di ogni istante è uguale.

**NON verificato:** `genera.py` sui Rocket e `prova_pico.sh` (vietati); il guscio grande rieseguito (letti i file); il guscio di PicoRV32 rifatto con il `genera.py` finale (la mia prova è scaduta a 280 s; `pico2` è di prima dell'ultima modifica, che dal diff agisce solo con `--fnx`); il seme 250 v1 (scaduto); P0 rifatto a mano fuori dallo script; un simulatore diverso da Verilator; i tempi di `genera.py`. Per un mio errore di partenza `genera.py` è partito circa 30 secondi sul Rocket piccolo; l'ho fermato e ho rifatto la copia.

## Rilievi

### 1. ALTO: la classe `race` può nascondere un guscio sbagliato, perché il banco "sicuro" non è lo stesso banco
- **Causa:** `lab/rtl-fpga/g1-g2/fuzz_comb.py`, riga 342, chiama `bench(c, seed, v, safe=True)` una seconda volta. `bench` prende le costanti da `c.constant` (riga 96), che usa il generatore del chip `self.r`, già andato avanti. Cambiano quindi i valori iniziali degli ingressi, la costante del filo uscita-ingresso e quella del `force`.
- **Prova sui file consegnati** (`diff s193/tb1.sv s193/safe1.sv`):
```
<   reg [3:130] i0 = 128'hc808c1d622ad0017b7117e17f7735b93;    >   reg [3:130] i0 = 128'h1;
<   reg signed [31:0] i3 = 32'hffffffff;                       >   reg signed [31:0] i3 = 32'h735e7049;
```
  Lo stesso in s203 (`o3 ^ 64'h30c3...` contro `o3 ^ 64'h4025...`) e s337.
- **Controesempio** (`t/go.py`, `t/mut/genera.py`): guscio consegnato del seme 193 con un errore messo apposta, un bit di `o1` sbagliato quando `i3` è tutto a 1 (un valore che `constant` sceglie apposta). La vera `one_seed` risponde:
```
(193, 1, 'race', 'chip: 0 change ...fd 0 0000... wrapper: 0 change ...fd 1 0000... (with <= at the edge: same)')
```
  Il valore è sbagliato al tempo 0, dove non c'è nessun fronte, e il caso finisce fra quelli spiegati. Con le stesse costanti e solo `<=` al fronte (`t/true_mut.py`) la differenza resta: `193 1 true ok ok DIFFER None`, cioè WRONG.
- **Frase falsa:** righe 15-19, "both proven on the case itself" e "the same bench, with `<=` in those instants only".
- **Effetto in più:** quando la classe scatta, anche i banchi delle varianti dopo cambiano, quindi un seme non si rifà uguale.
- **Correzione minima:** in `bench`, prendere le costanti da `r` (il generatore del banco) invece che da `c.r`; oppure salvare `c.r.getstate()` prima della prima chiamata e rimetterlo prima della seconda. Poi rifare i semi già fatti: con le stesse costanti tre casi `race` su tre restano spiegati.

### 2. MEDIO: `effects()` non vede le chiamate DPI, `$writememh` e `cover`, ma il documento dice "tutto quello che stampa o ferma"
- **Prova:** chip `four` con `import "DPI-C" ... hook` chiamata al fronte, e poi con `$writememh`; `genera.py --fnx --verilog --rapporto` con un rapporto vuoto, come fa `prova_fnx.sh`:
```
dpitask exit 0    rapporto del convertitore: letto (...); niente che vada diverso
writemem exit 0   rapporto del convertitore: letto (...); niente che vada diverso
```
  Con il solo `--verilog` tutti e due si fermano. Anche `cover property` dà `EFFECTS []`.
- **Causa:** `lab/rtl-fpga/g1-g2/genera.py`, riga 827, elenco `EFFECTS`. Frase inesatta: `RISULTATI-g4.md`, limite 7, "conta nel Verilog tutto quello che stampa o ferma". Una funzione DPI può stampare o fermare.
- **Perché non ALTO:** i Rocket hanno solo `assert`, tutti contati (75 e 370). Serve inoltre un rapporto che non nomini la chiamata.
- **Correzione minima:** aggiungere a `EFFECTS` i nodi di `$writemem` e delle funzioni importate, con due casi in `prova_fnx.sh`; oppure scrivere nel limite 7 che cosa non è contato.

### 3. MEDIO: "`burst` ha un solo valore legale per il chip" è falso
- **Prova nel sorgente:** `Fragmenter.scala`, righe 100-114, tratta BURST_FIXED e BURST_WRAP; nel Verilog del piccolo, `chip.sv` righe 6923 e 7041 (`burst == 2'h0`, `burst == 2'h2`).
- **Prova eseguita:** con `burst` a caso fra FIXED e INCR nessun `assert` del chip scatta e il programma è giusto 2 volte.
- **Effetto:** il limite 6 di `RISULTATI-g4.md` presenta come impossibile un buco che è del banco. Il commento "the bursts legal (INCR)" di `tb_rocket.sv` è giusto, la frase del documento no.
- **Correzione minima:** scrivere "il banco usa solo INCR; il chip accetta anche FIXED e WRAP, non provati". Meglio: `front_a[wr]_bits_burst = {1'b0, attributes[n]}` nel banco (riga 133). L'ho provato sul piccolo e il guscio resta uguale.

### 4. BASSO: `gen/` si rifà anche quando cambia un file che non c'entra con il guscio
- **Prova:** copiata `r3-small` senza toccarla e lanciato lo script: `gen/: made now`, e `genera.py` parte (6-15 minuti). L'impronta salvata è `d35f8dea...`, quella di oggi `cf5e14b4...`. Rimettendo `fuzz_comb.py` di `c124da5e` torna `d35f8dea...`.
- **Causa:** `lab/rtl-fpga/g4/prova_g4.sh`, riga 41, `"$G"/*.py` prende anche le prove a caso. È dalla parte sicura: non dà mai un "uguale" falso.
- **Correzione minima:** elencare i file usati da `genera.py`, o togliere `fuzz_*.py` e le prove.

### 5. BASSO: la classe `order` non guarda il valore finale dell'istante
- **Prova:** `instants('15 change 1\n15 change 0') == instants('15 change 0\n15 change 1')` dà `True`: il chip finisce a 0, il guscio a 1.
- **Causa:** `fuzz_comb.py`, righe 292-302. Di solito la riga del fronte dopo lo mostrerebbe, e nei 5 casi veri il valore finale è uguale.
- **Correzione minima:** chiedere anche che l'ultima riga `change` di ogni istante sia la stessa.

### 6. BASSO: fra i bit fermi c'è anche il bit 5 di `mmio_ar_bits_addr`, che il limite 6 non nomina
- **Prova:** maschera finale di `piccolo.txt` e `grande.txt` decodificata nell'ordine di `MEMORY_OUTPUTS`: in tutti e due `mmio_ar_addr 0011111111111111111100000100000`. Non è un bit alto. Un guscio con quel bit fisso a 0 passerebbe.
- **Causa:** `tb_rocket.sv`, riga `default: ar_addr <= 32'h60000000 + 64 * ...`: indirizzi multipli di 64 e al massimo 4 parole, quindi mai oltre 32 byte. `RISULTATI-g4.md`, limite 6, dice solo "bit alti di indirizzi".
- **Correzione minima:** `32 * ($random(s) & 63)` in quella riga (non provato), oppure nominare il bit nel limite 6.

## Rilievi del giro 2: stato
| Rilievo | Stato |
|---|---|
| ALTO, `assert` persi in silenzio | Corretto per i Rocket e per `assert`, stampe e fermate; `prova_fnx.sh` passa. Resta il rilievo 2 |
| Ingressi fermi, interruzioni | Corretto: il banco li muove e il buco rimasto è scritto. Una motivazione è sbagliata (rilievo 3) |
| Rocket grande senza righe di cache | Corretto: `mem_w_bits_last` non è più fra i bit fermi (maschera decodificata) |
| Guscio vecchio riusato | Corretto, anche troppo prudente (rilievo 4) |
| `CONSEGNA-chiusura.md`, "Unico caso" | Corretto |
| `g3-g4/CONSEGNA.md`, costo della macro | Corretto |
| 3 minuti di PicoRV32 | Corretto |

Chip dato con il solo `--verilog`: dal diff le righe di `effects()` si usano solo con `--fnx`; nessun difetto nuovo trovato.

## Risposte alle domande
1. **La prova è abbastanza forte?** Sì: uscite nel vettore, codici d'uscita, file vecchi ed errori apposta funzionano.
2. **P0 e P1 sono quelli del piano?** Sì, e macro e modulo in cima sono scritti nei risultati.
3. **Numeri e frasi?** Veri quelli controllati; una frase falsa (rilievo 3), una troppo larga (rilievo 2) e un elenco non completo (rilievo 6).
4. **Correzioni del giro 2?** Fatte. `prova_ingressi.py` è giusto e i suoi numeri sono riportati come sono. Le due consegne sono vere.
5. **`order` e `race` possono nascondere un difetto?** `race` sì, dimostrato (rilievo 1). `order` in teoria (rilievo 5).
