# Revisore esterno, giro 1 (22/12/2026): NON PULITO, 0 CRITICO, 1 ALTO, 6 MEDIO, 6 BASSO

Un'altra istanza di Claude, con solo i file e la domanda. Riassunto dei rilievi con l'esito; l'ordine consigliato (prima
l'idea 3, poi forse la 2) non è stato ribaltato.

| # | Rilievo | Prova | Esito |
|---|---|---|---|
| A1 ALTO | "Lo stesso cliente può farlo con Verilator" falso per una parte dei clienti: `--savable` rifiuta `--timing`, `--coverage` e le classi | provato su Verilator 5.054 | **corretto**, rifatto da me (`savable.sh`) |
| M1 | la tabella dell'idea 2 non conta le due corse di riprova: confine 17-22 milioni invece di 25-33 | conto | **corretto**, aggiunto ai conti (A4) nei due modi |
| M2 | la soglia non si può controllare con N8 com'è scritto | `CONTROLLO.md` r. 317-323 | **corretto**: soglia calcolata, e compilazione di Verilator su lr10 da aggiungere a N8 |
| M3 | N2 legge ma non riparte sulla FPGA; il ripristino per nome è nel runtime dell'ISA v4 | `CONTROLLO.md` r. 216-222, `ISA-v4.md` r. 451 | **corretto** |
| M4 | "0 € in più" vale solo per 1 FPGA | `CONTROLLO.md` r. 221 | **corretto**: 17,80 € per 8 FPGA, con il sì di Mirco |
| M5 | ripristino contato 0 secondi senza dirlo | conto | **corretto**, aggiunto il caso a 60 secondi |
| M6 | manca il legame con "le regressioni notturne non si vendono a 3 volte" | `PREZZI.md` r. 60-66 | **corretto** |
| B1-B6 | ordine contro date; 402 h DICHIARATO; PinDown di oggi; Palladium 2012; citazioni larghe; cache dopo il ripristino | varie | **corretti** |

**Confermati dal revisore:** tutti i conti, rifatti con un programma suo; i numeri presi dal repository; 13 fonti web
riaperte. **Chiuso:** `--savable` con 4 thread dà lo stesso risultato della corsa intera su un circuito piccolo
(MISURATO dal revisore). **Aperti:** PinDown su emulatori; compilazione di lr10, velocità vera, tempo e taglia di una
fotografia di lr10 (si chiudono con le misure delle fasi 4 e 5b).
