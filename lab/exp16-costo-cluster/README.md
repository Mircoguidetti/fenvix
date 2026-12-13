# Spese delle macchine per il piano v1 (13/12/2026)

Cosa vendiamo e a chi: `fenvixd` v1, per le aziende che fanno girare sandbox di agenti AI. Qui si conta solo quanto
costano le macchine per costruirlo e misurarlo (piano `docs/memos/fenvixd-v1-piano.md`, sezioni 3 e 7).

- Metodo 1: `costo_cluster.py` (Python) → `risultato.txt`.
- Metodo 2: `verifica.sh` (awk, prezzi ribattuti, ora per ora con contatori interi) → `verifica.txt`.
- Tetto mensile di Hetzner: per **mese di calendario**. Il giorno di partenza non è noto, quindi tutti e due i metodi
  provano ogni ora di partenza nel mese (mese = 730 ore) e danno la spesa con la partenza migliore e con la peggiore.
- Dati e fonti: `dati.json`. IVA esclusa; aliquota 22% a parte.

| Voce | Metodo 1 | Metodo 2 | Differenza |
|---|---|---|---|
| A) T5 GKE, 1 sett., credito libero / usato | 84,57 / 101,37 $ | 84,57 / 101,37 $ | 0 |
| A) T5 GKE, 2 sett., credito libero / usato | 169,13 / 202,73 $ | 169,13 / 202,73 $ | 0 |
| B) due CCX23, 6,5 / 10,5 sett. | 258,77 / 418,01 € | 258,77 / 418,01 € | 0 (il tetto della CCX23 non scatta mai: 0,1178 × 730 = 86,0 € < 86,49 €) |
| C) AX42 con KVM, 3 sett. | 128,93 € | 128,93 € | 0 |
| C) AX42 con KVM, 5 sett., partenza migliore / peggiore | 165,45 / 182,22 € | 165,45 / 182,22 € | 0 |
| D) una CCX23 per T6 e T8 in parallelo a T7, 3 / 5 sett. | 59,72 / 99,53 € | 59,72 / 99,53 € | 0 |

Totale fino al prodotto finito: B + C + D = **447-700 €**, più A = **85-203 $**, IVA esclusa.
Le settimane di B vengono da `lab/exp15-tempi/stima.txt` (6,5-10,5 fino al pilot); quelle di C e D da T7 (3-5).
Il minimo di A vale solo se il credito di gestione di GKE non è già usato da un altro cluster zonale sullo stesso
account di fatturazione.
