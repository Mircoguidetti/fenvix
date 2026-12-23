# O8, giro 4: revisore esterno (23/12/2026)

Istanza nuova di Claude (Codex non installato), solo file e domanda. Il rapporto `06` è stato aperto solo dopo i miei controlli, per confrontare i semi; `07` non letto.

**Verdetto: PULITO. CRITICO 0, ALTO 0, MEDIO 0, BASSO 2.**

Il documento risponde alla domanda e la raccomandazione discende dai dati: a pari core O8 costa in mediana da −0,3% a +1,8%; del +58% di core
lr10 tiene 1,08-1,12 con i t_x stimati; a 331 core va uguale o meglio.

## Confermati (rifatti da me)

- **Compilazioni rifatte** (`lr10.py /tmp/lr/sm/pezzi --proc 1`): `0:331:4:1` dà VCPL 2.517 e 15.570 `SEND`, uguale al JSON. Due corse con il
  seme 4, che nei JSON non c'è: FPGA 5, N 4, 331 core 2.540; 420 core 2.522. Coincidono con quelle del giro 3; con i semi 1-6 riportati lì ho rifatto
  le mediane: 2.606 a 331, 2.680 a 400 (N 2), 2.630 a 420, come nel §2.
- **Conti:** `conti.py` e `conti.sh` rifatti danno i file salvati, senza differenze; `confronta.sh`: 203 righe e 32 tetti uguali.
- **Quante corse:** 69 Gemmini + 46 64 core + 34 lr10 intero + 68 senza stato morto = 217, nessuna con errore; lr10 102.
- **Posto delle memorie senza O8:** 945 su 945 (64 core k 256) e 161 su 161 (Gemmini k 80) nello stesso core e con le stesse parole di
  `n4-memoria/risultati/*.memorie.tsv`.
- **§1:** tutte le righe della tabella, semi e coppie comprese; il massimo fra mediane +2,5% è Gemmini k 80 N 4, il +8,5% un seme su 8.
- **§2, macchina:** VCPL = massimo delle 8 FPGA. 266 → 420 N 4: 3.074 → 2.710 / 2.676 e 2.929 → 2.584, cioè 1,13-1,15 (t_x 0), 1,11-1,12 (2,74),
  1,08-1,09 (6,38). 266 → 331 N 4: 1,14-1,20, 1,11-1,15, 1,09-1,12. 320 → 504: 2.607 → 2.583, 1,01. Margini 2,9-3,2 e 2,7-3,1.
- **FPGA media:** mediana delle 8 da 2.806 a 2.361, 1,19.
- **Lavoro e fila:** 487.492 / 266, 331, 420 = 1.833, 1.473, 1.161; incrocio con 1.260 a 387 core, a 430 con 541.302 istruzioni a 420 core
  (1.289 per core); FPGA 5: 360.539 / 1.386 = 260. Parole mandate dalla FPGA 5: 30+120+260+45+180+0+195+135 = 965.
- **1 URAM di dati per lr10:** nei JSON senza O8 il core più pieno ha 16.384 parole (lr10) contro 32.768 (64 core, Gemmini). Quindi è giusto
  scrivere che il guadagno di lr10 viene dai core e che O8 serve al motore comune; a 331 core con e senza O8 il seme 1 dà 2.570.
- **§3:** tutte le righe rifatte da URAM 800 / 960, BRAM 1.680 / 2.016 e LUT 1.303.680 (`stima-yosys.txt`: 2.288 + 3.045, 320 RAM64M8 di buffer);
  88 BRAM comuni: 353 / 428 e 318 / 385; `XSEND` al più 254 nel 64 core e 68 in lr10.
- **§4:** massimi dei registri; sopra 256 di rete c'è solo `c64/k100-N4-s2` (289; gli altri due semi 83 e 92).
- **64 core:** la più lenta è la FPGA 3 in tutte le corse a k 80, 96 e 126; variazione fra semi 6,3% (k 80) e 14,7% (k 96).

## Da correggere (BASSO)

- **B1. La prova proposta "corsia con O8 a 331 core" (§6, e In breve 3) non sta nelle LUT del §3.** A 331 core finiscono per prime le LUT:
  1.086.400 / 3.273 = 331,9. La corsia scelta, con gli incroci, ne chiede 53.384 (STIMATO, `../corsia-calendario/registri/RISULTATI.md` §1):
  (1.086.400 − 53.384) / 3.273 = **315**; nel tetto (1.303.680 − 53.384) / 3.273 = **382**. Il "costo 0 core" di quel documento vale con il tetto dei
  BRAM, qui no. È il 5% dei core e non cambia la raccomandazione.
  *Correzione:* in §6, dopo "Provare la corsia su lr10 con O8 a 331 core", aggiungere "(con la corsia nella stessa FPGA ne restano circa 315 / 382,
  perché prende 53.384 LUT: STIMATO; la prova va fatta a 315)".
- **B2. §3 punto 3: "−28%" e "622 core" non contano la cassetta del v4, che lo stesso punto dice di tenere nelle LUT.** I due numeri vengono da 805 LUT
  come memoria, con il buffer v2 da 512 × 32 (320 LUT) e nessuna cassetta. Nel v4 coda (XF 512 × 16) e cassetta (2 · CP = 512 × 16,
  `core-v4/rtl/fnx4_core.sv` r. 23 e 210) sono 24 RAM64M8 l'una, 192 LUT, con la stessa resa delle 320 RAM64M8 di Yosys per 4.096 × 32 (STIMATO):
  805 − 320 + 384 = 869. Quindi 500.800 / 869 = **576** core, e la logica per 420 deve scendere a 2.586 − 869 = 1.717, cioè **−30%**.
  *Correzione:* "(−28%; con coda e cassetta del v4 nelle LUT circa 1.720, −30%)" e "le LUT come memoria bastano per 576 core". La conclusione regge
  (576 > 420).

## Aperti (già dichiarati nel documento, non sono rilievi)

- lr10 a 504 core ha un seme solo per FPGA: non rifatto, supera i 6 GB concessi per processo. L'1,01 del tetto resta con quella riserva.
- Core per FPGA e clock (serve Vivado), VCPL con il compilatore v4, t_x su 8 FPGA vere, programmi di lr10 intero mai eseguiti.
- Che la fila sia il freno oltre 331 core è STIMATO, e il documento lo scrive.

## Conteggio

CRITICO 0, ALTO 0, MEDIO 0, BASSO 2. **PULITO.**
