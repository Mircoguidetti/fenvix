# Revisore esterno: che cosa può partire la sera del 25/12/2026

Riassunto di chi ha scritto il documento, non il testo dei revisori. Ogni revisore è un'istanza nuova di Claude, con solo i file e la domanda. Codex non è installato.

## Giro 1: **pulito**, 0 critici, 0 alti, 3 medi, 3 bassi
| Grado | Rilievo provato | Che cosa è cambiato |
| --- | --- | --- |
| MEDIO | il lavoro 2 smette di compilarsi appena entrano le memorie grandi: la sua copia prende il modello del motore dall'albero (4 errori, provato) | il modello si estrae al commit fissato |
| MEDIO | la prova 5 del lavoro 1 passava già oggi, senza fare niente; e farla davvero rompe tre prove di `uvm-registers` | prova più stretta, e il permesso di cambiare quelle righe |
| MEDIO | `regfile` non passa così com'è: ha come porta un'interface, e il suo banco non dà mai il reset | corretto, con che cosa serve in più per U5 |
| BASSO | i due rifiuti del convertitore di oggi non erano nello script | `regfile` aggiunto; la MMU rifatta a mano, 3 minuti |
| BASSO | `check_paths.py` falliva su questo foglio | a posto, anche per tre fogli vecchi |
| BASSO | il margine sul 4× dipende dalla forma del motore | scritto che è provvisorio |

Controllati: nessun file in comune con i rami aperti né fra i due lavori, nessuna corsa GitHub che parte da sola, U5 e il reset corto aspettano davvero, nient'altro nella tabella delle attese può partire.
Non controllati: le prove di chiusura intere, i valori tradotti contro Verilator, i giorni stimati.

## Giro 2, sulle correzioni: **pulito**, 0 critici, 0 alti, 1 medio, 1 basso
| Grado | Rilievo provato | Che cosa è cambiato |
| --- | --- | --- |
| MEDIO | dare il nome ai registri con reset asincrono anche dalla versione 0 dà un valore sbagliato fra il reset e il fronte (chip 0, guscio f0), e `rifai_uvm.sh` non era fra i file permessi | nomi solo da FNX-IR v2; file aggiunto |
| BASSO | il rifiuto della MMU era lanciato a mano, non dallo script | detto nel foglio, comando scritto nello script |

Provato da lui: con il modello del motore estratto al commit fissato, la copia di `uvm-attach` si compila anche sull'albero con le memorie grandi.

## Giro 3, breve: **pulito**, 0 critici, 0 alti, 0 medi, 1 basso
| Grado | Rilievo provato | Che cosa è cambiato |
| --- | --- | --- |
| BASSO | anche dalla v2 il registro letto per nome tiene il valore vecchio finché il motore non fa il passo del reset | trappola aggiunta con le parole del revisore; nessun altro giro, perché gli ultimi due hanno trovato solo dettagli |
