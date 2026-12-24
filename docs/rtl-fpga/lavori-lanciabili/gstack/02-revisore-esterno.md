# Revisore esterno, giro 1 (24/12/2026): 0 critici, 2 alti, 4 medi, 7 bassi

Riassunto del rapporto, non il testo intero. Altra istanza di Claude, solo file e domanda. Esito: la scelta dei tre lavori regge, il testo va corretto. Alti e medi ricontrollati sui file: veri. Tutti corretti.

- **ALTO 1.** lr10 intero gira già nel modello su 8 FPGA, 60 cicli da stati a caso: manca solo la partenza dal reset con un software.
- **ALTO 2.** 451.524 cicli di lr10 intero a ogni ciclo vogliono fino a circa 10 giorni: criterio irraggiungibile.
- **MEDIO 1.** Le memorie partono a 0 per contratto: il programma va scritto prima del via.
- **MEDIO 2.** `lr10-fnxir/` non esiste a 8581e1fc: quel commit fissa solo le cartelle che usa.
- **MEDIO 3.** Il lavoro 3 si scosta anche da P4, non solo da W.
- **MEDIO 4.** Manca la prova che il banco vada bene anche per lr10.
- **BASSI.** Origine del Verilog; V1 aspetta il lavoro 1; C5b separato da L1; righe mancanti in attesa; spese già approvate separate; bozze del sito; banco al 50%.
