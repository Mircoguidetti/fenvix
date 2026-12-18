# Revisore esterno, giro 3: prove A4 e A2 (N4), 18/12/2026

Revisore: un'altra istanza di Claude, indipendente (ha ricevuto solo i file e la domanda; non ha letto gli altri file di
`gstack/` né la sezione "Revisione" di `RISULTATI-A4-A2.md`).

Domanda: le prove A4 e A2 sono fatte bene e quello che è scritto nei documenti è vero?

**Esito: PULITO** (0 CRITICO, 0 ALTO, 1 MEDIO, 2 BASSO, tutti provati).

## Cosa ho rifatto o controllato

| Controllo | Come | Risultato |
| --- | --- | --- |
| Commit di Parendi | `git -C /tmp/ext/parendi-paperspace-demo log -1` | `46cb8a77c078…`, come scritto |
| La copia di `SimRAMLoadHex.sv` non cambia il circuito | `diff` con l'originale del commit | solo il commento in cima e il blocco "misure N4 A4" (righe che leggono `addr`, `wen`, `ren`, `wstrb`, `wdata`, più `final`): nessuna riga del circuito cambiata |
| Le due cartelle differiscono solo in `SIZE` | `diff -r` di `/tmp/a4/s16384/src` e `/tmp/a4/s8192/src` con l'originale; `diff` dei due `SimTLRAM.sv` | solo `SimRAMLoadHex.sv` (copia con le misure) e `SimTLRAM.sv` r. 318 `SIZE(16384)` → `SIZE(8192)`; `Main.sv` uguale |
| Opzioni di Verilator come il Makefile di Parendi | `workloads/common/rules.mk` (`-O3 --x-assign 0 --top Main`) e `workloads/medium/rocket/Makefile` (`-DPRINTF_COND=0 … -Wno-WIDTH`, `+max-cycles=1000000`) | uguali, tolta `--debugi-V3EmitPoplarVertex` come scritto |
| Uscite delle due corse | `diff a4/risultati/corsa-s16384.txt corsa-s8192.txt` | diverse solo tempo e `SIZE`; ciclo 451.524, `max_addr 4935`, 2.312/24, 430.699, le due impronte uguali, come la tabella |
| Il metodo vede un accesso sopra 64 KiB? | `SimTLRAM.sv` r. 322: `.addr(… address[16:3])`, 14 bit | nella corsa a 64 KiB il bit 16 si perde (porta da 13 bit, `-Wno-WIDTH`), quindi lì un accesso alto non si vedrebbe; ma la corsa a 128 KiB ha la porta da 14 bit e dà 4.935 < 8.192. Il ragionamento del documento ("per costruzione", poi confermato) regge |
| `.hex` sta in 64 KiB | `wc -l mt-mm_32.hex` | 8.192 righe |
| Sintesi A2 rifatta | `sintesi_a2.sh` su una copia in `/tmp/rev3-est/a2` (Yosys 0.72) | tutti i sei `.stat` uguali a quelli del repo (`diff -q` senza differenze) |
| Conti A2 rifatti | `conti_a2.sh` sulla copia | uscita identica a `a2-conti.txt` |
| Equivalenza A2 rifatta | `equivalenza_a2.sh` sulla copia | `ok`: 799.996 letture, 0 errori per 2, 2b, 2c, 2d; `rotto`: 133.216 cicli con errori per 2c e 2d, come scritto |
| Somme dei LUT | a mano dai `.stat` | 2: 4.017+190+682+4.883+1.042+22 INV = 10.836; 2d: 4+76+21+122+62 = 285 + 64×8 = 797; 2c: 312 + 320×8 = 2.872 |
| 4 letture e 2 scritture nel contratto | `ISA.md` r. 96 (`LUT rd, a, b, c, d`), r. 122-123, r. 126 | come citato; nessuna istruzione legge più di 4 registri (r. 84-102) |
| 2d è un uso lecito di RAM64M8 | Verilog di `rf_2w4r_lvt_xor_m8.v` e modello Yosys | 8 LUT con scrittura comune ad `ADDRH`, letture A-E indipendenti; dati uguali su tutte: 64×1 con 5 letture; regge |
| DS923 tab. 33 | WebFetch del PDF Mouser | "FMAX_WF_NC … 825 737 645 585 MHz", "FMAX_RF … (READ_FIRST mode): 718 637 575 510 MHz", colonne -3 / -2 / -1 / -2 a 0,72 V: come scritto |
| Guida UltraScale+ (VU47P) | WebFetch del PDF Mouser | CLB LUT 1.304K, RAM distribuita 36,7 Mb, BRAM 70,9 Mb, URAM 270 Mb: come scritto |
| Manticore | WebFetch di arXiv 2301.09413v4 | app. A.2 "Each message is translated on the fly to a SET instruction and is written into instruction memory"; §5.1 "We use four write-mirrored and identical BRAMs to produce four values simultaneously": citazioni giuste |
| Vivado gratuito | WebFetch di UG973 "Device Availability by Subscription Tier" | "Virtex UltraScale+ HBM Devices: None (Basic) / All / All / All"; Kintex UltraScale+ in Basic: "XCKU3P, XCKU5P": come scritto |
| `N4-MEMORIA.md` righe del 18/12 | r. 31-34, 47-48, 80-81, 124-126, 299-302, 311-312 | dicono lo stesso di `RISULTATI-A4-A2.md` |

## Rilievi provati

### MEDIO 1: non è scritto che, con l'ISA di oggi, scende anche la capacità di oggi (266 / 320 → 210 / 252), quindi O8 da solo non dà nulla

- **Dove:** `RISULTATI-A4-A2.md`, "Cosa vuol dire" e "Raccomandazione"; `N4-MEMORIA.md` "In breve" punto 2 (r. 51-52:
  "i core per FPGA passano da 266 a 420 (+58%) e da 320 a 504 (+57%)").
- **Prova (calcolo con i numeri del documento):** con 2 scritture e un clock solo il documento misura 8 BRAM per core.
  Tetto BRAM = floor(1.680 / 8) = **210** e floor(2.016 / 8) = **252**. La capacità di oggi in `CAPACITA.md` r. 101 è
  266 / 320 (tetto URAM, con la riga BRAM r. 103 che suppone "4 per core come Manticore"). Quindi con il contratto
  com'è: oggi min(266, 210) = 210 e min(320, 252) = 252, non 266 / 320 (−21%); con O8 ("O8 sì" già deciso da Mirco,
  `N4-MEMORIA.md` r. 80-81) restano 210 / 252: guadagno 0, non +58%. `grep -n "266\|320" RISULTATI-A4-A2.md` non trova
  niente: il confronto con la capacità di oggi non è scritto. In `N4-MEMORIA.md` il punto 2 resta "da 266 a 420" con la
  sola etichetta "(STIMATO, 4 BRAM per core)", e la nota a r. 299-302 non dice che 210 / 252 sta sotto 266 / 320.
- **Perché conta:** il cambio di `ISA.md` §4 (o la variante 4) non serve solo a "tenere" 420 / 504: senza, anche la
  capacità usata oggi nei conti (`CAPACITA.md` §2) è troppo alta. È un'informazione per la decisione di Mirco.
- **Correzione proposta:** una riga in "Cosa vuol dire" e nel punto 2 di `N4-MEMORIA.md`: "con l'ISA di oggi anche la
  capacità senza O8 scende a 210 / 252 (da 266 / 320) e O8 non aggiunge core finché `ISA.md` §4 non cambia".

### BASSO 1: `a2-sintesi.txt` non è l'uscita dello script di oggi

- **Prova:** rilanciando `sintesi_a2.sh` su una copia, `diff` col file del repo dà differenze solo nella riga di
  commento: lo script scrive "in rf_2w4r_lvt_xor e _xor_m8 la LUTRAM è voluta: sono le tabelle t0 e t1", il file del
  repo "in rf_2w4r_lvt_xor la LUTRAM è voluta: sono le due tabelle t0 e t1" (righe 8, 23, 36, 50, 64, 73). Le celle sono
  identiche (tutti i `.stat` uguali), quindi i numeri sono giusti; ma il file non viene dall'ultima versione dello
  script. Basta rilanciarlo.

### BASSO 2: "660 file C++, 7,2 GB" confonde la memoria di Verilator con la misura dei file

- **Dove:** `RISULTATI-A4-A2.md`, sotto la tabella A4: "Verilator `verilator-*.txt` (660 file C++, 7,2 GB, 319-347 s)".
- **Prova:** `a4/risultati/verilator-s16384.txt`: "into 1287.410 MB in 660 C++ files" e "allocated 7180.594 MB". I
  7,2 GB sono la memoria usata da Verilator, i file C++ sono 1,29 GB. Scrivere "660 file C++ (1,3 GB), 7,2 GB di
  memoria".

## Punti aperti (non provati, non contano per l'esito)

1. **Forme a un clock con meno di 8 BRAM senza cambiare la semantica dell'ISA.** Il compilatore sceglie già i cicli di
   arrivo dei `SEND` (`ISA.md` r. 120-121, T3 passo 6): potrebbe farli arrivare solo nei cicli in cui la pipeline non
   scrive (`NOP`, `SEND`, `LST`, `XSEND`), con 1 sola porta di scrittura nel banco (4 BRAM). È una regola nuova per il
   compilatore (forse una riga in §4), non provata qui: costo in cicli non misurato. Il documento dice correttamente
   "tutte le forme sintetizzate" / "nelle forme provate", quindi non è un errore.
2. **Comportamento READ_FIRST dei RAMB36E2 in doppia porta semplice quando lettura e scrittura cadono sullo stesso
   indirizzo nello stesso ciclo.** La prova di equivalenza è sull'RTL (lo dice il documento); che il blocco vero dia il
   valore vecchio in quel caso dipende dalla configurazione che sceglie lo strumento (UG573). Non verificato.
3. Yosys mette `CARRY4` (primitiva 7-series) in `rf_2w4r_lvt` con `-family xcup`: 6 celle, ininfluente sui numeri.
4. Le corse A4 non le ho rifatte (27 minuti ciascuna, come concesso dalla domanda): ho controllato sorgenti, opzioni,
   uscite salvate e `diff`.

## Riepilogo

- Giro 3, revisore esterno: **PULITO**. CRITICO 0, ALTO 0, MEDIO 1, BASSO 2.
- A4: fatta bene, tutto quello che è scritto torna con file, sorgenti e `diff`.
- A2: sintesi, conti ed equivalenza rifatti con risultati identici; fonti (DS923, guida AMD, Manticore, UG973, `ISA.md`)
  citate correttamente. Manca solo la conseguenza su 266 / 320 (MEDIO 1).
