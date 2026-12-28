# plan-ceo-review: benchmark e valore dei mesi (27/12/2026)

gstack 1.115.0.0, commit e5d29cc, skill `plan-ceo-review`, seguita a mano (script non installati). Lettura strategica, modo HOLD SCOPE: solo i due punti approvati da Mirco. Oggetto: `../PUNTI-APERTI.md`.

## Step 0A. Premesse
| Premessa | Da chi | Esito |
| --- | --- | --- |
| Rifare il chip ciclo per ciclo è un vantaggio nostro sui benchmark | coordinatore | **falsa così:** lo fanno anche VCS, Verilator, FireSim e gli emulatori. Resta la velocità contro i simulatori, da misurare |
| Il cliente compra mesi, non MHz | ChatGPT | **vera a metà:** compra mesi, ma i MHz decidono quale software gira e quindi quanti mesi |
| I mesi valgono molto | ChatGPT | **vera:** da 0,22 a 1,44 milioni di dollari al mese di stipendi (stima); 8 la spesa intera di Cerebras (dichiarazione) |
| Quindi il cliente paga molto noi | implicita | **non dimostrata:** esistono FireSim gratis e l'emulatore in affitto |

## Step 0B. Che cosa c'è già
| REALITY | Esito |
| --- | --- |
| premise-table | finding: due premesse su quattro cadono o si riducono |
| already-done | pass: i 10-20 giorni per i dati nella HBM erano già in `../DETTAGLI.md` §3; il modello dei tempi HBM si aggiunge e non è stimato |
| surface-check | pass: file citati aperti |
| binding-decisions | pass: bersaglio principale scelto da Mirco non toccato; il secondo si propone di stringerlo, da confermare, 0 € di AWS, nessun lavoro nuovo avviato |
| numbers | pass: `points.py` e `points.awk` uguali su 25 righe |
| deferred-asks | pass: benchmark, memoria esterna, valore, chi paga, cambia o no |
| pr-count | n/a |

## Step 0C-0D. Alternative
| | Costo | Esito |
| --- | --- | --- |
| **A. Scelta uguale; il secondo bersaglio si stringe a chi non ha un emulatore, o ce l'ha sempre occupato, e non può usare FireSim** | 0 giorni adesso | **scelta** |
| B. Costruire adesso la memoria HBM | 10-20 giorni, più il modello dei tempi | rimandata: nessun cliente l'ha chiesto, e sposta la data del prodotto |
| C. Prodotto "benchmark prima del chip" | 18-33 giorni | scartata: chip intero non ci sta, emulatori e FireSim lo fanno già |
| D. Prezzo a progetto invece che a ore, per chi non ha emulatore | 0 giorni | idea da provare con il prodotto; il prezzo lo decide Mirco |

## Sezioni 1-10
1. **Architettura.** Memoria esterna fuori dal motore: tocca il circuito dei core o lo scambio. Rischio alto se fatta prima delle otto FPGA.
2. **Errori.** Il pericolo vero è un benchmark sbagliato senza avviso: con ritardi di memoria finti il numero sembra buono. Ogni numero deve uscire con scritto quale modello di memoria usa.
3. **Sicurezza.** Niente di nuovo.
4. **Flusso.** Chip ridotto → numero → il cliente lo estende al chip intero: quel passaggio è suo, non nostro. Scritto fra i limiti.
5. **Qualità.** Nessun codice di prodotto.
6. **Prove.** Prima di vendere cicli: stesso programma, stesso numero di cicli di Verilator, già condizione 1 del lancio.
7. **Prestazioni.** Su chip a più blocchi la nostra velocità non è stimata. Scritto.
8. **Osservabilità.** I registri si leggono già (foto dello stato nel piano).
9. **Lancio.** Nessuna frase nuova sul sito.
10. **Lungo periodo.** Reversibile.
11. SKIPPED (no UI scope).

## Decisione
Alternativa A. **Il bersaglio principale scelto da Mirco non cambia.** Stringere il secondo è una proposta di Claude, da confermare.
Voce esterna: `02-revisore-esterno.md`, parte sui punti aperti.
