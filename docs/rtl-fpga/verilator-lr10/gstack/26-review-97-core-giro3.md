# Review gstack, giro 3: le correzioni dopo il revisore del file 24 (25/12/2026)

**Zero critici, zero alti, 1 medio, 2 bassi.** Le due correzioni chieste nel file 24 funzionano. Il lancio normale spende una volta sola.

Skill: gstack `review` completa, con la lista `cross-cutting` (l'unica lista di specialisti di questa versione), fatta tutta da me. Saltati, come chiesto: altri modelli, telemetria, commit, GitHub. Qui **non** c'è il revisore esterno. Il file 25 non l'ho letto. Guasti provati solo in copie sotto `/tmp`; nessun AWS vero, nessuno spegnimento.

## Cosa ho verificato / cosa NON ho verificato
| Domanda | Prova | Esito |
| --- | --- | --- |
| Il nome della macchina non si legge: ora il blocco scatta? | AWS finto, risposta `???`, vuota e `None`; poi rilancio con la macchina accesa e con la macchina sparita | giusto, 6 casi su 6: FERMO, una sola accensione. La raccolta la trova lo stesso |
| Le prove nuove vedono i guasti del punto 2? | `bench.sh` rotto in una copia, un guasto alla volta: senza il 10%, senza la durata dell'ultima coppia, corsa che ignora il tempo rimasto | visti tutti e 3 ("SOMETHING IS WRONG") |
| Prove intere | `test_fake_aws.py`; `test_bench.sh`, tutti i casi; `test_machine.sh`, 10 casi su 11 | giuste (24+15+1 = 40 gruppi) |
| I costi nei documenti | `cost.py`, `allcores_cost.py` | tornano: tipica 199 min e 12,91 €, massimo 22,39 €, in più 18,6 min e 1,21 € |

**NON verificato:** il caso `stopped` di `test_machine.sh` (non rilanciato); quanto spesso AWS perde davvero una risposta; tutto quello che solo il server vero può dire.

## Problemi provati
**1. MEDIO: `FNX_ANCORA=si` resta acceso e toglie il blocco anche alle volte dopo.** `COME-SI-LANCIA.md` ("Per Claude") dice di aggiungerlo accanto a `FNX_TIPO` nel comando 1, che è un `export`: vale finché la pagina resta aperta. Prova con l'AWS finto, stessa pagina:
```
comando 1:                        FERMO
comando 1 con FNX_ANCORA=si:      CORSA PARTITA   (la seconda misura, con il sì)
macchina finita, comando 1 normale: CORSA PARTITA (una terza, senza un sì)   accensioni: 2
```
Danno: un'altra misura, fino a 22,39 €. Serve prima una seconda misura già approvata e finita, quindi non tocca il lancio di adesso. Rimedio: scriverlo solo davanti a `bash`, alla fine del comando: `| FNX_ANCORA=si bash`.

**2. BASSO: se la risposta di AWS all'accensione si perde, il blocco non scatta e il messaggio non avvisa.** È lo stesso tipo di caso di `unknown.txt`, ma nel ramo `*) echo "ERRORE: $OUT"; exit 1` di `launch.sh`. Prova con un guasto finto: macchina accesa, poi "Read timeout" e codice 255:
```
1: codice 1, macchina accesa, nessun allarme; ultima riga: ERRORE:  Read timeout on endpoint URL: ...
2: macchina ancora accesa: codice 1, accensioni 1 (la ferma l'altro controllo)
3: macchina finita da sola: codice 0, accensioni 2, nessun FERMO
```
In quel caso è falsa anche la frase di `COME-SI-LANCIA.md` "o non ha acceso niente, o ha già spento da solo la macchina, o scrive che cosa fare". Basso: è raro, i due freni sulla macchina restano e le istruzioni dicono di non rilanciare. Rimedio: in quel ramo scrivere `unknown.txt`, dire che una macchina può essere accesa e stampare il comando di raccolta. Un rifiuto chiaro di AWS deve restare ritentabile.

**3. BASSO: i documenti non seguono la correzione.** `COME-SI-LANCIA.md` ("Il blocco è il file `machine.txt`") e `PIANO-97-CORE.md` §5 citano solo `machine.txt`; la prova sopra dà FERMO con il solo `unknown.txt`. Rimedio: aggiungere `unknown.txt` nei due punti.

`Pre-Landing Review: 3 issues (0 critical, 3 informational)`. Gate edits: none: nessuna prova tolta o allentata, solo aggiunte.

PULITO
