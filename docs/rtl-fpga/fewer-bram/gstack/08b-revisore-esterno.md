# Revisore esterno, giro 6

Un'altra istanza di Claude, nuova, con solo i file e la domanda, su 0cf899c4 (base d0fc1594). Rapporto accorciato senza cambiare i giudizi.

**PULITO: 0 critici, 0 alti, 1 medio, 1 basso.** "Nessun motivo provato per non innestare."

| | Rilievo | Prova | Che cosa si è fatto |
| --- | --- | --- | --- |
| M1 medio | per `small-cl` si rompe più di due controlli: senza la patch, il suo `sulla_macchina.sh` lancia i nostri rapporti senza la forma, e una sintesi pagata finirebbe in "NON SI DECIDE NIENTE" | con il Vivado finto: `forma chiesta non passata` | scritto in `RISULTATI.md`: niente sintesi di `small-cl` prima della patch |
| B1 basso | "8 su 8": i casi sono 11 | elenco `CASES`; i tre che mancavano, lanciati da lui, sono visti | come B1 in [08](08-review-giro6.md) |

**Rifatto e giusto:** ha cercato in tutto `lab/rtl-fpga` impronte, copie, testi citati e patch: fuori passo ci sono solo `small-cl` e `less_bram.py`, già scritti. Le due patch si applicano anche al commit 2041ae2c. Impronte e file generati, `run_tests.py lint form places`, `masks`, `regola.py --prova`, le patch 4-6 delle memorie da file, i numeri di `RISULTATI.md` contro i file.

**Non rifatto:** le 17 prove brevi intere, i 2.042 programmi, i guasti interi, lo spazio con Yosys, `host-v4`, le prove brevi delle altre cartelle.
