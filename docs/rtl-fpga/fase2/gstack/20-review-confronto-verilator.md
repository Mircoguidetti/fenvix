# gstack review (full, --all-specialists): T5, confronto diretto del modello C++ con Verilator

- Skill: gstack `review` 1.111.7.0, "full review" con `--all-specialists`, 16/12/2026, specialisti A e B in agenti,
  revisore esterno nuovo (istanza di Claude, solo file e domanda). File: `modello/confronto_verilator.py`,
  `modello/test/test_confronto_verilator.py`, `risultati/confronto-verilator.txt`; per B anche la decisione di
  `CATENE-MUX.md` (passo annullato).

## Giro 1
A: **NON PULITO** (1 ALTO, 1 BASSO). B: **PULITO** (1 MEDIO, 4 BASSI). Esterno: **PULITO** (1 MEDIO, 1 BASSO). Rifatti
da loro: prove dei guasti (uguali), hash delle 4 corse lunghe (righe e ultimo hash uguali alla fase 1), sha dei
sorgenti; B ha rifatto la misura del cammino sul FNX-IR di oggi (269) e trova giustificata la decisione sulle catene.

| # | Fonte | Voto | Rilievo | Azione |
|---|---|---|---|---|
| 1 | A (ALTO), esterno (MEDIO) | ALTO | una memoria del modello più corta del FNX-IR passa (`zip` in `confronta`); nelle 4 corse lunghe l'hash della fase 1 l'avrebbe preso, nelle corse senza hash no | `stato()` si ferma se le voci non sono quelle del FNX-IR; guasto (g) preso |
| 2 | A, esterno | BASSO | bit oltre la larghezza nel modello non visti (né dal confronto né dall'hash) | controllo su uscite, registri, memorie; guasti (h) presi |
| 3 | B | MEDIO | la sezione in cima a FRA-FPGA cita i numeri del 64 core sul FNX-IR vecchio senza nota | nota SUPERATO in cima; 64 core rifatto sul FNX-IR di oggi (VCPL 4.193) |
| 4 | B | BASSO | nota "da capire in T6" senza rimando | rimando a CATENE-MUX nel file dei risultati |
| 5 | B | BASSO | sha di `test_confronto_verilator.py` mancante | scritto |
| 6 | B | BASSO | ramo `SOGLIA is None` morto | tolto |
| 7 | B | BASSO | file aperti senza chiuderli | `with` |

Dopo le correzioni (MISURATO): prove dei guasti tutte prese (con (g), (h)); PicoRV32 621.533 cicli e Rocket piccolo
24.000 rifatti, uguali, stessi hash della fase 1.

## Giro 2
Review completa (tutti gli specialisti, un agente): **PULITO** (2 BASSI). Revisore esterno nuovo: **PULITO** (0 rilievi;
ha fatto girare i 10 guasti del programma senza differenze per 20.000 cicli contro Verilator e contro il modello
giusto con tutto lo stato: identici, quindi non sono modelli sbagliati che sfuggono).

| # | Fonte | Voto | Rilievo | Azione |
|---|---|---|---|---|
| 1 | review | BASSO | il controllo dei bit alti delle memorie non ha un guasto | guasto (h) su `cpuregs[0]`: preso |
| 2 | review | BASSO | la corsa del 64 core non ha la riga dell'uscita | scritto che il processo è finito da solo e che l'uscita non è registrata |
| - | esterno | nota | grande e piccolo F = 2 non rifatti con il controllo dei bit alti | rifatti (corse in corso) |
