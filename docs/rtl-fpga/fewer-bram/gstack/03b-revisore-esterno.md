# Revisore esterno del circuito e dei comandi AWS, giro 1

Un'altra istanza di Claude, nuova, con solo i file e la domanda, sulla copia con `graft.patch` del commit bfb70369. Rapporto del revisore, riportato senza cambiare i giudizi.

**PULITO**: 0 critici, 0 alti, 0 medi, 3 bassi.

## Rilievi
| | Rilievo | Prova | Che cosa si è fatto |
| --- | --- | --- | --- |
| B1 | nessuna prova copre "tempo finito" insieme a un processo ucciso per memoria | tolto `[ $B != tempo_scaduto ]` da `sulla_macchina.sh`, `test_macchina.sh` passava lo stesso | il caso `tempi` ora ha anche la riga del sistema nel registro finto; con quella difesa tolta fallisce (provato) |
| B2 | un guasto di `run_faults.py` non è quello che dice il nome: con 256 posti `(XB+1)'(512)` vale 0, quindi la coda risulta piena quando è vuota | larghezze e corsa con il guasto | il guasto ora è `e_piena = 1'b0`, "la coda piena non si vede" |
| B3 | `PIANO.md:43` diceva che a 385 core le LUT non bastano più: con la coda da 256 bastano (1.029.000 di 1.034.432) | conto e `test_aws_finto.sh` (numeri di quel giorno, prima di contare il passaggio fra i clock: adesso 1.032.000) | frase corretta |

## Controllato e giusto
- Core uguale a ogni ciclo: la copia ferma di K1 è il file del commit 62112e95; registri di GitHub con 2.042 programmi per ognuna delle due code, 0 diversi, 1 rifiutato (316 posti).
- Coda da 256: 256 valori passano, 257 no, nel caricatore e nel circuito; il caricatore lasciato a 512 fa fallire la prova.
- Cassetta: 7.947 incontri nello stesso ciclo più 22.215 dell'host, tutto uguale; il guasto si vede.
- Forma: `form.py` con gli 8 guasti, `prova_design.py` con i 15, e la taglia vera (18 × 18, 32.768 parole, 1 core su 4, 256, lut) in 72 secondi.
- Comandi AWS: `test_aws_finto.sh`, `fai_aws.py --controlla`, `fai_ponte.py --controlla`, `regola.py --prova`, `prova_clock.py` a 210 MHz; forma mancante o sbagliata si ferma prima di chiamare AWS.
- Rapporti: 36 guasti visti; una forma diversa non decide mai niente. Memoria finita: casi `memoria`, `uccisa` e `forma` con il programma vero del kit.
- Le quattro correzioni del giro 2 del piano ci sono e sono giuste.

## Ancora da fare, secondo il revisore
Rifare la patch sul ramo comune (l'orologio è entrato): **fatto**. Prove 2, 5 e 6 da finire.
