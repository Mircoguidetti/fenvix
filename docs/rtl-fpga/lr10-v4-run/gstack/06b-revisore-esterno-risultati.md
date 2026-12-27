**Esito: NON pulito. 0 critici, 1 alto, 0 medi, 1 basso.**

# Revisore esterno sui risultati, giro 2 (27/12/2026, commit `1a99ee83`)

**Il risultato principale è vero e provato dai log.** L'alto è una frase non più vera sul programma host, scritta in due punti: non tocca la prova di lr10. La riga "Risultati, 2 | in corso" non è contata. Le altre revisioni le ho lette solo dopo essermi fatto la mia idea.

## ALTO
**A1. "Il programma con la corsia non passa dal programma host, che accetta solo il formato 4" (NON verificato) e "Con la corsia il programma host rifiuta ancora il formato 5" (§6, riga 2). È falso, su questo stesso commit.**
- **Codice:** `lab/rtl-fpga/host-v4/src/check.c:87` dice `MUST(isa == 4 || isa == 5, ...)`. Il cambio è `1bcffa8f` (26/12, 20:35 UTC). È entrato in questo ramo con l'unione `3c50c800`, prima dell'ultimo commit di `RISULTATI.md`.
- **Documenti:** `../host-v4/RISULTATI.md`, che questo foglio usa come fonte, dice: "Dal 26/12 sera accetta anche i programmi con la corsia (`isa` 5)". `../host-lane/RISULTATI.md`, prova 6: lr10 con la corsia, 8 FPGA, 10.000 cicli dal reset con il programma host in C; uscite uguali a ogni ciclo, alla fine uguali 172.243 registri e 9.773 memorie.
- **Rifatto da me**, con il programma con la corsia del chip a 6 core di questo lavoro, in una copia fuori dal repository: `host-lane/lr10.py 3x3/lane short.hex --cycles 2000` →
  `8 FPGAs of 6 x 6 cores, 8 lanes`, `opened by the host program in 0.3 s, loaded in 0.0 s: the words are those of the Python loader`, `13847 registers (2776 live in a lane) and 780 memories compared`, `RIGHT`.
- **Perché alto:** il foglio dà per mancante un pezzo che c'è ed è provato, proprio sul programma più veloce. Chi decide se usare la corsia, o che lavoro lanciare, parte da un dato sbagliato. È lo stesso tipo di errore dell'alto del giro prima (§6, prova sul circuito).
- **Correzione:** nei due punti, scrivere che il programma host accetta la corsia dal 26/12 sera e citare `../host-lane/RISULTATI.md`. Resta vero, e va detto, che `host_run.py` di qui prova solo il programma senza corsia, e che là lr10 è il programma da 2.064 cicli, non quello da 2.046 di questa corsa. La frase finale "restano due cose" non cambia.

## BASSO
**B1. "Con i ritardi il modello farebbe un ciclo di lr10 in 2-3 minuti": nei log arriva a 3,75.** Secondi diviso 30 cicli, nelle 12 righe `transport` di `run3-windows-*` e `run4-windows-*`: con la corsia da 2,4 a 3,0 minuti; senza corsia 2,8 / 3,0 / 3,2 / 3,2 / 3,7 / 3,75 (6.752 s, caso `60000-over`).
- La conclusione ("anni" per tutta la corsa) non cambia. Correzione: "da 2 a 4 minuti".

## Ricalcolato e giusto
| Che cosa | Esito |
| --- | --- |
| §1, corsa intera | nei due log 491.400 cicli uguali, stessa impronta `82d9bfda…` di `expected.txt`, memoria `bdb5fa17…`, fine a 491.634 (491.398 dopo il reset) |
| §1, confronto fra i due programmi | `compare_logs.py` rilanciato: 51 righe uguali. Uguali anche `run3-first` e le 10 finestre, con `--first` |
| §1, tempi | somma dei pezzi: 6.417 s (77 cicli al secondo) e 5.269 s (93) |
| §2, 6 core | 83.331 e 83.479 cicli, 13.715 registri, 780 memorie, un thread per 5.000 cicli: come nei log |
| §2, chip a caso | 1.824 programmi + 176 rifiutati = 2.000. Rifatti 40 chip nuovi (semi 7000-7039): 73 programmi, 0 sbagliati. Il chip 1233, l'errore della prova: ora 0 sbagliati |
| §3, pause | 0 al limite, almeno una con un ciclo in più, in tutti i casi; 68.395 − 68.360 = 35; da 1 a 14 per FPGA |
| §3, interprete | 15.005 e 19.741 registri, 546 e 670 memorie, con e senza corsia |
| §4 | 3 serie sul 6 core e 12.000 cicli di lr10 nei log. Il pezzo da 12.000 cicli "con la versione di oggi" non ha un log salvato: l'ho rifatto, uguale (13.847 registri, 780 memorie) |
| §5, guasti | istruzioni: 10 + 15 = 25 viste, 3 + 9 = 12 dai soli bus, 15 + 10 = 25 senza effetto; bit: 10 su 10, 3 dai bus |
| §6, il resto | 1, 2, 3, 4, 6 e 8 FPGA: letto nelle prove. 200 programmi e 171 con la corsia, 87 guasti: come nei fogli citati. `PASSAGGIO.md` e `CONSEGNA.md` non aggiornati: vero |
| §7 | i conti dei giri già chiusi sono quelli dei rapporti |
| Limiti dichiarati | 19 segnali su 40, 19.403 registri dopo il ciclo 80.000, finestre nel primo 12%, scambio di 2.240 cicli visto sul circuito: giusti e detti |

**Non rifatto:** le corse di lr10, le finestre con i ritardi, `golden.py`. Per quelli valgono i log.
