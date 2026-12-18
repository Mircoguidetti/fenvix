# Revisore esterno, prove A4 e A2, giro 4 (18/12/2026)

Revisore: altra istanza di Claude, indipendente. Ha ricevuto solo i file e la domanda; non ha letto gli altri file
in `gstack/` né la sezione "Revisione" di `RISULTATI-A4-A2.md`.

Domanda: quello che è scritto sulle prove A4 e A2 (`RISULTATI-A4-A2.md`, `lab/rtl-fpga/n4-memoria/a2/` e `a4/`,
`N4-MEMORIA.md` "In breve" punti 1 e 2 e righe del 18/12) è vero e coerente con i file di risultato?

## Esito: PULITO

0 CRITICO, 0 ALTO, 1 MEDIO, 0 BASSO. Più alcuni punti aperti non provati (in fondo).

## Cosa ho controllato e come

### A4 (lr10 a 64 KiB contro 128 KiB)

- Clone di Parendi in `/tmp/ext/parendi-paperspace-demo`: `git log -1` = `46cb8a77c078a2ff19369894f2f8b80c55cd0037`
  (giusto).
- Cartelle della corsa in `/tmp/a4`: tutti i file sorgente uguali (`cmp`) tranne `SimTLRAM.sv`, e
  `diff` di `SimTLRAM.sv` dà solo `318c318 .SIZE(16384) → .SIZE(8192)` (giusto, r. 318).
- `SimRAMLoadHex.sv` usato nella corsa = quello del repo (`diff` vuoto). Contro l'originale di Parendi la copia aggiunge
  solo il commento in cima e il blocco "misure N4 A4" (registri che leggono i segnali e un blocco `final`): non cambia
  il circuito (giusto).
- `a4/risultati/corsa-s16384.txt` e `corsa-s8192.txt`: `diff` mostra solo la riga del tempo e la riga con `SIZE`; ciclo
  451.524, `max_addr` 4.935, 2.312 / 24, 430.699, impronte `599429b53407891f` e `400aef3865d9d447` uguali; tempi
  1.528,557 s e 1.789,392 s. La tabella di `RISULTATI-A4-A2.md` corrisponde.
- `verilator-*.txt`: 1.287,410 MB in 660 file C++, allocated 7.180-7.181 MB, walltime 347,2 s e 319,1 s: corrisponde a
  "1,29 GB", "7,2 GB di memoria", "319-347 s".
- (4.935 + 1) × 8 = 39.488 byte = 0x9a40, uguale a `_end` 0x80005a40 + 16 KiB di pila citato in `N4-MEMORIA.md` r. 120-124.
  Il `.hex` ha 8.192 righe e l'ultima riga non zero è la 2.368 (quindi vuote dalla 2.369, giusto).
- Nota tecnica: nel Verilog di Parendi l'indirizzo passato alla memoria è `d_address[16:3]` (14 bit); a 64 KiB la porta
  ha 13 bit e il bit alto si perde. Non è un problema perché nella corsa a 128 KiB la voce più alta è 4.935 < 8.192: il
  bit 13 non vale mai 1. L'argomento "per costruzione" del documento regge.
- Opzioni di Verilator: confrontate con `workloads/common/rules.mk` (`-O3 --x-assign 0 --top Main`, `--cc --exe
  --stats --threads`) e `COMMON_FLAGS` del Makefile di rocket: corrispondono, tolto `--debugi-V3EmitPoplarVertex` come
  scritto.

Conclusione A4: vero e coerente.

### A2 (banco dei registri)

- Rifatto tutto in una copia (`/tmp/rev4-est/a2`): `sintesi_a2.sh` (Yosys 0.72, 68 s) dà `a2-sintesi.txt` identico a
  quello del repo (`diff` vuoto); `conti_a2.sh` dà `a2-conti.txt` identico; `equivalenza_a2.sh` dà le stesse righe
  (ok: 799.996 letture, 0 errori per le 4 varianti; rotto: 133.216 cicli con errori per 2c e 2d).
- Somme a mano dalle stat: variante 2 = 4.017 + 190 + 682 + 4.883 + 1.042 + 22 INV = 10.836; 2c = 312 + 320 × 8 =
  2.872; 2d = 285 + 64 × 8 = 797; banco diviso 68 LUT3. Tetti: 1.303.640 / (545 + 2.872) = 381, × 800/960 = 317;
  36,7 × 2^20 / 163.840 = 234, × 800/960 = 195; 1.680 / 8 = 210, 2.016 / 8 = 252; 1.303.640 = 2.392 × 545. Tutto giusto.
- Lettura del Verilog: 2d usa le porte A-E di ogni RAM64M8 (5 su 8), t0 letto in `wan` per la scrittura della rete e
  t1 letto in `wap` per quella della pipeline (giusto per il metodo XOR); 320 RAM64M8 in 2c = 2 tabelle × 5 letture ×
  32 blocchi (giusto). 4 letture: `isa.csv` ha al più 4 registri letti (`LUT` a, b, c, d).
- `ISA.md` r. 123: "una porta di scrittura dalla rete, oltre a quella della pipeline"; r. 126 "Differenza da Manticore:
  nessuna" (giusto; la frase sta tutta in r. 123, la citazione "r. 122-123" prende una riga in più: non conta).
- `CAPACITA.md` r. 101 (266 / 320) e r. 104 (545 LUT, 2.392) giusti; 210/266 e 252/320 = -21% giusto.
- Fonti esterne:
  - AMD DS923 tab. 33 (WebFetch dell'URL dato): "FMAX_RF Block RAM (READ_FIRST mode) 718 637 575 510 MHz", "FMAX_WF_NC
    ... 825 737 645 585 MHz" (colonne -3, -2, -1, -2 a 0,72 V). Le metà 359 / 318 / 287 / 255 e 412 / 368 / 322 sono
    giuste.
  - Guida AMD UltraScale+: VU47P 1.304K LUT, 36,7 Mb di RAM distribuita, 70,9 Mb di BRAM (giusto).
  - Manticore arXiv 2301.09413: app. A.2 "Each message is translated on the fly to a SET instruction and is written
    into instruction memory"; §5.1 "We use four write-mirrored and identical BRAMs"; tab. 7 545 LUT e 4 BRAM per core
    (giusto).
  - Vivado: UG973 "Device Availability by Subscription Tier": Virtex UltraScale+ "None" in Basic, "All" da Core in su;
    Basic ha solo XCKU3P, XCKU5P fra le Kintex UltraScale+ (giusto).

## Rilievi

### MEDIO 1: "In breve" punto 2 di `N4-MEMORIA.md` dice più di quanto dicono i risultati

`N4-MEMORIA.md` r. 52-54: "Le 4 BRAM valgono solo se cambia `ISA.md` §4 (una scrittura nel banco): con le 2 scritture
di oggi il banco usa 8 BRAM e i core scendono a 210 / 252, con O8 o senza".

Prova (testo dei file, letto con `sed -n 50,56p` e il file dei risultati):
- `RISULTATI-A4-A2.md` r. 101 limita la frase: "Con il contratto di oggi (2 scritture) **e un clock solo**, tutte le
  forme sintetizzate usano 8 BRAM"; e `N4-MEMORIA.md` r. 301-302 dice "con le 2 scritture di `ISA.md` §4 **e un clock
  solo, nelle forme provate**, 8 BRAM". Il punto 2 dell'"In breve" toglie tutti e due i limiti.
- `RISULTATI-A4-A2.md` riga 4 della tabella e r. 120-121: la variante 4 (2 BRAM, 2 scritture, "`ISA.md` com'è") "darebbe
  533 / 640 senza cambiare il contratto" (STIMATO), con il core al più a 287-359 MHz. Quindi "con le 2 scritture di oggi
  il banco usa 8 BRAM ... 210 / 252" e "solo se cambia `ISA.md` §4" contraddicono lo stesso file dei risultati.
- "(una scrittura nel banco)": la variante 3 (banco diviso), che tiene 4 BRAM, ha 2 scritture nel banco (tabella dei
  risultati, colonna "Scritture" = 2). La parentesi descrive solo la strada Manticore.

Perché MEDIO e non ALTO: i numeri sono giusti e i limiti sono scritti in `RISULTATI-A4-A2.md` e in `N4-MEMORIA.md`
r. 301-302; ma l'"In breve" è la parte che legge chi decide su `ISA.md` §4 e lì manca l'unica strada (variante 4) che
tiene il contratto com'è. Correzione proposta: "con un clock solo", e citare la variante 4 (STIMATA, frequenza del core
al più 287-359 MHz) e il banco diviso come seconda forma a 4 BRAM.

## Punti aperti (non provati, non sono rilievi)

- Strada (a) "come Manticore": i messaggi scritti come `SET` nella memoria di programma chiedono una porta di scrittura
  sulla URAM di programma. La prova A5 (`N4-MEMORIA.md`) vuole usare la seconda porta della URAM per un secondo
  programma: le due cose potrebbero voler la stessa porta. Non verificato (dipende dal core della fase 3); non scritto
  nella raccomandazione.
- 36,7 Mb "binari": la guida AMD non dice se sono 2^20 o 10^6; il valore cambia solo il tetto LUTRAM della 2c (195 / 234
  contro 186 / 223), non il risultato (2d, tetto BRAM).
- Nella sintesi `-family xcup` della variante 2 Yosys mette 6 `CARRY4` (cella della serie 7, non UltraScale+): fuori
  dal conto dei LUT, effetto trascurabile; segno che i LUT di Yosys non sono quelli di Vivado (già fra i NON verificati).
- La prova di equivalenza mette 3 indirizzi su 4 nei registri 0-15, cioè nel blocco 0 delle RAM64M8 della 2d: gli
  scontri negli altri 31 blocchi sono provati solo dal quarto di indirizzi casuali. Nessun errore trovato; è un limite
  di copertura, non un errore.
