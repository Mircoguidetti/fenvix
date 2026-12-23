# Risultati: i test RISC-V del PicoRV32 sul modello del motore (23/12/2026)

**45 programmi su 45 passano sul modello, e a ogni ciclo il modello è uguale a Verilator** (uscite e stato, sui bit che
in Verilator non dipendono da X). Nessuna differenza trovata. 0 €. In più passa un programma nostro
per `sltu`, un'istruzione che i 45 non provano mai.

| Chip | Programmi | Cicli confrontati | FNX-IR | VCPL (k = 4) |
| --- | --- | --- | --- | --- |
| `base`: PicoRV32 già convertito in fase 1 | 37 su 37 | 55.398 | 1.987 operazioni, 142 registri | 635 |
| `muldiv`: PicoRV32 con moltiplicatore e divisore | 45 su 45 | 67.717 | 2.360 operazioni, 168 registri | 792 |

Tutto MISURATO (`lab/rtl-fpga/fase5/riscv-tests-pico/results/run.txt`, una riga per programma). I cicli
comprendono il programma nostro. Il chip `muldiv` è la seconda forma del PicoRV32 convertita, provata qui per la prima
volta.

## Cosa ha verificato / cosa NON ha verificato
- **Verificato (MISURATO):** ogni programma due volte. Prima contro Verilator, ciclo per ciclo. Poi con la memoria
  comandata dal solo modello, senza Verilator, come nel prodotto: stesso testo, stessa fine, stessi cicli, stessi accessi,
  stessa memoria finale.
- **Verificato (MISURATO, `results/faults.txt`):** la prova vede gli errori. Su 40 istruzioni del programma compilato
  cambiate a caso, 23 danno una differenza con Verilator, 3 fermano il modello, 14 non cambiano niente nei 4 programmi
  usati (se quelle 14 contino in altri programmi non è stato misurato). Senza Verilator se ne vedono 22 (19 dal
  testo sbagliato, 3 perché il modello si ferma): il confronto ciclo per ciclo ne vede 4 in più e non ne perde nessuna. Presi anche tutti gli altri guasti: valore atteso sbagliato, moltiplicazioni sul chip
  che non le ha, un bit cambiato nel moltiplicatore e nel divisore, programmi mancanti, tetto di cicli.
- **Limiti:**
  - 44 programmi si controllano da soli; `simple` prova solo avvio e stampa.
  - Nei 45 programmi `sltu` non c'è mai e `sltiu` una volta sola: per questo c'è `ours/sltu.S`, 26 controlli.
  - È la raccolta che sta nel repository di PicoRV32 (RV32I e M), non tutta riscv-tests: niente interruzioni, istruzioni
    compresse, accessi non allineati, `fence`, `ecall` o CSR.
  - Il moltiplicatore è quello veloce (`picorv32_pcpi_fast_mul`). Quello lento (`ENABLE_MUL=1`) **non si converte**: il
    convertitore si ferma con un messaggio, non dà un risultato sbagliato. Costrutto: `next_rd[j +: CARRY_CHAIN]`
    con `j` di un `for` (`picorv32.v` r. 2264-2265). È un falso allarme del controllo H6-bis, perché `j` non esce mai
    dal vettore; tolto quello, si fermerebbe comunque sul ciclo (Q4, provato nel giro 1 della revisione).
  - Il banco non legge lo stato dentro un blocco `generate` (limite già scritto in `FNX-IR.md` §5). Per questo in
    `chip_muldiv.v` moltiplicatore e divisore stanno accanto al core, sulla sua porta PCPI, e non dentro.
- **NON fatto, è dopo:** Rocket, benchmark (Dhrystone, CoreMark), `$display` e `$finish`, corsa su FPGA vera.

## Cosa serve agli altri lavori
- **Traduttore:** i due limiti sopra sono casi veri di un chip pubblico. Caso piccolo del primo: `picorv32_pcpi_mul` da
  solo, senza parametri.
- **`$display` non serve** per questi programmi: scrivono l'esito in memoria, e il banco lo legge da lì.

## Come rifarlo
Comandi in `PIANO.md` §5. In tutto circa 3 minuti su 4 core (dagli orari dei file), 5 e mezzo con altri lavori sulla
stessa macchina (MISURATO dai revisori del giro 3).

Il codice è stato tradotto in inglese il 23/12 sera e tutto rifatto con gli stessi numeri: piano, controlli e revisione in
`PIANO-traduzione.md`. I rapporti in `gstack/01-06` usano i nomi di prima.

## Revisioni
Skill gstack 1.111.7.0 e, in ogni giro, un revisore esterno nuovo: un'altra istanza di Claude con solo i file e la domanda
(Codex non è installato). Voti: critici / alti / medi / bassi. Rapporti in `gstack/`.

| Giro | Su cosa | gstack | Esterno | Esito |
| --- | --- | --- | --- | --- |
| 1 | piano | plan-eng-review: 0 / 1 / 3 / 4 | 0 / 1 / 0 / 3 | non pulito: la seconda conversione scritta nel piano si fermava. Corretto |
| 2 | piano corretto, codice, risultati | review, tutti gli specialisti: 0 / 0 / 1 / 4 | 0 / 0 / 0 / 2 | puliti tutti e due; il medio era `sltu` mai provata. Corretto |
| 3 | correzioni e tutto da capo, revisori nuovi | review, tutti gli specialisti: 0 / 0 / 0 / 1 | 0 / 0 / 0 / 0 | **puliti tutti e due**. Il basso era la frase sui minuti: corretto e chiuso qui (regola del 22/12: solo bassi). Il codice non è cambiato dopo il giro 3 |
