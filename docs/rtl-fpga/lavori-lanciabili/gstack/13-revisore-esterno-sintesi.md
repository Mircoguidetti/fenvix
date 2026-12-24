# Revisore esterno: che cosa sblocca la sintesi del core v4 (24/12/2026)

Un'altra istanza di Claude, nuova a ogni giro, sola lettura, solo file e domanda. Voti: critici / alti / medi / bassi.

## Giro 1: 0 / 0 / 6 / 5, pulito
La decisione regge: E2 può partire, gli altri aspettano. Conti di velocità, spazio e somme degli screenshot rifatti con un metodo suo: uguali.
| Rilievo | Correzione |
| --- | --- |
| M1 il conto non allungava il programma per `XRCV` (1,024) e non lo diceva; con 1,07 a 266 core si va sotto 5,5 | fattore nei due programmi, tabella e frase in cima rifatte |
| M2 "serve almeno un registro in più" smentito dalla sintesi: una memoria è già in URAM senza | trappola riscritta: prima la lettura da 1 ciclo |
| M3 con quel registro le prove con L = 3 non passano | registro come parametro, L almeno 4 |
| M4 `NPREP` = 4 non ha un ciclo libero; anche le letture dell'host si spostano | scritti nella trappola |
| M5 `prove_cl4.py` usa l'anello che E2 toglie | prova 3 riscritta |
| M6 L2 aspetta anche la scelta sulla corsia | aggiunta |
| B1 Yosys usa le URAM solo se glielo si chiede | trappola corretta |
| B2-B5 fattore 1,21 da due divisioni; confronto di LUT fra core diversi; 124 è un minimo; dove sta la regola 4 | corretti |

## Giro 2: 0 / 0 / 5 / 2, pulito
E2 può partire adesso; i numeri di velocità e di spazio sono uguali nei due programmi e alle fonti; le trappole del registro in più sono giuste nel codice. Non ha lanciato Verilator né Yosys.
| Rilievo | Correzione |
| --- | --- |
| M1 la prova del `rst` andava contro `SCAMBIO.md` §4 regola 7 | prova 4 con la sequenza intera |
| M2 `prove_ponte.py` punta al ponte vecchio e a macchine finte senza le porte nuove | prova 3: copia adattata, bit del `rst` con una prova sua |
| M3 `banco4.cpp` legge la memoria per nome | trappola nuova |
| M4 mancavano SDK di AWS e Yosys fra gli strumenti | nell'incarico |
| M5 tre programmi riscrivono i risultati nelle cartelle degli altri | nell'incarico: si lanciano da una copia |
| B1, B2 parametri della CL; riga del costo | corretti |
