# Consegna: G3 e G4 (25/12/2026)

## Cosa ha verificato / cosa NON ha verificato
- **Verificato (MISURATO):** G3, le uscite che dipendono dagli ingressi dello stesso ciclo o da logica dopo i registri (`RISULTATI-g3.md`); G4, le stesse uscite del chip a ogni ciclo su PicoRV32, Rocket piccolo e Rocket grande, con P0 e P1 (`RISULTATI-g4.md`). Giri di revisione e voti sono in fondo ai due file.
- **NON verificato:** il guscio in un simulatore diverso da Verilator (P2, P3); i Rocket divisi su più FPGA; un banco UVM sui Rocket (U5); reset asincrono fra due fronti (N5).

## Che cosa cambia per chi usa `genera.py`
- Le uscite che sono logica non fermano più: si calcolano nel guscio dal FNX-IR (`cone.py`), i registri restano tutti nel motore. Il resoconto dice quali sono, da quali ingressi dipendono e quante operazioni servono.
- `--fnx FILE --verilog FILE --rapporto FILE`: per i chip che vengono da FIRRTL. Se il Verilog ha `assert`, stampe o fermate, che il FNX-IR non ha, `genera.py` si ferma e li elenca; con `--accetta-rapporto` va avanti e li scrive nel guscio. **Un guscio così non ha i controlli interni del chip** (Rocket piccolo 75, grande 371): un test che con il chip fallisce può passare.
- `+define+FNX_OTHER_SIMULATOR`, e il nome del modulo in cima: servono con un simulatore che non è Verilator. Così però una macro del chip cambiata dal banco non viene scoperta.

## Per chi continua
1. **Convertitore (altro lavoro):** un chip della misura di Rocket dato solo in Verilog riempie la memoria. Causa e misura: `RISULTATI-g4.md`, limite 1. Serve prima del chip vero di un cliente e per la UART di OpenTitan (U5c parte 2).
2. **Reset asincrono (N5):** Rocket ha 2 moduli così; `genera.py` si ferma e lo dice.
3. **P2:** decidere se confrontare le macro anche negli altri simulatori (limite 4 di G4).
4. **`genera.py` è lento sui chip grandi:** fino a 15 minuti sul Rocket grande, quasi tutti nella scelta di `k` del compilatore.

5. **`assert` del chip nel motore:** oggi si perdono (vedi sopra). Riguarda anche i clienti: chi ha asserzioni nel chip le vuole vedere. Il piano (U4) tiene solo quelle legate alle porte ed elenca le altre; metterle nel motore è stimato 40-80 ore, dopo.

## Casi noti con un valore diverso senza messaggio
`RISULTATI-g3.md`, limiti 1 (ingresso cambiato con `=` al fronte), 4 (`force` e `release` in catena) e 8 (`#0` nel banco, difetto di Verilator); `CONSEGNA-chiusura.md` di G1-G2 (una macro del banco con `\"` in una stringa).
Con `FNX_OTHER_SIMULATOR`: una macro del chip cambiata dal banco. Con `--accetta-rapporto`: quello che il guscio elenca.

## Due difetti di G1-G2 trovati dopo la sua chiusura, corretti qui
- Un'uscita a tre stati (`z`) poteva dare 0 senza messaggio. Ora `genera.py` si ferma; `fuzz_tristate.py` copre la famiglia.
- Un'uscita costante data in un certo modo perdeva la riga di cambio al tempo 0 (il valore era giusto). Corretto, con i casi fissi `g3_`.

## Comandi
Nella tabella "Prove" di `RISULTATI-g3.md` e in fondo a `RISULTATI-g4.md`. Tutte le prove di G1-G3: `bash lab/rtl-fpga/g1-g2/rifai_g12.sh CARTELLA`; su GitHub Actions, cambiare `lab/rtl-fpga/g1-g2/github/jobs.txt`.

## Prossimo passo
U3, U4 e U5b (`PIANO-v4.md`, fase 5).
