# plan-eng-review: che cosa sblocca la sintesi del core v4 (24/12/2026)

gstack 1.114.1.0, commit 225af3000430, skill `plan-eng-review`, seguita a mano: script e Codex non installati. Oggetto: `../CONTROLLO-24-12-sintesi.md` e `../SINTESI-V4-24-12.md`, ramo al commit 48655716.

## Scope
Solo quello che cambia con il risultato della sintesi, e il conto del 5,5×. Solo lettura. Ambito accettato.

## Architecture
- In W escono da S2: E2 e, con A2, A3. Solo E2 non aspetta un thread. E3, K1 e H1 aspettano E2.
- E2 in cartelle nuove con copie dei file del core: doppione voluto e a tempo, perché `core-v4/`, `core-v4-shell/` ed `exchange-shell/` li leggono due thread in corso.
- Ordine dentro E2: prima lo scambio, che vale per tutte e due le strade, poi le memorie, che valgono solo per la v4. Così la mancanza del file pesa il meno possibile.
- Alternativa scartata: aspettare il file. Ferma la catena più lunga del piano per un rischio che le somme rendono piccolo e che costa 0 €.
- Alternativa scartata: fare insieme E2, K1 ed E3. Il piano li tiene separati, ed E3 vuole i percorsi del file.
- Alternativa scartata: E3 subito in una cartella a parte. Dove passa il confine fra i due clock dipende da dove sta lo scambio, cioè da E2.

## Code quality
Un solo file con i numeri della corsa (`synthesis_numbers.csv`), letto dai due conti. Quando arriva il file si corregge lì.

## Tests
Le prove di E2 ci sono già quasi tutte e si rifanno sulla forma nuova. In più: `rst` dei soli core a scambio pieno, e lo stato uguale a ogni ciclo del chip fra core vecchio e nuovo.
Il conto ridà i numeri già noti di `clock55.txt` (199, 246, 131, 165 MHz) e i periodi del registro del compilatore (3.909, 4.819); il secondo modo dà le stesse 46 righe.

## Performance
Il numero che decide è la seconda riga della tabella: 190 MHz a 324 core, 230 a 266 (198 e 240 nel caso peggiore). I 2.862 cicli sono di 324 core: abbinarli a 256-266 avrebbe gonfiato il risultato.

## NOT in scope
Lanciare lavori o sintesi, scrivere ai thread, cambiare W, P4, il core o la CL; scegliere fra 324 e 266 core: lo fa L1 con lr10 compilato.

## What already exists
`regola.py`, `clock55.py`, `lr10_vero.py`, `exchange_shell`, `integration_top.py`, le prove di core, CL e scambio. Si riusano.

## Corsie
| Lavoro | Cartella | Aspetta |
| --- | --- | --- |
| E2 | `cl-v4-exchange/` | niente |
| K1, E3, H1 | dopo | E2 (E3 anche il file) |
| A3, L1 | dopo | thread del compilatore |
| V1 | `verilator-lr10/` | sì di Mirco |

## Failure modes
| Guasto | Come si vede |
| --- | --- |
| Un clock letto male dallo screenshot | le somme, poi la lettura con il file |
| Un registro in più in lettura e il core salta un'istruzione o parte a coda vuota | `e_vuota` e le prove del core; il registro è un parametro |
| Lettura e scrittura insieme danno il valore nuovo | prova 2, con lo stato confrontato a ogni ciclo |
| Una copia del core si allontana dall'originale | prova 7, elenco dei cambi da riportare |
| Il clock crolla a 324 core | solo la sintesi di lr10; il margine scritto è 14-18 % |
