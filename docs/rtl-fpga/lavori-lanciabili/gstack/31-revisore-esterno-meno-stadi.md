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
