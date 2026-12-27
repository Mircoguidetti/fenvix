# office-hours: "prova il software del tuo chip AI prima del chip", da zero (27/12/2026)

gstack 1.115.0.0, skill `office-hours`, modo Startup, seguita a mano: gli script non sono installati. Il prompt è quello approvato da Mirco il 27/12 (12:10 UTC). Le domande che la skill farebbe al fondatore hanno come risposta quello che dicono le fonti, perché non si parla con i clienti prima del prodotto. Le scelte sono "decise da Claude, da rivedere".

## Controllo della realtà
Nessun utente e nessun cliente pagante, né per questa idea né per VCS. Quindi la skill chiede un promemoria di una pagina con una sola azione, non un progetto.

## Le domande
| Domanda | Risposta con le fonti | Giudizio |
| --- | --- | --- |
| **Q1. La prova più forte che qualcuno lo vuole** | SiMa.ai, NeuReality e SimpleMachines (chiusa nel 2021) hanno affittato un emulatore, Etched ne ha 16. Skymizer usa HAPS. BrainChip, Quadric e Apex se lo sono costruito | bisogno provato. Che paghino un nuovo venditore, no |
| **Q2. Come fanno adesso** | emulatore in affitto, scheda da 88.500 $, FPGA in casa, modello in software, FireSim | alternative buone: è il problema principale dell'idea |
| **Q3. Chi ne ha più bisogno** | chi vende progetti di chip AI in licenza e deve farli provare prima del chip. In una FPGA: Expedera, forse MemryX. Più grandi: EdgeCortix, DeepX | categoria con nomi, ma nessuno ha detto di volerlo |
| **Q4. La versione più piccola che si paga** | il chip del cliente su una FPGA, dal browser, per i suoi programmatori e i suoi clienti | 35-65 giorni, più il lavoro per ogni cliente |
| Q5. Che cosa sorprende | l'uso di BrainChip: non prova il software in casa, fa provare il chip a chi lo comprerà | è l'angolo migliore trovato |
| Q6. Fra tre anni | le FPGA crescono (100 milioni di porte in una) e i progetti fatti con l'AI aumentano. Aiuta il bisogno, ma aiuta anche chi vende schede | neutro |

## Panorama
1. **Quello che si sa:** il software si prova prima del chip con emulatori e FPGA.
2. **Quello che si trova oggi:** FPGA più grandi, emulatori in affitto, startup come Oboe e Zero ASIC che vendono la semplicità.
3. **C'è un motivo per cui il modo comune sbaglia?** Non trovato. La saggezza comune qui sembra giusta.

## Premesse
1. "Le startup non hanno un modo per farlo": **falsa** per chi ha soldi, non dimostrata per i piccoli.
2. "Chi potrebbe usare FireSim non lo usa perché è scomodo": **indizi, nessuna testimonianza.**
3. "Nel cloud costa meno che comprare": **vera** per chi prova pochi mesi, almeno per le ore di macchina.
4. "Un chip AI sta in poche FPGA": **vera per i chip piccoli, falsa per quelli da data center.**

## Alternative
| | Sforzo | Rischio | Pro | Contro |
| --- | --- | --- | --- | --- |
| **A. Tenerla come riserva, con un fatto che la riapre** (minima) | 0 giorni | si perde tempo se VCS non funziona | non tocca il lavoro in corso | se è buona, altri vanno avanti |
| B. Il chip del cliente dal browser, una FPGA | 35-65 giorni | nessuno paga: Oboe, Zero ASIC e scheda S2C | tecnica già usata da altri | poche aziende, lavoro a mano per ognuna |
| C. Servizio completo, anche chip grandi (ideale) | mesi, non stimato | emulatori con anni di vantaggio | è il mercato ricco | circa 90 FPGA per un miliardo di porte |

**Scelta: A,** e se si riapre si parte da B.

## Promemoria
- **Decisione:** non si può ancora dire. Intanto non si cambia, e questa idea è la prima riserva.
- **Il dato che manca:** se un'azienda con un chip piccolo pagherebbe noi, e quanto. La skill direbbe di chiederlo a 5-10 aziende adesso. La regola del progetto è niente clienti prima del prodotto: la può cambiare solo Mirco.
- **Data e numero:** 16/04/2027, 5,5 volte Verilator su otto FPGA (prima misura il 13/02, 16/03 con intoppi; poi si corregge e si rimisura, `TABELLA-DI-MARCIA.md` tappa 6).
- **CONTINUA** su VCS se ci arriva: non prova che battiamo VCS, quella prova viene con il primo cliente. **RIGUARDA** questa idea se non ci arriva: si propone B a Mirco, che decide.
- Stato: DONE_WITH_CONCERNS. In nessuna delle due direzioni un cliente ha detto che pagherebbe.
