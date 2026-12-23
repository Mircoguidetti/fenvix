# Sintesi di prova, giro 4: gstack `plan-eng-review` (23/12/2026)

**Esito: PULITO** (0 CRITICI, 0 ALTI), 1 MEDIO, 4 BASSI. Istanza di Claude nuova, su `20cfc500`. Questo file riassume il suo rapporto: voti e prove sono i suoi.

## Cosa ha verificato / cosa NON ha verificato
- Verificato: 26 casi del core (attimi, scambio), tre guasti della consegna, 13 casi rapidi della CL, rapporti, regola, comandi AWS, un caso della macchina finta, lint; costi rifatti con Python e awk; nomi dei DCP letti nel kit.
- NON verificato: Vivado e AWS veri; `prove_cl4.py` intero (fermato dal suo tempo massimo, senza esito); guasti della CL; `stima_yosys.py`.

## Rilievi e cosa si è fatto
| | Rilievo e prova | Dopo |
| --- | --- | --- |
| M1 | il "conto di D4" di `regola.py` non mette P10 nel clock della B, come D4 scrive, e il piano non lo dice: con S 160, oggi e scambio 170, P10 150 dà "sotto", D4 alla lettera v4 | tre conti, con D4 alla lettera; se non sono d'accordo decide Mirco; il posto del percorso di P10 si dice sempre |
| B1 | il consiglio di "sotto" dimentica i percorsi fra raccolta e code | aggiunti |
| B2 | nessuno chiede se P10 è una corsa finita | scritto in `regola.py` e `LEGGIMI.md` |
| B3 | §3 non ha le prove più lunghe (guasti del core 42 min, chip veri) | aggiunte, con il conto su GitHub Actions |
| B4 | numeri vecchi dello scambio in `PROGETTO-core-v4.md` | aggiornati |

Sospetti che restano: il percorso dall'host alle tabelle può prendersi lo sforzo di Vivado (dichiarato in §4 e §6); pochi punti intorno al 95 % possono essere rumore di una corsa.
