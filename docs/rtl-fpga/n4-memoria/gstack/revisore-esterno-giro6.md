# Revisore esterno, giro 6 (N4-MEMORIA.md, commit 01cea1e)

Revisore: istanza di Claude nuova. Ha ricevuto solo i file e la domanda. Non ha letto i file in `gstack/`; ha solo
elencato i nomi e gli orari dei file della cartella per controllare gli orari della tabella dei giri.

Domanda: le frasi cambiate o aggiunte da `git diff 2f360b7 01cea1e -- docs/rtl-fpga/n4-memoria/N4-MEMORIA.md` sono
giuste e coerenti con il resto del documento?

## Cosa ho controllato

1. Ogni numero delle frasi cambiate contro `lab/rtl-fpga/n4-memoria/risultati/o8-o5-conti.txt` e
   `o8-o5-conti-awk.txt` (sezioni con 4, 3 e 2 BRAM per core). I due file danno gli stessi numeri.
2. I numeri rifatti in un modo mio: `/tmp/rev6e/rifai.py` (risultato in `/tmp/rev6e/rifai.txt`). Formula:
   core per FPGA = min(floor(URAM libere / (programma + dati per core)), floor(1680 o 2016 / BRAM per core)),
   programma = (1 − s) + s / G (senza O5: 1), dati per core con "1 su N" = 2 / N (senza O8: 2).
3. Gli orari nuovi della tabella dei giri contro `git log`.
4. Che le frasi nuove non contraddicano il resto del documento (In breve punto 3, §3, §4, "Perché No per ora").

## Risultati del controllo

| Frase (riga) | Numero nel testo | File dei conti | Rifatto da me |
| --- | --- | --- | --- |
| r. 70-71: 3 BRAM, "1 su 4", O8 da solo | 533 / 640 | 533 / 640 (righe "1 core su 4", 3 BRAM) | 533 / 640 |
| r. 70-71: 3 BRAM, "1 su 4", O5 + O8 | 560 / 672, +5% | 560 / 672 in tutti i 9 casi s, G (64 core e Gemmini) | 560 / 672; +5,07% / +5,00% |
| r. 70-71, 240, 261: 3 BRAM, "1 su 8" già al tetto | 560 / 672, O5 aggiunge 0 | O8 "1 su 8" 560 / 672 = tetto | 560 / 672, +0% |
| r. 70: 4 BRAM, "1 su 4" e "1 su 8", O5 non aggiunge | 420 / 504 | 420 / 504 con e senza O5 | 420 / 504, +0% |
| r. 73, 239, 258-259: 2 BRAM, "1 su 8" | 640 / 768 → 785-840 / 942-1.008, da +23% a +31% | uguale | 640 / 768 → 785-840 / 942-1.008; +22,7% a +31,25% in tutti e due i casi |
| r. 65: senza O8 | 316-370 (da +19% a +39%), Gemmini 288-309 (da +8% a +16%) | uguale | 64 core +18,8% a +39,1% (prudente); Gemmini +8,3% a +16,2% |
| r. 254: O5 contro O8 | da +19% a +39% contro +57-58% | O8 +58% / +57% | 420/266 = +57,9%, 504/320 = +57,5% |
| r. 330-331: orari | giro 4 correzioni fino alle 11:18; giro 5 revisione 11:18-11:23, correzioni dalle 11:23 | — | commit 2f360b7 alle 11:18:05, commit 01cea1e alle 11:23:43; file del giro 5 in `gstack/` fra 11:22 e 11:23 |

Tutte le frasi cambiate sono giuste. Sono coerenti con il resto: §3 (r. 189, 198) dice già 533 / 640 e 560 / 672 con
3 BRAM; la frase nuova in "Perché No per ora" (r. 260-261) dà anche il motivo per cui il +5% non basta a riaprire O5
("1 su 8" ci arriva senza O5), coerente con la raccomandazione.

Nota sul tetto, non un rilievo: senza O8 il 64 core nel caso tetto va da 379 / 320 = +18,4% a +38,7%, quindi
"da +19% a +39%" è il caso prudente; la frase confronta con 266, che è il prudente, quindi va bene.

## Rilievi (solo provati)

**R1 — BASSO.** Resta un intervallo scritto "x / y" dove "x / y" nel documento vuol dire prudente / tetto. Riga 234,
tabella di O5: `80 → 50-61 (-23% / -37%)`. Prova: `grep -nE "[+-][0-9]+% / [+-][0-9]" N4-MEMORIA.md` dà r. 177
(`+58% / +57%`, giusto: prudente / tetto) e r. 234. Qui i due numeri non sono prudente / tetto: sono i due valori di s
(61 URAM = -23,2% con s 23,9%; 50 URAM = -37,3% con s 38,5%; `o8-o5-conti.txt`, righe "O5, s 0.2391, G 32" e
"O5, s 0.3851, G 32"). È lo stesso tipo di ambiguità corretto al giro 5, e la riga 5 della tabella dei giri dice
"intervalli scritti 'da +x% a +y%'", ma questo è rimasto. Correzione: "(da -23% a -37%)". La riga non è stata toccata
da 01cea1e: è un residuo, non un errore delle frasi nuove.

Nessun rilievo CRITICO, ALTO o MEDIO.

## Conteggio

CRITICO 0, ALTO 0, MEDIO 0, BASSO 1.

## Esito

**PULITO** (zero CRITICO e zero ALTO provati).
