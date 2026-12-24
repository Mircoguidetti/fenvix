# Revisore esterno, piano, giro 1 (24/12/2026)
Un'altra istanza di Claude, con solo i file e la domanda. Ha costruito il 3×3 in Verilator 5.054 con un programma suo.

**Esito: NON PULITO. 0 CRITICO, 3 ALTO, 2 MEDIO, 3 BASSO.**
- **A1 ALTO.** Con 64 KiB di programma il bus di memoria tace: la L2 è di 64 KiB (`cc_dir_ext` 128 × 8, `cc_banks_0` 2.048 × 64 bit × 4). Letture sul 3×3, cicli 480.000-500.000: 8 con 64 KiB, 4.632 con circa 128 KiB.
- **A2 ALTO.** Una risposta persa non dà errori: il test non finisce mai (chip giusto 23.379 cicli; rotto fermo dopo 2.066, interrotto a 400.000).
- **A3 ALTO.** Il repository di Parendi non ha licenza (commit 46cb8a77) e i documenti non lo dicono, mentre C7 la chiede.
- **M1 MEDIO.** I core buttano i blocchi puliti senza dirlo (`DCache.sv` r. 2210-2213): 978 `Acquire NtoB` e 144 `ProbeAck NtoN` sul chip giusto da core che sembrano avere già il blocco. Il controllo 2 come scritto ha dato 0 falsi errori in 4 corse.
- **M2 MEDIO.** NVDLA ha file UVM nel ramo `master` (1a65f1f5); noi avevamo letto solo `nvdlav1`.
- **B1, B2, B3 BASSO.** Caliptra ha un banco UVM anche sul chip intero; `ucie_chiplet_soc` ha un core, non due; mancava un guasto per il controllo 5.

Verificato e giusto: porte dei chip, 435 bit per core, 6, 22 e 97 core, commit dei candidati, conclusione "nessun banco pubblico adatto".
