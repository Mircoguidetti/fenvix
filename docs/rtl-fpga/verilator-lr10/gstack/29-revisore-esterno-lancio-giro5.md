# Revisore esterno, lancio, giro 5 (25/12/2026)

**Voti: 0 critici, 0 alti, 1 medio, 1 basso.** Nessuna chiamata vera ad AWS. Prove su copie in `/tmp/rev29`.

## MEDIO: `RequestLimitExceeded` non è un rifiuto sicuro (`launch.sh`, riga 112)
Il comando `aws` riprova da solo e mostra solo l'**ultima** risposta. Se la prima è un 500 (macchina forse accesa) e le altre sono "troppe richieste", il 500 non si vede.

- **Prova 1, comando `aws` vero (1.36.0, `AWS_RETRY_MODE=standard`) contro un server finto su questo computer.** Risposte date: 500 `InternalError`, 503 `RequestLimitExceeded`, 503 `RequestLimitExceeded`. Il comando scrive solo: `An error occurred (RequestLimitExceeded) when calling the RunInstances operation (reached max retries: 2)`.
- **Prova 2, `launch.sh` con AWS finto, macchina accesa e poi quella risposta:** codice 1, macchina accesa, nessun allarme, `unknown.txt` cancellato, comando di raccolta non stampato. Rilancio con la macchina accesa: si ferma (la trova dall'etichetta). Rilancio dopo che si è spenta: **CORSA PARTITA, seconda accensione, senza `FNX_ANCORA=si`**.
- **Perché non è alto:** servono due guasti rari insieme; la macchina ha i suoi due freni; le istruzioni dicono di non rilanciare dopo un ERRORE. Non provato: che AWS vera dia proprio questa sequenza.
- **Rimedio provato:** togliere `RequestLimitExceeded` dall'elenco. La prova intera passa ancora, il blocco resta e il comando di raccolta si stampa. Aggiungere il codice alla lista della prova (riga 182).

## BASSO: la prova non guarda tutto l'elenco dei rifiuti
Tolti `InvalidParameter*`, `InvalidSubnet*`, `InvalidAMI*` e `InvalidInput`, `test_fake_aws.py` passa lo stesso. Lo stesso togliendo `RequestLimitExceeded`. L'errore andrebbe verso il blocco, non verso una seconda spesa.

## Che cosa torna
- `test_fake_aws.py`: tutto giusto, gruppi 25 + 15 + 1 = 41, in 37 s. Lancio normale, zona seguente e nuovo tentativo dopo un rifiuto chiaro funzionano.
- Guasti messi apposta in `launch.sh`: 8 visti su 10 (`InternalError` o risposta vuota presi per rifiuti; tolti i codici di posto, quota o permesso; `unknown.txt` non scritto o non tolto; `FNX_ANCORA` rotto). I 2 non visti sono quelli del BASSO.
- Per gli altri codici dell'elenco non ho una prova che una macchina possa essere accesa. Un rifiuto non in elenco blocca: scomodo, ma dalla parte sicura.
- Numeri uguali ai file grezzi: 46 corse, 20 delle coppie; ciclo 491.403 e impronte come in `expected.txt`; una coppia sola su lr10 (1.356 s richiesti, 545 rimasti); +6% e 18,8%; 11 casi del server finto.
- Costi rifatti con `cost.py`: 12,91 € tipico e 22,39 € massimo; 11,68 € per 3 ore; 3,89 € l'ora.
- Nessuna frase falsa provata nei tre documenti.

## Non controllato
- Pagine di AWS sui codici di errore: la rete di questa sessione le blocca.
- `test_bench.sh`, `test_machine.sh` e `test_allcores.py` letti in parte, non rieseguiti. I "40.000 casi" non rifatti.

PULITO
