# 27 - Revisore esterno: correzione di launch.sh (25/12/2026)

Prove fatte solo su una copia in `/tmp/rev27`, con l'`aws` finto. Nessuna chiamata vera ad AWS.

## Rilievi provati

### 1. ALTO - Un errore 500/502/503/504 di AWS viene preso per un rifiuto chiaro
`launch.sh` riga 110. Se la risposta di errore non ha un codice AWS dentro (per esempio un "Bad Gateway"), la libreria di AWS scrive il numero HTTP al posto del codice. Provato con botocore 1.40.0, senza rete:
```
502 -> An error occurred (502) when calling the RunInstances operation: Bad Gateway
503 -> An error occurred (503) when calling the RunInstances operation: Service Unavailable
504 -> An error occurred (504) when calling the RunInstances operation: Gateway Timeout
```
Questi errori non dicono se la macchina è partita. La riga 110 però li tratta come rifiuto e cancella `unknown.txt`. Prova con l'aws finto (macchina accesa, risposta 502; uguale con 503 e 504):
```
502 exit 1, machine on True, collect printed False, files []
relaunch without ANCORA: exit 0, run-instances total 2, machine on True
```
Quindi la macchina può restare accesa senza allarme e senza il comando di raccolta stampato. Finita la prima, un rilancio dalla stessa cartella accende una seconda misura a pagamento senza `FNX_ANCORA=si`.
Limiti: finché la prima è accesa, il rilancio è fermato dal controllo sull'etichetta; i freni dentro la macchina ci sono se lo user-data parte; COME-SI-LANCIA dice di non rilanciare dopo ERRORE. Quanto spesso succede su AWS vero non si può provare qui.
Correzione provata sulla copia: nella riga 110 aggiungere `*"An error occurred ("[0-9]*|` davanti a `*"An error occurred (Internal"*`. Con questa, 502, 503 e 504 lasciano `unknown.txt`, stampano la raccolta e il rilancio dice FERMO (run-instances totale 1). Serve anche il caso nel test.

### 2. BASSO - I test non vedono se si tolgono `Unavailable` e `ServiceUnavailable`
Tolti dalla riga 110, `test_fake_aws.py` resta verde: "all cases hold, groups [24, 15, 1]", uscita 0. Il codice di oggi li tratta bene (provato), ma niente lo protegge.

### 3. BASSO - Nome della macchina non leggibile: manca il comando di raccolta
Riga 107: `bad-name collect printed False ['unknown.txt']`. Dice di cercare la macchina a mano in EC2. Il blocco c'è, e un rilancio stampa la raccolta.

### 4. BASSO - I test non vedono se `unknown.txt` resta dopo che il nome è noto
Tolto `rm -f unknown.txt` dalla riga 108, i test restano verdi. Il blocco funziona lo stesso, perché c'è `machine.txt`.

## Che cosa funziona (provato)
- Test originale sulla copia: verde, uscita 0.
- Lancio normale: parte.
- Zona piena: prova la seguente e resta solo `machine.txt`. Zona A piena e risposta persa in B: resta `unknown.txt` e stampa la raccolta.
- Rifiuto chiaro (quota, posti finiti): non resta niente e il nuovo lancio parte.
- `collect.sh` dopo una risposta persa: trova la macchina.
- Risposta persa, pagina chiusa, `Internal...`, `Unavailable`, `ServiceUnavailable`: il rilancio dice FERMO.
- `FNX_ANCORA`: solo `si` sblocca.
- Guasti messi apposta: 10. I test ne vedono 8; i 2 non visti sono i rilievi 2 e 4.

Voti: CRITICO 0, ALTO 1, MEDIO 0, BASSO 3.

NON PULITO
