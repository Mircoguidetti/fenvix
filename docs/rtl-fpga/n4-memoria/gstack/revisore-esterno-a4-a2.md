# Revisore esterno indipendente: prove A4 e A2 (N4), 18/12/2026

Revisore: un'altra istanza di Claude, con solo i file e la domanda ("le prove A4 e A2 sono fatte bene e quello che è
scritto nei documenti è vero?"). Non ho letto le altre revisioni in `gstack/`.

**Cosa ho rivisto:** `PIANO-A4-A2.md`, `RISULTATI-A4-A2.md`, `lab/rtl-fpga/n4-memoria/a4/` (script, copia di
`SimRAMLoadHex.sv`, risultati), `lab/rtl-fpga/n4-memoria/a2/` (Verilog, script, risultati), le parti di `N4-MEMORIA.md`
cambiate in `git diff ba5ece1..HEAD`. Fonti: `ISA.md`, `CAPACITA.md`, Parendi (commit 46cb8a7), arXiv 2301.09413,
pagina AMD UG973 "Device Availability by Subscription Tier".

## Esito: PULITO

0 CRITICO, 0 ALTO, 1 MEDIO, 2 BASSO (provati). Le due conclusioni principali reggono: A4 "sì, stessa corsa" è vero;
A2 "4 BRAM con 1 scrittura o con il banco diviso, 8 BRAM con la LVT" è vero e riproducibile. Il rilievo MEDIO riguarda
il prezzo scritto per "tenere il contratto di oggi" (2 scritture), che è più alto del necessario.

## Controlli eseguiti (comando e risultato)

### A4

1. Le due cartelle di corsa differiscono solo in `SimTLRAM.sv`:
   `for f in s16384/src/*; do cmp -s $f s8192/src/$(basename $f) || echo "diff: $f"; done` (in `/tmp/a4`) → solo
   `diff: SimTLRAM.sv`; `grep -n "SIZE(" */src/SimTLRAM.sv` → r. 318 `.SIZE(16384)` e `.SIZE(8192)`. La copia di
   `SimRAMLoadHex.sv` usata in `/tmp/a4` è uguale a quella del repo (`cmp` → uguale).
2. Il binario a 64 KiB è davvero compilato con 8.192 voci (non solo il sorgente):
   `grep "mem__DOT__storage;" */obj/*.h` → `VlUnpacked<QData, 16384>` in s16384 e `VlUnpacked<QData, 8192>` in s8192;
   `addr_q` è `SData/*13:0*/` e `SData/*12:0*/`. `VMain.mk` (13:39 e 14:13) è più recente del sorgente (13:32).
3. La copia con le misure non cambia il circuito: `diff` con l'originale di Parendi → solo commenti in cima e un
   blocco nuovo (`always_ff` che aggiorna solo registri `n4_*` e un `final`); nessuna riga originale toccata.
4. Uscite: `diff corsa-s16384.txt corsa-s8192.txt` → cambiano solo la riga del tempo e `SIZE`; ciclo 451.524,
   `max_addr 4935`, letture 2.312, scritture 24, impronte `599429b53407891f` e `400aef3865d9d447` uguali. I file del
   repo sono uguali a `/tmp/a4/*/corsa.txt` (`diff` → uguali).
5. Il programma: `wc -l mt-mm_32.hex` → 8.192 righe; ultima riga non nulla 2.368 (come scritto in `N4-MEMORIA.md` §1).
   4.935 voci → byte fino a 39.487 (0x9a3f), sotto 64 KiB e coerente con "al più 0x80009a40" del dump.
6. Opzioni di Verilator confrontate con `workloads/common/rules.mk` di Parendi (`-O3 --x-assign 0 --top Main`, `--cc
   --exe --stats --threads 1`, `COMMON_FLAGS` e `+binary … +max-cycles=1000000` di `medium/rocket/Makefile`): uguali,
   tolta `--debugi-V3EmitPoplarVertex` come scritto nello script.
7. Memoria: `MemTotal 16473144 kB`; `ulimit -v 12000000` = 73% (sotto 80%); la prima corsa a 14.000.000 = 85%, come
   scrive il piano; Verilator ha allocato 7.181 MB (`verilator-*.txt`).
8. Corsa rifatta da me con il binario a 64 KiB (`ulimit -v 6000000`, uscita in `/tmp/rev-est/a4/corsa-s8192.txt`):
   risultato nella sezione "Rifacimento A4" in fondo.

### A2

9. Sintesi rifatta con Yosys 0.72 in `/tmp/rev-est/a2` (`synth_xilinx -family xcup`, stesso comando dello script):
   `rf_1w4r` → 4 RAMB36E2, 0 LUT, 0 FF; `rf_2w4r_lvt` → 8 RAMB36E2, LUT2 4.017 + LUT3 190 + LUT4 682 + LUT5 4.883 +
   LUT6 1.042 = 10.814, 2.052 FDRE, 22 INV, 6 CARRY4; `rf_2w4r_diviso` → 8 RAMB18E2, 68 LUT3, 4 FDRE. Uguale a
   `risultati/a2-sintesi.txt`. Nessuna cella RAM64M/RAM32M/RAM128X1D/RAM256X1D.
10. Il Verilog delle tre varianti fa quello che dice: lettura sincrona, una memoria per porta di scrittura, LVT a 2.048
    bit scritta da 2 porte e letta in 4 posti, banco diviso con la scelta su `ra[10]`. I conti di `a2-conti.txt`
    tornano a mano (es. LVT: 1.303.640 × 800/960 / (545 + 10.814) = 95,6 → 95; 1.303.640 / 11.359 = 114,8 → 114).
11. Manticore (arXiv 2301.09413, PDF letto con WebFetch il 18/12): app. A.2 "Each message is translated on the fly to a
    SET instruction and is written into instruction memory."; §5.1 "We use four write-mirrored and identical BRAMs to
    produce four values simultaneously."; §5.2 "An incoming message encodes an instruction, which is pushed at the end
    of the instruction memory." Le citazioni del risultato sono vere; anche la nota "`ISA.md` r. 126 dice nessuna
    differenza, ma r. 123 è una differenza" è vera.
12. Vivado gratuito: AMD UG973 "Device Availability by Subscription Tier"
    (https://docs.amd.com/r/en-US/ug973-vivado-release-notes-install-license/Device-Availability-by-Subscription-Tier):
    riga "Virtex UltraScale+ FPGA Devices | None | All | All | All" (Basic = None); Basic ha Kintex UltraScale+ XCKU3P e
    XCKU5P. Il RIPORTATO del risultato è vero.
13. `ISA.md` r. 34 (2.048 registri, `V` 16 bit + `C` 1 bit), r. 96 (`LUT` legge 4 registri), r. 123 ("una porta di
    scrittura dalla rete, oltre a quella della pipeline"): il banco sintetizzato corrisponde al contratto.

## Rilievi

### MEDIO 1: il costo di "tenere il contratto con 2 scritture" è scritto più alto del necessario (95 / 114 invece di almeno 168 / 201)

`RISULTATI-A4-A2.md` ("Con il contratto di oggi (2 scritture) fatto nel modo diretto (variante 2) i core per FPGA
scendono da 420 / 504 a 95 / 114") e `N4-MEMORIA.md` §5 A2 ("con 2 scritture nel modo diretto 8 BRAM e circa 10.800
LUT (95 / 114 core per FPGA)") danno a Mirco, per la decisione su `ISA.md` §4, solo la LVT come modo di tenere 2
scritture. Esiste un altro modo (banco "XOR": ogni porta di scrittura ha il suo banco e il valore è lo XOR dei banchi; in letteratura LaForest et al., FPGA 2012, che qui non è la prova: la prova è la sintesi e la simulazione sotto) che tiene 2 scritture e 4 letture con 10 BRAM e
circa 100 LUT, quindi senza il tetto dei LUT.

**Prova (eseguita):** ho scritto `rf_2w4r_xor.v` (sotto) e l'ho sintetizzato con lo stesso comando:
`yowasp-yosys -p "read_verilog rf_2w4r_xor.v; synth_xilinx -family xcup -top rf_2w4r_xor; tee -q -o rf_2w4r_xor.stat stat"`
→ `1 BUFG; 58 FDRE; 103 IBUF; 102 LUT2; 68 OBUF; 10 RAMB36E2` (nessuna LUTRAM). Con la stessa formula del piano:
min(533, floor(1.680/10), floor(1.303.640 × 800/960 / 647)) = **168**; min(640, floor(2.016/10), floor(1.303.640/647))
= **201**. Funziona: simulazione con Verilator 5.054 contro un modello di riferimento, 200.000 cicli, scritture casuali
dalle due porte e 4 letture per ciclo di registri scritti almeno 5 cicli prima → `controlli 799836 errori 0`; la stessa
prova con un errore messo apposta (`rd0 = p0` invece di `p0 ^ n0`) → `errori 99377`, quindi la prova vede gli errori.

```verilog
// stessa copia_1r1w di rf_2w4r_lvt.v; banco P (pipeline) e N (rete), 5 copie ciascuno; valore = P ^ N
module rf_2w4r_xor (input clk, input wep, input [10:0] wap, input [16:0] wdp,
  input wen, input [10:0] wan, input [16:0] wdn,
  input [10:0] ra0, ra1, ra2, ra3, output [16:0] rd0, rd1, rd2, rd3);
  reg wep1, wen1; reg [10:0] wap1, wan1; reg [16:0] wdp1, wdn1;
  always @(posedge clk) begin wep1 <= wep; wen1 <= wen; wap1 <= wap; wan1 <= wan; wdp1 <= wdp; wdn1 <= wdn; end
  wire [16:0] p0, p1, p2, p3, px, n0, n1, n2, n3, nx;
  wire [16:0] wp = wdp1 ^ nx;  wire [16:0] wn = wdn1 ^ px;
  copia_1r1w cp0 (clk, wep1, wap1, wp, ra0, p0);  copia_1r1w cp1 (clk, wep1, wap1, wp, ra1, p1);
  copia_1r1w cp2 (clk, wep1, wap1, wp, ra2, p2);  copia_1r1w cp3 (clk, wep1, wap1, wp, ra3, p3);
  copia_1r1w cpx (clk, wep1, wap1, wp, wan, px);
  copia_1r1w cn0 (clk, wen1, wan1, wn, ra0, n0);  copia_1r1w cn1 (clk, wen1, wan1, wn, ra1, n1);
  copia_1r1w cn2 (clk, wen1, wan1, wn, ra2, n2);  copia_1r1w cn3 (clk, wen1, wan1, wn, ra3, n3);
  copia_1r1w cnx (clk, wen1, wan1, wn, wap, nx);
  assign rd0 = p0 ^ n0; assign rd1 = p1 ^ n1; assign rd2 = p2 ^ n2; assign rd3 = p3 ^ n3;
endmodule
```

Limiti del controesempio (detti per onestà, non cambiano il rilievo): la scrittura va in memoria un ciclo dopo, quindi
serve un ciclo in più di latenza o un inoltro per le letture subito dopo una scrittura (il contratto già vieta di
leggere un registro con una scrittura in volo, `ISA.md` r. 60, ma l'arrivo dalla rete è "visibile dal ciclo t+L+h+1",
r. 117-118); l'inoltro costa qualche decina di LUT in più. Anche i tempi non sono misurati (Yosys non piazza).

**Effetto:** la raccomandazione (cambiare `ISA.md` §4 e tenere 4 BRAM, 420 / 504) resta la migliore anche così
(168 / 201 < 420 / 504), ma il confronto per Mirco va scritto con il costo vero di tenere il contratto: "almeno
168 / 201 con il banco XOR (10 BRAM, ~100 LUT, un ciclo in più sulle scritture)", non 95 / 114.

### BASSO 1: il numero dei LUT della VU47P (1.303.640) è attribuito a `CAPACITA.md` §2, che non lo contiene

`RISULTATI-A4-A2.md` r. 71: "LUT con 1.303.640 LUT della VU47P (`CAPACITA.md` §2)". Prova:
`grep -rn "1.303.6\|1303640\|1303680\|1.304" docs/rtl-fpga --include=*.md` → il numero c'è solo in `RISULTATI-A4-A2.md`
e in `conti_a2.sh`; `CAPACITA.md` ha solo il tetto "LUT (545 per core) 2.392" (r. 104), le altre fonti del repo dicono
"1.304K". Effetto sui risultati: nessuno (con 1.304.000 i core restano 95 / 114 per la LVT; il tetto LUT non decide le
altre varianti). Da sistemare: citare la fonte vera del numero esatto, o scrivere 1.304K come le altre fonti.

### BASSO 2: "LUT in più" non conta le 22 celle `INV` della variante LVT

`conti_a2.sh` somma solo le celle che iniziano con `LUT`; `a2-rf_2w4r_lvt.stat` ha anche `22 INV`, che sulla FPGA
diventano LUT1. Effetto: nessuno sui core (11.381 invece di 11.359 → 95,4 e 114,5: ancora 95 / 114). Basta scriverlo.

## Punti aperti (non provati, non contano come rilievi)

- Il numero dei LUT della LVT con Vivado: a mano una LVT da 2.048 bit con 2 scritture e 4 letture sta tra circa 6.000
  e 7.000 LUT (decodifica e 4 multiplexer da 2.048 a 1); Yosys ne dà 10.814. Il documento lo dice già ("Vivado può
  darne un numero diverso"); non cambia la conclusione.
- Esistono anche altre forme di LVT (per esempio con la tabella in BRAM) che non ho sintetizzato.
- La variante 4 (doppia frequenza) è indicata con 1 scrittura: con le 2 scritture del contratto servirebbero più copie.
  Il documento la segna "Scritture 1", quindi non è un errore, ma non è una alternativa a parità di contratto.

## Rifacimento A4

Corsa rifatta da me con il binario già compilato `/tmp/a4/s8192/obj/VMain` (`ulimit -v 6000000`, stesso programma e
`+max-cycles=1000000`), uscita in `/tmp/rev-est/a4/corsa-s8192.txt`:

```
@              451524: Test passed
Finished after 451524 cycles in 1601.830 seconds (0.282)
N4A4 SIZE 8192 max_addr 4935 letture 2312 scritture 24 ultimo_ciclo_scrittura 430699 impronta_scritture 599429b53407891f impronta_64KiB 400aef3865d9d447
exit 0 durata 1602 s
```

Uguale a `a4/risultati/corsa-s8192.txt` in tutto tranne il tempo: la prova si ripete.
