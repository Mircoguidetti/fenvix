# Revisore esterno nuovo, giro 2 (24/12/2026): 0 critici, 3 alti, 5 medi, 4 bassi

Riassunto del rapporto, non il testo intero. Alti e medi ricontrollati sui file: veri. Tutti corretti.

- **ALTO 1.** Il ramo era andato avanti (7c896a1a): mancavano il kit di Q1 fra i lavori lanciabili, QK, Q2 e QR fra le attese e il sì alle 32 vCPU.
- **ALTO 2.** Il nostro Rocket a 64 core ha una sola uscita, `vivo`: il banco UVM non ci si attacca. lr10 ha solo due bus esterni.
- **ALTO 3.** I testi di incarico 2 e 3 rimandavano al documento sbagliato; mancavano ramo e regole; il ramo di partenza è un altro.
- **MEDIO 1.** Con `mt-mm` lavora un core su 97.
- **MEDIO 2.** Esistono programmi più corti allo stesso commit.
- **MEDIO 3.** Il compilatore ad a5e90ee0 può rifiutare chip validi con poche memorie grandi.
- **MEDIO 4.** Lo scambio su 8 FPGA aspetta le 192 vCPU.
- **MEDIO 5.** Il banco della UART aspetta anche una correzione del convertitore, e un sì.
- **BASSI.** Niente sintesi accese durante la misura di Verilator; condizione dei 75 €; `esegui_grande.py` non basta da solo; attesa di riga di comando e CI.
