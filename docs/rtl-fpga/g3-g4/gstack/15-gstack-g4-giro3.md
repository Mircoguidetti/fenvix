# G4, terzo giro: gstack `review` completa, tutti gli specialisti (commit 386db497)

PR type: mixed (codice Python/SystemVerilog, script, documenti)

## Verdetto: NON PULITO. 0 CRITICO, 1 ALTO, 1 MEDIO, 4 BASSO
**Il risultato di G4 regge:** sui 3 chip il guscio dà le uscite del chip, P0 e P1 passano. L'ALTO non è in G4: è nella prova a caso `fuzz_comb.py`. La classe nuova `race` può contenere un guscio davvero sbagliato, e la prova esce lo stesso con 0. Oggi non nasconde niente nei 3 casi `race` che ho rifatto.

## Cosa ha verificato / cosa NON ha verificato
**Verificato, con comandi eseguiti da me:**
- `chip.cycles`, `chip_sync.cycles` e `wrapper.cycles` di r3-small hanno lo stesso sha256 (`37e78252…`), e così quelli di r3-big (`eec51072…`). Le copie in `risultati/piccolo.txt` e `grande.txt` sono uguali agli originali.
- **Il vettore del banco ha tutte le uscite**, con la larghezza giusta: 37 su 37 nel piccolo (288 bit), 63 su 63 nel grande (488 bit). Confronto fatto con le porte di `chip.sv`.
- **PicoRV32:** la corsa consegnata (02:50-03:03) è di prima dell'ultima modifica a `genera.py`. Ho rifatto il guscio con il codice di adesso, `--senza-confronto`. Il `.cpp` e il `.fnxm` sono identici. Il `.sv` cambia solo in due righe di commento e nel percorso del `.fnxm`. La corsa vale ancora.
- `prova_fnx.sh`: 4 `ok`, exit 0.
- 14 chip piccoli con altri effetti, dati con `--fnx --rapporto` (B1); 2 di questi anche con il solo `--verilog`.
- Ingressi dei Rocket un **bit** alla volta, sul piccolo: 293 bit, 586 corse (M1).
- I 3 casi `race` di `/tmp/g3/fz` rifatti, e 256 varianti di un errore messo nel guscio del seme 193 (A1).

**NON verificato:**
- Non ho rifatto `prova_g4.sh` per intero sulla copia di r3-small: ho usato il tempo per A1 e M1. I due giri prima l'avevano rifatto.
- Bit per bit sul Rocket grande.
- Un guscio in un simulatore diverso da Verilator.
- Perché nel seme 193 il chip in Verilator aggiorna `o2` 2 unità dopo il cambio degli ingressi (A1, nota).
- I numeri del limite 1 (300-650 MB, 14 GB) e i tempi di `genera.py` su PicoRV32.

## Risposte alle 5 domande
1. **La prova è abbastanza forte?** Sì per le uscite: ci sono tutte, con la larghezza giusta. I file vecchi si cancellano, i codici d'uscita si controllano, il numero di righe e il valore del programma sono obbligatori. Sugli ingressi il limite scritto è più piccolo di quello vero (M1).
2. **P0 e P1 sono quelli del piano?** Sì. P1 prova prima la libreria buona e quella cattiva. Il modulo in cima e `FNX_OTHER_SIMULATOR` sono scritti nei risultati e nella consegna, con quello che si perde.
3. **Numeri di RISULTATI-g4.md:** cicli, righe diverse, bit fissi, operazioni e ingressi corrispondono alle corse. Fanno eccezione B2 e B3.
4. **Correzioni del secondo giro:**

| Rilievo del giro 2 | Stato |
|---|---|
| `assert` persi in silenzio (ALTO) | corretto per `assert`, `$fatal`, `$display`, `$monitor`, `$fwrite`, `$system`, `final`; resta B1 |
| ingressi fissi | corretto; resta M1 |
| righe di cache del grande | corretto: `mem_aw_bits_len` cambia nei 3 bit bassi, quindi ci sono scritture lunghe |
| guscio vecchio riusato | corretto con `made-from` |
| consegna di G1-G2, macro nella consegna di G4 | corretti |

   Con il solo `--verilog` non ho trovato difetti nuovi: `effects()` non entra nel rapporto, e per PicoRV32 il guscio è lo stesso. `prova_ingressi.py` è giusto, e i suoi risultati sono riportati come sono.
5. **`order` e `race` possono nascondere un difetto vero?** `race` sì, provato (A1). `order` confronta le stesse righe riordinate dentro un istante; con l'errore provato qui non ha nascosto niente (0 su 256).

## Rilievi

### A1. ALTO: la classe `race` accetta gusci sbagliati, e la sua "prova sul caso stesso" usa un banco diverso
**File:** `lab/rtl-fpga/g1-g2/fuzz_comb.py`, righe 342-346 (causa), 252-254 e 286 (costanti), 16-19 (frase falsa). `race` non fa fallire la prova: `fuzz_env.py`, riga 513.

**Prova 1: il banco non è lo stesso.** `bench()` prende le costanti da `c.constant()`, che usa il generatore del chip. La seconda chiamata (`safe=True`) trova quel generatore già avanzato. Succede in tutti e 3 i casi `race` che ho guardato (`diff tbN.sv safeN.sv`):
```
s203 v1  <  assign i1 = o3 ^ 64'h30c3ef40906a7906;     >  assign i1 = o3 ^ 64'h4025ae2e2d503b7c;
s193 v1  <  reg [3:130] i0 = 128'hc808c1d6…;           >  reg [3:130] i0 = 128'h1;
s337 v0  <  initial i2 = 4'h0;                         >  initial i2 = 4'hb;
```
**Prova 2: un guscio sbagliato diventa `race`.** Seme 193, variante 0, che senza errore è `same`. Nel guscio ho capovolto il bit 0 di `fnx_n_316` (l'uscita `o2`) solo quando `fnx_r_4[7:0] == N`, con N da 0 a 255. Poi ho rifatto la classificazione delle righe 335-348 (`hide2.py`):
```
{'same': 205, 'WRONG': 42, 'race': 9,  di questi, con lo stesso banco davvero: nessuna differenza: 9}
```
L'errore si vede in 51 casi, e in 9 (18%) la classe è `race`. **Correggere solo le costanti non basta:** con lo stesso banco quei 9 restano nascosti. Con `<=` i registri prendono altri valori, e l'errore non capita più.

**Perché ALTO:** la prova può uscire con 0 con un guscio sbagliato. Un errore che capita spesso darebbe anche `WRONG` in altri semi; uno raro no. Il risultato di G4 sui 3 chip non dipende da questa prova, e la sua riga in RISULTATI-g3.md non è ancora scritta.

**I casi di oggi:** ho rifatto s193 v1, s203 v1 e s337 v0 con lo stesso banco davvero. Restano `race`, quindi per ora non c'è un difetto nascosto.

**Nota:** in s193 v1 la prima differenza è al tempo 23, dove non c'è nessun fronte: il guscio cambia `o2` a 23, il chip a 25. In s203 v1 è al tempo 20, un fronte di discesa. Il limite 1 di RISULTATI-g3.md parla solo di differenze al fronte.

**Correzione più piccola:**
1. Salvare lo stato di `c.r` prima di `bench()` e rimetterlo prima della versione `safe`.
2. Mettere `race` fra le classi da guardare, che danno uscita 1, finché ogni caso non è spiegato dal chip da solo. Per esempio: il chip con gli ingressi del fronte ritardati o anticipati dà le righe del guscio, come già si fa per `unstable`.
3. Correggere le righe 16-19.

### M1. MEDIO: "31 ingressi su 39 si vedono" conta le porte intere; altri 58 bit su 293, non scritti, possono restare fissi a 0 e la prova passa
**File:** `docs/rtl-fpga/g3-g4/RISULTATI-g4.md`, "Quali ingressi guarda la prova" e limite 6; `lab/rtl-fpga/g4/prova_ingressi.py`, riga 25 (taglia la porta intera).

**Prova:** stesso chip e stesso banco del piccolo, un bit alla volta (`bits.py`, `bits.out`):
```
293 bits; not seen at 0: 71   not seen at 1: 17   in neither: 13
('front_aw_bits_addr', 0) [11..28]
('front_ar_bits_addr', 0) [0..5, 11, 13, 14, 15, 17..25, 28]
('front_aw_bits_len', 0) [2..7]   ('front_ar_bits_len', 0) [2..7]   ('front_aw/ar_bits_size', 0) [2]
('mmio_b_bits_id', 0) [2, 3]   ('mmio_r_bits_id', 0) [2, 3]   ('mmio_b/r_bits_resp', 0) [0]
```
In tutto 75 bit non si vedono in almeno uno dei due modi. 17 sono quelli già scritti nel limite 6 (interruzioni, `burst`, `lock`, `qos`, `front_w_bits_last`). Gli altri 58 non sono scritti.

Per esempio, un guscio con 18 bit di `front_aw_bits_addr` fissi a 0 passa. Il documento conta quella porta fra le 31 viste.

**Perché non ALTO:** il collegamento è generato porta per porta dallo stesso codice provato a caso su PicoRV32, e il `.sv` passa gli ingressi interi al motore.

**Correzione:** scrivere nel limite 6 il conto per bit, oppure far tagliare a `prova_ingressi.py` un bit alla volta. Sul piccolo sono 586 corse di circa 0,2 secondi.

### B1. BASSO: `$writememh` e un rapporto vuoto passano senza una parola con `--fnx`
**File:** `lab/rtl-fpga/g1-g2/genera.py`, riga 827 (`EFFECTS`) e righe 1167-1174.

**Prova:** chip con `if (x==5) $writememh("o.hex", mm);`, dato con `--fnx --verilog --rapporto`. Exit 0, e il resoconto dice "niente che vada diverso": il file che il chip scrive non c'è più. Lo stesso chip con il solo `--verilog` si ferma. Passano allo stesso modo `$stacktrace`, `$timeformat`, `$monitoroff` e `$fseek`. Il commento sopra `EFFECTS` promette "print, stop, or write outside". Inoltre `--rapporto` con dentro `{}` è accettato come rapporto letto e pulito.

**Correzione:** aggiungere ad `EFFECTS` i nodi di queste istruzioni, e fermarsi se nel rapporto mancano `scartate` o `avvisi`.

### B2. BASSO: gli `assert` del Rocket grande sono 371, non 370
**File:** RISULTATI-g4.md, limite 7; `g3-g4/CONSEGNA.md`, riga 9; `g4/fnx_da_firrtl.py`, riga 6.

**Prova:** la somma dei `DISPLAY xN` e quella degli `STOP xN` nel resoconto di r3-big danno 371 e 371. In `src/chip.sv` le istruzioni `assert` sono 371: 370 con un'etichetta e una con l'etichetta sulla riga sopra. Nel piccolo sono 75, giusto.

**Correzione:** scrivere 371 nei tre posti.

### B3. BASSO: alcuni tempi non sono quelli delle corse consegnate
**File:** RISULTATI-g4.md, limiti 1 e 5; `g3-g4/CONSEGNA.md`, punto 4.

**Prova:** dagli orari dei file di r3, `genera.py` ha impiegato 8,0 minuti sul piccolo (03:46:04-03:54:05) e 12,9 sul grande (03:46:13-03:59:08). Il documento dice 6,5 e 15. La conversione dal FIRRTL ha impiegato circa 11 e 18 secondi; il documento dice 15 e 22, cioè i `real` di una corsa vecchia che nei file consegnati non ci sono più.

**Correzione:** mettere i tempi di r3, o scrivere da quale corsa vengono.

### B4. BASSO: fra i bit fissi non ci sono solo "bit alti di indirizzi"
**File:** RISULTATI-g4.md, limite 6.

**Prova:** la maschera di `mmio_ar_bits_addr`, uguale nei due chip, è `0011111111111111111100000100000`: non cambia mai nemmeno il bit 5.

**Correzione:** aggiungere "e il bit 5 di `mmio_ar_bits_addr`".

## Liste di gstack
- **Gate edits:** le classi `order` e `race` spostano righe che prima erano `WRONG` in classi che non fanno fallire la prova. È un controllo allentato (RH-15); la sua giustificazione, "proven on the case itself", non regge per `race` (A1). `--accetta-rapporto` in `prova_g4.sh` è scritto e spiegato.
- **Testing, cross-cutting, reliability:** A1, M1, B1.
- **Maintainability:** B2, B3, B4.
- **Security, performance, simplification, targeted:** niente di provato.
- **Non applicabili:** API, migrazioni, design, macchine a stati, SQL, LLM.
- **Edge-case audit:** fatto da me, in linea. Nessun altro agente lanciato, nessuna modifica al codice.

File delle prove in `/tmp/rev54/gstack`: `hide.py`, `hide2.py`, `bits.py`, `bits.out`, `eff/`, `fnx/`, `pico/`.
