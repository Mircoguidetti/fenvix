# Revisore esterno, prova A2 (N4), giro 2 — 18/12/2026

Revisore: istanza di Claude indipendente. Ha ricevuto solo i file e la domanda; non ha letto gli altri file di
`docs/rtl-fpga/n4-memoria/gstack/` né la sezione "Revisione" di `RISULTATI-A4-A2.md`.

Domanda: la prova A2 è fatta bene e quello che è scritto in `RISULTATI-A4-A2.md` (sezione A2 e intestazione), in
`lab/rtl-fpga/n4-memoria/a2/` e nella riga A2 del §5 di `N4-MEMORIA.md` è vero?

## Esito: PULITO (0 CRITICO, 0 ALTO, 1 MEDIO, 2 BASSO)

Le misure di fondo sono giuste e si rifanno: 4 BRAM con 1 scrittura, 8 BRAM con 2 scritture e un clock solo (nelle
forme sintetizzate), 4 BRAM con il banco diviso. La raccomandazione (4 BRAM per core: messaggi come `SET` oppure
banco diviso, decisione di Mirco perché cambia `ISA.md` §4) regge. Il numero della variante 2c (186 / 223) invece è
un effetto di come Yosys mette le tabelle in LUTRAM, non un limite della variante (rilievo M1).

## Cosa ho rifatto (comandi eseguiti)

1. **Sintesi rifatta** su una copia (`/tmp/rev2-est/a2`, `A2=/tmp/rev2-est/wk bash sintesi_a2.sh`): `diff` con
   `risultati/a2-sintesi.txt` del repo, tolta la riga della versione: **uguale**.
2. **Conti rifatti** (`bash conti_a2.sh`): `diff` con `risultati/a2-conti.txt`: **uguale**. Ricontrollati a mano i
   LUT: variante 2 = 22 + 4.017 + 190 + 682 + 4.883 + 1.042 = 10.836; 2b = 6.959; 2c = 312 + 320 × 8 = 2.872; tetti
   con 545 LUT per core e 1.303.640 LUT: giusti.
3. **Equivalenza rifatta** (`A2EQ=/tmp/rev2-est/eq bash equivalenza_a2.sh`): `ok: 799996 controlli, 0 errori` per 2,
   2b, 2c; `rotto: lvt_xor 133216`. Uguale al file del repo. Il banco di prova è sensato: 3 indirizzi su 4 in 16
   registri (scontri frequenti), mai lo stesso registro dalle due porte nello stesso ciclo, modello "prima leggi poi
   scrivi" come `copia_1r1w`.
4. **Fonti controllate:**
   - Manticore (arXiv 2301.09413, letto con WebFetch il 18/12): §5.1 "We use four write-mirrored and identical BRAMs to
     produce four values simultaneously", registri 2048 × 17 con il bit di riporto nella stessa parola; app. A.2
     "Each message is translated on the fly to a SET instruction and is written into instruction memory"; tab. 7:
     545 LUT, 128 LUTRAM, 4 BRAM, 2 URAM per core; 475 MHz. **Citazioni giuste.**
   - Vivado: UG973 "Device Availability by Subscription Tier"
     (https://docs.amd.com/r/en-US/ug973-vivado-release-notes-install-license/Device-Availability-by-Subscription-Tier):
     Kintex UltraScale+ Basic "XCKU3P, XCKU5P", Virtex UltraScale+ Basic "None", Core/Pro/Enterprise "All".
     **Giusto.**
   - `ISA.md`: r. 34 (registri 16 + 1 bit), r. 96 (`LUT` legge 4 registri), r. 123 ("una porta di scrittura dalla
     rete, oltre a quella della pipeline"), r. 126 ("Differenza da Manticore: nessuna"). **Giusti** (il documento dice
     r. 122-123: la frase è tutta in r. 123, differenza trascurabile).
   - `CAPACITA.md` r. 104: 545 LUT per core, 2.392 core → 1.303.640 LUT. **Giusto.**
   - Guida di selezione AMD UltraScale+ (https://www.mouser.lt/pdfDocs/ultrascale-plus-fpga-product-selection-guide.pdf,
     pag. 4): VU47P "CLB LUTs (K) 1,304", "Max. Dist. RAM (Mb) 36.7", "Total Block RAM (Mb) 70.9", "UltraRAM (Mb)
     270.0". Giusto come numero; vedi B1 per l'unità.

## Rilievi

### M1 — MEDIO: il risultato della variante 2c (186 / 223, "tetto LUTRAM") è un effetto della mappatura di Yosys

**Cosa dice il documento:** tabella A2, riga 2c: "2.872 (312 di logica + 320 RAM64M8 da 8 LUT) … **186 / 223**
(tetto LUTRAM; BRAM 210 / 252)"; "Cosa vuol dire": "la migliore misurata (2c) dà **186 / 223**" e "circa 2,3 volte
di più"; `N4-MEMORIA.md` §5 riga A2: "186 / 223 la forma migliore misurata".

**Prova.** Le due tabelle della 2c hanno 2 × 2.048 bit, ognuna con 1 scrittura e 5 letture (4 `ra` più l'indirizzo
dell'altra porta). Anche copiando ogni tabella una volta per lettura servono 2 × 2.048 × 5 = 20.480 bit = 320 LUT da
64 bit. Yosys ne usa 320 RAM64M8 = 2.560 LUT = 163.840 bit, cioè 8 volte tanto: le mappa con
`$__XILINX_LUTRAM_SDP_` (log `a2-rf_2w4r_lvt_xor.log` r. 9194-9195), che nella libreria di Yosys è "abits 6; widths
7" con 1 scrittura e 1 lettura (`yowasp_yosys/share/xilinx/lutrams_xcu.txt` r. 112-130): una RAM64M8 intera per ogni
blocco da 64 bit e ogni lettura, con 1 bit usato su 7. La stessa libreria ha la forma a 8 porte, 1 scrittura e 7
letture, larghezza 1 (`$__XILINX_LUTRAM_OP_`, r. 90-108), che Yosys qui non ha scelto.

Controprova eseguita (in `/tmp/rev2-est/x/`, Yosys 0.72 e Verilator 5.054 come la prova):
- `t_xor_m8.v`: le stesse due tabelle con RAM64M8 istanziate a mano, 32 blocchi per tabella; nel blocco le 8 LUT
  hanno lo stesso dato scritto a `ADDRH` e letture `ADDRA`-`ADDRE` = `ra0`-`ra3` e l'indirizzo dell'altra porta;
  poi un mux 32:1 per lettura (il codice è sotto).
- Simulazione contro le tabelle originali (`t_xor_tab.v`, copiate da `rf_2w4r_lvt_xor.v`), 300.000 cicli, stimoli
  come `tb_equivalenza.sv` (indirizzi che si scontrano, mai stesso registro dalle due porte nello stesso ciclo):
  `cicli 300000 errori 0 letture a 1 598120`, sia con un modello mio di RAM64M8 sia con il modello di Yosys
  (`share/xilinx/cells_sim.v` r. 2106-2173). Controllo: con la lettura E di t0 rotta apposta (`ADDRE` a 0)
  `errori 209000`.
- Sintesi solo tabelle: originale **320 RAM64M8 + 240 LUT**; a mano **64 RAM64M8 + 214 LUT**.
- Sintesi della 2c intera con le tabelle a mano (`rf_xor_m8.v`, stesse 8 copie in BRAM e stessi mux d'uscita):
  `8 RAMB36E2, 64 RAM64M8, LUT2 6, LUT3 72, LUT4 39, LUT5 95, LUT6 68, FDRE 4`. Con la formula di `conti_a2.sh`:
  LUT in più 280 + 64 × 8 = **792**, bit di LUTRAM **32.768**; tetti LUT 812 / 975, LUTRAM 933 / 1.119, BRAM
  **210 / 252** → la 2c arriva al **tetto dei BRAM, 210 / 252**, non 186 / 223.

**Cosa cambia:** il numero della 2c e il "tetto LUTRAM" vanno scritti come effetto di Yosys (o sostituiti da
210 / 252 con la mappatura a 8 porte); il rapporto con le varianti a 4 BRAM diventa **2,0 volte** (420 / 210), non 2,3.
**Non cambia** la conclusione: tutte le forme a 2 scritture con un clock solo stanno sotto 210 / 252, le forme a 4
BRAM danno 420 / 504, e la raccomandazione resta quella.

Codice della controprova (le righe `wt0`/`wt1` sono dichiarate dopo l'uso: Yosys e Verilator le accettano):

```verilog
module t_xor_m8 (input clk, input wep, input [10:0] wap, input wen, input [10:0] wan,
  input [10:0] ra0, ra1, ra2, ra3, output reg s0, s1, s2, s3);
  wire [31:0] a0[0:4]; wire [31:0] b0[0:4];   // a = t0, b = t1; 0-3 = ra, 4 = indirizzo dell'altra porta
  genvar k;
  generate for (k = 0; k < 32; k = k + 1) begin : g
    RAM64M8 m0 (.DOA(a0[0][k]), .DOB(a0[1][k]), .DOC(a0[2][k]), .DOD(a0[3][k]), .DOE(a0[4][k]), .DOF(), .DOG(), .DOH(),
      .DIA(wt0), .DIB(wt0), .DIC(wt0), .DID(wt0), .DIE(wt0), .DIF(wt0), .DIG(wt0), .DIH(wt0),
      .ADDRA(ra0[5:0]), .ADDRB(ra1[5:0]), .ADDRC(ra2[5:0]), .ADDRD(ra3[5:0]), .ADDRE(wan[5:0]), .ADDRF(6'd0),
      .ADDRG(6'd0), .ADDRH(wap[5:0]), .WE(wep && wap[10:6] == k), .WCLK(clk));
    RAM64M8 m1 (.DOA(b0[0][k]), .DOB(b0[1][k]), .DOC(b0[2][k]), .DOD(b0[3][k]), .DOE(b0[4][k]), .DOF(), .DOG(), .DOH(),
      .DIA(wt1), .DIB(wt1), .DIC(wt1), .DID(wt1), .DIE(wt1), .DIF(wt1), .DIG(wt1), .DIH(wt1),
      .ADDRA(ra0[5:0]), .ADDRB(ra1[5:0]), .ADDRC(ra2[5:0]), .ADDRD(ra3[5:0]), .ADDRE(wap[5:0]), .ADDRF(6'd0),
      .ADDRG(6'd0), .ADDRH(wan[5:0]), .WE(wen && wan[10:6] == k), .WCLK(clk));
  end endgenerate
  wire wt0 = b0[4][wap[10:6]];      // t1[wap]
  wire wt1 = ~a0[4][wan[10:6]];     // ~t0[wan]
  always @(posedge clk) begin
    s0 <= a0[0][ra0[10:6]] ^ b0[0][ra0[10:6]]; s1 <= a0[1][ra1[10:6]] ^ b0[1][ra1[10:6]];
    s2 <= a0[2][ra2[10:6]] ^ b0[2][ra2[10:6]]; s3 <= a0[3][ra3[10:6]] ^ b0[3][ra3[10:6]];
  end
endmodule
```
Sintesi: `yowasp-yosys -p "read_verilog -lib +/xilinx/cells_sim.v; read_verilog t_xor_m8.v rf_xor_m8.v;
synth_xilinx -family xcup -top rf_xor_m8; stat"`, dove `rf_xor_m8` è `rf_2w4r_lvt_xor` con le tabelle sostituite da
un'istanza di `t_xor_m8`.

### B1 — BASSO: i 36,7 Mb di RAM distribuita sono contati come 36,7 × 10^6 bit, ma le "Mb" di AMD sono binarie

`conti_a2.sh` usa `36.7e6`. Nella stessa guida AMD, 70,9 Mb di Block RAM sono 2.016 blocchi × 36.864 bit =
74.317.824 bit = 70,875 × 2^20, e 270,0 Mb di UltraRAM sono 960 × 294.912 bit = 270,0 × 2^20 (calcolo eseguito con
python); il repo lo scrive già (`docs/rtl-fpga/provider/CONFRONTO-PROVIDER-FPGA.md` r. 111: "le 'Mb' di AMD sono
binarie"). Con 36,7 × 2^20 = 38.482.739 bit il tetto LUTRAM della 2c (con la mappatura di Yosys) è **195 / 234**, non
186 / 223 (+5%). Basso perché con la mappatura di M1 la LUTRAM non è più il limite.

### B2 — BASSO: per la variante 4 (frequenza doppia) il datasheet dà già un tetto, non serve aspettare la fase 3

Il documento: "solo se i BRAM reggono il doppio della frequenza del core: si vede solo con la sintesi vera della fase 3".
DS923 (Virtex UltraScale+, https://www.mouser.com/datasheet/2/903/ds923_virtex_ultrascale_plus-1670499.pdf, tab. 33,
letto con WebFetch): F_MAX dei BRAM in WRITE_FIRST/NO_CHANGE 825 MHz (-3, 0,90 V), 737 (-2), 645 (-1); READ_FIRST
718 / 637 / 575. Quindi con la variante 4 il core non può andare oltre circa 412 MHz in nessun grado di velocità
(368 MHz con -2, 322 con -1): a 250 MHz (clock della shell, `PIANO.md` r. 149) i BRAM a 500 MHz stanno nel datasheet;
il clock extra a 450-500 MHz (`PIANO-v3.md` r. 154, voce C) è escluso dal datasheet stesso. La sintesi vera serve
comunque per la logica intorno (il passaggio fra i due clock), ma il tetto dei BRAM si sa già. Non cambia la
raccomandazione.

## Punti aperti (non provati, non contano nell'esito)

- "Con le 2 scritture … e un clock solo 8 BRAM" nella riga di `N4-MEMORIA.md` §5 è scritto in generale; il documento
  dei risultati dice correttamente "tutte le forme sintetizzate". Non ho trovato una forma a 1 clock con meno di 8
  BRAM, ma non ho provato che non esista (per esempio: le scritture della rete sono note al compilatore, che potrebbe
  scegliere il banco nella codifica delle letture, o metterle in un piccolo buffer da svuotare nei cicli senza
  scrittura della pipeline). Basta scrivere "nelle forme provate".
- I LUT delle varianti 2 e 2b (6.959-10.836) sono di Yosys; una tabella LVT da 2.048 bit in flip-flop con 4 letture e
  2 scritture a mano costa circa 4.000-5.000 LUT (4 mux 2.048:1 più la decodifica delle scritture: stima mia, non
  sintetizzata). Non cambia nulla, perché la 2c è comunque migliore.
- L'opzione (a) "messaggi come `SET`" cambia anche i tempi del contratto: in Manticore il `SET` passa dalla pipeline,
  quindi il valore arriva L cicli dopo l'arrivo del messaggio, e serve un posto libero nel programma per ogni
  messaggio. Il documento dice "costa un'istruzione per messaggio"; il ritardo in più non è scritto.
- L'equivalenza delle varianti 2b e 2c è provata sull'RTL, non sulla rete dopo la sintesi (il documento non dice il
  contrario).
