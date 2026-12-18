# Revisore esterno, giro 5: prove A4 e A2 (N4), 18/12/2026

Revisore: un'altra istanza di Claude, che ha ricevuto solo i file e la domanda. Non ha letto gli altri rapporti in
`gstack/` né la sezione "Revisione" di `RISULTATI-A4-A2.md`.
Domanda: quello che è scritto su A4 e A2 è vero, coerente fra i documenti e con i file di risultato?
File: `RISULTATI-A4-A2.md` (senza "Revisione"), `PIANO-A4-A2.md`, `lab/rtl-fpga/n4-memoria/a2/` e `a4/`,
`N4-MEMORIA.md` ("In breve" punti 1-3 e le righe del 18/12). Stato del repo: ramo `claude/agenti`, commit `68ac0b6`;
i file sotto esame non hanno modifiche non salvate (`git status`).

## Esito: PULITO (0 CRITICO, 0 ALTO, 1 MEDIO, 2 BASSO)

## Cosa ho controllato e come

**A4 (le corse non sono state rifatte, come chiesto):**
- `diff a4/risultati/corsa-s16384.txt corsa-s8192.txt`: cambiano solo la riga del tempo (1.528,557 s contro
  1.789,392 s) e `SIZE`. Ciclo 451.524, `max_addr` 4.935, letture 2.312, scritture 24, ultima scrittura 430.699,
  impronte `599429b53407891f` e `400aef3865d9d447`: uguali, come nella tabella di `RISULTATI-A4-A2.md`.
- `verilator-*.txt`: 660 file, "1287.410 MB", "allocated 7180.594 MB" / "7181.102 MB", 347 s / 319 s. 1.287,41 MiB =
  1,35 GB e 7.180,6 MiB = 7,53 GB: i numeri del documento tornano.
- `diff` fra `SimRAMLoadHex.sv` originale (Parendi, commit 46cb8a77, controllato con `git log` nel clone in
  `/tmp/ext`) e la copia `a4/SimRAMLoadHex.sv`: cambiano solo il commento in cima e il blocco delle misure (solo
  letture dei segnali, nessuna assegnazione a segnali del circuito). `SimTLRAM.sv` r. 318 è `.SIZE(16384),` e r. 322
  è `.addr (... address[16:3] ...)`: le righe citate sono giuste. `mt-mm_32.hex` ha 8.192 righe (`wc -l`).
- (4.935 + 1) × 8 = 39.488 byte = 38,6 KiB: coerente con la lettura del dump in `N4-MEMORIA.md` §1 e "In breve" punto 1.
- `ulimit -v 12000000` (KiB) = 12,3 GB, sotto l'80% di questa macchina (`MemTotal` 16.473.144 kB, 80% = 13,5 GB).

**A2 (rifatto tutto in una copia, `/tmp/rev5-est/a2`):**
- `sintesi_a2.sh` (Yosys 0.72): `a2-sintesi.txt` e tutti i sei `.stat` identici a quelli del repo (`diff` vuoto).
- `conti_a2.sh`: `a2-conti.txt` identico. Ricontati a mano: 2 = 22 INV + 4.017 + 190 + 682 + 4.883 + 1.042 = 10.836;
  2b = 6.959; 2c = 312 + 320 × 8 = 2.872; 2d = 285 + 64 × 8 = 797; 1.680 / 8 = 210, 2.016 / 8 = 252;
  36,7 × 2^20 / (320 × 512) = 234,9; 210 / 266 = 0,789 (-21%). Tutto torna.
- `equivalenza_a2.sh` (Verilator 5.054): stessa uscita (799.996 letture, 0 cicli con errori; rotte 133.216).
- Netlist di `rf_1w4r` scritta con `write_verilog`: ogni RAMB36E2 ha `WRITE_WIDTH_A 18`, `READ_WIDTH_B 18`,
  `WRITE_MODE_A/B "READ_FIRST"`: i banchi sintetizzati sono davvero in READ_FIRST, come scritto.
- Fonti: DS923 tab. 33 (v1.19): FMAX_RF 718 / 637 / 575 / 510 MHz, FMAX_WF_NC 825 / 737 / 645 / 585 MHz (colonne
  0,90 V -3, 0,85 V -2 e -1, 0,72 V -2): giusto. Guida AMD: VU47P 1.304K LUT, 36,7 Mb di RAM distribuita, 70,9 Mb di
  BRAM: giusto. HDK AWS `build_all.tcl` r. 144: `set DEVICE_TYPE "xcvu47p-fsvh2892-2-e"`: giusto. Manticore
  (arXiv 2301.09413v4): app. A.2 "Each message is translated on the fly to a SET instruction and is written into
  instruction memory", §5.1 "four write-mirrored and identical BRAMs": giusto. UG973 "Device Availability by
  Subscription Tier": Basic ha solo XCKU3P e XCKU5P fra le Kintex UltraScale+ e "None" per tutte le Virtex
  UltraScale+ (anche HBM): giusto.
- `ISA.md` §4 r. 123: "Un core riceve al più un messaggio per ciclo (una porta di scrittura dalla rete, oltre a quella
  della pipeline)"; r. 126 "Differenza da Manticore: nessuna": citazioni giuste.

## Rilievi

### MEDIO 1. Il tetto "al più 318 MHz" della variante 4 usa READ_FIRST, ma la variante 4 non ne ha bisogno: il tetto del solo BRAM sulla FPGA di F2 è 368 MHz

- Dove: `RISULTATI-A4-A2.md` r. 107 e 110 ("READ_FIRST, quello dei nostri banchi"; "lì il core della variante 4 va al
  più a **318 MHz** (READ_FIRST)"), r. 123 (raccomandazione: "va bene solo se la frequenza scelta per il core nella
  fase 3 sta sotto quel tetto"); `N4-MEMORIA.md` r. 68-69 ("con il core al più a 318 MHz sulla FPGA di F2").
- Prova (controesempio con i numeri): READ_FIRST serve quando nello stesso ciclo del BRAM una porta scrive e la
  lettura (stessa porta o l'altra) deve dare il valore vecchio. È il caso dei banchi a un clock solo (scrittura su A,
  lettura su B nello stesso ciclo: la netlist di Yosys infatti usa READ_FIRST). Nella variante 4 a frequenza doppia,
  ogni copia ha 2 porte × 2 cicli del BRAM per ciclo del core e deve fare 2 letture e 2 scritture. Si possono mettere
  così: ciclo 0 del BRAM, porta A e porta B leggono (nessuna scrittura); ciclo 1, porta A scrive il dato della
  pipeline e porta B quello della rete. Gli indirizzi delle due scritture sono sempre diversi (`ISA.md` r. 124-125:
  "Un invio e una scrittura della pipeline sullo stesso registro non possono essere in volo insieme"). In nessun
  ciclo del BRAM c'è una lettura insieme a una scrittura, quindi la modalità può essere NO_CHANGE (o WRITE_FIRST), e
  vale FMAX_WF_NC = 737 MHz (grado -2, DS923 tab. 33). Le letture vanno prima delle scritture, quindi la lettura non
  vede la scrittura dello stesso ciclo del core, come nei banchi sintetizzati. Tetto del core: 737 / 2 = **368 MHz**,
  non 318 (+16%). Il documento scrive già 412 / 368 / 322 MHz per WRITE_FIRST/NO_CHANGE (r. 106-107), ma sceglie
  READ_FIRST come tetto senza motivo, e "al più 318" non è un tetto vero.
- Correzione proposta: tetto del solo BRAM per la variante 4 su F2 = 368 MHz (NO_CHANGE, con lo schema "prima le
  letture, poi le scritture"); 318 MHz solo se lo schema mette letture e scritture nello stesso ciclo del BRAM.
  Va corretto anche in `N4-MEMORIA.md` r. 69.
- Perché MEDIO e non ALTO: cambia un tetto di frequenza e la soglia della raccomandazione, non i BRAM né i core.

### BASSO 1. Con 2 BRAM per core (variante 4), le regole di `N4-MEMORIA.md` danno N = 8 e 640 / 768 core, non 533 / 640

- Dove: `RISULTATI-A4-A2.md` r. 76 e r. 122-123 ("darebbe 533 / 640 senza cambiare il contratto"); `N4-MEMORIA.md`
  r. 67-68 ("la variante a frequenza doppia (2 BRAM, 533 / 640, STIMATO)").
- Prova: `N4-MEMORIA.md` r. 58-59: "con 2 BRAM per core N = 8 dà di più (640 / 768 contro 533 / 640)", e N si sceglie
  "dopo A1 (VCPL) e A2 (BRAM per core)". Conto: con N = 8 le URAM per core sono 1 + 2/8 = 1,25; 800 / 1,25 = 640,
  960 / 1,25 = 768; BRAM 1.680 / 2 = 840, 2.016 / 2 = 1.008; LUT 1.993 / 2.392: il minimo è **640 / 768**. Inoltre
  `N4-MEMORIA.md` r. 79 dice che con 2 BRAM o meno O5 si riapre (785-840 / 942-1.008). `RISULTATI-A4-A2.md` calcola
  con N = 4 fisso (r. 79, ed è scritto), quindi il numero non è sbagliato, ma confrontando le scelte per Mirco la
  variante 4 (l'unica che non cambia `ISA.md`) appare più piccola di quanto dice l'altro documento (533 contro 640).
- Correzione proposta: accanto a 533 / 640 scrivere "640 / 768 con N = 8 (se A1 lo permette), e O5 si riapre".

### BASSO 2. La fonte del grado -2 di F2 non è nella sezione "Cosa ha verificato" in cima

- Dove: `RISULTATI-A4-A2.md` r. 10-12 (elenco RIPORTATO: Manticore, licenze Vivado, guida AMD, DS923) contro r. 108-110
  (il grado -2 di F2, RIPORTATO dall'HDK di AWS, su cui si basa il tetto di 318 MHz).
- Prova: `grep -n "RIPORTATO:" RISULTATI-A4-A2.md` dà solo la r. 10, e l'HDK di AWS non c'è. Nel corpo la fonte è
  citata bene; manca solo nella sezione in cima.

## Punti aperti (non provati, non contano per l'esito)

- In A4 `max_addr` vede solo `address[16:3]`: un accesso sopra i 128 KiB (se la regione di memoria del chip fosse più
  grande) apparirebbe "sotto" nella corsa a 128 KiB. Non cambia la conclusione: se ogni indirizzo modulo 128 KiB è
  sotto i 64 KiB, allora indirizzo mod 64 KiB = indirizzo mod 128 KiB, e le due corse accedono alle stesse voci; e le
  uscite uguali lo confermano. Ma la frase "nessun accesso sopra i 64 KiB" vale in senso stretto solo per gli
  indirizzi modulo 128 KiB (non ho controllato quanto è grande la regione nel Verilog di Parendi).
- La netlist di `rf_2w4r_lvt` ha 6 celle `CARRY4` anche con `-family xcup` (UltraScale+ ha `CARRY8`): non cambia
  BRAM né LUT contati, ma dice che i LUT di Yosys non sono quelli di Vivado (già scritto fra i NON verificati).
- "8 BRAM con 2 scritture e un clock solo" vale per le forme provate (è scritto così); non ho trovato né provato una
  forma a un clock con meno di 8 RAMB36 e 2 scritture.
- La variante 4 non è sintetizzata: oltre ai BRAM servono un secondo clock (MMCM a 2×) e i multiplexer degli
  indirizzi; i LUT in più sono contati 0.

## Comandi usati (riassunto)

`diff` sui file di `a4/risultati/`; `diff` fra `SimRAMLoadHex.sv` originale e copia; `sed -n 300,330p SimTLRAM.sv`;
copia di `a2/` in `/tmp/rev5-est/a2`, poi `A2=/tmp/rev5-est/a2work bash sintesi_a2.sh`, `bash conti_a2.sh`,
`A2EQ=/tmp/rev5-est/a2eq bash equivalenza_a2.sh` e `diff` con i risultati del repo (tutti uguali);
`yowasp-yosys ... write_verilog` per la netlist di `rf_1w4r` (WRITE_MODE); `curl` di `build_all.tcl` (r. 144);
DS923, guida AMD, arXiv 2301.09413v4 e UG973 letti con WebFetch; `free -b`.
