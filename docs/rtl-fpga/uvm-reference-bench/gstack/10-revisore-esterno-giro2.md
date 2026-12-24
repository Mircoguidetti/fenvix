# Revisore esterno su codice e risultati, giro 2 (24/12/2026)

**Verdetto: PULITO. 0 CRITICO, 0 ALTO, 1 MEDIO, 5 BASSO.** Vale per 3×3 e 5×5; lr10 con il codice corretto stava ancora girando.

Istanza nuova di Claude, che ha ricevuto solo i file e la domanda. Riassunto del suo rapporto, scritto da chi ha chiesto la revisione.

## Cosa ha verificato / cosa NON ha verificato
- **Verificato:** ha rotto il chip 3×3 in altri modi, diversi dai nostri sette (permessi, `Probe`, `GrantAck`, dati cambiati in rete e in memoria,
  blocchi persi solo a fine corsa, indirizzi sbagliati). Il banco ha visto tutti quelli che hanno agito, tranne uno: un permesso abbassato
  da scrittura a lettura, che può essere lecito; non ha controllato quale richiesta fosse.
- **Verificato:** nessun falso errore con memoria molto lenta e con 10 giri; mappa dei blocchi giusta da 1 a 126 core; tabelle uguali ai file.
- **NON verificato:** lr10 con il codice corretto; il reset sincrono confrontato con l'originale; le tabelle di `SCELTA.md`.

## Rilievi e cosa è cambiato
| # | Voto | Rilievo | Cosa è cambiato |
| --- | --- | --- | --- |
| 1 | MEDIO | lo script finale non controllava chi vede ogni guasto con 1, 2 e 4 agenti, né quante corse per numero di agenti | `check_results.py` controlla ogni casella; `test_check_results.sh` lo prova con risultati sbagliati apposta |
| 2 | BASSO | "0 errori con 97 core" scritto prima del risultato | aspettata la corsa su lr10, righe salvate in `results/` |
| 3 | BASSO | alcune corse contate due volte come prove diverse | scritto nel documento |
| 4 | BASSO | il banco non dà errore se il controllo dei dati comuni non lavora mai | lo controlla lo script finale; scritto nel documento |
| 5 | BASSO | con memoria lenta il silenzio sul 5×5 arriva a 39.035 cicli | scritto nel documento, con la finestra da usare |
| 6 | BASSO | la maschera dei byte sulle porte dei core non è controllata; la prova dello script finale non era salvata | scritto fra le cose non verificate; prova salvata in `results/checker-test.txt` |
