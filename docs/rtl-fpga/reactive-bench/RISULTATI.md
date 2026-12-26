# Banchi che rispondono a ogni ciclo: quanti sono, e come non perdere velocità

26/12/2026. Lavoro 5 di `../lavori-lanciabili/CONTROLLO-26-12.md` §4. Solo studio: nessuna modifica al motore, zero spese. Regole scritte prima: `PIANO.md`. Dati e programmi: `lab/rtl-fpga/reactive-bench/`.

## In breve
1. **Sì, sono tanti.** Nei banchi pubblici letti, almeno 128 piloti su 199 (64%) dipendono dalle uscite del ciclo prima: 53 su 81 in UVM, 75 su 118 in cocotb.
2. **Sì, i pacchetti bastano quasi sempre.** Per 102 di quei 128 (80%) la risposta è una regola fissa o una tabella: può stare nella FPGA, accanto al chip. Per 20 decide il software, una volta per operazione. Per 6 i pacchetti non bastano.
3. **Con la risposta nel computer a ogni ciclo si va a 2,4 volte Verilator (STIMATO, 250 MHz), e a 1,4-1,8 volte contando anche il tempo del banco.** Con la risposta nella FPGA si torna a 4,7-5,4 volte.
4. **Il resto non basta.** Togliere il campanello porta da 2,4 a 2,6-2,7. I due viaggi da soli, senza chip, si fermano a 3,3 volte: 4× e 5,5× non si raggiungono finché risponde il computer a ogni ciclo.
5. **Quanti clienti hanno un banco così non si sa,** e questi banchi pubblici non lo dimostrano.

## Cosa ha verificato / cosa NON ha verificato
- **CONTATO:** 199 piloti in 17 repository pubblici, letti uno per uno, con la riga di codice che prova ogni voto. Un programma controlla che ogni riga esista e che nessuna classe trovata sia rimasta fuori (1.203 classi: 199 piloti, 1.004 scartate con il motivo).
- **MISURATO, in altri lavori e solo riletto qui:** Verilator su lr10, 19,96 kHz; il tempo dei banchi (§3); la lettura senza campanello, 288 cicli.
- **STIMATO:** i cicli del motore, tutti e due i tipi: li calcola il compilatore. Il clock: 250 MHz è l'obiettivo, 229,9 il più alto visto. I 533 cicli del campanello su otto FPGA. Quindi **ogni "volte Verilator" di questo foglio è una stima**, e nessun banco che risponde a ogni ciclo ha mai girato sul motore.
- **NON verificato:** che la risposta di quei 102 piloti, messa davvero nella FPGA, funzioni. Lo abbiamo provato, nel modello, solo per gli agenti di `../uvm-attach/`. Farlo per gli altri vuol dire riscriverli come circuito.
- **I voti sono letture, non misure.** Due riletture alla cieca, 24 piloti ciascuna, erano più lontane dai miei voti del limite del 10% scritto nel piano (§2). Il 64% regge come "almeno"; la divisione fra "bastano" e "si ferma" ha un intervallo.
- **Il campione non è il mercato:** i 17 banchi li ho scelti io, e tre librerie di piloti (cocotbext, cocotb-bus, tvip-axi) contano molto.

## 1. Quanti dipendono dal ciclo prima
| | Piloti | Dipendono | Solo il passo (aspettano un ready o un ack) | Anche il contenuto (un indirizzo, un comando) |
| --- | --- | --- | --- | --- |
| UVM | 81 | **53 (65%)** | 31 | 22 |
| cocotb | 118 | **75 (64%)** | 41 | 34 |
| Insieme | 199 | **128 (64%)** | 72 | 56 |

- **Quasi tutti i banchi ne hanno almeno uno:** 16 repository su 17. L'unico senza è quello di cocotb stesso, che ha un solo pilota d'esempio.
- **25 dei 128 rispondono nello stesso ciclo** (un ready che dipende dal valid di adesso, un clock fatto dal chip). Con la risposta nel computer il motore non li può servire in un viaggio solo: non sono nel conto di §3. Con la risposta nella FPGA diventano logica come quella del chip.
- **A parte:** 552 funzioni cocotb scrivono i segnali da sole, senza un pilota (163 sono le prove di cocotb stesso). Non le ho votate.

## 2. I pacchetti bastano?
| | UVM | cocotb | Insieme |
| --- | --- | --- | --- |
| **Sì:** regola fissa, i valori si sanno prima | 31 | 42 | **73** |
| **Sì, con una memoria** accanto al chip | 13 | 16 | **29** |
| **Il chip si ferma** a ogni operazione: decide il software | 7 | 13 | **20** |
| **No:** decide a ogni ciclo, o entra nel chip con un `force` | 2 | 4 | **6** |

- **Intervallo.** 28 dei 73 "sì" sono piloti che leggono dal chip e riportano il valore al test. Sui fili la regola è fissa, ma se il test guarda quel valore per scegliere l'operazione dopo, il chip lì si ferma. Contandoli tutti come fermate, i "sì" sono 74 su 128 (58%) invece di 102 (80%).
- **Chi si ferma:** soprattutto i modelli PCIe, I3C, SDIO e i debug via JTAG.
- **I 6 "no":** due di OpenTitan che spiano e cambiano segnali dentro la ROM; quattro di Tenstorrent, due che forzano dentro il chip e due che muovono i fili a mano.
- **Le riletture.** Prima: diversi 3 voti su 24 per "quanto guarda" e 8 per "i pacchetti bastano". Ho precisato le regole e riguardato tutti i 199. Seconda, altri 24: diversi 9 e 7. Quasi tutte le differenze erano la stessa domanda, quella dei 28 qui sopra: per questo adesso è contata a parte. Sul punto che conta di più, dipende o no, lo scarto è stato 5 su 48, sempre nello stesso verso: chi rileggeva ne vedeva di più. Da qui "almeno 128".

## 3. La velocità con questi banchi
lr10 su 8 FPGA, i 30 programmi con lo scambio previsto, valore di mezzo. Tutto STIMATO, tranne Verilator e il tempo dei banchi.

| Dove sta la risposta | Tempo del banco per ciclo (MISURATO) | A 250 MHz | A 229,9 MHz |
| --- | --- | --- | --- |
| **Nel computer, a ogni ciclo** (5.121 cicli; da 4.646 a 5.570) | non contato | **2,4×** (da 2,2 a 2,7) | 2,2× |
| | UVM corretto, 17,1 µs | **1,8×** | 1,7× |
| | cocotb, circa 36 µs | 1,5× | 1,5× |
| | UVM di oggi, 56,9 µs | 1,4× | 1,3× |
| **Nella FPGA**, programma migliore con corsia (2.064 cicli) | pacchetti, 1,29-2,29 µs | **5,0-5,4×** | 4,7-5,0× |
| **Nella FPGA**, senza corsia (2.228 cicli) | pacchetti, 1,29-2,29 µs | **4,7-5,0×** | 4,4-4,7× |

- **Il 2,4× e il 2,5× scritto finora sono lo stesso conto:** allora si era presa una cifra tonda, 5.050 cicli; il valore di mezzo dei 30 programmi è 5.121.
- **Il tempo del banco conta da tutte e due le parti,** anche in Verilator. Con lo scambio lento (2.700 cicli) il 2,4× diventa 1,9×.
- **Le righe "nella FPGA" sono il caso buono:** non contano quanto la logica della risposta rallenta il motore (il vecchio conto di `../uvm-packets/` mette il 15%, stimato).
- **Il banco stesso è un tetto.** Con 17,1 µs per ciclo anche un motore che non ci mette niente si ferma a 3,9×; con 36 µs a 2,4×; con 56,9 µs a 1,9×. Lì non è il motore che manca.

## 4. Come alzarla, dalla strada più forte
1. **Mettere la risposta nella FPGA, come i pacchetti.** Toglie i due viaggi e quasi tutto il tempo del banco: da 1,8× a circa 5×. Vale per l'80% dei piloti che dipendono (58% nel conto severo).
2. **Fermarsi di rado.** Se il computer risponde solo ogni tanto e il resto lo fa la FPGA, la perdita sparisce in fretta (17,1 µs di banco a ogni risposta, programmi di mezzo):

   | Una risposta del computer ogni | 1 ciclo | 2 | 5 | 10 | 100 |
   | --- | --- | --- | --- | --- | --- |
   | Volte Verilator | 1,8 | 2,5 | 3,7 | **4,4** | 5,6 |

   Quindi anche i 20 piloti "si ferma" vanno bene, se le loro operazioni sono lunghe almeno una decina di cicli.
3. **Leggere senza campanello:** 288 cicli in meno (MISURATI, una lettura) o 533 (STIMATI). Da 2,4× a 2,6-2,7× senza contare il banco, da 1,8× a 1,8-1,9× contandolo. Tocca il circuito dello scambio, dell'altro account: qui c'è solo il conto.
4. **Uscite prima e ingressi dopo, nel compilatore.** Se fra l'ultima uscita e il primo ingresso si tolgono 500 cicli, da 2,4× a 2,7×; con il campanello tolto, 2,9-3,1×. Non è misurato quanto si può togliere davvero.

**Il limite delle strade 3 e 4:** due viaggi da 1.919 cicli fanno 3.838. Senza un solo calcolo sono già 3,3×. Per 4× servono al massimo 3.131 cicli, per 5,5× 2.277.

## 5. Che cosa ne segue
- **La strada è una: portare la risposta accanto al chip.** Per i banchi che non si possono portare, la velocità onesta da dire oggi è 1,4-1,8× con UVM, 2,4× se il banco non costasse niente.
- **Proposta, da decidere con gstack:** quando si scriverà il guscio dei pacchetti, le prime risposte da mettere dentro sono quelle che tornano in quasi tutti i banchi: ready/valid, AXI e AXI-Lite con memoria, APB/AHB.
- **Da chiedere al primo cliente:** "Quali vostri piloti guardano il chip, e in quali il test sceglie l'operazione dopo da un valore letto?" È la risposta che questo studio non può dare.
