# Spese delle macchine per il piano v1 (13/12/2026)

Cosa vendiamo e a chi: `fenvixd` v1, per le aziende che fanno girare sandbox di agenti AI. Qui si conta solo quanto
costano le macchine per costruirlo e misurarlo (piano `docs/memos/fenvixd-v1-piano.md`, sezioni 3 e 7).

- Metodo 1: `costo_cluster.py` (Python, ore intere, tetto mensile per blocco di 730 ore) → `risultato.txt`.
- Metodo 2: `verifica.sh` (awk, prezzi ribattuti, somma giorno per giorno a passi di un'ora) → `verifica.txt`.
- Dati e fonti: `dati.json`. IVA esclusa; aliquota 22% a parte.

| Voce | Metodo 1 | Metodo 2 | Differenza |
|---|---|---|---|
| A) T5 GKE, 1 sett., credito libero / usato | 84,57 / 101,37 $ | 84,57 / 101,37 $ | 0 |
| A) T5 GKE, 2 sett., credito libero / usato | 169,13 / 202,73 $ | 169,13 / 202,73 $ | 0 |
| B) due CCX23, 6,5 / 10,5 sett. | 258,77 / 418,01 € | 258,77 / 418,01 € | 0 |
| C) AX42 con KVM, 3 / 5 sett. | 128,93 / 165,45 € | 128,93 / 165,29 € | 0,16 € (confine del mese a passi di un'ora) |

Totale fino al prodotto finito: B + C = **388-583 €**, più A = **85-203 $**, IVA esclusa.
Le settimane di B vengono da `lab/exp15-tempi/stima.txt` (6,5-10,5 fino al pilot).
