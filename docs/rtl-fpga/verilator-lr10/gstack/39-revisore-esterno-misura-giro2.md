# Revisore esterno, giro 2: RISULTATI-MISURA.md (25/12/2026)

**Esito: 0 CRITICI, 0 ALTI, 1 MEDIO, 5 BASSI. PULITO.**

## Che cosa ho rifatto
- Con un programma mio, dalle 114 righe: 58 corse giuste, 19,92 / 19,96 / 19,73, distanza 3,7%, −2,2%, i passi del 2,15, tutte le tabelle dei §3 e §4, i 2.277 cicli, 408 e 322 MHz, 59,9 kHz. **Tornano tutti.** Tornano anche la spesa (3,63 e 5,67 €, dagli orari scritti in `read_c8a.py`) e i quattro rapporti 5.054 / 5.006.
- `read_c8a.py`, `read_c8a.awk` e il file salvato sono uguali; `speed_synthesis.py` ridà `synthesis_speed.txt`.
- **Articolo:** dalla shell arxiv.org è bloccato (errore 403). L'ho letto con WebFetch, che dà estratti e non la pagina intera: 9,27 con 28 thread, 6,27 con 32, L3 da 42 e 256 MiB, 5.006, g++ 10.5.0, `-O3`, da 2 a 32 thread. Uguali al documento. Negli estratti il programma non è nominato.
- **§2:** cause non stabilite e ipotesi sono dette come tali. **5,5×:** il documento non propone di cambiarlo.
- **Non verificato:** gli orari di CloudShell (non sono nelle righe); la tabella delle revisioni (non ho letto gli altri file di `gstack/`).

## Rilievi
**1. MEDIO. In cima e nei punti del §4 c'è solo il caso migliore della stima (r. 3, 92, 93).**
Prova: `synthesis_speed.txt`, 324 core, scambio per otto: con 1,024 dà 3.717 cicli, con 1,07 ne dà 3.884. Quindi 2,71-2,83 a 210 MHz e 3,22-3,37 a 250; scambio gratis 4,09-4,27; clock 408-426 e 322-336 MHz. La tabella del §4 ha i due valori, la cima no. In cima manca anche che i 324 core per FPGA non sono provati (r. 87: oggi al più 127).
- Testo per la r. 3: "Con la stima di oggi il nostro motore arriva a **2,7-2,8 volte** a 210 MHz e a **3,2-3,4 volte** a 250 MHz, se in ogni FPGA stanno 324 core (non provato: il circuito di oggi ne tiene 127). Se lo scambio fra le FPGA non costasse niente, a 250 MHz arriverebbe a 4,1-4,3 volte."
- Testo per la r. 92: "Oggi la stima è 3.717-3.884, e 2.931-3.062 anche con lo scambio gratis."
- Testo per la r. 93: "Con i cicli di oggi servirebbero almeno 408-426 MHz; con lo scambio gratis 322-336."

**2. BASSO. Il 19,96 non viene dalla regola citata (r. 16 e 21).**
Prova: la regola di `PIANO.md` §3 ha stampato `REFERENCE|19.9225 kHz|...|5.5x = 109.57 kHz` (riga 93). Il 19,9605 è della riga 111, tappa ALLCORES, regola di `PIANO-97-CORE.md` §3, che è segnata "raccomandazione di gstack, da rivedere con Mirco". Cambia lo 0,2%.
- Testo per la r. 16: "Le regole scritte prima della misura danno (il numero: `PIANO.md` §3; il riferimento: `PIANO-97-CORE.md` §3, regola ancora da rivedere con Mirco; con il solo `PIANO.md` sarebbe 19,92, cioè 109,6 kHz):"

**3. BASSO. "Il miglior Verilator su lr10 fa 19,96" è detto senza limiti (r. 3).**
Prova: le r. 35 e 36 dicono che più core o i profili con g++ potrebbero superarlo, e non sono stati provati.
- Testo: "Il più veloce fra i Verilator che abbiamo provato, su un server da 64 core, fa 19,96 kHz su lr10, 2,15 volte i 9,27 dell'articolo di Parendi."

**4. BASSO. A 28 e 32 thread le corse sono due, non una, e la seconda conta per il sospetto (r. 75).**
Prova: righe 29 e 35. Con i thread messi da Verilator, 28 fa 12,6962 (blocchi da 12,63 a 12,77) e 24 fa 12,9377: anche qui 28 è sotto 24, senza sbalzi. Nella corsa usata, invece, i blocchi vanno da 9,27 a 14,83 (riga 28).
- Testo: "sono **una corsa sola per ogni modo di mettere i thread** (qui la più veloce), con clang. Quella a 28 è sospetta: va più piano di quella a 24 (14,47) e balla da 9,27 a 14,83. Ma anche nell'altro modo 28 thread vanno un po' più piano di 24 (12,70 contro 12,94), quindi il calo può essere vero;"

**5. BASSO. Mancano due condizioni della stima (r. 87).**
Prova: `TABELLA-DI-MARCIA.md` r. 13: vale anche "se lo scambio fra le 8 FPGA dura quanto stimato" e "se il chip gira da solo, senza un banco che interviene a ogni ciclo". `PIANO-v4.md`: se il banco interviene "si scambia due volte per ciclo e si va più piano".
- Testo: "Vale solo se 324 core stanno in ogni FPGA e reggono quel clock, se lo scambio fra 8 FPGA dura quanto stimato (mai misurato) e se il chip gira da solo, senza un banco di prova che interviene a ogni ciclo."

**6. BASSO. Non è detto che sotto i 250 MHz la stima è prudente (tabella del §4, r. 89 e 95).**
Prova: `speed_synthesis.py`: "The transport is kept in cycles as simulated at 250 MHz: at a lower clock it really takes fewer cycles, so the speed is a low one". Rifatto con il trasporto a tempo fisso, invii alla fine, 210 MHz: 2,23-2,29 volte invece di 2,14-2,20. Sopra i 250 MHz vale il contrario: 408 MHz è un minimo.
- Testo da aggiungere sotto la tabella: "I cicli del trasporto sono quelli a 250 MHz. A 210 e 229,9 MHz ne servono meno, quindi con lo scambio per otto quei valori sono un po' bassi; sopra i 250 ne servono di più."

**PULITO**
