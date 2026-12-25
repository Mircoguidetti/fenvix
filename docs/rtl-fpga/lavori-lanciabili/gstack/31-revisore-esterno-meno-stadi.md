# Revisore esterno: meno stadi, scadenze e corsia su lr10 (25/12/2026)

Ogni giro: un'altra istanza di Claude, nuova, che riceve solo i file e la domanda. Contano solo i rilievi provati. Oggetto: `../RISULTATO-MENO-STADI-25-12.md` e `lab/rtl-fpga/lavori-lanciabili/short-wait/`.

## Giro 1: 0 critici, 1 alto, 4 medi, 4 bassi. Non pulito
| Voto | Rilievo | Prova del revisore | Che cosa ho fatto |
| --- | --- | --- | --- |
| ALTO | "Con uno scambio di 2.288 il ciclo non scende sotto 2.304" è falso: era il modo di scegliere le scadenze | calendari veri con scambio di 2.600 e 3.000 e ciclo di 2.331 | frase tolta; aggiunta la scelta delle scadenze dal lato di chi spedisce nei due programmi: 2.323 e 2.331 con 3.000. Corretto anche `STRADA-5.5x-25-12.md`. Rifacendolo ho trovato che `deadlines.py` non contava i ritardi sotto zero: corretto |
| MEDIO | `both.py` non dava la scadenza, né la controllava, a chi scrive, copia o rispedisce un dato arrivato: 42 nodi su lr10 | `wrong` vuoto con 42 arrivi violati; corretto in una copia, il ciclo senza corsia non cambia | corretto; ora anche gli invii della corsia seguono il contratto (L cicli, uno per ciclo). Rifatte le misure: 2.316 resta, A + B da 2.126 a 2.154 |
| MEDIO | il peso della parola della fermata non era scritto accanto al 5,75× | §5.4 del contratto: entro il ciclo 202 | scritto in cima, con il numero nuovo: 230, e 353 per restare a 5,5× |
| MEDIO | 3,5× a 14 stadi contro il 4,1-4,8× del documento prima, senza spiegazione | le due tabelle | spiegato, e misurato con il compilatore v4: 3.546 |
| MEDIO | A + B ha un programma solo | `deadlines.py` non sa fare la corsia | scritto al §3 |
| BASSO | regola citata a metà; scostamento dalla regola non dichiarato; "durata vera" che contiene una stima; un paragrafo fuori posto | righe del documento | corretti tutti e quattro |

## Giro 2: 0 critici, 0 alti, 4 medi. Pulito
| Voto | Rilievo | Prova del revisore | Che cosa ho fatto |
| --- | --- | --- | --- |
| MEDIO | la regola "si cerca un programma più corto fra quelli già calcolati" era letta male | in `L5.log` ce n'è uno da 2.331 con lo stesso ultimo invio; `candidates.py` cercava solo sotto 700 | testo corretto, riga nuova in `candidates.py`. L'esito diventa "si continua", non più "non deciso" |
| MEDIO | nella corsia i dati ricevuti stavano nei banchi sbagliati (8-15 invece di 0-7) e il controllo non se ne accorgeva | 21 parole su 21 nella FPGA 7; contratto della corsia §2 e §5 | banco corretto e controllo aggiunto in `both.py`; le misure con 306 core sono già così. Quelle con 315 no: sul chip a 6 core il revisore ha misurato 5 cicli di differenza su 2.305 |
| MEDIO | non era scritto quanto pesa il 2,4% della ricezione | con il 7% A + B scende sotto 5,5× | scritto in cima |
| MEDIO | i core che restano con la corsia sono 302-307, non 309-315: la fonte partiva da 331 | `corsia-lr10/RISULTATI.md` | rifatte le misure con 306 core; scritta la differenza con C5b |

## Giro 3: 0 critici, 0 alti, 2 medi, 1 basso. Pulito
| Voto | Rilievo | Che cosa ho fatto |
| --- | --- | --- |
| MEDIO | le righe a 315 core non passano il controllo aggiunto dopo, e il documento non lo diceva | scritto in cima e al §3 |
| MEDIO | il 6,3% è contro 324 core; contro i 331 della regola C5b scende intorno al 4-5%, e la prova proposta non li comprendeva | scritto al §3; la prova gratis ora comprende i 331 core |
| BASSO | i due limiti della fermata avevano basi diverse | rifatto con la stessa base: circa 300 (2.231 meno 1.919 meno 5) e 353 |

Le ultime correzioni sono frasi, prese dai rilievi con i loro numeri. Il numero della corsia da sola a 306 core è arrivato dopo il terzo giro: esce dalla stessa tabella fatta due volte.

## Giro 4, sulle ultime frasi: 0 critici, 0 alti, 2 medi, 2 bassi. Pulito
| Voto | Rilievo | Che cosa ho fatto |
| --- | --- | --- |
| MEDIO | il margine della corsia da sola (0,8%) non era scritto: con il 3,6% di ricezione fa 5,48× | scritto in cima e al §5 |
| MEDIO | "a cavallo della soglia" vale solo a 5 stadi; a 14 la corsia è il 16% più veloce, e la prova non diceva con quanti stadi | scritto al §3: la prova si fa con 5 stadi |
| BASSO | l'effetto dei banchi sbagliati sembrava misurato su lr10 | scritto: chip a 6 core, su lr10 non misurato |
| BASSO | i giorni del clock sono stimati solo per i 5 stadi | scritto al §5 |

Due giri di fila hanno trovato solo dettagli, corretti con frasi e numeri presi dai rilievi. Mi fermo qui: un quinto giro non è stato fatto.
