# Rilettura di COSTO-CLIENTE.md, giro 5 (24/12/2026)

**Esito: PULITO. 0 CRITICO, 0 ALTO, 1 MEDIO, 3 BASSO.**
I quattro rilievi del giro 13 sono corretti nella sostanza; del primo e del secondo resta un pezzo (rilievi 1, 2 e 4). I numeri tornano. Il 4× sul chip grande non cambia.

## Cosa ha verificato / cosa NON ha verificato
- **Programmi:** `customer_cost.py` e `.awk` rifatti in una copia; uscite uguali fra loro e a `customer_cost.txt` (`cmp`).
- **Testo:** i numeri di §1, §4, §5 e §6 che vengono dai programmi, confrontati a occhio con `customer_cost.txt`: coincidono.
- **Righe cambiate dal giro 13,** aperte nelle fonti: `RIMISURA.md` §2, `parendi_tab3.csv` riga lr3, `NUMERI.md` §2, `lane-compiler/RISULTATI.md`, `SINTESI.md`, `PREZZI.md` §2.2, `m-gen.txt`, `rocket-grande-programma.txt`, `PIANO-v4.md` §2.
- **Conto del medio rifatto** con la formula `bench` del programma e il tempo di Verilator di lr3: 64,3 e 135,1 kHz; motore da solo 1,06-1,90× e 2,22-3,99×; banco al 20% 0,91-1,80× e 1,60-3,39×. Il documento è giusto.
- **NON verificato:** le fonti web non le ho riaperte; gli altri rami non li ho cercati.

## Rilievi del giro 13
| Rilievo | Esito |
| --- | --- |
| 1 ALTO, stima sul chip medio | corretto: numeri, soglia, avviso in tabella, riga in cima. Manca che la corsia non è ancora nel motore (rilievo 1) |
| 2 MEDIO, "Piccolo: non si vende" | corretto nel §1; nel §9 resta una frase senza il limite (rilievo 4) |
| 3 BASSO, condizione del 7,8-10,5× | corretto: 5,2-6,9×, uguale a `SINTESI.md` |
| 4 BASSO, bando cinese | corretto: uguale a `PREZZI.md` §2.2 |

## Rilievi

### 1. MEDIO. Il chip medio passa la soglia solo con la corsia, e il documento non dice che nel motore non c'è ancora
- **Testo:** §1, "Fa 1,1-1,9×, o 2,2-4,0× con la corsia". "Corsia" non è spiegata in nessun punto del documento.
- **Prova:** senza corsia il massimo è 1,90×, sotto i 2,06× che servono: tutta la parte sopra la soglia viene dalla corsia. `../../riporti-corsia/RIMISURA.md`, "NON verificato": "Il programma vero con la corsia, che non c'è ancora". Dopo, `../../lane-compiler/RISULTATI.md` ha fatto i programmi per PicoRV32 e Rocket piccolo, non per il 6 core. `../../PIANO-v4.md`, voce C7: il circuito si fa "solo dopo il sì di Mirco", 8 giorni, e "oggi `corsia.v` è solo la corsia da sola". Il giro 13 chiedeva di scriverlo.
- **Correzione:** dopo "Ne servono 2,1": "Senza la corsia (pochi core veloci per le istruzioni che frenano il chip) non ci si arriva. La corsia nel motore non c'è ancora: il circuito è da fare, dopo il sì di Mirco." Aggiungere "STIMATO, a 250 MHz".

### 2. BASSO. "L'unica stima è sul Rocket a 6 core" non è esatto
- **Prova:** il giro 13 riporta un secondo caso, a favore: Gemmini 16 × 16 con Rocket, 160 core, 3.368 cicli (`../../gemmini/RISULTATI-GEMMINI.md`, L6), cioè 74 kHz a 250 MHz. In GEM Verilator a 8 thread fa 9,6-10,6 kHz su un Gemmini (`lab/rtl-fpga/mercato/dati/velocita-commerciale-verilator.csv`, righe 12-13): circa 7×.
- **Limiti:** non è provato che la configurazione sia la stessa, e la CPU è vecchia. Per questo "in bilico, da misurare" resta giusto.
- **Correzione:** "La stima migliore, sullo stesso chip, è il Rocket a 6 core". Poi: "Su un Gemmini il conto grezzo dà circa 7×, ma il chip potrebbe non essere lo stesso."

### 3. BASSO. I conti nuovi sul medio non stanno nei due programmi, e manca il banco al 50%
- **Prova:** in cima, "Verificato: i conti, fatti da due programmi". Ma 3889, 1851, 33.89 e 60.93 non compaiono in nessun file `customer_*` (`grep -c`: 0 in tutti e cinque). Il testo non dice nemmeno che "banco al 20%" suppone i pacchetti da 4 volte, mai misurati. Il §3 dice che i casi pubblici stanno "intorno al 50% o sopra": lì il conto dà 0,93-1,61× senza corsia e 1,46-2,50× con la corsia.
- **Correzione:** aggiungere il caso ai due programmi e nel testo: "con pacchetti da 4 volte; con il banco al 50% 0,9-1,6× e 1,5-2,5×".

### 4. BASSO. L'ultima riga del §9 dice più del §1
- **Testo:** "l'esclusione resta giusta, ma il motivo principale è la velocità".
- **Prova:** il §1 dice che la velocità è sotto la soglia solo contro Verilator, che contro un simulatore a pagamento "non si sa", e che non partire dal piccolo è una proposta. `../../PIANO-v4.md` r. 69 parla di "blocchi piccoli con test corti": per i test di secondi, dice lo stesso §1, la compilazione (108-144 s) dura più del test, quindi quel motivo resta valido.
- **Correzione:** "Per i test di secondi il motivo del piano resta giusto. Per quelli da 10 minuti il motivo è la velocità, e vale solo contro Verilator."
