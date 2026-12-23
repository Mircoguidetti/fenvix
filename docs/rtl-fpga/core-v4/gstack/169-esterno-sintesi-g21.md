# Sintesi di prova, giro 21: revisore esterno (23/12/2026)

**Esito: PULITO** (0 CRITICI, 0 ALTI), 1 MEDIO, 3 BASSI. Istanza di Claude nuova, solo file e domanda, su `93cd5e47`. Questo file riassume il suo rapporto: voti e prove sono i suoi.

## Cosa ha verificato / cosa NON ha verificato
- Verificato: una corsa buona simulata con le funzioni vere della macchina, letta giusta; i costi in due modi; le prove brevi.
- NON verificato: AWS, CloudShell e Vivado veri; prove lunghe non rilanciate.

## Rilievi e cosa si è fatto
| | Rilievo e prova | Dopo |
| --- | --- | --- |
| M1 | se la pagina si chiude prima di "CORSA PARTITA", nessuno ha dato il comando di raccolta: fino a 17,40 € persi | è scritto intero nel LEGGIMI, e `lancia.sh` lo stampa appena la macchina è accesa e se si rilancia per sbaglio |
| B1 | con una cartella di un lancio vecchio, `raccogli.sh` guarda la macchina vecchia | vince la macchina accesa |
| B2 | come B4 di gstack | corretto |
| B3 | tempo scaduto, circuito instradato, numeri mancanti: "NON RIESCE" | si ferma: decide Claude con gstack |

Dai sospetti: il LEGGIMI ora dice di lanciare fra le 18 e le 20, così l'ora limite cade di giorno.
