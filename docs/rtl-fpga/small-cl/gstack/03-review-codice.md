# Revisione del codice: pezzi C (caricatore) ed E (comandi della sintesi), 25/12/2026

## Cosa ha verificato / cosa NON ha verificato
- **Verificato:** il codice di `lab/rtl-fpga/small-cl/` ai commit 46d52b1e (giro 1) e a90d6c3a (giro 2). Ogni rilievo sotto ha una prova eseguita dal revisore o un percorso seguito riga per riga.
- **NON verificato:** niente su AWS vero o su una FPGA vera; le prove lunghe le ho lanciate io, non i revisori.

## Giro 1: skill gstack `review` completa (con il lettore trasversale) e un revisore esterno nuovo
Codex non è installato: il revisore esterno è un'altra istanza di Claude, con solo i file e la domanda.

| Voto | Rilievo | Trovato da | Che cosa si è fatto |
| --- | --- | --- | --- |
| ALTO | se il deposito AWS non risponde per un minuto alla fine della build, il file pagato (9-20 €) si perde, anche se la macchina resta accesa altre ore | tutti e due | si riprova finché c'è tempo, prima e dopo i rapporti; prove `torna` e `torna_tardi` |
| ALTO | un circuito con un core in meno veniva dato per provato | gstack | la taglia contata nel circuito finito è obbligatoria; prova `taglia` |
| ALTO | un risultato sbagliato, nello stesso giro di una pausa del computer, veniva scusato come disturbo e la corsa finiva "OK" | esterno | si scusa solo se tutto il resto è giusto; due prove nuove |
| MEDIO | build che si ferma dopo aver scritto il circuito finito: il file si buttava | gstack | il pacchetto si fa lo stesso; prova `dopo` |
| MEDIO | corsa lunga fermata da un segnale: diceva "OK" | gstack | esce con codice 2; prova `stop` |
| MEDIO | la prova `sealed-word` non passava: il bit cambiato non si sentiva | gstack | si cambia una parola dello stato finale, che si deve vedere |
| BASSO | la pausa più lunga era solo quella dell'ultimo giro | esterno | corretto |
| BASSO | DP non era controllato sulla scheda | esterno | corretto, con la sua prova |

Totale: 0 critici, 3 alti, 3 medi, 2 bassi.

## Giro 2: revisore esterno nuovo, sulle correzioni
**pulito**: 0 critici, 0 alti, 0 medi, 3 bassi. Non si correggono: sbagliano tutti verso la prudenza, e chiedono coincidenze rare. Restano scritti qui e nei limiti di `PASSAGGIO.md`.
1. Se il segnale di stop arriva nello stesso giro in cui il computer si è fermato per più di 2 ms, l'esito è "fallito" invece di "fermato prima".
2. Una pausa del computer di più di 1 secondo è "fallita" invece di "ripetuta".
3. Se il deposito viene cancellato durante la sintesi, la macchina riprova fino a 40 minuti dal tetto. La spesa massima resta quella del tetto, 18,34 €, e `storage.sh delete` rifiuta di cancellare con la macchina accesa.
