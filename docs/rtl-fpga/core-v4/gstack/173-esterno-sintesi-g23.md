# Sintesi di prova, giro 23: revisore esterno (23/12/2026)

**Esito: PULITO** (0 CRITICI, 0 ALTI), 1 MEDIO, 1 BASSO. Istanza di Claude nuova, solo file e domanda, su `090ad7c9`. Questo file riassume il suo rapporto: voti e prove sono i suoi.

## Cosa ha verificato / cosa NON ha verificato
- Verificato: dalla macchina alla regola con accenti, tab, CR, righe tagliate; righe rovinate; errore dello user-data; freni, allarme e ore letti; costi in due modi.
- NON verificato: AWS e Vivado veri; prove lunghe non rilanciate.

## Rilievi e cosa si è fatto
| | Rilievo e prova | Dopo |
| --- | --- | --- |
| M1 | in una sessione nuova un errore di AWS diventa "macchine: nessuna": sembra finita, e la macchina resta accesa | si riprova 3 volte; se AWS non risponde lo dice, non tocca niente e ridà il comando |
| B1 | con la cartella di una corsa vecchia e la nuova già spenta, sceglie la vecchia | vale l'ultima macchina che AWS conosce, anche spenta |

Dal sospetto (righe spezzate copiando da CloudShell): `raccogli.sh` salva `righe-<macchina>.txt`, che si scarica intero.
