# Sintesi di prova, giro 9: gstack `review` completa, tutti gli specialisti (23/12/2026)

**Esito: PULITO** (0 CRITICI, 0 ALTI), 2 MEDI, 4 BASSI. Istanza di Claude nuova, su `aace7b41`. Questo file riassume il suo rapporto: voti e prove sono i suoi.

## Cosa ha verificato / cosa NON ha verificato
- Verificato: tutto il diff; macchina vecchia e nuova fianco a fianco (1,85 milioni di cicli, 3.000 avvii, 1.660 reset: 0 differenze non dichiarate); HR = 0 contro HR = 1 (2,4 milioni di cicli, 0 differenze); ponte con macchina finta (252.000 battute, 216 reset).
- NON verificato: prove lunghe intere, 8 × 8 nel suo banco, Vivado.

## Rilievi e cosa si è fatto
| | Rilievo e prova | Dopo |
| --- | --- | --- |
| M1 | il guasto "una battuta aperta alla volta" costa solo un ciclo in più e non viene preso (585 cicli contro 553, limite 660) | guasto corretto (due posti), quello di prima resta con il suo nome vero; un banco a caso nuovo ha un limite stretto (35 cicli ogni 4 battute) |
| M2 | il guasto "freno guardato un ciclo prima" non viene preso: si vede solo un ciclo dopo l'avvio | banco nuovo della porta dell'host: un comando a ogni distanza dall'avvio |
| B1 | il reset arriva alle copie di tutti i core e il controllo non lo vede | come nel file 139 |
| B2 | commento falso sul bit basso di j | corretto |
| B3 | "sotto" e "non è un motivo per passare alla B" nella stessa risposta | frase cambiata |
| B4 | testo vecchio sul ponte | corretto |
