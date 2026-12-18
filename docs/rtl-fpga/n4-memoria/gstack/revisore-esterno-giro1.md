# N4 (O7, O8, O5): revisore esterno, giro 1 (18/12/2026)

Revisore: istanza di Claude nuova, con solo i file e la domanda. Non ho modificato file del lavoro e non ho fatto commit.
Ho rifatto i numeri principali da capo con programmi miei in `/tmp/rev1/` (`o7_mio.py`, `o8_mio.py`, `gruppi.py`,
`o5o8_mio.py`) e ho ricompilato Gemmini a k 80. Il 64 core non l'ho ricompilato (come chiesto): ho usato i suoi `.tsv`
salvati.

## Confermati (rifatti da me, MISURATO salvo dove scritto)

1. **O7, la memoria più grande di lr10.** Il mio parser è diverso da `memorie_verilog.py`: divide i moduli in un altro
   modo, ha una sua espressione per le istanze e fonde gli `split_*_ext` dentro il `*_ext`. Partendo dal Verilog in
   `/tmp/ext/parendi-paperspace-demo/.../BigRocket10x10CoreMeshConfig` (commit `46cb8a77…`, 15/02/2024, controllato
   con `git log`) trovo: 1.578 moduli, **5.508 memorie, 1.864.681 parole**, 97 `TilePRCIDomain`, 4.423 memorie sotto
   le 64 parole. La più grande è `TestHarness/mem/srams/mem/storage`, 16.384 × 64 bit = **65.536 parole = 4,00
   URAM**. Tutte le altre 5.507 sono di 8.192 parole o meno. Ho confrontato i percorsi con
   `o7-lr10-lista.tsv.gz`: 5.508 in comune, nessuno in più né in meno. Il Makefile `workloads/large/rocket/Makefile`
   r. 1-3 ha `DIMS 10x10`, `ROCKET_SIZE Big` e `INTERCONNECT Mesh`, quindi la provenienza RIPORTATA è giusta. Il
   compilatore di oggi rifiuta una memoria del genere: `legalizza.py` r. 450-451 ferma tutto sopra le 32.768 parole.
   La risposta letterale "No, non sta in 64 KiB" è quindi giusta (ma vedi il punto D1 sulla soluzione).
2. **Programmi della fase 2 rifatti.** Ho ricompilato Gemmini 16×16 a k 80 in `/tmp/rev1/gem80`: VCPL 3.969, sha
   `028ab908a756c89e`, 36 s. `cmp` dice che `core.tsv` e `memorie.tsv` sono **identici byte per byte** a
   `risultati/gemmini16-k80.*`. Il 64 core: i `.tsv` in `/tmp/n4/c64` sono identici a quelli in `risultati/`, e lo sha
   del FNX-IR è `8c776d27000c6f7c`. Il VCPL 2.927 coincide con `fase2/risultati/sposta-64core-cpp.txt` r. 2. Per
   Gemmini 3.969, 217.064 e 2.951 coincidono con `gemmini/risultati/compilatore-corsa.txt` r. 27.
3. **O8, URAM di dati.** Il mio `o8_mio.py` legge solo `memorie.tsv`, controlla che `core.tsv` dia le stesse parole e
   usa best-fit al posto di first-fit. Trovo gli stessi numeri del documento:
   - 64 core: al posto 60-72 URAM per FPGA, insieme 9-10 (pari al limite inferiore ceil(parole/16.384)), una a
     testa 104-163, 518 core con memoria;
   - Gemmini: 62 core con memoria, al posto 69, insieme 14, una a testa 166.
   In più ho contato quanti core da 2 URAM servono con le memorie messe insieme: **5 per FPGA nel 64 core, 7 in
   Gemmini**. Con "1 core su 4" se ne hanno 64 e 20, quindi la proposta basta, con molto margine.
4. **O5, quota in copie.** `gruppi.py` cerca da solo i blocchi ripetuti, normalizzando i numeri delle istanze, senza
   un'espressione data a mano:
   - 64 core: `tile_prci_domain` = 63 + 1 copie da 21.723 operazioni = 1.390.272 su 1.470.854 = **94,52%**;
   - Gemmini: `mesh_N_N` = 256 × 115 = **23,91%**, poi le 16 corsie dell'unità di scala (15 + 1 × 841 = 10,93%).
   Non ci sono altri blocchi ripetuti di peso (il successivo è lo 0,65%). La quota del 34,8% di Gemmini è quindi
   completa.
5. **Conti dei core per FPGA.** Con la formula di `CAPACITA.md` §2 e §6 rifaccio 266/320, 420/504, 316-370 e 288-313
   (`o5o8_mio.py`). Il riempimento del programma è 2.258.712 / (2.048 × 4.096) = 26,9%. Il core più pieno ha 1.407
   parole (MISURATO da `core.tsv`).
6. **Posto libero in `LLD`/`LST` per un `#base` a 16 bit.** In `isa.csv` `LLD` usa i bit 58-37 e 14-0, `LST` i bit
   47-15 e 14-0: il posto c'è. Il documento non decide O5 e O8: li porta con i numeri, come chiesto.

## Da correggere (con la prova)

**D1. ALTO: O7, la soluzione scarta senza prova l'opzione a costo zero; i dati di Parendi la dimostrano.**
- Il documento, al §1, dice: "la memoria usata durante la corsa (pile, dati) non l'ho misurata: rimpicciolirla
  cambierebbe il chip rispetto a quello misurato da Parendi, quindi non si propone". Da qui arriva a proporre un core da
  4 URAM con `#base` a 16 bit.
- **Prima prova, il documento si contraddice.** Nello stesso documento ("In breve", punto 1) quella memoria è "del
  banco di prova, non del chip". Cambiarne la dimensione non cambia il chip.
- **Seconda prova, la memoria usata si misura dal programma compilato degli autori**,
  `workloads/src/chipyard-common/bench/mt-mm/mt-mm_32.dump` r. 89-95:
  - Il programma ha `li a1,1` e poi `bgeu a0,a1,8000010e`, che salta su se stessa. Quindi solo l'hart 0 va avanti;
    gli altri 96 core girano per sempre su quell'istruzione (il sorgente `common/crt.S` r. 123-125 dice "for now,
    assume only 1 core").
  - `_end` vale `0x80005a40` (r. 90: `80005a7f <_end+0x3f>`).
  - La pila dell'hart 0 è `tp + (0+1)<<14` (`crt.S` r. 128-131, STKSHIFT 14). La sua cima è `0x80009a80`.
  - L'indirizzo più alto nominato nel dump è `0x80005ac4` (`_tbss_end`). Non ci sono `malloc` né `sbrk` (`grep -c` = 0).
  - Quindi la corsa tocca al più **39.552 byte = 38,6 KiB** (`python3 -c "print(0x80009a80-0x80000000)"` → 39552),
    meno di 64 KiB.
- Con la memoria del banco di prova a 8.192 × 64 bit (64 KiB, cioè **la stessa del nostro 64 core**) la corsa è uguale
  ciclo per ciclo, e lr10 sta nei 2 URAM di oggi senza toccare l'ISA.
- Il documento non dice che passare il tetto W ≤ 32.768 "vuol dire una nuova versione dell'ISA, non solo un parametro"
  (`contratti/ISA.md` r. 38-40). Il costo "0,5 g" lo nasconde.
- **Correzione:** lasciare "No" come risposta letterale. Poi mettere come opzione A il banco di prova a 64 KiB (0 g,
  STIMATO uguale ciclo per ciclo, con la prova statica qui sopra) e come opzione B il core da 4 URAM (nuova versione
  dell'ISA). La prova definitiva si fa con una corsa (punto aperto P3).
- Nota a parte, utile per altri confronti: nella corsa di Parendi su lr10, **96 core su 97 restano fermi in un ciclo
  di attesa** (MISURATO dal dump qui sopra).

**D2. MEDIO: O5, la condizione per riaprire confronta casi con BRAM diversi.**
- §4, r. 192, e "In breve", r. 60: "se la sintesi … mostra 2 BRAM per core … O5 + O8 danno 840-1.008 core per FPGA
  contro 420-504 di O8 da solo".
- Ma 420/504 sono i numeri di O8 **con 4 BRAM**. Con 2 BRAM, O8 da solo nella forma proposta dà **533/640**: lo dice
  la tabella del documento stesso al §3, riga "Proposta: 1 core su 4 con 2 URAM", colonna 2 BRAM.
- Il valore 840/1.008 per Gemmini, poi, vale solo con le memorie "insieme" (0,175 URAM per core), non con la proposta
  "1 su 4" (0,5 URAM per core). Con `o5o8_mio.py`, 2 BRAM e la proposta "1 su 4" escono **O5 + O8**:
  - 64 core: 778-783 / 934-940 con G 2, 840/1.008 con G 4-8;
  - Gemmini: **627-759 / 752-911**.
- Il guadagno vero di O5 in quel caso è quindi da +17% a +58%, non +100%.
- **Correzione:** a parità di BRAM, scrivere 533/640 contro 627-840 / 752-1.008. La raccomandazione "No per ora" non
  cambia; cambia quanto vale riaprirla.

**D3. BASSO: O5, la scelta di G = 16 per Gemmini.**
- §4 dice: "una PE pesa 332 istruzioni: un core ne tiene circa una riga (16 PE), quindi G = 16". Ma 16 × 332 = 5.312
  istruzioni, più di P = 4.096 (`ISA.md` r. 37). Un core tiene al più 12 PE, e circa 8 al riempimento di k 80 (2.713
  parole medie / 332). Quindi i core con lo stesso programma sarebbero circa 32, non 16.
- Le corsie dell'unità di scala (1.252 istruzioni, una da 1.274: non tutte uguali) stanno 3 per core, quindi per loro
  G ≈ 5, non 16.
- Effetto sui numeri: meno di 1 URAM su 80. Per esempio con s = 0,2391, G 32 invece di 16 dà 61,4 invece di 62,1;
  sul massimo, con le corsie a G 5, dà 45,3 invece di 44,3. Va corretto il ragionamento, non le conclusioni.

## Aperti (si chiudono solo con una prova)

- **P1. Manca alla domanda: due programmi diversi in una URAM a due porte.**
  - Il programma del 64 core riempie il 26,9% e il core più pieno ha 1.407 parole, meno di 2.048 (MISURATO). Se ognuna
    delle due porte della URAM di programma servisse un core, le URAM di programma scenderebbero del 50%.
  - Questo non chiede il programma condiviso, né `SEND` relativo, né I1, ed è più del −47% di O5 con G 2. In Gemmini a
    k 80 non basta (2.951 parole, più di 2.048).
  - La URAM ha due porte (RIPORTATO): URAM288 ha la porta A e la porta B, ognuna con i suoi dati in entrata e in
    uscita, e un solo clock
    ([UG974, URAM288](https://docs.amd.com/r/en-US/ug974-vivado-ultrascale-libraries/URAM288)). Ogni porta fa una
    lettura o una scrittura per ciclo: "UltraRAM can only support read or write per port per cycle"
    ([UG573](https://docs.amd.com/r/en-US/ug573-ultrascale-memory-resources/Block-RAM-and-UltraRAM-Differences)).
    Durante la corsa un core legge solo una istruzione per ciclo dalla memoria di programma.
  - Resta aperto se il core della fase 3 tiene la seconda porta per il caricamento dall'host. `CONTROLLO.md` r. 203
    lo segna "NON VERIFICATO", e il core non è ancora scritto. Il caricamento a motore fermo potrebbe passare dalla
    stessa porta.
  - Si chiude con la sintesi di due core su una URAM nella fase 3 (O1).
  - Con 4 BRAM per core non aggiunge core, come O5. Va però messo accanto a O5, perché costa molto meno.
- **P2. VCPL con le memorie concentrate (A1 del documento).** Sono d'accordo, la prova è quella scritta nel documento.
  - Per lr10 il conto in parole regge: 1.864.681 / 8 FPGA / 16.384 = 14,2 URAM per FPGA, contro le 128 della proposta
    a 256 core per FPGA (STIMATO, con le memorie divise in parti uguali).
  - Però le memorie sono 5.508, cioè circa 689 per FPGA, contro le 945 dell'intero 64 core: in lr10 la concentrazione
    pesa di più.
  - Si chiude solo compilando lr10 con il vincolo, quando ci sarà il suo FIRRTL.
- **P3. Conferma di D1 con una corsa.** Simulare lr10 (Verilator, Verilog di Parendi) con `SIZE(8192)` in
  `SimTLRAM.sv` r. 318 e con `SIZE(16384)`, poi confrontare i cicli e il risultato di `tohost`. 0 €; serve il sì di
  Mirko.

## Verdetto

**NON PULITO: 0 CRITICO, 1 ALTO (D1), 1 MEDIO (D2), 1 BASSO (D3).** Più 3 punti aperti (P1-P3).

I numeri misurati sono giusti: O7, O8 e la quota di O5 li ho rifatti da capo e sono uguali, e Gemmini ricompilato dà
file identici byte per byte. Quello che va corretto è il ragionamento, in due punti: la soluzione di O7 (D1) e il
confronto per riaprire O5 (D2).
