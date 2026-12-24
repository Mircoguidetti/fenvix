# Sintesi di prova, giro 22: revisore esterno (23/12/2026)

**Esito: PULITO** (0 CRITICI, 0 ALTI), 1 MEDIO, 3 BASSI. Istanza di Claude nuova, solo file e domanda, su `1e870d7e`. Questo file riassume il suo rapporto: voti e prove sono i suoi.

## Cosa ha verificato / cosa NON ha verificato
- Verificato: raccolta con `aws` finto in una sessione nuova e da un'altra regione, impronta, CRLF; prove brevi. Nessuna corsa buona fermata.
- NON verificato: AWS e Vivado veri; quanto resta la console dopo la cancellazione; prove lunghe non rilanciate.

## Rilievi e cosa si è fatto
| | Rilievo e prova | Dopo |
| --- | --- | --- |
| M1 | "rilancia fra un'ora o due" anche a 55 minuti dall'ora limite: si può arrivare a macchina cancellata | `raccogli.sh` dice una sola ora, italiana, mai dopo l'ora limite |
| B1 | l'ultima ora stampata è 15 min dopo quella vera | corretta |
| B2 | una corsa vecchia letta come nuova | come M1 di gstack; `regola.py` scrive data e commit della corsa |
| B3 | data UTC con ora italiana | solo ora italiana, con la sua data |
