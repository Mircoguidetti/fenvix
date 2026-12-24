# Revisori esterni sul controllo dopo la traduzione dello scambio (24/12/2026)

Riassunto dei rapporti, non il testo intero. Due istanze nuove di Claude, solo file e domanda. Tutti i rilievi corretti.

## Giro 1: PULITO, 0 critici, 0 alti, 5 medi, 4 bassi
- **MEDIO 1.** `xs_open` accetta solo FPGA vere: serve una piattaforma nostra e una prova con l'SDK finto.
- **MEDIO 2.** Lo script AFI era assegnato a due lavori: tolto dal lavoro 4 di `LAVORI-24-12.md`.
- **MEDIO 3.** Mancava il salvataggio del file della sintesi: le macchine di oggi lo cancellano.
- **MEDIO 4.** Mancavano `core-v4/`, `isa-v4/`, `n4-memoria/` e il codice di AWS fra gli ingressi.
- **MEDIO 5.** Senza le 20 ore le FPGA finte non hanno un uso previsto: messe per ultime.
- **BASSI.** Limiti dei freni; cautele su AFI e ruolo IAM; cicli del chip e non colpi di clock; apertura più semplice.

## Giro 2: PULITO, 0 critici, 0 alti, 3 medi, 6 bassi
- **MEDIO 1.** Il traffico di 20 ore non si registra intero: si ripete una corsa corta, provata 100 volte di fila.
- **MEDIO 2.** La memoria a pagine grandi vera qui non si prova: limite dichiarato.
- **MEDIO 3.** Lo script indicato non scarica l'SDK di AWS: comando giusto scritto.
- **BASSI.** `fase2/motore/` fra gli ingressi; tetto fra 1.200 e 1.440 minuti e costo; cifratura e AFI da chiarire; `fnxs_host.h` firma come host; due frasi troppo larghe; nota in cima a `LAVORI-24-12.md`.
