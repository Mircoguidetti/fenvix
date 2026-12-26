# Revisore esterno delle correzioni e dei risultati, giro 2

Un'altra istanza di Claude, nuova, con solo i file e la domanda, sulla copia con base c09ba66b. Rapporto del revisore, accorciato senza cambiare i giudizi.

**NON PULITO: 0 critici, 1 alto, 1 medio, 1 basso.** "Il circuito e `lancia.sh` sono giusti. È rotta una prova obbligatoria dei comandi AWS, e il documento dice che è passata."

| | Rilievo | Prova | Che cosa si è fatto |
| --- | --- | --- | --- |
| A1 alto | `test_aws_finto.sh` fallisce, sempre con gli stessi 5 `MANCA`: attese vecchie | lanciata quattro volte; corretta in una copia passa | come in [04](04-review-giro2.md), A1 |
| M1 medio | "vuole 264 posti" non è vero, e la coda da 512 non basterebbe | 1, 2, 4, 8, 16, 32 giri: 88, 93, 176, 264, 528, 968 posti; con gli invii presto 88 | come in [04](04-review-giro2.md), M1 |
| B1 basso | "1,00 volte nel core e nella CL" riassume male: il core è a 0,92-0,94, e nella CL 1,00 è la migliore di 4 copie, 2 nel limite | `results/space.txt` | i due numeri scritti separati |

**Controllato e giusto:** la patch si applica pulita al ramo comune; impronte di `sources.txt`; niente dell'orologio si è perso in `regola.py` e `LEGGIMI.md`; correzioni del giro 1; la copia ferma di K1; `pair-k1-256` su 53 programmi, 0 sbagliati e 1 rifiutato; `form.py`, lint, `places.py` con il guasto; cassetta sulla rete di Yosys (7.947 e 22.215 incontri); posti di PicoRV32, lr10 e Rocket rifatti, uguali ai file: "bastano 256 posti regge"; spazio dei pezzi principali rifatto; limiti di 342, 385 e 368 core; `prova_rapporti.py`, `prova_design.py`, `test_macchina.sh` (5 casi).

**Non rifatto:** le corse intere da 2.042 programmi, `space.py`, `space_large.py`, i guasti interi, `prova_design.py --taglia` a 18 × 18.
