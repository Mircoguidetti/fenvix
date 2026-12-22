# Revisore esterno, giro 2 (22/12/2026)

**Esito: PULITO.** 0 CRITICI, 0 ALTI, 1 MEDIO, 4 BASSI provati.

Ho letto solo file, programmi e dati. I rapporti in `gstack/` non li ho aperti. `@@C64B@@`, `@@REVISIONI@@` e il seme 2 sono
in corso e non li ho giudicati. Prove mie in `/tmp/rev2-esterno`.

## Da correggere

**1. MEDIO - "lo scambio diretto serve davvero" è smentito dal file dei risultati.** `RISULTATI-LR10.md` §4, sotto la tabella.
La frase usa solo la barriera lenta (22,8 µs). In `risultati/otto-senza-morti-k266-coppie.txt` e `...k320-coppie.txt` lo scambio
dall'host (BAR4) con una barriera ad attesa attiva dà, a 250 MHz (STIMATO):

| Core | Diretto | Host, barriera attiva 1 µs | Host, barriera attiva 2 µs |
| --- | --- | --- | --- |
| 266 | 2,41-2,70 | 2,53-2,64 | 2,45-2,55 |
| 320 | 2,84-3,19 | 2,98-3,11 | 2,89-3,01 |

Con lr10 senza stato morto i byte sono pochi, quindi anche il piano B passa largo.
Correzione: "con la barriera misurata l'host non basta (0,76-1,02); con una barriera ad attesa attiva, non misurata sulla F2,
arriverebbe a 2,45-3,11: serve lo scambio diretto **oppure** quella barriera".

**2. BASSO - `SYNTHESIS` non è in `prepara.sh`.** `RISULTATI-LR10.md`, "Limiti della conversione".
`grep -n SYNTHESIS prepara.sh` e lo stesso su `converti.py` e `converti_leggero.py`: nessuna riga. `circt-verilog` da solo non la
definisce: un modulo con `ifdef SYNTHESIS b=a / else b=~a` esce con `comb.xor %a, %true`. La definisce solo
`prova_verilator.py` r. 108. Quindi conversione e Verilator leggono lo stesso Verilog con definizioni diverse; sul 3x3 il
risultato è comunque uguale. Correzione: togliere `SYNTHESIS` dalla frase su `prepara.sh` e scrivere questa differenza.

**3. BASSO - "833 somme" vale per un contatore solo, e non sommano "un bit".** §3, "Cosa frenava".
Cammino contato su `/tmp/lr/10x10/pezzi/p0.fnx`: `debug_sa_stall_ctr` 833 somme, `debug_va_stall_ctr` 437. In `NoC.sv` gli
addendi sono fili `[2:0]`, cioè 3 bit. Correzione: "un numero da 3 bit per ogni ingresso dei router; fino a 833 somme in fila
(437 nell'altro contatore)".

**4. BASSO - picco di memoria della compilazione.** §5, tabella: "5,68 GB dei soli processi".
`risultati/compila-10x10-senza-morti-k320.txt` ha `picco_mib_fpga ... 5504`, cioè 5.504 MiB = 5,77 GB; `/tmp/lr/10x10m/coda6.log`
dice 5,78 GB. Resta sotto il tetto di 10,7 GB. Correzione: 5,78 GB.

**5. BASSO - la prova del motore è descritta più larga di com'è.** "Cosa ha verificato", "Il programma compilato fa le stesse cose".
`esegui_motore.py` mette a caso solo i registri: le memorie partono da 0 (lo dice il suo testo in testa). Il chip provato è il
3x3 **senza** stato morto (13.247 fra registri e memorie, non 14.382), con 32 e 64 core per FPGA. Correzione: scriverlo.

## Confermati

- **Tabella del §4:** rifatta con un mio programma dalle matrici: 266 core 2,406-2,701, 320 core 2,836-3,185; lr10 intero
  0,188-0,251; impacchettato 2,425 e 2,859; 103,9 MHz minimi. I VCPL sono i massimi dei 16 file JSON; 266 e 320 core usati,
  nessun errore e nessun riparto dei registri; programma più lungo 2.224 istruzioni su 4.096.
- **Una FPGA per volta = macchina intera:** sì. In `compila_fpga.py` le FPGA si compilano una per una e `unisci` prende il VCPL
  più alto. `prepara` rifà gli stessi passi; le caselle (al più 6.940) stanno nel limite di 65.536. Sul 3x3 i VCPL salvati sono uguali.
- **Causa della lentezza:** nel cono dei due contatori il cammino è di 1.711 istruzioni, × 14 stadi = 23.954 cicli senza contare
  gli invii; il massimo ammesso è circa 8.990. Senza stato morto la fila di somme più lunga è 2.
- **Parole:** 14.650 servono solo ai due contatori, 18.806 vanno alla FPGA 0; 22.233 e 3.239 in tutto.
- **`togli_morti.py`:** rifatto a modo mio sul testo del 3x3: stessi 13.247 vivi. Nessuna riga persa. Le uniche uscite del chip
  lasciate fuori dall'involucro sono clock e reset. Non cambia le uscite.
- **3x3, 6 core:** 204 istruzioni in fila nella conversione nuova e 106 senza stato morto (con le LUT 201 e 94; 201 anche nella vecchia).
- **Verilog:** 1.568 file, 0 righe "axi", 3.713 `$fatal`, 933 `$fwrite`; righe 9.639-9.697 di `NoC.sv` giuste.
- **Prove:** le somme dei confronti tornano (4.316.202 e 4.398; 6.633.500; 796.020) e le prove misurano quello che dicono, salvo il punto 5.

## Aperti

- **lr10 intero:** non ho rifatto le compilazioni (circa 5 GB l'una) né la vivezza sul 10x10. La vivezza l'avevo lanciata con un
  limite di 1,9 GB, sopra il mio di 1,2 GB: il comando è stato bloccato e non l'ho ripetuto. Decide: lo stesso controllo a macchina libera.
- **Programmi a 266 e 320 core mai eseguiti:** nel modello sono girati solo quelli a 32 e 64. Decide: `esegui_motore.py` sul 3x3 a k 266.
- **Barriera attiva sulla F2:** decide il punto 1. Va misurata nella prossima corsa.
