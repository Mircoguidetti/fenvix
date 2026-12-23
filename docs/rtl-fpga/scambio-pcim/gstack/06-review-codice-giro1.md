# Codice, giro 1: gstack `review` completa, tutti gli specialisti (23/12/2026)

**Esito: NON PULITO. 0 critici, 1 alto, 5 medi, 5 bassi.** Sul commit ef92a3d7. Istanza di Claude separata, specialisti fatti uno per uno. Questo file riassume il suo rapporto: voti e prove sono i suoi; la colonna "Dopo" è di chi ha corretto.
gstack 1.113.3.0 non ha più `--all-specialists` (dice "solo due revisori"): la regola del progetto prevale, e gli elenchi degli specialisti sono stati applicati tutti.

| | Rilievo e prova | Dopo |
| --- | --- | --- |
| A1 | registro 23 (cicli senza posto): conta un ciclo su quattro. 2.000 su 8.001 tutti fermi | corretto (`senza_posto`), diretta 25, guasto apposta |
| M1 | `WVALID` aspetta `AWREADY`, AXI4 lo vieta. Con una shell che aspetta il dato: 2 corse su 2 bloccate. Il banco lo nascondeva | corretto: la raffica entra nella fila dei dati quando si alza l'indirizzo. Il testo è confermato (IHI0022K A3.5.1, RIPORTATO dal forum di Arm). Una corsa a caso su quattro ha quella shell, e la diretta 33 |
| M2 | crediti soli: il turno può saltarli sempre. Fino a 1.057 cicli invece di 289 (lotti da 9 righe) | corretto (`turno`), diretta 26, guasto apposta |
| M3 | `fnxs_spegni` dice "tutte ferme" anche se una FPGA fuori da `n` è accesa e scrive (39 righe in 20.000 cicli) | campo `tutte`, obbligatorio; contratto regola 7.1; diretta 27, due guasti apposta |
| M4 | `fnxs_manda` accetta 256 righe e blocca il canale | risponde -1, errore bit 2; diretta 28, guasto apposta |
| M5 | 19 guasti suoi, 0 presi: sessione, errore 6 falso, campi della testata, registro 7, `letto`, controlli dell'host | dirette 21-24, 29-32; 25 guasti nuovi nella lista |
| B1 | 1 nel registro 2 da acceso non dà errore 0 | corretta la frase del contratto |
| B2 | il guasto `SENZA_RST` promesso dal progetto non lo lancia nessuno (acceso da lui: 12 su 12 falliscono) | in `prove.py`, gruppo `vere` |
| B3 | `stima-yosys.txt` non è di questo codice | rifatto |
| B4 | `LEGGIMI.md`: quattro funzioni, sono tre | corretto |
| B5 | la spec r. 219 parla del BAR4, non dell'OCL | corrette le due frasi |

**Verificato da lui, con banco reso più duro:** 440 corse, 0 sbagliate; 40 riaccensioni a trasporto vuoto senza `rst`; 34 casi con macchine v4 vere (32 buoni, 2 saltati); lint, tabella del CRC, host senza avvisi; lettura riga per riga.
**NON verificato da lui:** shell vera, clock, `prove.py` e `guasti.py` interi.
