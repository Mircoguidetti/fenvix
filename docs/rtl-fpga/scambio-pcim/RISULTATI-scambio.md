# Risultati: lo scambio fra FPGA avviato dalle FPGA (PCIM), 23/12/2026

**In breve.** Il modulo c'è e funziona in simulazione: le FPGA si passano i lotti da sole attraverso la memoria dell'host, senza che l'host faccia niente. Sul Rocket a 64 core uno scambio intero dura **791-819 cicli**
con i tempi misurati su una FPGA, e **1.384-1.426** con quelli stimati per 8 insieme (MISURATO in simulazione); i calendari contano 890 e 1.878. Contratto: `SCAMBIO.md`. Codice: `lab/rtl-fpga/scambio-pcim/`. Costo: 0 €.

**Verilator non prova la shell vera di AWS e non dice il clock.** La memoria dell'host qui è finta, con le latenze misurate in fase 3a su una FPGA sola. Il primo numero vero viene dalla F2.

## Cosa ha verificato / cosa NON ha verificato
- **Verificato (MISURATO in Verilator 5.054, `risultati/`):** tutto il §2 e il §3. **Verificato (Yosys 0.72):** l'area, §4.
- **NON verificato, serve la F2:** la shell vera; in che ordine un'altra FPGA vede le scritture; che gli 8 byte di un campanello arrivino interi (contratto §7); tempi con 8 FPGA insieme e con l'altro processore.
- **NON verificato, serve Vivado:** il clock a 250 MHz. Yosys non lo dice.
- **Non fatto qui, è l'innesto:** collegare il modulo alla CL e alla shell (§6).

## 1. Che cosa c'è
| Pezzo | Dove | Righe |
| --- | --- | --- |
| Il modulo, 3 file più la tabella del CRC | `rtl/` | 1.004 di SystemVerilog, più il generatore |
| La parte dell'host, in C, un file | `host/fnxs_host.h` | 257 |
| Memoria dell'host finta, arbitro del bus, prove | `banco/`, `prove.py`, `guasti.py` | 1.912 |

Vale anche per la strada B (contratto §6): il formato non dice niente su come il core fa le righe.

## 2. Prove
`prove.py`, un processo per CPU, circa 11 minuti (`risultati/prove.txt`). Sulla versione finale in due volte: nella corsa intera 155 prove di spegnimento sono fallite, perché il banco accendeva un ciclo dopo il `rst` dei moduli, prima che `fermo` tornasse alto, e il controllo nuovo
della parte host diceva di no. Il modulo non c'entrava: corretto il banco, rifatte tutte le famiglie che danno `rst`, 0 sbagliate.

| Prova | Corse | Sbagliate | Lotti consegnati | Riletture |
| --- | --- | --- | --- | --- |
| dirette, 43 casi precisi, anche vicino al giro di `pos` | 86 | 0 | 10.126 | 10 |
| a caso, 1-8 FPGA e l'host | 500 | 0 | 302.547 | 23.266 |
| memoria fuori ordine | 140 | 0 | 33.215 | 83.469 |
| risposte lontane | 100 | 0 | 91.380 | 36.563 |
| macchina che si ferma, anello pieno, me stesso | 220 | 0 | 76.610 | 7.388 |
| spegnere e riaccendere in mezzo al traffico | 130 | 0 | 123.993 | 127.064 |
| **core v4 vero**, 1-4 `fnx4_macchina` con il loro scambio e l'host in C, uguali al modello C++: 193 programmi su 2-4 FPGA, 78 su una sola con l'host | 271 programmi | 0 | 31.036 con l'host | 75.445 |

I programmi veri provati erano 300: 29 dei 60 circuiti a caso non si compilano con le misure piccole del banco e si saltano. Le riletture servono: vogliono dire che il campanello si è visto prima delle righe, e il modulo se n'è accorto ogni volta.

- **Il banco è severo anche con sé stesso:** controlla ogni riga, ogni credito, ogni regola del bus, e a ogni ciclo libero se il modulo dice il vero quando dice `fermo` o `niente`.
- **Guasti apposta:** 137 messi uno alla volta nel modulo e nella parte host, **137 presi**, in 1.501 s (`risultati/guasti.txt`). In più il guasto "core senza `rst` dopo una caduta dell'host": preso 8 volte su 8.
- **Prove dei revisori** (`gstack/06`-`08b`): due banchi scritti da zero, 174 e 633 corse, e questo banco reso più duro, 440, 225, 59 e 172 corse: a scambio acceso 0 dati sbagliati. La parte host su un processore vero mentre altri fili cambiano la memoria: 252 milioni di messaggi, 0 sbagliati.

## 3. Quanto dura (MISURATO in simulazione; 1 ciclo = 4 ns a 250 MHz)
"Misurati": latenze e bande della 3a su una FPGA (`fase3a/RISULTATI.md` r. 49-53). "Stimati per 8": quelle per 1,5 più 101 cicli (`otto.py`). Tutto in `risultati/durata.txt`.

| Cosa | Tempi misurati | Tempi stimati per 8 |
| --- | --- | --- |
| Rocket a 64 core, un ciclo del programma, 8 FPGA | **791-819** cicli | **1.384-1.426** |
| lr10, un ciclo del programma, 8 FPGA | **644-661** | **1.159-1.203** |
| un lotto da 8 righe, da solo | 595-630 | 1.115-1.184 |
| un lotto da 255 righe, da solo | 1.702-1.745 | 2.532-2.564 |
| banda, 8 FPGA insieme, lotti da 20 righe | 0,672 righe per ciclo e per FPGA (10,8 GB/s) | 0,449 (7,2 GB/s) |

- **Sotto il conto dei calendari** (890 leggero, 1.878 pesante), con tutto dentro: dalla prima riga uscita all'ultima entrata. Il guadagno resta da confermare sulla F2: non si cambiano i calendari adesso.
- La stima del progetto (§4) per un lotto da 8 righe era 640-740 cicli: ne servono un po' meno.

## 4. Quanto spazio prende (Yosys 0.72, non Vivado)
LUT 23.352 (21.815 di logica e 1.537 di memoria, 1,79 % della VU47P), FF 13.515 (0,52 %), BRAM36 16,5 (0,82 %) per FPGA. MISURATO con Yosys, `risultati/stima-yosys.txt`. Il progetto stimava circa 16 BRAM36.

## 5. Tempo di lavoro contro la stima
Stima: 5 giorni per questo modulo. Fatto in circa 5 ore e mezza di lavoro di Claude, revisioni comprese. **Vale la regola di Mirco: finito molto prima, quindi il codice si considera da junior e si rilegge da capo.** Fatto: riletto tutto riga per riga (trovato un difetto nella parte host: una scheda che non
risponde passava per ferma), poi in ogni giro due revisori hanno riletto tutto da zero (§7; il rilievo più serio: una regola di AXI4 violata). Dal primo banco completo a oggi, per le revisioni, le prove dirette sono passate da 20 a 43 e i guasti apposta da 92 a 137. La stima dell'innesto resta 2 giorni.

## 6. Che cosa serve per l'innesto nella CL (non fatto qui)
Da fare dopo la sintesi di prova del core v4. In ordine:
1. **Porte del core:** sono già le stesse di `fnx4_macchina.sv` r. 39-47 (controllate sul commit 1f29acde, l'ultimo che tocca il core). In più `rx_pronto`, legato a 1.
2. **`rst` del core separato** da quello del modulo, con un suo bit di comando nell'OCL: dopo uno spegnimento con dei lotti in viaggio si azzerano i core, mai il modulo (contratto, regola 7).
3. **Registri:** 104 registri da 32 bit, 416 byte. Nella mappa dell'OCL di `CL.md` §2 il posto dopo 0x7F è libero: proposta 0x200-0x3FF. `CL.md` lo cambia il suo padrone.
4. **Shell:** `m_*` su `cl_sh_pcim_*` e `sh_cl_pcim_*`, con un `axi_register_slice` in mezzo come fa AWS in `cl_pcim_mstr.sv`; i segnali che il modulo non ha a 0 (`cl_sh_pcim_awuser` e `aruser`, come in `cl_dram_hbm_dma.sv` r. 88-89).
5. **Host:** le tre funzioni di `fnxs_piattaforma` sopra l'OCL; **gli anelli in un file di pagine grandi** (hugetlbfs, 2 MiB per lettore) con `fpga_dma_mem_map(fd, …)` dell'SDK, che dà anche l'indirizzo fisico. **Questo è da scrivere:** la 3a (`misura/piattaforma_vera.c`) usa una pagina grande senza file, che sparisce se il programma cade, e la regola 8 non lo permette. Il bus master si accende con `setpci`, come in `fase3a/aws/sulla_macchina.sh` r. 79.
6. **All'avvio, e dopo ogni ricarica dell'AFI, il programma host spegne tutte le FPGA della macchina** (campo `tutte`), anche quelle che non usa, prima di toccare la memoria; poi `rst` e caricamento di tutti i core (regola 8).
7. **Programma host** (`docs/rtl-fpga/runtime-host/DOPO-parte-v4.md`): la sua porta si adatta così: spedire = `fnxs_manda`, ricevere = `fnxs_ricevi`, rendere un credito = `fnxs_rendi`, crediti tornati = `fnxs_credito`, azzerare = `fnxs_spegni`, `rst` dei core, `fnxs_accendi`; a ogni giro `fnxs_gira`.
8. **Prime misure sulla F2:** il contatore delle riletture (registro 22) dice subito se l'ordine delle scritture c'è; poi la durata con 2 FPGA, e con 8.

**Limite noto:** una shell che regge una sola scrittura per volta, con conferme da 520 cicli, rallenta tutto da circa 100 a circa 2.000 volte, secondo quante FPGA si scambiano righe (misurato dai revisori: 205 volte con 4, 1.850 con 8), perché i campanelli passano davanti ai messaggi; non si blocca. La 3a ha misurato conferme da 52 cicli.

**Da aggiornare da chi li tiene** (non toccati qui): `PIANO-v4.md` r. 472 e `CONFRONTO-D4.md` r. 88: la stima di D4 è 5 giorni per il modulo più 2 per l'innesto, non 5 in tutto.

**Piano B:** se il PCIM non va sulla F2, l'host sposta i lotti con gli stessi messaggi (`PROGETTO-scambio.md` §6). Se il CRC tiene basso il clock: un registro in più nel suo albero.

## 7. Revisione del codice e dei risultati
Un giro = skill gstack `review` completa, con gli elenchi di tutti gli specialisti, e un revisore esterno nuovo (un'altra istanza di Claude, solo file e domanda; Codex non è installato). Voti: critici / alti / medi / bassi, solo con la prova.

| Giro | gstack | Esterno | Dopo |
| --- | --- | --- | --- |
| 1 | 0 / 1 / 5 / 5 NON PULITO (`gstack/06`) | 0 / 2 / 0 / 4 NON PULITO (`gstack/06b`) | corretti tutti (13 diversi) |
| 2 | 0 / 0 / 3 / 4 PULITO (`gstack/07`) | 0 / 0 / 1 / 4 PULITO (`gstack/07b`) | corretti tutti |
| 3 | 0 / 0 / 0 / 3 PULITO (`gstack/08`) | 0 / 0 / 0 / 2 PULITO (`gstack/08b`) | corretti tutti, prove automatiche rifatte |

**Chiuso al giro 3** con la regola del 22/12: tutti e due puliti, solo rilievi bassi. Le correzioni dopo il giro 3 (un controllo nella parte host, 5 prove dirette, 11 guasti apposta, una frase qui) non le ha rilette nessun revisore: le coprono le prove rifatte (§2) e `guasti.py` rifatto intero. L'RTL non è cambiato dopo il giro 3.
