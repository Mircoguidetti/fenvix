# plan-eng-review: K1 chiuso, lavori liberi e prossima sintesi (25/12/2026)

gstack 1.114.1.0, commit 225af3000430, skill `plan-eng-review`, seguita a mano: script e Codex non installati. Oggetto: `../CONTROLLO-25-12-k1-sintesi.md`, circuito al commit 62112e95.

## Scope
Che cosa parte a 0 € con K1 chiuso; se, quando e con che taglia pagare la prossima sintesi. Una misura breve con Yosys, nessuna spesa.

## Architecture
- **Sintesi dopo, non adesso.** Il risultato di oggi non serve a nessun lavoro in corso, e il circuito cambia con l'innesto dell'orologio.
- **Alternativa scartata, 64 core subito (circa 1 €):** dice prima se URAM e scambio tengono 250 MHz, e può evitare una corsa lunga sprecata. Ma usa una delle 3 sintesi rimaste, chiede tempo a Mirco, e a FPGA quasi vuota un sì non garantisce niente. I rapporti a 324 core separano già i pezzi.
- **Alternativa scartata, 266 core:** servono 230-240 MHz, sopra il massimo visto. Resta il piano B.
- **Alternativa scartata, aspettare lr10 compilato:** il programma non entra nella sintesi, solo la taglia. Sapere prima se 324 core reggono serve al compilatore e alla scelta sulla corsia.
- **Block RAM:** 1.560 su 1.644 a 324 core. Spostare la cassetta ne toglie 162. La soglia del 90 % è quella del piano della sintesi.

## Code quality
`less_bram.py` usa gli stessi programmi di K1, e cambia il core solo in copie. La forma si sceglie al lancio: niente due circuiti.

## Tests
Punto debole: una coda più corta può bastare per i programmi vecchi e non per quelli che mandano presto. Prova 2, con i programmi di oggi.

## Performance
La cassetta nelle LUT può allungare il percorso di lettura: prova 6. Clock vero solo dalla sintesi.

## NOT in scope
Lanciare, dare comandi a Mirco, cambiare `regola.py`, la corsia.

## What already exists
`XCL_RTL`, `space_large.py`, `space.py`, `prova_design.py`, `XF` come parametro e come registro. Si riusano.

## Failure modes
| Guasto | Come si vede |
| --- | --- |
| Programma che chiede più posti della coda | caricatore e circuito si fermano, prova 3 |
| Vivado finisce la memoria del server | prova 8 |
| Due innesti sugli stessi comandi AWS | il lavoro 2 aspetta la chiusura dell'orologio |
| Sintesi oltre 16 ore | si ferma da sola, al massimo 17,40 € |

## Esito
0 critici, 0 alti aperti.
