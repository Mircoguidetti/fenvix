# Banchi che rispondono a ogni ciclo: quanti sono, e come non perdere velocità

26/12/2026. Lavoro 5 di `../lavori-lanciabili/CONTROLLO-26-12.md` §4. Solo studio: nessuna modifica al motore, zero spese. Regole scritte prima, con le correzioni datate: `PIANO.md`. Dati e programmi: `lab/rtl-fpga/reactive-bench/`.

## In breve
1. **Sì, sono tanti.** Nei banchi pubblici letti, circa 6 piloti su 10 dipendono dalle uscite del ciclo prima: 123 su 197 (62%). UVM 53 su 81, cocotb 70 su 116.
2. **I pacchetti bastano per una parte che va dal 51% al 78% di quei 123.** Sui fili la risposta è una regola fissa o una tabella per 96 su 123 (78%): può stare nella FPGA, accanto al chip. Per 33 di questi 96 il test riceve anche un valore letto dal chip: se lo usa per scegliere l'operazione dopo, lì il chip si ferma, e il conto scende a 63 su 123 (51%).
3. **Con la risposta nel computer a ogni ciclo si va a 2,4 volte Verilator a 250 MHz, e a 1,4-1,8 volte contando il tempo del banco. Con la risposta nella FPGA a 4,7-5,4 volte,** o 4,2-4,8 se la logica in più rallenta il motore del 15%. Tutto STIMATO.
4. **Il resto non basta.** Leggere senza campanello porta da 2,4 a 2,6-2,7. Anche con un chip che non calcola niente, i due viaggi si fermano a 3,8 volte: finché risponde il computer a ogni ciclo, 4× e 5,5× non si raggiungono.
5. **Quanti clienti hanno un banco così non si sa,** e questi banchi pubblici non lo dimostrano.

## Cosa ha verificato / cosa NON ha verificato
- **CONTATO:** 197 piloti in 16 repository pubblici, letti uno per uno, con la riga di codice che regge ogni voto. Un programma controlla che ogni riga esista e che nessuna classe trovata sia rimasta senza voto o senza motivo (1.203 classi: 197 piloti, 1.006 scartate). Un diciassettesimo repository, cocotb, non ha piloti suoi da contare.
- **MISURATO in altri lavori, qui solo riletto:** Verilator su lr10, 19,96 kHz; i cicli dei programmi senza banco (2.064 e 2.228); una lettura del campanello, 288 cicli; il tempo dei banchi, ma **su altri chip e altre macchine** (§3).
- **STIMATO:** i cicli con il banco che risponde (li calcola il compilatore); il clock, 250 MHz è l'obiettivo e 229,9 il più alto visto; i 533 cicli del campanello su otto FPGA; il tempo dei banchi portato su lr10. Quindi **ogni "volte Verilator" di questo foglio è una stima.**
- **Mai provato:** un banco che risponde a ogni ciclo sulla FPGA vera, o con lr10. Nel modello del motore ha girato solo con chip piccoli (`lab/rtl-fpga/cocotb-k0/`).
- **NON verificato:** che la risposta di quei 96 piloti, messa davvero nella FPGA, funzioni. Lo abbiamo provato, nel modello, solo per gli agenti di `../uvm-attach/`. Gli altri vanno riscritti come circuito.
- **I voti sono letture, non misure.** Quanto sbagliano è in §2.
- **Il campione non è il mercato:** i banchi li ho scelti io, e tre repository (VeeR EL2, Tenstorrent, OpenTitan) hanno 103 piloti su 197.

## 1. Quanti dipendono dal ciclo prima
| | Piloti | Dipendono | Solo il passo (aspettano un ready o un ack) | Anche il contenuto (un indirizzo, un comando) |
| --- | --- | --- | --- | --- |
| UVM | 81 | **53 (65%)** | 30 | 23 |
| cocotb | 116 | **70 (60%)** | 38 | 32 |
| Insieme | 197 | **123 (62%)** | 68 | 55 |

- **Tutti e 16 i repository ne hanno almeno uno.**
- **25 dei 123 rispondono nello stesso ciclo** (un ready che dipende dal valid di adesso, un clock fatto dal chip). Dal computer il motore non li può servire in un viaggio solo: non sono nel conto di §3. Nella FPGA diventano logica come quella del chip.
- **A parte:** 508 funzioni cocotb scrivono i segnali da sole, senza un pilota (163 sono in cocotb stesso). Non le ho votate. Anche i piloti scritti dentro i file di test sono fuori, per regola.

## 2. I pacchetti bastano?
| | UVM | cocotb | Insieme |
| --- | --- | --- | --- |
| **Sì:** regola fissa, i valori si sanno prima | 30 | 37 | **67** |
| **Sì, con una memoria** accanto al chip | 13 | 16 | **29** |
| **Il chip si ferma** a ogni operazione: decide il software | 8 | 13 | **21** |
| **No:** decide a ogni ciclo, o entra nel chip con un `force` | 2 | 4 | **6** |

- **I 33 da guardare con il cliente** sono dentro i 67 "sì". Il pilota da solo non dice se il test usa quel valore: è la differenza fra 78% e 51%.
- **Chi si ferma:** soprattutto i modelli PCIe, I3C, SDIO, UCIe e i debug via JTAG.
- **I 6 "no":** due di OpenTitan che spiano e cambiano segnali dentro la ROM; quattro di Tenstorrent, due che forzano dentro il chip e due che muovono i fili a mano. Altri tre piloti usano un `force` ma non guardano il chip, quindi non sono fra i 123.

**Quanto sbagliano i voti.** Tre riletture alla cieca, 24 piloti ogni volta, sempre diversi. Dopo ognuna ho corretto; ogni riga dice lo scarto prima delle correzioni.

| Rilettura | "Dipende o no" diverso | Fra chi dipende per tutti e due, "bastano o no" diverso | Un voto qualsiasi su "bastano" diverso |
| --- | --- | --- | --- |
| Prima | 3 su 24 | 2 | 8 su 24 |
| Seconda | 2 su 24 | 4 | 7 su 24 |
| Terza, con le regole finali | **1 su 24** | **2** | 4 su 24 |

Il limite scritto nel piano era 10%. La terza lo rispetta su quanto il pilota guarda (2 su 24, 8%), non sul voto preciso dei pacchetti (4 su 24, 17%). Per questo si scrive "circa 6 su 10", e per i pacchetti un intervallo. Prima della terza, i revisori avevano trovato cinque piloti contati per errore, tutti di librerie cocotb: gli sbagli vanno nei due versi.

## 3. La velocità con questi banchi
lr10 su 8 FPGA, i 30 programmi con lo scambio previsto, valore di mezzo. Volte Verilator, tutte STIMATE.

| Dove sta la risposta | Tempo del banco per ciclo | A 250 MHz | A 229,9 MHz |
| --- | --- | --- | --- |
| **Nel computer, a ogni ciclo** (5.121 cicli; da 4.646 a 5.570) | non contato | **2,4×** (da 2,2 a 2,7) | 2,2× |
| | UVM corretto, 17,1 µs | **1,8×** | 1,7× |
| | cocotb, circa 36 µs | 1,5× | 1,5× |
| | UVM di oggi, 56,9 µs | 1,4× | 1,4× |
| **Nella FPGA**, programma con corsia (2.064 cicli) | pacchetti, 1,29-2,29 µs | **5,0-5,4×** | 4,6-5,0× |
| | lo stesso, motore più lento del 15% | 4,4-4,8× | 4,2-4,4× |
| **Nella FPGA**, senza corsia (2.228 cicli) | pacchetti, 1,29-2,29 µs | **4,7-5,0×** | 4,4-4,7× |
| | lo stesso, motore più lento del 15% | 4,2-4,5× | 3,9-4,1× |

- **Da dove viene il tempo dei banchi.** 17,1 e 56,9 µs sono MISURATI sul 5×5 con 22 agenti (`../uvm-packets/RISULTATI.md` §4), 36 su PicoRV32 (`lab/rtl-fpga/cocotb-k0/RISULTATI.md`), 1,29 sul 5×5 con i pacchetti (`../uvm-attach/RISULTATI.md` §5). 2,29 è 1,29 riportato alla macchina delle altre misure: è un conto. Le macchine sono diverse, e su lr10 sono tutte stime.
- **Il tempo del banco conta da tutte e due le parti,** anche in Verilator. Con lo scambio lento (2.700 cicli) il 2,4× diventa 1,9×.
- **Il 15%** è la vecchia stima di `../uvm-packets/` per la logica dei pacchetti. Non è misurato.
- **Il 2,5× di `CONTROLLO-26-12.md`** usava circa 5.050 cicli; il valore di mezzo dei 30 programmi è 5.121. È lo stesso conto.
- **Il banco stesso è un tetto.** Con 17,1 µs per ciclo anche un motore che non ci mette niente si ferma a 3,9×; con 36 µs a 2,4×; con 56,9 µs a 1,9×. Lì non è il motore che manca.

## 4. Come alzarla, dalla strada più forte
1. **Mettere la risposta nella FPGA, come i pacchetti.** Toglie i due viaggi e quasi tutto il tempo del banco: da 1,8× a 4,2-5,4×.
2. **Fermarsi di rado.** Se il computer risponde solo ogni tanto e il resto lo fa la FPGA, la perdita cala in fretta (17,1 µs di banco a ogni risposta, più i pacchetti a ogni ciclo, 250 MHz, senza il 15%):

   | Una risposta del computer ogni | 1 ciclo | 2 | 5 | 10 | 20 | 100 |
   | --- | --- | --- | --- | --- | --- | --- |
   | Volte Verilator | 1,7-1,8 | 2,4-2,5 | 3,3-3,5 | **3,9-4,1** | 4,3-4,5 | 4,6-5,0 |

   Quindi anche i piloti "si ferma" vanno bene, se fra una fermata e l'altra passano almeno 10-20 cicli, contando tutti i piloti del banco insieme. Vale per 16 dei 21: gli altri 5 rispondono nello stesso ciclo.
3. **Leggere senza campanello:** al massimo 288 cicli in meno (il tempo MISURATO di una lettura) o 533 (STIMATI). Da 2,4× a 2,6-2,7× senza contare il banco; contandolo resta a 1,8-1,9×. Tocca il circuito dello scambio, dell'altro account: qui c'è solo il conto.
4. **Uscite prima e ingressi dopo, nel compilatore.** Se fra l'ultima uscita e il primo ingresso si tolgono 500 cicli, da 2,4× a 2,7×; con il campanello tolto, 2,9-3,1×. Quanto si può togliere davvero non lo dice nessuna misura.

**Il limite delle strade 3 e 4.** Due viaggi da 1.919 cicli, senza un solo calcolo, sono 3,3×; tolto il campanello, 3,5-3,8×. Per 4× servono al massimo 3.131 cicli, per 5,5× 2.277.

## 5. Che cosa ne segue
- **La strada è portare la risposta accanto al chip.** Per i banchi che non si possono portare, la stima da dire oggi, al clock più alto visto, è 1,4-1,7×.
- **Proposta, da decidere con gstack:** quando si scriverà il guscio dei pacchetti, le prime risposte da mettere dentro sono quelle che tornano in più banchi: ready/valid, AXI e AXI-Lite con memoria, APB e AHB.
- **Da chiedere al primo cliente:** "Quali vostri piloti guardano il chip, e in quali il test sceglie l'operazione dopo da un valore letto?" È la risposta che questo studio non può dare.

## 6. Revisione
Rapporti in `gstack/`. Ogni rilievo provato è stato corretto.

| Giro | Chi | Critici | Alti | Medi | Bassi |
| --- | --- | --- | --- | --- | --- |
| Piano | gstack `plan-eng-review` | 0 | 3 | 5 | 1 |
| 1 | gstack `review` | 0 | 2 | 5 | 8 |
| 1 | il suo secondo lettore (cross-cutting) | 0 | 0 | 2 | 4 |
| 1 | revisore esterno | 0 | 1 | 5 | 5 |
