# Piano corto: prova formale dello scambio fra FPGA (24/12/2026)

Incarico: "Testo 2: scambio" di `lavori-lanciabili/ALTRO-ACCOUNT-24-12.md`, sì di Mirco del 24/12. Codice di partenza: commit 48655716. Contratto: `scambio-pcim/SCAMBIO.md`. Spesa 0 €.
**Cerca:** dati persi, ripetuti, mescolati; blocchi; regole AXI4 violate. **Non corregge** gli originali.

## Come
| Passo | Modulo | Che cosa si prova | Come si rimpicciolisce |
| --- | --- | --- | --- |
| 1 | `exchange_skid` | ordine, niente perso o doppio, stabilità, al più 2 posti, mai fermo senza motivo | niente: file originale, larghezze vere |
| 2 | `exchange_ocl_tap` | ogni accesso ha una risposta sola e giusta, va dalla parte giusta, letture dopo le scritture già viste, tempo di risposta limitato | niente: file originale |
| 3 | `fnxs_send` | regole AXI4, 4 KB, posto nell'anello, righe e crediti una volta sola e in ordine, campanello solo dopo le righe, spegnimento | prima l'originale con `BB` piccolo; poi copia con "pagina" corta, campanelli frequenti, CRC semplice |
| 4 | `fnxs_receive` | risposte in qualunque ordine e righe non ancora arrivate: escono solo i messaggi giusti, una volta, in ordine; ID mai doppi; non si blocca | come il 3 |
| 5 | `fnxs_exchange` | registri, ritorno verso sé stesso, unione dei crediti, accendere e spegnere; poi due moduli con una memoria in mezzo | come il 3 |
| 6 | `fnx4_*` | solo se resta tempo | |

- **Strumenti:** OSS CAD Suite 2026-12-23 (Yosys 0.72+113, SBY 0.72), Verilator 5.054 per rifare le violazioni.
- **Proprietà** in file a parte (`props/`), attaccate dalle porte: il file originale entra così com'è. Ogni proprietà ha un nome.
- **Copie:** le scrive uno script, sostituzione per sostituzione; ogni sostituzione deve trovare il testo esattamente una volta, se no si ferma. Una prova sulla copia vale per la copia e si dice.
- **CRC:** la tabella vera si prova a parte contro la definizione bit per bit. Nelle copie il CRC diventa un controllo che vede sempre una riga sbagliata: così si prova la logica, non la probabilità 1 su 2^32.
- **Ordine per ogni modulo:** `bmc`, `cover` (la prova non è vuota), `prove`, poi un guasto apposta per proprietà.
- **Una violazione** è un errore solo dopo che si ripete in Verilator sul file originale e che la rifà un subagente nuovo.

## Revisione del piano (`plan-eng-review` di gstack, commit 149f5729, seguita a mano)
Eseguita a mano, senza gli script della skill (non è installata), da chi ha scritto il piano: non è indipendente. Le scelte sono "decise da Claude, da rivedere".
| | Rilievo | Voto | Che cosa cambia |
| --- | --- | --- | --- |
| Ambito | esiste già un banco a caso con guasti (`scambio-pcim`, `exchange-shell`): non si rifà | informativo | qui solo prove formali; Verilator serve solo a rifare le violazioni |
| Architettura | con anelli sotto le 64 righe il modulo originale non spezza le raffiche al giro dell'anello (`al_4k` guarda 64 righe): darebbe errori finti | critico per la prova | con l'originale `ring_a` ≥ 6; anelli più corti solo nella copia con la pagina corta |
| Architettura | con `BB` piccolo una lettura da 64 righe non entra mai nel buffer: blocco finto | critico per la prova | stesse proporzioni dell'originale: pagina ≤ buffer / 2, messaggio ≤ buffer / 2 |
| Prove | una ipotesi troppo stretta sull'ambiente fa passare tutto | critico per la prova | `cover` per ogni situazione difficile e un guasto per proprietà; ipotesi elencate nei risultati |
| Prove | "non si blocca" non si vede con una prova corta | informativo | si prova come tempo massimo, con ritardi dell'ambiente limitati, e si scrive il numero |
| Prestazioni | 4 CPU, 15 GB | informativo | al più 4 prove insieme, tempo massimo per ognuna |
