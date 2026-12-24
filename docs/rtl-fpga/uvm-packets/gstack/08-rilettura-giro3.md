# Pacchetti UVM, giro 3: rilettura delle correzioni e delle aggiunte (24/12/2026)

**Esito: PULITO. 0 CRITICO, 0 ALTO, 1 MEDIO, 3 BASSO.** Le correzioni del giro 2 risolvono i loro rilievi. Il conto a 4× è giusto, tranne una casella. Il medio è una
risposta che manca in cima a `RISULTATI.md`: con la regola del piano, a 4× con il motore a 5,5× non è provato nessun numero di agenti.

Rivisto: differenze dal commit 542f3b41 al commit f9e8ee87, più `RISULTATI.md` non ancora salvato. I segnaposto (`@@LR10@@`, `@@P1@@`, `@@D1@@`, `@@REVIEW@@`) non li ho contati.

## Cosa ha verificato / cosa NON ha verificato
- **Verificato, le correzioni:**

| Rilievo del giro 2 | Prova | Esito |
| --- | --- | --- |
| `corrupt.sh` senza banchi da confrontare | lanciato con la lista vuota e con soli spazi | si ferma, esce con 1 |
| `check_live.sh` con la lista degli agenti vuota | lanciato | `of 0`, esce con 1 |
| `collect.sh`, valori da 16 cifre | tre righe finte: valore semplice, valore con `0x` e maiuscole, sole impronte | ferma le prime due, lascia passare la terza; nessun file di `results/` ha valori così |
| `collect.sh`, nomi delle prove persi | filtro nuovo sui nomi delle due liste | 441 su 441 passano, in tutte e due |
| `analyze.sh` senza minimi, massimi e casi peggiori | rilanciato | ci sono, e l'uscita è uguale al file salvato |
| messaggi `told`, controlli mai scattati (`corrupt.py`) | 9 prove rifatte da me con 8 agenti: `r173`, `t27w`, `t38_long0-2`, `t36_two_up`, `get_off24`, `put_off40`, `mmio10` | 9 uguali su 9 |
| `checks_seen.py` | con 8 agenti da soli mancano 2 controlli; con quelle da 1 agente (file vecchio) `never seen the same: 0` | la frase "scattano tutti" regge, ma serve anche la corsa con 1 agente |
| frasi di `RISULTATI.md` (cosa paga Verilator, banco corretto, 10,5 e 17,1 in cima, 3× mai provato) | rilette contro i dati | corrette |

- **Verificato, il conto a 4×:** rifatto da zero da `measure.csv`, `measure_uvm.csv` e `convert.txt`. Tutti i rapporti a 3×, 5,5×, 7,8× e 10,5× tornano, con differenze fino a 0,02 solo dove entra il
  rumore. "UVM fino a 5,6" è giusto: 5,57. A 7,8×: 14,53. A 10,5× no (B1). `uvm_verdict.py` è identico all'originale, byte per byte.
- **Verificato, i numeri di `RISULTATI.md`:** le tabelle delle sezioni 2, 4, 5 e 6; 421 uguali e 20 diverse con 8 agenti (19 `CAPACITY` e `mem1`, misura 7); 2,415 della sezione 6; 18.944 confronti.
- **NON verificato:** le corse ancora accese su GitHub Actions; lr10; "la macchina era ferma, tranne pochi secondi" (in `results/` c'è solo il carico, da 0,56 a 1,18); le ore della sezione 9; la conversione della logica
  e le misure di tempo, che non ho rifatto.
- **NON verificato, la decisione:** "4× scelto da Mirco il 24/12 alle 18:50" non ha una fonte. In `obiettivo-uvm/COSTO-CLIENTE.md` il 4× sta sotto "Proposta, la decide Mirco". Può essere stato detto in chat: conviene scrivere dove.
- **Passi di gstack:** questo è il revisore esterno. Non ho lanciato skill né altri revisori.

## MEDIO
**M1. In cima manca la risposta della regola del piano a 4×: nessun numero di agenti è provato.**
- **Dove:** `RISULTATI.md`, prima tabella, riga 5,5×: "aperto, 3,55-4,14× con 22 agenti, e no nel caso peggiore". Sezione 6, riga 5,5×: "regola del piano: aperto".
- **Prova:** `results/analysis.txt`, motore 5,5×, regola del piano. Il numero basso è sotto 4 sempre, e il caso peggiore è "no" già da 4 agenti:

| Agenti | Mezzo | Peggiore |
| --- | --- | --- |
| 1 | 3,81-4,28 aperto | 3,78-4,23 aperto |
| 4 | 3,63-4,11 aperto | 3,56-3,97 **no** |
| 8 | 3,63-4,19 aperto | 3,52-3,94 **no** |
| 14 | 3,75-4,49 aperto | 3,44-3,83 **no** |
| 22 | 3,55-4,14 aperto | 3,08-3,35 **no** |

- La colonna chiede "fino a quanti agenti". Chi legge solo il caso con 22 può pensare che con meno agenti il sì ci sia. È lo stesso difetto corretto nel giro 2 per il motore a 3×, dove adesso la frase c'è.
- Stesso punto: "fino a 5,6 µs per ciclo: circa 3 volte quello che misuriamo" vale solo per la misura (a), 1,79. Con la (b), 10,5, che è quella della regola del piano, il limite è già superato di quasi 2 volte.
- **Come si corregge:** "Con la regola prudente per nessun numero di agenti è provato; da 4 agenti in su il caso peggiore è no". E accanto a "3 volte": "con la misura (a); con la (b) è già oltre".

## BASSO
**B1. "UVM può costare fino a 17 µs" con il motore a 10,5× è sbagliato: sono 19,3. E i due programmi non vanno d'accordo.**
- **Prova:** con 22 agenti `analysis.txt` dice 17,05 e `analysis_awk.txt` 20,03. Con la formula, UVM a 19,28 dà 4,001× e a 20,03 dà 3,91×: il limite vero è 19,29.
- **Perché:** `analyze.py` cerca solo fino al costo del banco (`hi = bench[0]`, 17,054) e lì si ferma. `analyze.sh` usa una formula che vale solo se UVM costa meno del banco. A 10,5× sbagliano tutti e due, con ogni numero di agenti.
  A 7,8× succede con 4 agenti: 14,46 e 14,70, il valore vero è 14,64. A 5,5× non succede mai.
- Nessun sì o no cambia, e l'errore è contro di noi. *Rimedio:* cercare oltre il costo del banco in `analyze.py`; in `analyze.sh`, se il risultato supera il banco, usare `(107,87 + banco) / 4 - motore - viaggi`.

**B2. "Ogni numero è il tempo in più rispetto alla stessa corsa senza banco" non è vero per UVM** (sezione 4, "Come si leggono").
- **Prova:** con 22 agenti la corsa a pacchetti meno quella senza banco fa 36,4 µs (valore di mezzo), non 1,79, 10,5 o 0,83. In `analyze.py` (a) e (c) sono orologi (`host_ns` diviso i cicli), e (b) è la differenza con la corsa della **sola logica**.
- *Rimedio:* dire che la frase vale per i due banchi e per L, e che (b) si confronta con la sola logica.

**B3. Alle stime 7,8× e 10,5× manca la loro condizione.**
- **Prova:** la sezione 5 di `COSTO-CLIENTE.md`, che `RISULTATI.md` cita, dice: "valgono se passa la revisione il programma che manda i dati prima; senza, sono 5,2-6,9×".
- Con un motore a 5,2× e 22 agenti (conto mio): solo (a) 4,24-5,54, peggiore 4,18-5,28, quindi il 4× regge; regola del piano 3,42-3,99, peggiore 2,97-3,24, quindi **no**. UVM può costare fino a 3,8 µs.
- *Rimedio:* aggiungere la condizione accanto alle due righe.

## Nota, senza voto
- Sezione 5: i 2.416.819 di lr10 non stanno in `lr10-fnxir/risultati/`, dove ci sono i 583.106 del 5×5, ma in `lr10-program/results/lr10-compile.txt`. Basta citare anche quello.

## Voto
| CRITICO | ALTO | MEDIO | BASSO |
| --- | --- | --- | --- |
| 0 | 0 | 1 | 3 |

PULITO
