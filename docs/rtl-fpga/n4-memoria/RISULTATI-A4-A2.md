# Risultati delle prove A4 e A2 (N4), 18/12/2026

Richiesta: Mirco, 18/12 12:59 UTC ("Sì ad A4 e A2 … O8 sì, O5 no per ora"). Piano: `PIANO-A4-A2.md`. Costo 0 €,
questa macchina. Programmi in `lab/rtl-fpga/n4-memoria/a4/` e `lab/rtl-fpga/n4-memoria/a2/`.

## Cosa ha verificato / cosa NON ha verificato

- **MISURATO:** A4 con due corse di Verilator 5.054 sul Verilog di lr10 di Parendi; A2 con Yosys 0.72 per
  UltraScale+ (celle dopo la sintesi).
- **RIPORTATO:** come Manticore porta i messaggi della rete nel banco dei registri (arXiv 2301.09413); quali FPGA ha il
  Vivado gratuito (pagina AMD "Vivado licensing options"); LUT e RAM distribuita della VU47P (guida AMD UltraScale+);
  frequenza massima dei BRAM (AMD DS923 tab. 33); grado -2 della VU47P di AWS F2 (HDK di AWS, `aws/aws-fpga` ramo
  `f2`, `build_all.tcl` r. 144).
- **STIMATO:** i core per FPGA (formula del piano); la variante a doppia frequenza (non sintetizzata).
- **MISURATO con una simulazione:** che le varianti 2b, 2c e 2d del banco dei registri facciano la stessa cosa della 2
  (sull'RTL).
- **NON verificato:** i tempi (frequenza) di tutte le varianti: Yosys non piazza; i LUT che darebbe Vivado; quanta
  LUTRAM resta libera per i banchi (il tetto LUTRAM suppone tutta).

## A4: lr10 con il banco di prova a 64 KiB

**Esito: sì.** Con il banco di prova a 64 KiB lr10 fa la stessa corsa che a 128 KiB.

**Come (MISURATO, `a4/prepara_a4.sh` e `a4/corsa_a4.sh`):** Verilog di Parendi (`BigRocket10x10CoreMeshConfig`,
commit 46cb8a7), Verilator 5.054 con le opzioni del Makefile di Parendi per x86, programma `mt-mm_32.hex`,
`+max-cycles=1000000`. Due corse: `SIZE(16384)` (128 KiB, com'è) e `SIZE(8192)` (64 KiB, `SimTLRAM.sv` r. 318). Le
misure sono in una copia di `SimRAMLoadHex.sv` che conta e non cambia il circuito.

| Misura (MISURATO) | 128 KiB | 64 KiB |
| --- | --- | --- |
| "Test passed" al ciclo | 451.524 | 451.524 |
| Voce più alta letta o scritta (voci da 8 byte) | 4.935 | 4.935 |
| Letture / scritture del banco di prova | 2.312 / 24 | 2.312 / 24 |
| Ultima scrittura al ciclo | 430.699 | 430.699 |
| Impronta delle scritture (FNV-1a) | 599429b53407891f | 599429b53407891f |
| Impronta dei primi 64 KiB alla fine | 400aef3865d9d447 | 400aef3865d9d447 |
| Tempo della corsa | 1.529 s | 1.789 s (girava insieme a un'altra compilazione) |

File: `a4/risultati/corsa-s16384.txt`, `corsa-s8192.txt`; Verilator `verilator-*.txt` (660 file C++, "1287.410 MB";
memoria "allocated 7180.594 MB"; 319-347 s. I "MB" di Verilator sono MiB: 1,35 GB di file e 7,5 GB di memoria).
Tutta l'uscita delle due corse è uguale, tolti tempo e `SIZE` (confronto con `diff`).

**Cosa vuol dire:**
- La voce più alta è 4.935: il programma tocca i byte fino a (4.935 + 1) × 8 = **39.488** (38,6 KiB), lo stesso numero
  letto prima dal dump del programma (`N4-MEMORIA.md`, "In breve" punto 1 e §1). È sotto le 8.192 voci dei 64 KiB: nessun accesso sopra.
  Quindi la corsa a 64 KiB accede alle stesse voci per costruzione, e la seconda corsa lo conferma: stesso ciclo e
  stesse impronte.
- **O7, soluzione A confermata per il programma:** il banco di prova a 64 KiB basta, la memoria più grande sta in 2 URAM
  per core come oggi.
- **Limite:** prova il programma di Parendi sul suo chip, non il chip a 64 KiB del nostro flusso: quello resta A3
  (FIRRTL di lr10 con `WithExtMemSize(0x10000)`, memorie e operazioni nel nostro FNX-IR).

## A2: quanti BRAM per core usa il banco dei registri

**Vivado:** non si può avere qui. La rete della sessione rifiuta www.xilinx.com, download.amd.com e www.amd.com (403),
serve un account AMD, e il livello gratuito di Vivado (BASIC) non ha le Virtex UltraScale+: le ha da CORE in su, a
pagamento; gratis ci sono le Kintex UltraScale+ KU3P e KU5P (RIPORTATO, pagina AMD "Vivado licensing options", letta
il 18/12). La sintesi è fatta con **Yosys 0.72** (`yowasp-yosys` da PyPI, versione fissata) con
`synth_xilinx -family xcup`: famiglia UltraScale+, gli stessi blocchi RAMB36E2 / RAMB18E2 della VU47P. Yosys conta le
celle; non piazza e non dice la frequenza.

**Cosa si sintetizza:** solo il banco dei registri del core: 2.048 registri da 17 bit (`V` 16 bit + `C`, `ISA.md`
§1), 4 letture per ciclo (`LUT` legge 4 registri), lettura sincrona. Il contratto chiede **2 scritture per ciclo**:
"una porta di scrittura dalla rete, oltre a quella della pipeline" (`ISA.md` v1 §4 r. 123; nella v2 la regola è cambiata, vedi sotto).

**Risultato (MISURATO, `a2/sintesi_a2.sh`, `risultati/a2-sintesi.txt` e `a2-*.stat`; il banco dei registri sta sempre in
RAMB, mai in LUTRAM o flip-flop):**

| Variante | Scritture | BRAM da 36 Kb | LUT in più | FF | Core per FPGA (STIMATO) |
| --- | --- | --- | --- | --- | --- |
| 1. 4 copie da 1 lettura e 1 scrittura (come Manticore) | 1 | **4** (4 RAMB36E2) | 0 | 0 | **420 / 504** (tetto BRAM) |
| 2. Tabella "chi ha scritto per ultimo" (LVT) in flip-flop, vettore `reg [2047:0]`; 2 banchi × 4 copie | 2 | 8 (8 RAMB36E2) | 10.836 | 2.052 | 95 / 114 (tetto LUT) |
| 2b. Come la 2, tabella scritta come array `reg lvt [0:2047]` | 2 | 8 | 6.959 | 2.052 | 144 / 173 (tetto LUT) |
| 2c. Come la 2, tabella col metodo XOR (LaForest e Steffan): due tabelle da 1 scrittura in LUTRAM, messe da Yosys | 2 | 8 | 2.872 (312 di logica + 320 RAM64M8 da 8 LUT) | 4 | 195 / 234 (tetto LUTRAM; BRAM 210 / 252) |
| 2d. Come la 2c, tabelle fatte a mano con 64 RAM64M8 (5 delle 8 letture di ogni blocco usate) | 2 | 8 | 797 (285 di logica + 64 RAM64M8) | 4 | **210 / 252** (tetto BRAM) |
| 3. Banco diviso: registri 0-1.023 scritti dalla pipeline, 1.024-2.047 dalla rete | 2 | **4** (8 RAMB18E2) | 68 | 4 | **420 / 504** (tetto BRAM) |
| 4. 2 copie a frequenza doppia, porta doppia (non sintetizzata) | 2 | 2 (STIMATO) | — | — | 533 / 640 (tetto URAM), con il core a metà della frequenza dei BRAM (sotto) |

Core per FPGA = min(URAM, BRAM, LUT, LUTRAM) (STIMATO, `a2/conti_a2.sh`, `risultati/a2-conti.txt`, due modi con gli
stessi numeri): URAM con O8 "1 core su 4" 533 / 640; BRAM floor(1.680 / b) e floor(2.016 / b); LUT con 1.303.640 LUT
(= 2.392 core × 545, `CAPACITA.md` r. 104; la VU47P ne ha 1.304K, guida AMD UltraScale+) e 545 LUT per core di
Manticore più i LUT in più della variante (anche le celle `INV` e gli 8 LUT di ogni RAM64M8); LUTRAM con 36,7 Mb di RAM
distribuita della VU47P (RIPORTATO, guida AMD UltraScale+; Mb binari, 2^20 bit, come i 70,9 Mb di BRAM = 2.016 × 36.864
bit) e 512 bit per RAM64M8, supponendo tutta la LUTRAM libera per i banchi (è un tetto). Il secondo modo conta i BRAM dalla
forma dei blocchi (RAMB36E2 = 2.048 × 18, RAMB18E2 = 1.024 × 18) e rilegge LUT e LUTRAM con awk: stessi numeri.

**Le varianti 2b, 2c e 2d fanno la stessa cosa della 2** (MISURATO, `a2/equivalenza_a2.sh`, `risultati/a2-equivalenza.txt`):
Verilator 5.054, 200.000 cicli con scritture casuali su pochi registri (lo stesso registro scritto dalle due porte in
cicli vicini, mai nello stesso ciclo) e confronto con un modello di riferimento: 799.996 letture controllate, 0 cicli con errori
per le varianti 2, 2b, 2c e 2d (RAM64M8 simulata con il modello di Yosys). La stessa prova con la 2c e la 2d rotte
apposta (metà delle scritture della rete perse) dà 133.216 cicli con errori: la prova vede gli errori. È una prova
sull'RTL, non sulla rete dopo la sintesi. Le varianti 2b e 2c vengono dal revisore gstack del giro 1, la 2d dal
revisore esterno del giro 2.

**Una quarta forma con 2 scritture, non presa:** XOR sui dati (banco P scritto dalla pipeline, banco N dalla rete,
valore = P ^ N, 10 RAMB36E2, proposta dal revisore esterno del giro 1: 168 / 201 core, tetto BRAM). Dà meno core della 2d, la
scrittura arriva un ciclo dopo (serve un ciclo in più o un inoltro, lo dice il revisore stesso) e la sua prova teneva le
due porte su registri diversi (pipeline in 0x00-0x3f, rete in 0x40-0x7f di ogni blocco da 128), quindi non provava lo
scontro sullo stesso registro.

**Cosa vuol dire:**
- Con il contratto v1 (2 scritture) e un clock solo, tutte le forme sintetizzate usano 8 BRAM per core: il tetto
  è **210 / 252 core per FPGA**, e la 2d lo raggiunge. È **meno dei 266 / 320 di oggi** (`CAPACITA.md` r. 101, -21%):
  con `ISA.md` v1 §4, O8 non aggiunge core (il tetto passa dalle URAM ai BRAM) e il +58% di O8 non c'è. Con 1
  scrittura o con il banco diviso si resta a 4 BRAM e **420 / 504**: il doppio di 210 / 252.
- **Frequenza della variante 4 (RIPORTATO, AMD DS923 tab. 33):** i BRAM della Virtex UltraScale+ arrivano a 718 / 637 /
  575 MHz in modo READ_FIRST (gradi -3 / -2 / -1) e a 825 / 737 / 645 MHz in WRITE_FIRST o NO_CHANGE. A frequenza
  doppia il core va al più alla metà: 359 / 318 / 287 MHz (READ_FIRST, quello dei nostri banchi) o 412 / 368 / 322 MHz;
  con il grado -2 a 0,72 V (510 MHz in READ_FIRST) 255 MHz. **La FPGA di AWS F2 è -2E**: grado -2 a 0,85 V, E =
  temperatura "extended" (DS923 tab. 2 e 21; la colonna a 0,72 V vale solo per i -2LE)
  (RIPORTATO, HDK di AWS, `aws/aws-fpga` ramo `f2`, `hdk/common/shell_stable/build/scripts/build_all.tcl`:
  `set DEVICE_TYPE "xcvu47p-fsvh2892-2-e"`): lì il core della variante 4 va al più a 318 MHz in READ_FIRST, e a
  **368 MHz** se in ogni ciclo del core il BRAM fa prima le letture e poi le scritture in due cicli suoi diversi (così
  può stare in NO_CHANGE, 737 MHz; le due scritture vanno sempre su registri diversi, `ISA.md` v1 r. 124-125; idea del
  revisore esterno del giro 5, STIMATO, non sintetizzata).
  Sono tetti del solo BRAM: il core intero si vede con la sintesi della fase 3 (O1).
- Manticore non ha questo problema: i messaggi della rete diventano istruzioni `SET` scritte nella memoria di
  programma, quindi il banco ha una sola porta di scrittura (RIPORTATO, arXiv 2301.09413, app. A.2: "Each message is
  translated on the fly to a SET instruction and is written into instruction memory"; §5.1: "four write-mirrored and
  identical BRAMs"). `ISA.md` v1 r. 126 diceva "Differenza da Manticore: nessuna", ma la r. 123 (porta della rete in più) era
  una differenza (corretto nella v2).
- **Raccomandazione (decisione di Mirco, perché cambia il contratto `ISA.md` §4):** tenere 4 BRAM per core in uno di
  due modi. (a) Come Manticore: la porta della rete scrive nella memoria di programma come `SET` (1 scrittura nel
  banco, variante 1); costa un'istruzione per messaggio ricevuto e una porta di scrittura sulla memoria di programma
  (da mettere d'accordo con A5, che vuole la seconda porta della URAM di programma per un secondo programma). (b) Banco diviso (variante 3): i `SEND` scrivono solo
  nei registri 1.024-2.047, la pipeline solo in 0-1.023; nessuna istruzione in più, ma metà dei registri per ciascuno.
  Con tutti e due restano i 420 / 504 core per FPGA usati per O8. La variante 4 (2 BRAM, 2 scritture, `ISA.md` v1)
  darebbe 533 / 640 con O8 "1 su 4" (640 / 768 con "1 su 8", che con 2 BRAM conviene, `N4-MEMORIA.md` "In breve"
  punto 2; e lì O5 si riapre, punto 3) senza cambiare il contratto, ma con il core al più a 368 MHz sulla FPGA di F2
  (sopra): va bene
  solo se la frequenza scelta per il core nella fase 3 sta sotto quel tetto. Con il contratto v1 e un clock solo:
  210 / 252 (variante 2d).
- **Decisione di Mirco (19/12, 07:40 UTC): banco diviso (b).** La misura dopo la decisione (`BANCO-DIVISO.md`) mostra
  che la metà per la pipeline non basta a 3 core di Gemmini su 80, e che la rete usa al più 133 registri: il contratto
  (`ISA.md` v2) dà alla rete i registri 1.792-2.047 (Rn = 256, parte della rete in LUTRAM), sempre 4 BRAM e 420 / 504
  core per FPGA. Rn = 256: proposto da Claude, confermato da Mirco il 19/12.

## Revisione

Piano: `plan-eng-review` (`gstack/10-plan-eng-review-a4-a2.md`, NON PULITO: 1 ALTO, 5 MEDIO, 3 BASSO) e revisore
esterno (`gstack/revisore-esterno-piano-a4-a2.md`, PULITO: 2 MEDIO, 1 BASSO); tutti corretti nel piano.

| Giro | gstack `review` (full, `--all-specialists`) | Revisore esterno (altra istanza di Claude, solo file e domanda) | Correzioni |
| --- | --- | --- | --- |
| 1 | PULITO: 0 CRITICO, 0 ALTO, 2 MEDIO (95 / 114 dipende da come è scritta la tabella LVT: come array 144 / 173, XOR in LUTRAM 186 / 223; la doppia frequenza regge 2 scritture), 1 BASSO (`sintesi_a2.sh` ricopiava `.stat` vecchi se Yosys non li scriveva) — `gstack/11-review-a4-a2.md` | PULITO: 0 CRITICO, 0 ALTO, 1 MEDIO (con XOR sui dati 168 / 201, non 95 / 114), 2 BASSO (1.303.640 attribuito a `CAPACITA.md` §2; celle `INV` non contate) — `gstack/revisore-esterno-a4-a2.md` | varianti 2b e 2c sintetizzate e provate in simulazione contro un modello; XOR sui dati scritto con i motivi per cui non è preso; doppia frequenza con 2 scritture; controllo delle statistiche in `sintesi_a2.sh` (provato con `YOSYS=/bin/true`: si ferma); fonte di 1.303.640; `INV` e LUTRAM nei conti |
| 2 | PULITO: 0 CRITICO, 0 ALTO, 0 MEDIO, 2 BASSO (36,7 Mb contati in decimale, sono binari: 195 / 234, non 186 / 223; il tetto LUTRAM suppone tutta la LUTRAM libera, non scritto) — `gstack/12-review-a4-a2-giro2.md` | PULITO: 0 CRITICO, 0 ALTO, 1 MEDIO (186 / 223 viene da come Yosys mette le tabelle: a mano con 64 RAM64M8 si arriva a 210 / 252), 2 BASSO (Mb binari; il tetto di frequenza dei BRAM per la variante 4 c'è già nel DS923) — `gstack/revisore-esterno-a4-a2-giro2.md` | variante 2d sintetizzata e provata in simulazione; Mb binari nei conti; tetto LUTRAM scritto fra i NON verificato; frequenza dei BRAM (DS923 tab. 33) per la variante 4; "nelle forme provate" in `N4-MEMORIA.md`; 2b e 2c attribuite al revisore gstack; nella prova "letture controllate" e "cicli con errori" |
| 3 | PULITO: 0 CRITICO, 0 ALTO, 0 MEDIO, 1 BASSO (`a2-sintesi.txt` scritto prima dell'ultima riga di commento dello script) — `gstack/13-review-a4-a2-giro3.md` | PULITO: 0 CRITICO, 0 ALTO, 1 MEDIO (non era scritto che con `ISA.md` §4 com'è i core scendono a 210 / 252, sotto i 266 / 320 di oggi, e O8 non aggiunge core), 2 BASSO (stesso `a2-sintesi.txt`; "7,2 GB" era la memoria di Verilator, non i file) — `gstack/revisore-esterno-a4-a2-giro3.md` | script rilanciato (celle uguali); 210 / 252 contro 266 / 320 scritto in A2 e in `N4-MEMORIA.md` "In breve" punto 2; Verilator 1,29 GB di file e 7,2 GB di memoria; 2d "5 delle 8 letture"; grado -2 a 0,72 V (255 MHz) e grado di F2 cercato e non trovato |
| 4 | PULITO: 0 CRITICO, 0 ALTO, 1 MEDIO (il grado della FPGA di F2 si trova: -2, nell'HDK di AWS), 2 BASSO ("In breve" punto 2 senza "un clock solo"; i "MB" di Verilator sono MiB) — `gstack/14-review-a4-a2-giro4.md` | PULITO: 0 CRITICO, 0 ALTO, 1 MEDIO ("In breve" punto 2 senza "un clock solo" e "nelle forme provate", senza banco diviso e variante 4), 0 BASSO — `gstack/revisore-esterno-a4-a2-giro4.md` | grado -2 di F2 (controllato nell'HDK) e tetto 318 MHz; frase di "In breve" spostata in fondo al punto 2 con tutti i limiti; unità di Verilator; nota sulla porta della memoria di programma e A5; `ISA.md` r. 123 |
| 5 | PULITO: 0 CRITICO, 0 ALTO, 0 MEDIO, 2 BASSO ("In breve" punto 3 dà O5 a 316-370 senza dire "con 4 BRAM per core"; l'HDK di AWS manca in cima fra i RIPORTATO) — `gstack/15-review-a4-a2-giro5.md` | PULITO: 0 CRITICO, 0 ALTO, 1 MEDIO (la variante 4 non ha bisogno di READ_FIRST: letture e scritture in cicli diversi del BRAM, NO_CHANGE, 368 MHz e non 318), 2 BASSO (con 2 BRAM conviene N = 8: 640 / 768, e O5 si riapre; HDK di AWS in cima) — `gstack/revisore-esterno-a4-a2-giro5.md` | 368 MHz (318 in READ_FIRST) in A2 e in `N4-MEMORIA.md`; 640 / 768 con "1 su 8" e O5 che si riapre; "con 4 BRAM per core" nel punto 3 di "In breve"; HDK di AWS fra i RIPORTATO |
| 6 | PULITO: 0 CRITICO, 0 ALTO, 0 MEDIO, 1 BASSO (il tetto di 368 MHz in "In breve" di `N4-MEMORIA.md` senza fonte ed etichetta in cima) — `gstack/16-review-a4-a2-giro6.md` | PULITO: 0 CRITICO, 0 ALTO, 0 MEDIO, 1 BASSO ("versione E": la E è la temperatura, -2E vuol dire 0,85 V) — `gstack/revisore-esterno-a4-a2-giro6.md` | riga STIMATO/RIPORTATO in cima a `N4-MEMORIA.md`; "-2E" spiegato |
| 7 | PULITO: 0 rilievi — `gstack/17-review-a4-a2-giro7.md` | PULITO: 0 rilievi — `gstack/revisore-esterno-a4-a2-giro7.md` | nessuna |

Esito: 7 giri, tutti PULITO; l'ultimo con 0 rilievi da tutti e due i revisori. Nei giri 1-6 i revisori hanno
rilanciato sintesi, conti, simulazione e una corsa di A4 e ottenuto gli stessi risultati. I sotto-specialisti della
skill `review` sono stati applicati in fila dallo stesso revisore (lo strumento per lanciarli separati non c'era);
Codex non è installato, quindi il revisore esterno è sempre un'altra istanza di Claude con solo i file e la domanda.
