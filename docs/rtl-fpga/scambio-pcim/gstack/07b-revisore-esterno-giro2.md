# Codice e risultati, giro 2: revisore esterno nuovo (23/12/2026)

**Esito: PULITO. 0 critici, 0 alti, 1 medio, 4 bassi.** Sul commit 5eaf8ced. Altra istanza di Claude, solo file e domanda. Riassunto del suo rapporto: voti e prove sono i suoi; la colonna "Dopo" è di chi ha corretto.

| | Rilievo e prova | Dopo |
| --- | --- | --- |
| M1 | l'elenco dell'innesto dà per fatti gli anelli in un file: la 3a usa `fpga_dma_mem_map_huge`, senza file, e il bus master è in uno script | corretto: è da scrivere, con la funzione giusta |
| B1 | sguardi sempre davanti alle righe: con una shell che regge meno di 6-8 letture insieme il modulo si blocca (sulla F2 sono 32). In scrittura non si blocca, ma rallenta molto | letture: dopo uno sguardo tocca alle righe; diretta 35, guasto apposta, una corsa a caso su otto con 1-8 letture. Scritture: detto nei risultati, §6 |
| B2 | come `07` M2 | corretto |
| B3 | il banco parte con i registri a 0: un `rst` tolto non si vede | `randReset(2)` in ogni corsa, guasto apposta |
| B4 | "2-3 macchine"; `AxUSER` e `AxCACHE` non sono nel file citato | corretti |

**Verificato da lui, con un banco scritto da zero:** 633 corse buone, 307.670 lotti, 49,1 milioni di cicli, circa 15.000 spegnimenti; `ready` legati fra loro in sette modi; parte host con fili veri, quattro compilazioni (due con controlli di memoria), circa 320.000 lotti, 0 sbagliati. Numeri dei risultati ricontrollati.
**NON verificato da lui:** shell vera, clock, macchine v4 vere, durate, Yosys.
