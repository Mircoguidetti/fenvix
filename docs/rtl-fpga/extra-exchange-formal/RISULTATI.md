# Prova formale dello scambio fra FPGA: risultati (24/12/2026, lavoro in corso)

**Finora no: nessun errore vero trovato.** I moduli finiti sono provati per sempre, cioè per qualunque numero di cicli, con le ipotesi scritte sotto. Il lavoro non è finito: la tabella dice che cosa manca.

Codice provato: commit 48655716, file originali mai toccati. Contratto: `scambio-pcim/SCAMBIO.md`. Prove e comandi: `lab/rtl-fpga/extra-exchange-formal/`. Spesa: 0 €. Tutti i numeri qui sotto sono MISURATI.

## Stato
| Modulo | Che cosa è provato | Esito | Profondità | File |
| --- | --- | --- | --- | --- |
| `exchange_skid` | niente perso, doppio o fuori ordine; dati fermi finché non sono presi; al più 2 posti; non si ferma senza motivo | provato | per sempre (larghezze 8 e 577 bit) | originale |
| `exchange_ocl_tap` | ogni accesso ha una risposta sola e giusta e va dalla parte giusta; una lettura non passa davanti alle scritture già viste | provato | per sempre | originale |
| `exchange_ocl_tap` | non si blocca: se fuori si aspetta al più 2 cicli, una scrittura ha risposta entro 18 cicli e una lettura entro 36 | provato | per sempre | originale |
| `fnxs_exchange` da solo | registri, errori, contatori, accendere e spegnere; righe e crediti verso sé stessa; unione delle due uscite | provato | per sempre | originale; i due moduli dentro sono sostituiti da uscite libere |
| tabella del CRC (`fnxs_crc.svh`) | uguale alla definizione di CRC-32C per ogni riga e ogni registro | provato | tutti i casi | originale |
| `fnxs_send` | regole del bus, posti nell'anello, testate, campanelli, righe, crediti, CRC | quasi finito: ogni proprietà provata almeno una volta, manca il giro completo sulla versione finale | induzione | originale, misure vere |
| `fnxs_send` | ogni campanello attivo si ripete: al più 512 cicli per ogni partecipante attivo, più 11 | provato | per sempre | originale |
| `fnxs_receive` | regole del bus, letture, campanelli, righe, crediti, CRC | in corso: circa due terzi delle proprietà provate, nessuna violazione | induzione | originale, con 8 letture in volo (parametro `NID`); poi con le 24 vere |
| `fnx4_raccolta`, `fnx4_consegna`, `fnx4_passo` | proprietà scritte; `fnx4_passo` senza violazioni fino al ciclo 13, le altre due ancora da far girare | in corso | limitata | originali, con parametri piccoli |

Guasti messi apposta: 63 visti su 63 (8 `exchange_skid`, 22 `exchange_ocl_tap`, 33 `fnxs_exchange`).

## Errori
Nessuno finora.
