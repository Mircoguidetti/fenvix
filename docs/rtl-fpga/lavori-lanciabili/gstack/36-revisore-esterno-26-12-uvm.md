# Revisore esterno su `../CONTROLLO-26-12-sera-uvm.md` (26/12/2026)

Un'altra istanza di Claude, nuova a ogni giro, che riceve solo i file e la domanda. Codex non è installato.

## Giro 1: **non pulito**, 0 critici, 1 alto, 2 medi, 1 basso
| Grado | Rilievo provato | Che cosa è cambiato |
| --- | --- | --- |
| ALTO | il lavoro 3 poteva scrivere in `fase3/modello/motore.cpp`, ma il guscio usa quello di `fase2`: compilati tutti e due, il primo rifiuta il formato del guscio | file corretto nel paragrafo, nel testo e fra le cose verificate |
| MEDIO | prove 6 e 7 del lavoro 3 in contrasto: le due fermate stanno nel guscio anche senza `--backdoor` | la prova 7 vale senza reset asincrono |
| MEDIO | una prova di `memory-images/`, dell'altro account, pretende il rifiuto della scrittura | quella memoria è riempita da un file: il rifiuto resta per queste, e la prova non si cambia |
| BASSO | la regola del lavoro 1 non diceva su quale programma si applica | si applica due volte, con e senza corsia |

Rifatti da lui e giusti: le soglie, la tabella del paragrafo 2, i file scritti dai tre lavori, i motivi delle attese.

## Giro 2, sulle correzioni: **non pulito**, 0 critici, 1 alto, 0 medi, 2 bassi
| Grado | Rilievo provato | Che cosa è cambiato |
| --- | --- | --- |
| ALTO | anche `big-memories/proofs/outside.py` pretende il rifiuto, e per una memoria senza file | è il secondo rilievo dello stesso tipo, quindi si cambia metodo: `fnxn_scrivi` resta com'è e il guscio usa una funzione nuova. Le chiamate di `fnxn_scrivi` su una memoria, cercate in tutto il repository: quelle due e `g1-g2/prova_nomi.py` |
| BASSO | `prova_same.py` prova un chip su due con `--backdoor` | detto nella prova 7 |
| BASSO | le prove da cambiare non avevano un nome | scritti i nomi |

## Giro 3, breve: **pulito**, 0 critici, 0 alti, 1 medio, 2 bassi
| Grado | Rilievo provato | Che cosa è cambiato |
| --- | --- | --- |
| MEDIO | il nome `fnxn_scrivi_memoria` aggiunge un errore a `memory-images/proofs/opening.py --scan`, provato su una copia | nome `fnxn_scrivi_parola`, provato da lui: nessun errore in più |
| BASSO | mancavano `l` e `n1`, le stesse due forme di reset | aggiunti |
| BASSO | le prove che pretendono il rifiuto sono tre, non due | corretto |

Corretti con le parole del revisore. Nessun altro giro: resta solo il dettaglio.
