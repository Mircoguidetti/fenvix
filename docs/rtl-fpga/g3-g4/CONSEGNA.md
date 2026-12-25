# Consegna: G3 e G4 (25/12/2026)

## Cosa ha verificato / cosa NON ha verificato
- **Verificato (MISURATO):** G3, le uscite che dipendono dagli ingressi dello stesso ciclo o da logica dopo i registri (`RISULTATI-g3.md`); G4, le stesse uscite del chip a ogni ciclo su PicoRV32, Rocket piccolo e Rocket grande, con P0 e P1 (`RISULTATI-g4.md`). Giri di revisione e voti sono in fondo ai due file.
- **NON verificato:** il guscio in un simulatore diverso da Verilator (P2, P3); i Rocket divisi su più FPGA; un banco UVM sui Rocket (U5); reset asincrono fra due fronti (N5).

## Che cosa cambia per chi usa `genera.py`
- Le uscite che sono logica non fermano più: si calcolano nel guscio dal FNX-IR (`cone.py`), i registri restano tutti nel motore. Il resoconto dice quali sono, da quali ingressi dipendono e quante operazioni servono.
- `--fnx FILE --verilog FILE`: per i chip che vengono da FIRRTL.
- `+define+FNX_OTHER_SIMULATOR`, e il nome del modulo in cima: servono con un simulatore che non è Verilator.

## Per chi continua
1. **Convertitore (altro lavoro):** un chip della misura di Rocket dato solo in Verilog riempie la memoria. Causa e misura: `RISULTATI-g4.md`, limite 1. Serve prima del chip vero di un cliente e per la UART di OpenTitan (U5c parte 2).
2. **Reset asincrono (N5):** Rocket ha 2 moduli così; `genera.py` si ferma e lo dice.
3. **P2:** decidere se confrontare le macro anche negli altri simulatori (limite 4 di G4).
4. **`genera.py` è lento sui chip grandi:** 15 minuti sul Rocket grande, quasi tutti nella scelta di `k` del compilatore.

## Due difetti di G1-G2 trovati dopo la sua chiusura, corretti qui
- Un'uscita a tre stati (`z`) poteva dare 0 senza messaggio. Ora `genera.py` si ferma; `fuzz_tristate.py` copre la famiglia.
- Un'uscita costante data in un certo modo perdeva la riga di cambio al tempo 0 (il valore era giusto). Corretto, con i casi fissi `g3_`.

## Comandi
In fondo a `RISULTATI-g3.md` e a `RISULTATI-g4.md`. Tutte le prove di G1-G3: `bash lab/rtl-fpga/g1-g2/rifai_g12.sh CARTELLA`; su GitHub Actions, cambiare `lab/rtl-fpga/g1-g2/github/jobs.txt`.

## Prossimo passo
U3, U4 e U5b (`PIANO-v4.md`, fase 5).
