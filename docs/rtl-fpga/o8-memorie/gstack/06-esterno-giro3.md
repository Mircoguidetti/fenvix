# O8, giro 3: revisore esterno indipendente (23/12/2026)

Letti `RISULTATI-O8.md`, `PIANO-O8.md`, tutto `lab/rtl-fpga/o8-memorie/`, N4 §3 e §5, NUMERI §1, RISULTATI-LR10, corsia-calendario, ISA, stima
Yosys, P10. Rapporti precedenti in `gstack/` non letti. 19 compilazioni di lr10 senza stato morto rifatte o aggiunte (una alla volta, al più 5,5 GB)
e una di Gemmini.

**Verdetto: PULITO.** 0 CRITICO, 0 ALTO, 1 MEDIO, 1 BASSO.
Il documento risponde alla domanda: O8 costa circa zero in VCPL, e da 266 a 420 core lr10 guadagna poco. "Tenere O8, N 4" regge.
Va dichiarato che su lr10 i core in più fino a 331 non dipendono da O8.

## Confermati (rifatti da me)

- **Conti:** `conti.py` e `conti.sh` ridanno `conti.txt` e `conti-awk.txt` senza differenze; `confronta.sh`: 187 righe e 32 tetti uguali. Le
  tabelle dei §1, §2 e §3 corrispondono. I JSON sono 210, cioè 209 più la corsa `oggi`.
- **Strumento:** le 161 e 945 memorie delle corse N 0, seme 1, stanno nella stessa FPGA e nello stesso core di N4 (0 diverse).
- **Corse rifatte:** Gemmini `80:4:1` → 3.963; lr10 `5:420:4:3` → 2.584. Uguali ai salvati.
- **Costo di O8 su tutta la macchina** (il documento a 331 core ha il confronto a coppie solo sulla FPGA 5): fatte le altre 7 FPGA a 331 senza O8, seme 1.

  | FPGA | 0 | 1 | 2 | 3 | 4 | 5 | 6 | 7 | macchina |
  | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
  | senza O8 (mie; la 5 salvata) | 2.507 | 2.513 | 2.548 | 2.522 | 2.501 | 2.570 | 2.568 | 2.543 | **2.570** |
  | N 4 (salvate) | 2.517 | 2.514 | 2.550 | 2.540 | 2.510 | 2.570 | 2.556 | 2.534 | **2.570** |

- **"Sopra 331 core lr10 non va più veloce" regge con il doppio dei semi.** FPGA 5, semi 1-6 (4-6 miei):
  - 331 N 4: 2.570 2.843 2.568 2.540 2.991 2.642, mediana 2.606, migliore 2.540;
  - 400 N 2: 2.382 2.788 2.770 2.540 2.747 2.614, mediana 2.680, migliore 2.382;
  - 420 N 4: 2.710 2.676 2.584 2.522 2.559 2.697, mediana 2.630, migliore 2.522.
  Il 1,22 di N 2 a 400 core viene da un solo seme su 6.
- **Tetto, 320 → 504:** a 320 senza O8 la FPGA 5 dà 2.433 e 2.558 con i semi 2 e 3 (2.607 con l'1). La più lenta diventa la 6 (2.592), contro 2.583 a
  504: 1,00. "Non cambia niente" regge (a 504 resta un seme solo).
- **Fonti:** lr10 a 266 e 320, 1.153 operazioni per core, t_x 2,74-6,38 µs, 35,96 µs, 3.889 → 1.831, 20 BRAM, 2.288 e 3.045 LUT, 1.303.680 e
  600.960 LUT, coda da 512 del v4, piano C di P10 (+1 g): tutte presenti nei file citati, con lo stesso valore.
- **Formula e margini:** f / (VCPL + f · t_x) è quella di NUMERI §1; i margini 2,9-3,2, 2,7-3,1 e 2,4-2,7 tornano.

## Da correggere

**M1 (MEDIO). Su lr10 "senza O8" è compilato con 1 URAM di dati per core, ma i core sono contati con 2.** I 266 / 320 vengono da 3 URAM per core
(1 programma + 2 dati). Il compilatore però dà a ogni core la memoria più grande del chip (`compila.py` r. 80-83), e in questo lr10 è di 8.192
parole (RISULTATI-LR10 §2): W esce 16.384, cioè 1 URAM.
- Prova: `jq '[.nome,.W,.parole_memoria_max]' risultati/lr10*/*-N0-*.json` → W 16384 e al più 16.384 parole in tutte le corse N 0 di lr10.
  Gemmini e 64 core hanno invece W 32768: per loro il conto è giusto.
- Con 1 + 1 URAM i core senza O8 sono 800 / 2 = 400 e 960 / 2 = 480 per le URAM, e **331 / 398 per le LUT: gli stessi di O8**. A 331 core
  senza O8 il VCPL della macchina è 2.570, uguale a N 4 (tabella sopra).
- Effetto: il lettore attribuisce a O8 il guadagno 1,09-1,16 di lr10. Con un core da 1 URAM di dati lr10 lo ha anche senza O8. O8 dà quel
  guadagno solo se lo stesso motore deve ospitare anche chip con una memoria oltre 32 KiB (64 core, Gemmini, o lr10 con il banco di prova da
  64 KiB nel motore). È una buona ragione per tenerlo, e la raccomandazione non cambia, ma va scritta.
- Correzioni esatte:
  1. "In breve" punto 2, in fondo: "I 266 / 320 contano 2 URAM di dati per core, che servono al 64 core e a Gemmini. Questo lr10, senza la memoria
     del banco di prova, ne usa 1 (W 16.384): con un core da 1 URAM di dati starebbe in 331 / 398 core anche senza O8, con lo stesso VCPL (2.570).
     Su lr10 il guadagno viene quindi dai core in più, non da O8."
  2. "In breve" punto 5: "senza, i core sono al più 266 / 320" → "senza, un motore che ospita anche memorie da 64 KiB ha al più 266 / 320 core".
  3. §3, sotto la tabella: "La colonna 'senza O8' vale con 2 URAM di dati per core; con 1 sola (memorie fino a 32 KiB) la riga 2 dà 331 / 398."
  4. §2, tabella di lr10: aggiungere la riga "331, senza O8 (1 URAM di dati): 2.570 (seme 1)", se le 7 corse vengono salvate in `risultati/lr10sm/`.
     I JSON sono in `/tmp/revD3/`; comando: `lr10.py /tmp/lr/sm/pezzi --o … --proc 1 {0,1,2,3,4,6,7}:331:0:1`.

**B1 (BASSO). Conteggio delle corse.** §6 dice "lr10 vero (94 corse)" e §7 "aggiunte 60 corse"; i JSON sono 34 + 61 = 95
(`ls risultati/lr10/*.json | wc -l`, idem `lr10sm`), e solo così torna il 209 in cima (68 + 46 + 95). Correzione: "95 corse" al §6 e "61" al §7.

## Aperti (già dichiarati nel documento, non sono rilievi)

- Core per FPGA e clock: solo con Vivado. VCPL con il compilatore v4 e con la corsia: non misurato.
- lr10 a 504 core con altri semi: non rifatto (circa 6 GB per corsa, al limite della memoria concessa).
- Programmi di lr10 intero mai eseguiti; un solo seme della divisione fra FPGA.

## Conteggio

CRITICO 0, ALTO 0, MEDIO 1, BASSO 1. **PULITO.** M1 è una condizione non dichiarata: non cambia nessun VCPL misurato né la scelta di N.
