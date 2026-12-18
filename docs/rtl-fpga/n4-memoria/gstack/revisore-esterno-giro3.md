# N4, revisore esterno, giro 3 (18/12/2026)

Revisore: un'istanza di Claude nuova, con solo i file e la domanda. Non ho letto gli altri rapporti in `gstack/`.
Documento rivisto: `docs/rtl-fpga/n4-memoria/N4-MEMORIA.md` al commit `0c91836` (tutto il documento, con attenzione a
`git diff d0ca4d2 0c91836`), più `lab/rtl-fpga/n4-memoria/` (script e `risultati/`). Le mie uscite sono in `/tmp/rev3/`.
Nota: in `/tmp/rev3/` c'erano già dei file prima di me; ho riscritto `o8-o5-conti.txt` e `o8-o5-conti-awk.txt` (passo 6
di `esegui.sh`), con risultato uguale a quello salvato nel repo.

## Cosa ho controllato e come

1. **Passo 6 di `esegui.sh` rifatto** (conti O8 e O5 con 4, 3 e 2 BRAM, Python e awk) in `/tmp/rev3/`: `diff` contro
   `risultati/o8-o5-conti.txt` e `o8-o5-conti-awk.txt` (senza le righe `#`): **uguali**. I `.tsv` in `risultati/` sono
   identici a quelli in `/tmp/n4/` (`cmp`).
2. **O8 rifatto in un modo mio** (`/tmp/rev3/o8_mio.py`): legge `memorie.tsv` e `core.tsv`, controlla che le parole
   per core di `core.tsv` siano la somma di `memorie.tsv` e che parole = profondità × ceil(larghezza/16); impacchetta con
   *best-fit* decrescente (non first-fit) e calcola anche il limite inferiore ceil(somma/16.384). Risultati: 64 core per
   FPGA core con memoria 60-68 (518 in tutto), al posto 60-72 (524), insieme 9-10 (76, uguale al limite inferiore, quindi
   ottimo), una a testa 104-163 (946); Gemmini 62, 69, 14 (= limite inferiore), 166. Riempimento del programma 26,9% e
   66,2%; programma più pieno 1.407 (64 core), più piccolo in Gemmini 2.386 (> 2.048). **Tutti uguali al documento.**
3. **Core per FPGA rifatti** con la formula min(floor(L / (programma + dati)), BRAM / BRAM per core) per tutti i casi
   del documento (oggi, 1 su 2/4/8, A5, O5 con G 2/4/8/32 e 4, 3, 2 BRAM): 266/320, 400/480, 420/504, 533/640,
   560/672, 640/768, 778-783/934-940, 785/942, 630/756, 709/851, 738/886, 800/960, 840/1.008, 316-370/379-444,
   288-309/346-371. **Tutti uguali al documento**, comprese le percentuali (+19/+39%, +8/+16%, +23/+31%, -47/-84%).
4. **"1 su N" con core veri da 2 URAM** (controllo che il documento non fa, `/tmp/rev3/core2uram.py`): impacchettando
   le memorie in core da 32.768 parole servono 5 core con memoria per FPGA nel 64 core e 7 in Gemmini, contro 32-64 e
   10-20 disponibili. La conclusione "messe insieme bastano sempre" regge anche così.
5. **O5 rifatto in un modo mio** (`/tmp/rev3/o5_mio.py`, percorsi spezzati a mano, senza le regex degli script;
   istruzioni dal file `w.tsv`): 64 core 64 × 21.723 operazioni = 94,52%, istruzioni 63 × 34.153 + 1 × 34.150 = 95,83%;
   Gemmini 256 × 115 = 23,91%, istruzioni 256 × 332 = 38,51%. **Uguali.** Riscontro esterno: 21.723 + uncore del
   Rocket da 1 core ≈ 32.565 operazioni (`fase2/risultati/catene-mux.txt` r. 61), coerente.
6. **O7 sul Verilog di Parendi** (commit 46cb8a77, 15/02/2024): `SimTLRAM.sv` r. 318-320 `SIZE(16384) BITS(8)
   LANES(8)`, indirizzo `[16:3]` = 128 KiB; unica istanza `SimTLMemGen mem` in `TestHarness.sv` r. 171 (l'altra, `mmio`,
   ha `SIZE(128)`); 97 istanze di `TilePRCIDomain` in `DigitalTop.sv`; il più grande array scritto in tutti i `.sv`/`.v`
   (grep mio, per modulo) è 2.048 × 64 bit = 8.192 parole: nessun'altra memoria supera mezza URAM. Il Makefile di
   `large/rocket` (DIMS 10x10, ROCKET_SIZE Big) include `medium/rocket/Makefile`, che carica `mt-mm_32.hex` (r. 28).
   Dump: `tp = (_end+0x3f) & -64 = 0x80005a40`, `bgeu a0,a1` su se stessa (solo hart 0), pila `(0+1)<<14 + tp =
   0x80009a40` = 39.488 byte; `.hex` 8.192 righe, ultima non nulla 2.368. `crt.S` r. 124-133 lo conferma. Il Makefile
   usa `-Wno-WIDTH`, quindi `SIZE(8192)` (porta a 13 bit collegata a 14) compila. **Tutto uguale al documento.**
7. **Riferimenti**: `ISA.md` r. 38-40 (W ≤ 32.768), bit liberi in `isa.csv` (`LLD` 36-15, `LST` 58-48), `LUT` legge 4
   registri, `CAPACITA.md` r. 279/281/282 (O5/O8/O7), §0 r. 31-32 (formula N×N−3), §1 r. 65 (1.608-2.296), §2
   (266/320, BRAM 420/504), §6 (10-326 URAM, 99,3%), `PIANO-v4.md` r. 36-38, `catene-mux.txt` r. 74 (131.072 bit),
   `rigenera.txt` contro `sposta-64core-cpp.txt` r. 2 (1.470.854, VCPL 2.927) e `gemmini/risultati/compilatore-corsa.txt`
   r. 3 e 27 (123.145, 161, 3.969, 217.064, 2.951). Somme della tabella dei costi (3-4 g, 8-11,5 g), conti a mano del
   §4 (46,7 e 43,8 URAM) e del §5 (8,8 e 1,8 memorie per core), orari dei commit (10:19:55, 10:42:13, 10:59:34).
   **Corretti**, salvo quanto sotto.

## Rilievi (solo provati)

**R1 — BASSO. Riga sbagliata per il `WithExtMemSize` del 64 core.** N4-MEMORIA.md r. 43 dice "`FnxRocket.scala` r. 42,
già a 64 KiB nel 64 core" (e r. 124). Prova: `grep -n 'WithExtMemSize\|^class' lab/rtl-fpga/fase1/rocket/FnxRocket.scala`
→ r. 42 è `FnxDefaultProvaConfig` (Rocket grande a **1** core); il 64 core usa `FnxMultiProvaConfig`, r. 46-47
(`esegui.sh` r. 23 e `rocket/misura_core.sh` r. 18 passano `--config fenvix.FnxMultiProvaConfig`). Il valore è lo stesso
(`0x10000`), quindi la conclusione non cambia; va corretta solo la riga citata (r. 46-47).

**R2 — BASSO. A4 descritta in due modi diversi.** r. 124-125 (§1, soluzione A): "la corsa A4 deve contare anche le
operazioni, oltre ai cicli". r. 284-286 (§5, la definizione di A4 che si eseguirà): "corsa di Verilator sul Verilog di
Parendi con `SIZE(8192)` contro `SIZE(16384)` ... stesse uscite e stesso numero di cicli", niente operazioni; e su quel
Verilog cambia solo il banco di prova, quindi non c'è un conteggio di operazioni FNX-IR da fare (le operazioni cambiano
solo generando il FIRRTL di lr10 con `WithExtMemSize(0x10000)`, che è A3). Va scritto in un solo modo: A4 = cicli e
uscite sul Verilog di Parendi; il conteggio delle operazioni con il chip a 64 KiB va in A3.

**R3 — BASSO. "La misura cade dentro" non è esatto.** r. 179: "`CAPACITA.md` §6 aveva STIMATO 10-326 URAM ... la misura
cade dentro (60-72 al posto, 9-10 insieme)". 9 è sotto 10 (FPGA 1, 2, 5, 7 hanno 9, `o8-o5-conti.txt` e il mio
`o8_mio.txt`). Il 10 di `CAPACITA.md` è la FPGA più carica: scrivere "il massimo, 10, coincide" o "9-10, al bordo".

**R4 — BASSO. Due conti fatti a mano, senza programma salvato né secondo modo** (regola di `CLAUDE.md`, "Calcoli"):
43,8 URAM (r. 217) e 8,8 memorie per core con memoria su lr10 (r. 272). Prova: `grep -rn -E '43[.,]8|8[.,]8|8[.,]76'
lab/rtl-fpga/n4-memoria/` non trova nulla. I valori sono giusti (li ho rifatti: 80 × (0,524 + 0,3851/32 + 0,0909/8) =
43,79; 5.605 / (8 × 320 / 4) = 8,76): basta aggiungerli a `conti_n4.py`/`.awk` o toglierli. Sono numeri di contorno
(spiegano la scelta di G e il punto aperto A1), non cambiano nessuna conclusione.

Nessun rilievo CRITICO, ALTO o MEDIO: ogni numero delle tabelle e del riassunto l'ho riottenuto in un modo mio o dalla
fonte, e le due raccomandazioni (Sì a O8 nella forma "1 su N" con memorie messe insieme; No per ora a O5) seguono dai
numeri con le ipotesi dichiarate come STIMATE.

## Punti aperti (senza voto: si chiudono solo con una prova)

- **Copie davvero uguali per O5.** Una delle 64 copie del Rocket ha 3 istruzioni in meno (34.150 contro 34.153) già dopo
  `legalizza`; costanti diverse per copia (per esempio il numero del core) possono rendere i programmi diversi anche a
  parità di conteggio. Con la raccomandazione "No per ora" non cambia nulla; se O5 si riapre, lo dice solo la prova del
  compilatore I1 (blocco compilato una volta).
- **G = 32 in Gemmini e G = 8 nel 64 core** suppongono che la divisione metta le copie intere e allineate nei core; lo
  dice solo una compilazione con I1.
- **Dimensione della memoria esterna nel chip di Parendi.** Il banco di prova è da 128 KiB; se nel chip di Parendi anche
  `ExtMem` è 128 KiB, la corsa A4 con `SIZE(8192)` prova il programma ma non il chip a 64 KiB del nostro flusso (vedi
  R2). Lo chiudono A4 (cicli) e A3 (FIRRTL con `WithExtMemSize(0x10000)`).

## Esito

**PULITO**: 0 CRITICO, 0 ALTO, 0 MEDIO, 4 BASSO (R1-R4), 3 aperti.
