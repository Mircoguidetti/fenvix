# Revisione del codice, giri 2 e 3 (26/12/2026)

Ogni giro: skill gstack `review` in modo completo con tutti gli specialisti (fatti dallo stesso revisore, che non poteva lanciarne altri) e un revisore esterno nuovo, che ha ricevuto solo i file e la domanda.
I revisori non hanno avviato i programmi di servizio di gstack (registro, confronto dei cancelli), perché scrivono in git o usano la rete.

## Giro 2, commit 484bc5165: pulito per tutti e due
| Chi | Voto | Rilievo provato | Che cosa si è fatto |
|---|---|---|---|
| revisore esterno | MEDIO | un chip con un `full_case` che arriva **da solo** a un valore senza ramo, dopo 1.000 cicli: lì il simulatore tiene il valore vecchio e il motore segue l'ultimo ramo. Una scrittura per nome nella parola letta da quel ramo si vedeva solo nel guscio. `genera.py` avvisava, ma durante la prova non usciva nessun messaggio | la prima scrittura di qualunque nome ora lo dice (`without_a_branch`); il chip è nelle prove (`chips/timeout.v`). Un PicoRV32 non ha l'avviso: lì è provato che non succede |
| gstack | BASSO | nessuna prova si accorgeva se `_possible` metteva i bit nell'ordine sbagliato | due memorie in più in `chips/part.v` e due guasti nuovi |
| revisore esterno | BASSO | `prova_moments.py` passava anche se quasi tutti i momenti erano rifiutati | ora i numeri devono essere esatti: 36, 12 e 4 |

Provato giusto dai revisori sulla regola nuova: 12.000 circuiti a caso (2.334 selettori accettati, 0 sbagliati), 160 chip Verilog a caso, 400 chip con `full_case`; per i reset 38 coppie di banchi su 38.

## Giro 3, commit 8a3ea6ada: pulito per tutti e due, nessun rilievo
- gstack: 20.000 espressioni a caso contro il calcolo di tutti i valori raggiungibili: 3.292 accettate, 0 sbagliate. I nomi chiusi sono gli stessi di prima della correzione su 6 chip. L'avviso esce alla prima scrittura e una volta sola.
- Revisore esterno: circa 30 chip scritti per rompere la regola, 0 rotti; `prova_refused.py` e `prova_moments.py` rifatte, giuste.

## Dopo il giro 3 (solo nelle prove)
La corsa di tutti i guasti ha mostrato tre righe da correggere in `prova_faults.py` e `prova_refused.py`: un guasto era provato sul chip sbagliato, uno era coperto da una seconda difesa e la prova non guardava quale messaggio usciva, e la riga senza guasto leggeva come errore una frase giusta. Ora 25 su 25 sono visti.
