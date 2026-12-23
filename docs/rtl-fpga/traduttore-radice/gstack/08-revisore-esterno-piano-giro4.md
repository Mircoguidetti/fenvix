# Revisore esterno, giro 4 del piano "radice" (23/12/2026)

**Verdetto: NON pulito.** 1 critico, 1 alto, 2 medi, 1 basso, tutti provati. La strada regge: 24 dei 26 file delle
forme danno 0 differenze con la mia versione scritta secondo la sezione 3 (gli altri 2 sono i nomi doppi, già previsti
dal passo 6). Vanno cambiati un passo di circt, il passo 1 su `full_case` e tre righe del criterio.

Come ho lavorato: ho riscritto la sonda seguendo la sezione 3 (giri di `llhd-deseq`, segno su ogni registro, tabella
dei versi letta dal formato del passo 2, controllo finale, niente `llhd-deseq` in `PASSI_CIRCT_OPT`), in
`/tmp/rev_g4_est/r3/`. Confronto con Verilator sui file originali, modi v2 e v0 (`corri.py`): circa 50 moduli miei (2
semi, 300 tick) e i 26 file (25 con 1 seme e 100 tick, uno con 2 semi e 200). I chip in `/tmp/pub` li ho solo letti
come testo, mai convertiti. Non ho letto gli altri rapporti di `traduttore-radice/gstack/` né `/tmp/rev_*` altrui.

### 1. CRITICO: una memoria con reset asincrono perde il reset, in silenzio (passo 4)
Il piano fa "gli stessi passi che circt-verilog fa da solo". Uno è `seq-reg-of-vec-to-mem`: quando una memoria ha una
scrittura e una lettura la trasforma in `seq.firmem` e **butta via reset e valore iniziale**, senza messaggio.
- Prova sul passo da solo: `circt-opt --seq-reg-of-vec-to-mem /tmp/rev_g4_est/p1.mlir`. Entra `seq.firreg ... reset
  async %rst, %z preset 16909060`, esce `seq.firmem` senza reset e senza preset.
- Prova intera, `t/mra1.sv` (`if (!rst_n) m <= '{default:'0}; else if (we) m[a] <= d;`): `DIFFERENZA tick attivo 0:
  memoria m[2] diversa: interprete 0x5b, verilator 0x0`. Uguale con `t/mra3.v` (Verilog semplice, `m[0] <= 0; m[1] <=
  0;`) e `t/memrsta.sv` (reset attivo alto, valori 1-4: uscita 0xbb invece di 0x1). 4 corse su 4 diverse per file.
- Succede con la mia versione, con la sonda `/tmp/p` **e con il convertitore di oggi**: è una 16ª forma silenziosa, ed
  è nel convertitore in uso.
- Il "controllo finale" del passo 4d non la vede: guarda i registri, e nel testo finale non ce n'è più nessuno. Anche
  il controllo di oggi ("registro-array con reset asincrono: non supportato") arriva troppo tardi. La sezione 4 non la
  nomina, e un solo modulo pubblico così fa fallire 5.3, che conta anche gli errori di circt.
- **Correzione:** togliere `seq-reg-of-vec-to-mem` dai passi. Provato (`r3nofm/`): i 3 file si fermano con "registro-array
  con reset asincrono: non supportato", e 5 memorie giuste (`memz`, `m2w`, `mbyte`, `mnp2`, `mclk`) passano ancora con 0
  differenze. Mettere i 3 file in `casi/aperte/`, estendere il controllo finale ("nessuna `seq.firmem` che non viene da
  un registro segnato, senza reset e con valore 0") e rifare la famiglia `firmem` di 5.2. Dire a Mirco che oggi il
  convertitore del ramo sbaglia questa forma.

### 2. ALTO: 5.1 è falso per un file giusto (sezione 5)
"I registri non confrontati [...] In 5.1 non ne è ammesso nessuno". In `pm_cr_d6` il registro `u.k` parte da 0, il reset
lo mette a 0 e poi tiene se stesso: vale sempre 0, circt lo sostituisce con la costante 0 e non è più nel `.fnx`.
- Prova: `mancanti.py` su 26 file: 25 senza registri persi, `pm_cr_d6` perde `('b','k')`. `pm_cr_d6_reg.py`: registri
  `['k']`, uscita `o1` = `const 0`. I valori sono giusti (0 differenze), ma `u.k` c'è in Verilator e non è confrontato.
- Alla lettera 27 su 27 non si raggiunge, quindi "Non riesce: 5.1 falso, si passa alla sezione 7".
- Stesso difetto in 5.3: "un registro da cui un'uscita dipende e che manca nel `.fnx` conta come *diverso*".
  `t/spento.sv` (registro usato solo con un parametro spento) e `t/cost1.sv` (registro mai scritto) danno 0 differenze
  e il registro manca: sarebbero *diversi* con tutti i valori giusti.
- **Correzione:** terzo motivo ammesso, "sostituito da una costante", con la prova: il banco legge quel registro in
  Verilator a ogni tick e controlla che valga sempre quella costante (il valore iniziale). Se cambia una volta, è
  *diverso*. Così il controllo diventa più forte, non più debole.

### 3. MEDIO: il controllo dei guasti sui 10 moduli può fallire con qualunque ingresso (5.3)
"Almeno 5 su 10 devono dare *diverso*, se no gli ingressi non bastano e si cambiano". Se i valori iniziali e di reset
sono tutti 0, il guasto 2 (tolto il valore) lascia 0 lo stesso, e il guasto 3 (verso invertito) dà lo stesso valore.
- Prova: `GUASTO=2` e `GUASTO=3` su `t/g_axis.sv` (reset sincrono, iniziali 0) e `t/g_aes.sv` (`negedge reset_n`, reset a
  0): 0 differenze in 6 corse su 6 da 1000 tick, per tutti e due i guasti. Nella mia versione il verso si usa solo se
  il filo è negato, come nel `Convertitore2` di oggi: un guasto 3 che scambia anche i clock diretti si vedrebbe.
- Quanto pesa (conto approssimato sui testi, `conta_moduli.py`): su 407 moduli con valore iniziale o reset asincrono,
  205 scrivono solo 0; 114 hanno almeno un numero diverso da 0. La scelta è "i primi 10 in ordine di nome".
- **Correzione:** scegliere i primi 10 che hanno un valore iniziale o di reset asincrono **diverso da 0** (guasto 2: un
  iniziale diverso da 0; guasto 3: un reset asincrono con valore diverso dall'iniziale), con un conto separato per guasto.

### 4. MEDIO: `full_case` tenuto dà un valore sbagliato, e il criterio lo conta come *diverso* (passo 1)
Il passo 1 dice che, se senza attributo circt si ferma, l'attributo si tiene e si avvisa. Il limite del committente è
"passano con i valori giusti" e 5.3 chiede 0 *diversi*.
- Prova: `t/fc.v` (`always @* (* parallel_case, full_case *) case (1'b1) s[0]: ...; s[1]: ...; s[2]: ...;`). Senza
  attributo si ferma (`t/fcs.v`), con l'attributo `DIFFERENZA tick attivo 5: uscita o: interprete 0x5, verilator 0x9`.
- **Correzione:** di norma fermarsi, come per gli altri latch della sezione 4. Tenere l'attributo solo con una scelta
  esplicita (serve a PicoRV32), e scrivere in 5.3 come si conta un caso con l'avviso.

### 5. BASSO: i moduli con più di 4.096 parole non possono mai "passare" (5.3)
Con una porta di scrittura, 200 tick e 2 semi si scrivono al massimo 400 parole su oltre 4.096, meno del 10%: la regola
"almeno metà dei bit di stato cambia" li mette sempre in "poco provato". Correzione: contare la metà sui registri e,
per le memorie, chiedere un numero minimo di parole scritte e rilette.

## Provato e a posto
- Verso dal circuito: due inversioni, reset negato passato da una porta, stesso modulo con reset diretto e negato
  (`a/q.sv`, `t/sm2.sv`): 0 differenze.
- `unique case`, `priority case`, `unique if`, enum, `bit`, `x` nel codice, funzioni nei valori iniziali: 0 differenze.
- `initial` che legge un altro registro o una porta, `initial` a pezzi, `iff`, `$stop`, `$error`: si fermano.
- Dove gira (sezione 6): la scelta "tutto qui" è giusta e le voci chieste ci sono; non ho rimisurato i tempi.

## Domande aperte (non sono rilievi)
- `mini_femtorv32.v` di learn-fpga (riga 241) ha un `case` combinatorio con `full_case` senza `default`: non so se
  cambia un'uscita. Lo decide 5.3 B, se la cartella `Attic` entra.
- Quanti moduli pubblici hanno una memoria con reset asincrono, una scrittura e una lettura: lo dice 5.3.
