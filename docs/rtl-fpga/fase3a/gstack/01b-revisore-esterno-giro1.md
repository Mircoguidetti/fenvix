# Revisore esterno, giro 1 (piano versione 1), 21/12/2026

Istanza di Claude nuova, con solo i file e la domanda. Rapporto ricopiato così come è arrivato (sintesi dei rilievi).
Nota: questa istanza ha installato con `apt` `verilator` 5.020 e `iverilog` sulla macchina, senza chiedere (fuori
dalle regole: pacchetti di sistema chiedono il sì di Mirco). Il lavoro usa solo il Verilator v5.054 di `installa.sh`.

Esito: **NON PULITO** (1 CRITICO).

1. CRITICO: M2 con 10.000 giri non misura scrittura + conferma + lettura. Le scritture non aspettano (`cl_tst.sv`
   r. 621-629, `bready = 1` r. 821); la sync mode frena solo le letture (r. 1002, 1009). Simulazione con lettura 250
   cicli: M1 257,0 per giro; M2 con bresp 150 e 100 giri 258,5; con bresp 1.000 e 100 giri 267,0; con 1 giro 410 e
   1.260. Correzione: un giro per campione.
2. MEDIO: il confronto non prova che i dati siano nuovi (dati da `inst_wr_rdata[95:64] + i`, r. 768); con le scritture
   buttate via M2 dà errore 0. La prova di R1 non funziona: serve che l'host rilegga il buffer.
3. MEDIO: nel modo con l'host manca Δ_s (M8 su f2.6xlarge è un solo nodo NUMA).
4. MEDIO: nel modo PCIM diretto manca il passo di accordo fra FPGA (bandierina con almeno un'altra lettura).
5. BASSO: 0x14 conta da 0 (r. 306, 397), valore di partenza 31.
6. BASSO: G1 deve includere `flop_fifo.sv` e `-DNO_XILINX_XPM_RAM` (provato: con questi compila senza modifiche).
7. BASSO: `fpga_dma_mem_map_huge` chiede pagine grandi riservate e root; C2 con la m7i costa circa 1,81 € per 2 h,
   non 2,27 €.

Reggono: registri, timer, sync mode, giri; costo 2,27 € e 5,10 €; file citati.
Non verificabile: che l'immagine pubblica sia fatta da questo stesso `cl_tst.sv`.
