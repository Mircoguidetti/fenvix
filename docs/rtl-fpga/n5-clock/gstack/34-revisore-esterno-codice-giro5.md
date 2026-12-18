# N5 — revisore esterno del codice, giro 5 (18/12/2026)

## Chi sono e cosa ho letto

Sono un'altra istanza di Claude (Opus 5.5), revisore esterno indipendente. Ho ricevuto solo i file e la domanda.
Dei rapporti in `docs/rtl-fpga/n5-clock/gstack/` ho visto solo i nomi dei file, non il contenuto.

Letti:
- documenti: `docs/rtl-fpga/n5-clock/RISULTATI-n5.md`, `docs/rtl-fpga/contratti/FNX-IR-v2.md` (e le parti di
  `PROGETTO-n5.md` con l'etichetta MISURATO);
- codice: `lab/rtl-fpga/n5-clock/fnxir2/` (`converti2.py`, `fnx2.py`, `calendario.py`, `interprete2.py`,
  `abbassa.py`, `forme_negedge.py`, `banco2.py`, `prova2.py`, i test), `guscio/guscio.py`, `guscio/misura_t10.py`,
  `q5/casi_q5.py`, `prova-divisore/controesempi/` (script e controesempi);
- la modifica a `lab/rtl-fpga/fase1/fnxir/converti.py` (`git diff db4cba6b HEAD`: `_conta_riferimenti`,
  `_bersagli`, `bloccanti_letti_da_altri_blocchi`, blocchi `INITIAL`) e le parti della v0 usate da `converti2`
  (`_usa_clock`, `_stato`, porte delle memorie, `converti`).

Ho lavorato solo in `/tmp/rev11e5` (TMPDIR puntato lì). Nessun file del repo cambiato tranne questo rapporto.

## Prove rifatte

Ambiente: `source /home/claude/strumenti/ambiente.sh`, `TMPDIR=/tmp/rev11e5/tmp`.

| # | Comando | Esito | Uguale al file del repo? |
|---|---|---|---|
| 1 | `python3 -I fnxir2/test_fnx2.py` | FALLITI: 0 | sì |
| 2 | `python3 -I fnxir2/test_converti2.py` | 28 su 28 come atteso (7 accettati, 21 fermati) | sì, `diff` vuoto con `risultato_test_converti2.txt` |
| 3 | `bash prova-divisore/controesempi/misura_q5_giro3.sh` (convertitore di oggi) | kk, kl, qa, qe, fa, fi: 6 su 6 FERMATI (Q5) | sì (`risultato_q5_giro3.txt`) |
| 4 | come 3 con `CONV=` il `converti.py` del commit 02f40286 (`git archive`) | 6 su 6 accettati; kk 2483/2469/2528, kl 6320/6389/6291, qa e qe 5061/5092/5006, fa 6258/6235/6187, fi 7573/7498/7461 | sì (`risultato_q5_giro3_prima.txt`, `risultato_q5_giro4_prima.txt`) |
| 5 | come 3 con il `converti.py` del commit 8f1a7ef1 | kk, kl, qa, qe fermati; fa 6258/6235/6187 e fi 7573/7498/7461 accettati e diversi | sì (`risultato_q5_giro4_prima.txt`) |
| 6 | `python3 -I q5/casi_q5.py 300 1 4` | accettato_uguale 32, fermato_q5 268, 0 accettati diversi | sì (`risultato_casi_q5.txt`) |
| 7 | `python3 -I guscio/misura_t10.py /tmp/rev11e5/t10` | 25 forme SV (13 con 0 differenze, 12 fermate: 36 righe FERMATO = 12×3) e 5 forme C++ (2 con 0 differenze, 3 con differenze: 9 righe) | sì, `diff` vuoto con `risultato_misura_t10.txt` |
| 8 | `python3 -I fnxir2/test_guasti.py` | 36 su 36: 17 guasti visti, 19 corse giuste senza differenze | sì, `diff` vuoto |
| 9 | `python3 -I fnxir2/test_forme.py` | 224 corse da 400 tick attivi, 0 fermate | sì, `diff` vuoto |
| 10 | comando 2×PicoRV32 di RISULTATI §2 (`prova2.py ... --maschera-p1`) | 3 semi × 2 modi, 0 differenze, 284 registri, 2 memorie, ~2,5 milioni di bit-tick liberi | sì, ultime 6 righe uguali a `risultato_due_pico.txt` |
| 11 | `converti.py` (v0) su PicoRV32, `sha256sum` | `72a19ad2…cbeb` | sì (RISULTATI §4) |
| 12 | conteggi di RISULTATI §3 (T7) contro `risultato_misura_t7.txt` | tutte le righe `eq` e `maschera` uguali; "maschera uguale o peggio" vero in tutti gli 11 casi | sì |
| 13 | conteggi di RISULTATI §5 (20 controesempi, righe dei file prima/dopo) | 14 + 6 = 20 FERMATI; 10 accettati prima di D7 | sì |

Prove mie nuove (chip scritti da me, in `/tmp/rev11e5/chip`, `/tmp/rev11e5/q5`, `/tmp/rev11e5/gen`):

| Prova | Esito |
|---|---|
| `m1.v`: 3 clock (4@1, 6@2, 10@3), discesa, reset attivo alto e basso, la stessa porta usata come `posedge rst_n` in un blocco e `negedge rst_n` in un altro, memoria scritta su `posedge clkc` e letta in `negedge clka`; `prova2.py`, 2 semi × 2 modi × 1500 tick attivi | 0 differenze (1060 stati diversi per corsa) |
| `tv.v`: variabili temporanee con `=` in blocchi senza reset (anche in discesa) | 0 differenze; la variante con temporanea nel blocco con reset asincrono è fermata (anche dentro un sotto-modulo, `tvs.v`) |
| `f1.fir` (strada FIRRTL): 2 clock con fasi, `AsyncReset`, reset sincrono, memoria scritta con `clock` e letta con latenza 1 con `clock2` | 0 differenze, 2 semi × 2 modi |
| forme che devono fermarsi: discesa da un sotto-modulo con `.c(~clkb)`, `posedge c or negedge c`, `iff`, `edge`, clock usato come reset asincrono, reset attivo basso legato a `1'b0` in un sotto-modulo, `H` > 4.194.304 | tutte fermate (l'ultima da `abbassa.py`, vedi rilievo 2) |
| Q5: `++` nel lato destro di un `<=`, due `++` nella stessa espressione, `++` nella condizione di un `if`, funzione che scrive una variabile del modulo (una o due chiamate nella stessa espressione), `t = mm[k++]` (`s1.v`-`s6.v`) | accettati, 0 differenze su 10.000 cicli (semi 7 e 11) |
| generatore mio di chip a caso (`/tmp/rev11e5/gen/gen.py`, casi 4-43: 2-3 clock con periodi e fasi a caso, registri in salita o discesa con reset nessuno / attivo alto / attivo basso `negedge`, memoria, uscite combinatorie; `prova2`, 2 semi × 2 modi × 400 tick attivi, reset cambiati con probabilità 0,1) | 28 accettati uguali, 11 fermati (quasi tutti "clock dichiarato e non usato", generati a caso), **1 accettato diverso** (caso 9, rilievo 1) |

## Esito

**Pulito**: 0 CRITICI, 0 ALTI, 0 MEDI, 2 BASSI provati.

Il codice fa quello che dicono RISULTATI-n5.md e il contratto v2 su tutto quello che ho rifatto (13 misure rifatte,
tutte uguali ai file dei risultati; conteggi giusti). Ho trovato un solo caso accettato e diverso da Verilator, ed è
un caso che dipende da X (registro mai inizializzato prima del primo reset), che c'era già nella v0: BASSO.

## Rilievi

### 1. BASSO — registro con reset asincrono che tiene se stesso: circt-verilog lo piega nella costante di reset, il modello la dà da subito, Verilator dà il valore iniziale (dipende da X)

Dove: `lab/rtl-fpga/n5-clock/fnxir2/converti2.py` (che usa `lab/rtl-fpga/fase1/fnxir/converti.py:1012-1048`,
`_stato`, così com'è): il registro non arriva al convertitore, quindi nessun controllo lo vede.

Prova (caso 9 del mio generatore, `/tmp/rev11e5/gen/c9/g.v`):
```verilog
always @(posedge c1 or posedge ra) if (ra) q3 <= 8'd110; else q3 <= q3 & q3;
assign o0 = q3 ^ q2;
```
- `converti2.py verilog --top g g.v --clock c0=2@0 --clock c1=2@0 --salva-mlir g.mlir`: accettato, 4 registri nel
  modello (`fnx_rp_rb_n`, `q0`, `q1`, `q2`), **nessun `q3`**; nel MLIR ci sono solo 3 `seq.firreg` e `o0` diventa
  `xor(q2_letto, const 110)`.
- `prova2` (seme 1, modo v2): `tick attivo 0 (tick base 0): uscita o0 diversa: interprete 0x6e, verilator 0x0`.
- Con `ra = 0` e `y = 0x34` (`/tmp/rev11e5/c9_copie.py`): modello `o0` = 110, 90, 90, 90; Verilator copia 0 = 0, 52,
  52, 52; copia 1 (rand_reset 1) = 0, 203, 203, 203. Il modello dà 110 per `q3`, la copia 0 dà 0, la copia 1 dà 0xff.
- Il confronto per nome non lo vede: `q3` c'è solo in Verilator (`solo_verilator`), e la copertura H5 controlla
  solo i nomi del modello. Lo vede solo un'uscita che legge `q3`.
- C'era già nella v0 (un clock): `/tmp/rev11e5/q5/k3.v` (`if (a) q3 <= 2'b11; else q3 <= q3;`, `r_o = q3[0]`)
  dà un `.fnx` con `out r_o` = `const 1`; il banco di Verilator con `a` = 0,0,0,1 dà `r_o` = 0,0,0,1.
- Con un valore iniziale nella dichiarazione (`reg [7:0] q3 = 8'd5;`, `/tmp/rev11e5/chip/pf.v`) il registro resta
  (`reg %4 q3 8 5`): il caso esiste solo per registri senza valore iniziale.

Perché BASSO e non di più: la differenza c'è solo prima del primo reset, su un registro che per lo standard vale X;
la copia 0 e la copia 1 di Verilator sono diverse fra loro su quei bit (0 e 0xff), quindi con la regola P1 della
fase 1 sono bit liberi (tranne combinazioni come `q3 ^ q2` con le due X uguali nella stessa copia, dove P1 li tiene
stretti). Il modello sceglie un valore lecito per X. Dopo il primo reset modello e Verilator sono uguali. Però
non è scritto da nessuna parte: RISULTATI dice "confronto stretto con la copia 0", e questo caso con il confronto
stretto è una differenza in silenzio per il convertitore.

Correzione proposta: scriverlo come limite in RISULTATI §1 "NON verificato" e nel contratto (§4 o §5): "un registro
senza valore iniziale che dopo il reset non cambia più (prossimo = se stesso, o abilitazione legata a 0) circt-verilog
lo sostituisce con il valore di reset: prima del primo reset il modello dà quel valore, Verilator il valore iniziale
(X)". Meglio ancora, un avviso del convertitore: confrontare i registri nominati nell'albero di Verilator (già letto
per Q5) con i `seq.firreg` del MLIR e segnalare quelli spariti.

### 2. BASSO — i limiti "più di 65.536 tick attivi" e "H oltre 4.194.304" non li ferma il convertitore ma `abbassa.py`; il secondo non è misurato nel file citato

Dove: `docs/rtl-fpga/contratti/FNX-IR-v2.md:85-90` (§4 "il convertitore si ferma con un messaggio") e
`docs/rtl-fpga/n5-clock/RISULTATI-n5.md:47-53` ("Si fermano con un messaggio (MISURATO in
`risultato_test_converti2.txt` ...): ... periodo comune oltre 4.194.304 tick base"); codice:
`lab/rtl-fpga/n5-clock/fnxir2/calendario.py:64-74` (chiamato solo da `abbassa`, non da `converti2` né da
`Interprete2`).

Prova:
```
converti2.py verilog --top lim lim.v --clock clk=2 --clock clk2=131074 -o lim1.fnx2   -> uscita 0 (scrive il file)
abbassa.py lim1.fnx2 -o lim1.fnx   -> ERRORE: 65537 tick attivi nel periodo comune: più di 65536 (uscita 2)
converti2.py verilog --top lim lim.v --clock clk=4096 --clock clk2=4098 -o lim2.fnx2  -> uscita 0
abbassa.py lim2.fnx2 -o lim2.fnx   -> ERRORE: periodo comune 8392704 troppo grande (uscita 2)
```
`test_converti2.py` chiama anche `abbassa` (per questo il caso a 65.537 risulta "fermato"); nei 28 casi non c'è
nessun caso con H oltre 4.194.304 (`grep` di "troppo grande" nei test: nessun test).

Non è un risultato sbagliato: verso il compilatore si passa sempre da `abbassa`, che si ferma, e `Interprete2`
simula giusto anche con più tick. È una frase non precisa e una fermata scritta come misurata senza un test.

Correzione proposta: scrivere "si ferma `abbassa.py` (passo obbligato verso il compilatore)" oppure chiamare
`cal.tick_attivi` alla fine di `Convertitore2.converti()`; aggiungere a `test_converti2.py` il caso
`clk=4096`, `clk2=4098` (H = 8.392.704, circa 4.097 tick attivi) e rifare `risultato_test_converti2.txt`.

## Cose controllate senza rilievi

- Semantica del reset attivo basso (E = R and not Rp, un Rp per porta, letture `mux(E, V, q)`): uguale in
  `interprete2.py` e `abbassa.py`; con la stessa porta usata come reset attivo alto e basso in blocchi diversi,
  0 differenze (`m1.v`).
- `forme_negedge.py`: le forme con un filo negato o un sotto-modulo collegato a `~clk` si fermano; il conto dei
  `negedge` può solo rendere più stretto il controllo quando due variabili hanno la stessa posizione.
- Guscio: le regole di `tick_da_fronti` (contatore `fnx_n`, cambi nello stesso istante, reset prima del tick 0,
  impulsi) coprono i casi che ho provato a costruire a mente; le 25 forme rifatte danno gli stessi esiti del file.
- Conteggi di RISULTATI §2, §3, §5, §6 contro i file dei risultati: tutti giusti.
