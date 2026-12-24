# gstack `plan-eng-review` 1.114.0.0 (commit 9ab3826) sul piano, giro 1 (23/12/2026)

**0 critici / 1 alto / 1 medio / 3 bassi. NON PULITO.** Eseguita da un'altra istanza di Claude. Rapporto accorciato da Claude: i rilievi ci sono tutti.

| | Rilievo | Prova | Esito |
| --- | --- | --- | --- |
| H1 | la configurazione del core che usa la CL (`HR` 1, `DT` 2) non è provata | `fnx4_per_cl.sv` r. 21 e 57; con `HR` 1 il banco si ferma su `densi 0` e `ingressi 0`: "manca la risposta a una lettura" | corretto: prove 0b e 5 |
| M1 | la prova 4 boccia un modulo giusto: il banco controlla `niente` sulle porte della shell | con un registro da due posti: 40 su 40 e 41 su 43 fallite; tolto quel controllo 0 e 0 | corretto: il controllo resta, prima del registro |
| L1 | la prova 0 scrive in `scambio-pcim/costruito` | `vera.py` r. 16 | corretto (`FNXS_CARTELLA`) |
| L2 | stati dell'immagine non elencati tutti | `fpga_common.h` r. 223-235: sono sette | corretto |
| L3 | fonte sbagliata per i segnali fissi | ERRATA r. 13; `cl_dram_hbm_dma.sv` r. 278 | corretto |

Aperti, non contati: il sì alla partenza e l'uso di GitHub Actions. Risposta: il lavoro è stato annunciato a Mirco dal coordinatore il 23/12 alle 21:43 UTC; Actions è coperto dalla regola "DOVE GIRA IL LAVORO" delle istruzioni del progetto.
