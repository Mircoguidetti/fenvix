# Revisore esterno, giro 3 (22/12/2026)

**Esito: PULITO.** 0 CRITICI, 0 ALTI, 0 MEDI, 3 BASSI provati.

Ho letto prima file, programmi e dati, e aperto `02-review.md`, `02b-revisore-esterno.md` e poche righe di `03-review.md` solo a giudizio finito (per capire da
dove viene il numero del punto 1). Prove mie in `/tmp/rev3-esterno`. Nessun file del repo cambiato, a parte questo rapporto.

## Da correggere

**1. BASSO - "ne leggono circa 11.200" non torna con le 3.206 del §4.** `RISULTATI-LR10.md` §3, "Cosa frenava" (14.650 parole).
Il §3 dice che le altre "non le legge nessuno, §4": 14.650 − 11.200 = 3.450, ma il §4 ne conta 3.206 in tutto. Rifatto con
`legalizza` e `bilancia` del compilatore su `/tmp/lr/10x10/pezzi/p0.fnx` (`letti.py`; stesso numero anche dopo le LUT):

    chip, lette solo dai contatori 10.021; anticipa, lette solo dai contatori 1.431; lette da altri 4.148; non lette 3.206; tutte 18.806

Quindi le istruzioni che servono solo ai contatori leggono **11.452** parole; le non lette fra le 14.650 sono 3.198 (le altre 8 stanno
in registri letti anche da altro). 11.200 viene da un conto diverso, bit per bit sul FNX-IR (`02-review.md`, punto 2).
Correzione: "ne leggono circa 11.450", oppure dire che i due conti sono fatti in modo diverso.

**2. BASSO - la sintesi in testa non dice la condizione dello scambio.** `RISULTATI-LR10.md`, "In breve".
2,3-2,7 e 2,8-3,2 valgono solo con lo scambio diretto fra FPGA. Con l'host e la barriera misurata, `risultati/otto-senza-morti-*-coppie.txt`
dà a 250 MHz 0,76-0,86 (266, seme 1), 0,76-0,85 (266, seme 2) e 0,89-1,02 (320): sotto 1 o sul filo. Il §4 lo scrive, la sintesi no.
Correzione: aggiungere "con lo scambio diretto fra FPGA (o dall'host con una barriera attiva, non misurata)".

**3. BASSO - percorso sbagliato.** §2, "Un errore trovato": `luce-giro4/converti_leggero.py` non esiste; il file è
`luce-giro4/rocket/converti_leggero.py` (così lo scrive anche `converti_lr10.py`, r. 1).

## Confermati (rifatti a modo mio)

- **`togli_morti.py` non cambia il chip, neanche su lr10 intero.** Programma mio, senza `fnx.py` (`morti.py`): vivezza dalle uscite e confronto
  riga per riga, **nell'ordine**. 10x10: 2.779.123 righe attese, 0 diverse, 0 in più; restano 2.415.167 operazioni, 172.138 registri, 9.768
  memorie. 3x3: 203.363 righe, 0 diverse. L'ordine conta, perché con due scritture vince l'ultima, e il programma non lo controlla (guarda solo che le righe
  ci siano): qui è giusto. Le sole uscite di `DigitalTop` fuori dall'involucro sono clock e reset. Caso piccolo con doppia scrittura, memoria e
  contatore morti, uscita = ingresso: giusto.
- **Contatori di debug:** 437 e 833 somme sul cammino più lungo; ognuno è letto solo da se stesso; righe 9.639-9.697 giuste. Nella FPGA 0 il cammino
  del secondo è di 1.716 istruzioni, il più lungo di tutto il resto è 100. 14.650 parole solo per loro, 18.806 alla FPGA 0.
- **Parole:** da `att.tsv` con un conto mio: 22.233, 3.239, 2.827 (seme 2) e 34.865 (64 core); stretti, gruppi, pacchi e minimi uguali. La matrice del 64
  core è uguale a quella di A2.
- **VCPL e margini:** `riassumi` e `matrice_otto.sh` rifatti sui JSON: file uguali. Formula rifatta a mano: 2,406-2,701 (266), 2,836-3,185 (320),
  2,344-2,628 (seme 2), 0,188-0,251 (intero), 103,9 MHz. `riassumi` rifiuta i pezzi del seme 2 con la matrice del seme 1.
- **Compilatore:** `pianifica` mette gli ingressi non letti nel primo core; le 3.206 sono tutte `anticipa/...`; `bilancia.py` ribilancia solo
  AND, OR, XOR; lo spostamento si tiene solo se il VCPL scende; `unisci` prende il VCPL più alto e le caselle (al più 6.940) stanno nel limite.
- **6 core:** `sweep_L.py` rifatto: **2.187** (cammino 1.471). Istruzioni in fila 204 con il passo, 204 senza, 106 senza stato morto.
- **Verilog:** 1.568 file, 0 con "axi", 3.713 `$fatal`, 933 `$fwrite`; nel FNX-IR i soli registri `count*` sono larghi 2, 3 e 7 bit. Canale B:
  `TLBToNoC.sv` r. 92 `.io_enq_valid (1'h0)`, e da lì vengono gli ingressi 291 e 295. Il Makefile di Parendi (r. 32-34) spegne stampe e controlli.
- **Le prove provano quello che dicono:**
  - Verilator con un seme nuovo (77), 30 stati a caso: 431.642 confronti, 0 diversi, 418 saltati;
  - motore con un numero di core nuovo (16) e seme 9: 796.020 confronti, 0 diversi. Togliendo **una sola** destinazione dallo scambio fra
    FPGA la corsa si ferma al Vcycle 0 ("una copia dopo lo scambio è diversa dal padrone"): la prova vede anche lo scambio;
  - `prova_togli_morti.py`: 0 diversi, e il guasto si vede al ciclo 21.
- **Documenti citati:** `PIANO-v4.md` r. 69-71, A2 §3, `CAPACITA.md` §5, `luce-giro4` (3.889 e 3.871) e corsia r. 107 dicono quello che è scritto.

## Aperti

- **266 e 320 core con il compilatore ISA v1.** Il documento dichiara tutte e due le cose, ma non che insieme non tornano con un'altra misura del repo:
  `n4-memoria/RISULTATI-A4-A2.md` r. 101-105 dà, con l'ISA v1 e un clock solo, **210 / 252** core per FPGA; 266 / 320 richiedono il banco diviso (ISA
  v2, scelto il 19/12), e `BANCO-DIVISO.md` dice che il VCPL con quella regola non è misurato. Se il VCPL cresce in proporzione, a 210 core
  il margine pesante sarebbe circa 1,9 (STIMATO: 3.074 × 266 / 210 = 3.894): sopra 1 comunque. Lo decide: contare sui programmi di lr10 a k 266 i valori vivi della
  pipeline (al più 1.792) e della rete (al più 256), come in `BANCO-DIVISO.md`; se stanno, il calendario non cambia.
- **Compilazioni di lr10 non rifatte:** 3,4-5,5 GB per FPGA, sopra il mio limite di 4 GB. Ho controllato JSON, file e formule. Lo decide: rifare la FPGA 6 a k 266 a
  macchina libera.
- **Programmi a 266 e 320 core mai eseguiti** (già dichiarato). Lo decide: `esegui_motore.py` sul 3x3 a k 266 a macchina libera.
