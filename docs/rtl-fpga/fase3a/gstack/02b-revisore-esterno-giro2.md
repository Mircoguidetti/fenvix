# Revisore esterno, giro 2 (piano versione 2), 21/12/2026

Istanza di Claude nuova, con solo i file e la domanda. Prove con Verilator 5.054 sui file AWS non modificati (banchi in
`/tmp/rev3a/`, fuori dal repo). Sintesi dei rilievi così come sono arrivati.

Esito: **NON PULITO** (1 ALTO, 2 MEDI, 3 BASSI).

1. ALTO: M3/M4 con indirizzo che cresce escono dal buffer da 2 MiB (`fpga_dma_mem.c` r. 123): 1.000 giri × 4 KB =
   4.096.000 B; il contatore dei giri va in OR sull'indirizzo (r. 700, 728, 1234, 1238). Banco: `araddr` fino a
   base + 0x3e7000. Correzione: al più 512 giri con shift 12 e base allineata a 2 MiB, controllo nella piattaforma.
2. MEDIO: abbassare 0x14 senza "read reset" (0x0c bit 1, r. 432, 935, 940) fa partire fino a 493 letture insieme
   (1.000 letture da 4 KB: 166.175 cicli invece di 269.999). Correzione: 0x0c = 2 prima di ogni gruppo.
3. MEDIO: scrivere solo 0x28/0x48 non cambia l'istruzione (si scrive con 0x2c/0x4c all'indice 0x1c/0x3c, che sale da
   solo, r. 404, 442, 450-452). Correzione: a ogni campione riscrivere l'istruzione intera.
4. BASSO: in G3, M2 − M1 contiene anche gli n beat della scrittura (LW = 0: 4, 11, 67 per n = 1, 8, 64).
5. BASSO: C1 con `cl_sde` chiede anche OCL 0x2000 bit 3 (`cl_sde.sv` r. 946-955); quella immagine è Small Shell, senza
   XDMA (niente M7).
6. BASSO: la riga del bus master nella specifica della shell è r. 291-293, non 287-289.

Reggono: righe del generatore citate; M2 a un giro (410 contro 206); costo; limiti 8,7 e 35,6 KB; file citati.
