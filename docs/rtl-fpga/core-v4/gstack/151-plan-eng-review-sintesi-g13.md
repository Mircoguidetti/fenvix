# Sintesi di prova, giro 13: gstack `plan-eng-review` (23/12/2026)

**Esito: PULITO** (0 CRITICI, 0 ALTI), 2 MEDI, 2 BASSI. Istanza di Claude nuova, solo sulle modifiche dopo il giro 12 (`cb37252d`). Questo file riassume il suo rapporto: voti e prove sono i suoi.

## Cosa ha verificato / cosa NON ha verificato
- Verificato: 160.000 combinazioni della regola rifatte in un secondo modo (0 differenze); la prova sui documenti fallisce se si cambia la frase in uno solo.
- NON verificato: Vivado, Yosys, circuito, comandi AWS.

## Rilievi e cosa si è fatto
| | Rilievo e prova | Dopo |
| --- | --- | --- |
| M1 | prima corsa "v4" con l'host più lento, seconda "sotto": non è scritto se il tentativo unico è già consumato (124/130/130/90, poi 150/170/170/200) | tabella "Cosa si fa" in §4, presa dal programma: il tentativo si conta dalla prima risposta "sotto" |
| M2 | host più lento due volte, con "sotto": due proposte diverse nel piano (60/130/130/59) | stessa tabella: un passo solo per ogni caso, e alla terza sintesi si chiude comunque |
| B1 | "non entra nella scelta": ora può cambiare il passo dopo | corretto in piano, `LEGGIMI.md` e programma |
| B2 | con "v4" già certa l'avviso chiede di rifare il conto | con "v4" nessuna sintesi in più |
