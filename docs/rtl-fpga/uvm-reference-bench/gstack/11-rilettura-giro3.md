# Rilettura delle correzioni del giro 2, giro 3 (24/12/2026)

**Verdetto: PULITO. 0 CRITICO, 0 ALTO, 2 MEDIO, 2 BASSO.**

Istanza nuova di Claude, che ha ricevuto solo i file e la domanda e ha seguito la skill gstack `review`. Riassunto scritto da chi ha chiesto la revisione.

## Cosa ha verificato / cosa NON ha verificato
- **Verificato:** 896 modifiche sbagliate alle righe dei guasti e 175 a quelle del chip giusto, tutte fermate; un errore ferma `run_all.sh`; tabelle, impronte
  e numeri uguali ai file.
- **NON verificato:** nessuna simulazione rifatta; lr10 con 8 agenti, che girava ancora.
- **Skill:** saltati i programmi `gstack-*`, la telemetria, `AskUserQuestion` e Codex, che qui non ci sono.

## Rilievi e cosa è cambiato
| # | Voto | Rilievo | Cosa è cambiato |
| --- | --- | --- | --- |
| 1 | MEDIO | la finestra di 50.000 cicli non basta su lr10: un core giusto tace per 54.884 | scritto nei limiti; su GitHub la finestra è di 120.000 |
| 2 | MEDIO | lo script finale non leggeva i risultati di lr10 | `results/lr10.txt`, controllato da `check_results.py` |
| 3 | BASSO | una corsa con guasto finita con un crash poteva passare per "guasto visto" | servono `fatal 0`, `exit 0`, seme, opzioni e somma degli errori |
| 4 | BASSO | la memoria finita nel container non ha un registro salvato | scritto nel documento |

## Giro 4: rilettura di queste correzioni
**Verdetto: PULITO. 0 CRITICO, 0 ALTO, 1 MEDIO, 2 BASSO**, da un'altra istanza nuova. Le righe di lr10 sono uguali al registro pubblico; nessun
segreto e nessun Verilog scaricato nelle modifiche.

| # | Voto | Rilievo | Cosa è cambiato |
| --- | --- | --- | --- |
| 1 | MEDIO | non era scritto che su lr10 i dati comuni non sono controllati | scritto fra le cose non verificate |
| 2 | BASSO | lo script finale accettava righe buone incoerenti, copiate male a mano | richiesti test finito, `exit 0`, nessun nome di errore e, per lr10, le opzioni esatte |
| 3 | BASSO | la finestra di 120.000 su lr10 è provata solo fino a 22 agenti | scritto nei limiti |

**Cambio di metodo:** due giri di fila hanno trovato solo dettagli, quasi tutti sullo script finale. Invece di un altro giro uguale c'è una prova
automatica, `test_check_results.sh`: 22 risultati sbagliati, fermati tutti (`results/checker-test.txt`). Queste ultime tre correzioni sono
controllate così, non da un quinto revisore.
