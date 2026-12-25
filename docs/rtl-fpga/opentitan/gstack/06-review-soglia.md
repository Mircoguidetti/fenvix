# gstack `review` (full): la soglia di velocità su OpenTitan (24/12/2026)

**Oggetto:** `git diff --cached` sopra `95d1efd4`: `docs/rtl-fpga/opentitan/PIANO.md`, `docs/rtl-fpga/tabella-di-marcia/TABELLA-DI-MARCIA.md`, `lab/rtl-fpga/opentitan/threshold.{py,sh,txt}`.

## Cosa ha verificato / cosa NON ha verificato
- **Verificato, eseguito:** `threshold.py` rifatto, uguale a `threshold.txt`; `threshold.sh` rifatto, stesse 12 soglie; soglie per 1 e 8 FPGA uguali a `COSTO-CLIENTE.md` §1 e §6 (2,06; 3,98; 4,25); prove di guasto su una copia dei file; conto del motore da solo con il banco, in Python e in awk.
- **Verificato, letto:** tutto il diff, `COSTO-CLIENTE.md`, `customer_cost.py`, `RISULTATI-O1a.md`, le parti sul 5,5× di `TABELLA-DI-MARCIA.md`; ricerca di "opentitan" e "earl grey" nel ramo, in `1060073e` e nei rami remoti scaricati.
- **NON verificato:** le ipotesi di `COSTO-CLIENTE.md` (prezzi, ingegnere, banco); la nostra velocità vera; i rami remoti non aggiornati prima della ricerca.
- **Come è stata fatta la skill:** specialisti applicati in linea dallo stesso revisore; saltati avvio, telemetria, registro e strumenti `gstack-*`, come chiesto. Non sostituisce il revisore esterno.

## Risposte
- **Regola, taglie, durata:** applicate bene. I numeri delle soglie sono giusti.
- **Banco compreso:** no. La soglia lo comprende, le colonne in kHz e in cicli del motore no (rilievo 1).
- **5,5×:** resta scritto che è la condizione su lr10 con 8 FPGA; manca che l'ha decisa Mirco (rilievo 3).
- **Nessuna stima nostra su OpenTitan:** vero, per quanto cercato. In `1060073e` OpenTitan compare solo per mercato, banco UVM e strumenti. I 20 kHz e 5 kHz di `../../obiettivo-uvm/gstack/19-plan-ceo-review-vcs.md` sono esempi, non stime.
- **Script:** i numeri salvati sono giusti; due difetti di robustezza (rilievi 5 e 6).

## Rilievi: 0 CRITICI, 1 ALTO, 2 MEDI, 4 BASSI

### 1. ALTO. "Cicli del motore, al massimo" non conta il banco né lo scambio
- **Dove:** `PIANO.md` §6, ultima colonna, e il paragrafo che la confronta con 3.889 e 2.862; `threshold.py`, `engine cycles`.
- **Prova:** la soglia è "banco compreso", ma 24.631 cicli/s è Verilator **senza** banco UVM, e 229,9 MHz / (soglia × 24.631) dà tutto il tempo al motore. Con la formula di `customer_cost.py` (`bench`), banco al 20% e pacchetti 4 volte, un motore a 4,25× (i 2.197 cicli della tabella) dà 3,57× in tutto, o 2,96× con 2,5 µs di scambio: sotto la soglia. Al motore da solo serve, per un test da 4 ore:

| FPGA | Banco al 20% (senza scambio; con 2,5 µs) | Banco al 50% |
| --- | --- | --- |
| 1 | 2,2×; 2,6× = 4.234; 3.659 cicli | 2,8×; 3,4× |
| 2 | 2,6×; 3,1× = 3.598; 3.023 | 3,6×; 4,6× |
| 4 | 3,4×; 4,3× = 2.725; 2.150 | 6,0×; 9,5× |
| 8 | 5,3×; 7,9× = 1.751; 1.176 | 22,6×; impossibile |

- **Effetto:** O3 passerebbe con un motore che non basta. Se servono 8 FPGA, al motore serve circa il 5,5× o di più, non 4,3×.
- **Testo nuovo, titolo e valori dell'ultima colonna:** "Cicli del motore per ciclo del chip, al massimo, test da 4 ore, banco al 20% con i pacchetti (senza scambio; con 2,5 µs di scambio; server più nuovo, 229,9 MHz misurati con 64 core)": 1 FPGA "4.234; 3.659"; 2 "3.598; 3.023"; 4 "2.725; 2.150"; 8 "1.751; 1.176".
- **Testo nuovo, primo punto sotto la tabella:** "La soglia e i kHz sono del test intero, banco compreso; il Verilator misurato qui non ha il banco UVM. Al motore da solo serve di più: con un banco al 20% e i pacchetti 2,2-2,6× con una FPGA e 5,3-7,9× con otto; con un banco al 50% 2,8-3,4× con una, e da 22,6× in su con otto, cioè non ci si arriva (STIMATO)."
- **Testo nuovo, fine del §6:** al posto di "Dicono solo che i numeri dell'ultima colonna sono dello stesso ordine di quelli che facciamo altrove: il risultato può cadere sopra o sotto." → "Dicono solo che con una FPGA i numeri sono dello stesso ordine, mentre con otto quelli di lr10 oggi non basterebbero: il risultato può cadere sopra o sotto."
- `threshold.py` deve stampare questi numeri, così la tabella ha una fonte.

### 2. MEDIO. `RISULTATI-O1a.md` dice ancora che la soglia di questo chip è 5,5×
- **Prova:** "Per noi: 5,5 volte Verilator su questo chip vuol dire circa 135.000 cicli al secondo […] non i 3.500" e "La soglia dura su questo chip è contro Verilator […] 5,5 volte". `PIANO.md` ora dice "Il 5,5× non è la soglia di questo chip" e lo cita. Il file non è nel diff; `CLAUDE.md` chiede l'aggiornamento nello stesso commit.
- **Testo nuovo, da aggiungere in fondo al punto "Per noi" e al punto 1 di "Che cosa vuol dire per noi":** "**Superato il 24/12 sera:** il 5,5× è la condizione del motore su lr10 con 8 FPGA. La soglia di OpenTitan dipende da quante FPGA servono: `PIANO.md` §6."

### 3. MEDIO. Non è scritto che il 5,5× l'ha deciso Mirco
- **Prova:** `PIANO.md` §6 dice "È la condizione di lancio del motore da solo […] resta com'è", senza dire di chi è. La riga nuova di `TABELLA-DI-MARCIA.md` dà 2,1-4,3× senza nominare il 5,5×, che lo stesso file apre con "deciso da Mirco, non si ridiscute". La regola del §2 di `COSTO-CLIENTE.md` è invece "decisa da Claude, da rivedere".
- **Testo nuovo, `PIANO.md`:** "**Il 5,5× non è la soglia di questo chip.** È la condizione di lancio decisa da Mirco per il motore da solo, sul chip grande (lr10) e su 8 FPGA: non cambia e si prova lì. Per la taglia di OpenTitan vale la regola di `../obiettivo-uvm/COSTO-CLIENTE.md` §2 (decisa da Claude, da rivedere),"
- **Testo nuovo, `TABELLA-DI-MARCIA.md`, dopo "la nostra velocità lì non è ancora stimata":** " Il 5,5× deciso da Mirco non cambia: vale per il motore da solo su lr10 con 8 FPGA."

### 4. BASSO. I 229,9 MHz sono di una sintesi con 64 core
- **Prova:** `TABELLA-DI-MARCIA.md` §3: "229,9 MHz con 64 core. Se il clock restasse questo con 324 core". Il §6 non lo dice.
- **Testo nuovo:** compreso nel titolo di colonna del rilievo 1.

### 5. BASSO. `threshold.sh` esce con 0 anche se awk fallisce
- **Prova:** su una copia, con `customer_cost.awk` che fa `exit 3`, lo script non stampa niente e dà `rc=0`.
- **Testo nuovo:** `set -euo pipefail`

### 6. BASSO. `threshold.py` ha il prezzo delle 8 FPGA scritto a mano
- **Prova:** su una copia con `F2 19.80` negli ingressi, `threshold.py` dà ancora 3,98 e `threshold.sh` dà 4,25.
- **Testo nuovo:** `c.v["F2"] = float(next(l.split()[1] for l in open(os.path.join(here, "../obiettivo-uvm/customer_inputs.txt")) if l.split()[:1] == ["F2"]))      # customer_cost.py ends with the price of Frankfurt`

### 7. BASSO. Nel listino già nel repo non c'è una macchina con 4 FPGA
- **Prova:** i memo riportano solo f2.6xlarge, f2.12xlarge e f2.48xlarge (1,98; 3,96; 15,84 $/h, cioè 1, 2 e 8 FPGA). La riga "4" usa 7,92 $/h.
- **Testo nuovo, primo punto sotto la tabella:** "2 e 4 sono lo stesso conto con i prezzi in proporzione; una macchina AWS con 4 FPGA nel listino che abbiamo non c'è: pagandone 8 vale la riga 8."

**Esito: NON PULITO** (1 ALTO aperto).
