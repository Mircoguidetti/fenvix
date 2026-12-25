# G4, revisore esterno, giro 4 (25/12/2026, commit 22069f0a)

## Verdetto: PULITO. 0 CRITICO, 0 ALTO, 2 MEDIO, 3 BASSO
Il risultato di G4 sui 3 chip regge. I due MEDI sono nella prova a caso di G3 (`fuzz_comb.py`, classe `race`) e vanno corretti **insieme**: correggere solo il primo apre un buco da ALTO, provato sotto. Oggi quel buco è chiuso solo perché la classe `race` è rotta e non scatta mai.

## Cosa ha verificato / cosa NON ha verificato
**Verificato (comandi eseguiti, file in `/tmp/rev55/ext`):**
- **Corse consegnate:** `chip`, `chip_sync` e `wrapper.cycles` hanno lo stesso sha256 fra loro nel piccolo (`ae686408…`) e nel grande (`9f4b42f3…`). `piccolo.txt` e `grande.txt` sono uguali a `r4-small.out` e `r4-big.out`; `pico.txt` è `prova_pico.txt` più P0 e P1.
- **Chip grande rifatto in Verilator** (solo il chip, non il guscio): file identico a `chip.cycles`. Poi ho fermato a metà ciclo un ingresso alla volta (rilievo 3).
- **P0** rilanciato sui 3 gusci consegnati: 0 errori, 0 funzioni sconosciute.
- **`prova_fnx.sh`:** exit 0. In più 4 chip con effetti fuori dal modulo o rari (rilievo 4).
- **Numeri:** 111/10.346 e 1.139/28.422 operazioni; 75 e 371 `assert`; ingressi 11+59 e 11+91 bit, 33 bit di `mem_r_bits_data`; `genera.py` circa 6 e 11 minuti, dagli orari dei file.
- **`#0`:** `verilator_zero_delay.sv` eseguito con 4 opzioni.
- **Classi della prova a caso:** gusci già fatti copiati, errori messi apposta, funzione `explained` del codice di adesso.

**NON verificato:** `prova_g4.sh` rifatto per intero (tempo usato per la domanda 5); quindi anche i gusci Rocket non rieseguiti da me; `prova_ingressi.py` rilanciato (letti codice e uscite); P1 rilanciato (letti script e uscite); `genera.py` sui Rocket e `prova_pico.sh` (vietati); i 440 semi su GitHub; i 300-650 MB e i 14 GB del limite 1; un simulatore diverso da Verilator. Non ho trovato una corsa vera, con il codice di adesso e un guscio giusto, che dia righe diverse: in 7 banchi con un ingresso cambiato con `=` al fronte l'esito è `same` (6) o `unstable` (1).

## Rilievi

### 1. MEDIO: la classe `race` non può scattare, e per quella classe `prova_classi.py` non prova niente
- **Causa:** `lab/rtl-fpga/g1-g2/fuzz_comb.py`, `late_clock`, mette `` `timescale 1ns/1ps ``. Il banco stampa con `%0t`, che senza `$timeformat` usa la precisione più fine: i tempi escono in ps, 1000 volte più grandi. `last_values(late) == last_values(wrap)` confronta anche il tempo, quindi è falso appena un'uscita cambia dopo il tempo 0. Il commento "($time rounds to 1 ns)" non basta: conta come lo stampa `%0t`.
- **Prova sui file degli autori** (`/tmp/g3/fw/classes193v0/run-late0.log`): `1000 change…`, `3000 change…`, `5000 edge…`; il fronte è a 5. Lo stesso in `classes334v0` e `classes522v0`.
- **Prova eseguita** (`late.py`): in 3 casi su 3 (i gusci con un errore apposta del rilievo 2) in cui alla fine di ogni istante i valori sono proprio quelli previsti, la classe è `WRONG`; dividendo per 1000 i soli tempi di `late` diventa `race`.
- **Effetto:** oggi è dalla parte sicura, non nasconde niente. Però: (a) un guscio giusto con una corsa vera uscirebbe `WRONG` nei 440 semi in coda (segue dal codice, un caso vero non l'ho trovato); (b) `prova_classi.py` dà "nessuno nascosto in `race`" perché la classe è irraggiungibile, non perché è giusta; (c) `RISULTATI-g4.md`, riga del giro 3, la presenta come la prova che la correzione dell'ALTO funziona.
- **Correzione minima:** stampare `late` in ns (per esempio `$timeformat(-9, 0)` nel banco di `late`; non provato), e far fallire `prova_classi.py` se non trova almeno una corsa vera classificata `race`. Farla insieme al rilievo 2.

### 2. MEDIO (ALTO se si corregge solo il rilievo 1): `race` non guarda i valori letti al fronte e non controlla che nel banco ci sia una corsa
- **Causa:** `fuzz_comb.py`, `explained` e `last_values`: si confronta solo l'ultima riga `change` di ogni istante. Le righe `edge` e `clock` non contano, e nessuno controlla che il banco cambi un ingresso con `=` al fronte.
- **Controesempio A** (seme 554, variante 2, banco senza `#0`): nel guscio i registri si aggiornano con `=` invece che con `<=`, l'errore classico di un guscio. Un banco che legge al fronte prende il valore nuovo:
```
early seed 554 v 2 -> present code: WRONG ; with the times put right: race ; edge lines that differ 21
   chip    25 edge 0a 0 0 6c 6c
   wrapper 25 edge 03 0 0 6c 6c
```
  Lo stesso con il seme 319, variante 1 (2 righe al fronte diverse).
- **Controesempio B** (seme 193, variante 0, ingressi cambiati solo a 1, 3 e 8 dopo ogni decina, quindi **nessuna corsa**): un bit di `o0` sbagliato a ogni fronte e giusto subito dopo:
```
glitch seed 193 v 0 -> present code: WRONG ; with the times put right: race ; edge lines that differ 54
```
- **`prova_classi.py` non lo vede:** i suoi errori dipendono dal valore di un registro e restano fino a fine istante. Nessuno sbaglia solo al fronte.
- **Correzione minima:** per dire `race` chiedere anche che ogni riga `edge` del guscio sia quella del chip o quella di `late` (non provato), e aggiungere a `prova_classi.py` questi due errori.
- **`order` e `unstable`:** non ho trovato un difetto che si nasconda. `order` chiede le stesse righe nell'istante, comprese quelle `edge`, e lo stesso ultimo valore; `unstable` chiede righe identiche a quelle del chip.

### 3. BASSO: "sempre per `mem_r_valid`" e "`mem_r_bits_id`… da soli non cambiano un'uscita, nemmeno nel chip" sono falsi in questa corsa
- **File:** `docs/rtl-fpga/g3-g4/RISULTATI-g4.md`, "Uscite che dipendono da ingressi dello stesso ciclo". La frase era vera nel giro 3; il banco è cambiato e la frase no.
- **Prova** (`big.py`, chip grande in Verilator, un ingresso fermo a metà ciclo):
```
mem_r_valid fermo:    23816 righe diverse; un'uscita cambia ancora in 1 ciclo (764), quando si capovolge solo `id`
mem_r_bits_id fermo:  20 righe diverse
mem_b_valid fermo: 0     mem_b_bits_id fermo: 0     tutti e 4 fermi: 23817
```
- Lo dice anche `risultati/grande.txt`, riga `input`: "change an output 1".
- **Effetto:** la prova è un po' più forte di come è raccontata: un errore a metà ciclo su `mem_r_bits_id` si vedrebbe.
- **Correzione:** "in 23.816 cicli per `mem_r_valid`, in 1 per `mem_r_bits_id`"; lasciare fra i non visti solo `mem_b_valid` e `mem_b_bits_id`.

### 4. BASSO: `$printtimescale` passa ancora in silenzio con `--fnx`
- **Causa:** `lab/rtl-fpga/g1-g2/genera.py`, elenco `EFFECTS`.
- **Prova:** chip con `if (x == 5) $printtimescale;`: `genera.py` esce 0 e scrive "niente che vada diverso"; il chip in Verilator stampa `Time scale of four is 1ps / 1ps`. Una funzione DPI o un `$display` in un package, e un `import` fuori dai moduli, invece fermano: giusto.
- **Correzione:** aggiungere quel nodo a `EFFECTS`. I Rocket non sono toccati.

### 5. BASSO: `--rapporto` con un file che manca o non è JSON ora dà un traceback (difetto nuovo della correzione)
- **Causa:** `genera.py`, `main`: `report = json.load(open(a.rapporto))` è stato spostato fuori dal `try` che trasforma gli errori in un messaggio.
- **Prova:** `--rapporto missing.json` finisce con `FileNotFoundError: [Errno 2]…`, `--rapporto nj.json` con `json.decoder.JSONDecodeError…`.
- **Correzione:** un `try` intorno a quella riga, con `ap.error`.

## Risposte alle domande
1. **La prova è abbastanza forte?** Sì. File vecchi cancellati, codici d'uscita controllati, più di 20.000 righe e valore del programma giusto 2 volte obbligatori, errori apposta trovati. Quello che non vede è scritto nel limite 6.
2. **P0 e P1 sono quelli del piano?** Sì. P1 prova prima la libreria buona e quella cattiva. Il modulo in cima e `FNX_OTHER_SIMULATOR` sono scritti nei risultati e nella consegna, con quello che si perde.
3. **Numeri e frasi di `RISULTATI-g4.md`?** Veri quelli controllati, tranne il rilievo 3 e la frase su `prova_classi.py` (rilievo 1).
4. **Correzioni del giro 3?**

| Rilievo del giro 3 | Stato |
|---|---|
| ALTO, classe `race` | Non nasconde più niente, ma perché non scatta mai (rilievi 1 e 2) |
| `order` senza valore finale | Corretto |
| Ingressi bit per bit | Corretto; il codice di `prova_ingressi.py` è giusto e i numeri sono riportati come sono |
| `burst` | Corretto: INCR, FIXED e WRAP |
| `$writememh`, DPI, rapporto vuoto | Corretto; restano i rilievi 4 e 5 |
| 371 `assert`, tempi, bit 5 di `mmio_ar_bits_addr`, `gen/` rifatto senza motivo | Corretto (`gen/`: solo letto nel codice) |

5. **Un difetto può nascondersi nelle classi?** Con il codice di adesso non ne ho trovati. Con la sola correzione dei tempi sì, in `race` (rilievo 2). **`#0`:** il motivo è vero ed è raccontato com'è. Con il solo chip `y` resta vecchio (`3 a 4 b 5 y e z 0STALE`), con `--public-flat-rw` è giusto; anche `-fno-gate` e `-fno-dfg` restano indietro. La riga "non ancora finita" e i limiti 1, 2 e 8 non risultano falsi; il limite 1 non l'ho riprodotto da capo.
6. **Le due consegne?** Vere. Una sola imprecisione: `g3-g4/CONSEGNA.md` dice che i comandi sono "in fondo a `RISULTATI-g3.md`", ma lì sono nella tabella delle prove.
