# Rilettura di COSTO-CLIENTE.md, giro 4 (24/12/2026)

**Esito: NON PULITO. 0 CRITICO, 1 ALTO, 1 MEDIO, 2 BASSO.**
I quattro rilievi del giro 12 sono corretti e tutti i numeri tornano. Resta un ALTO dello stesso tipo del giro 12, ora sul chip medio: "non l'abbiamo stimato" non è vero. Il 4× sul chip grande non cambia.

## Cosa ha verificato / cosa NON ha verificato
- **Programmi:** `customer_cost.py` e `.awk` rifatti; uscite uguali fra loro e ai due file salvati (`cmp`).
- **Testo:** i numeri di §1, §2, §4, §5 e §6 che vengono dai programmi, confrontati a occhio con `customer_cost.txt`: coincidono, arrotondamenti compresi.
- **Frasi "non misurato / non stimato / non trovato":** cercate nel ramo e al commit `1060073e`. Sugli altri rami remoti ho cercato solo file in più che nominano VCS, Xcelium o Questa: fra i nomi usciti (al più 10 per ramo) nessuno riguarda i simulatori; i file non li ho aperti.
- **NON verificato:** le fonti web non le ho riaperte.

## Rilievi del giro 12
| Rilievo | Esito |
| --- | --- |
| 1 ALTO, velocità sul chip piccolo | corretto: 0,4-1,9× nel §1, avviso nella tabella, riga in cima, §5. La frase nuova sul medio apre il rilievo 1 |
| 2 BASSO, "vale per" | corretto: "chip grande su 8 FPGA" |
| 3 BASSO, fonte dei 144 s | corretto: citati i due file |
| 4 BASSO, frase del piano | corretto: ultima riga del §9 |

## Rilievi

### 1. ALTO. "Quanto andiamo veloci su un chip che riempie quasi una FPGA non l'abbiamo stimato" è falso
- **Testo:** §1, "Medio: da misurare"; in cima, "NON misurato: la nostra velocità sui chip medi in una FPGA sola (sui piccoli c'è solo una stima)". La tabella dà al medio 53 $ invece di 124 a 4×, senza avviso.
- **Prova:** `../../riporti-corsia/RIMISURA.md` §2, un file che il §1 cita già per il piccolo, dà per il Rocket a 6 core **1.851 cicli, 7,404 µs, STIMATO**: 135 kHz. Usa 256 core in una FPGA, contro i 266-331 per FPGA previsti per lr10. Senza corsia i cicli sono 3.889, cioè 64 kHz.
- Lo stesso chip (`BigRocket3x3`, riga lr3) ha il miglior Verilator in `lab/rtl-fpga/dati/parendi_tab3.csv`: 33,9 kHz su Intel, 60,9 su AMD (RIPORTATO). Conto mio, con la formula `bench` di `customer_cost.py`, pacchetti da 4 volte e viaggio da 2,5 µs a 0:

| Programma | Contro | Motore da solo | Banco al 20% | Banco al 50% |
| --- | --- | --- | --- | --- |
| Senza corsia | Intel | 1,90× | 1,58-1,80× | 1,45-1,61× |
| Senza corsia | AMD | 1,06× | 0,91-1,05× | 0,93-1,04× |
| Con la corsia | Intel | 3,99× | 2,67-3,39× | 2,13-2,50× |
| Con la corsia | AMD | 2,22× | 1,60-2,07× | 1,46-1,78× |

- La soglia del medio è 2,06×. Con il banco, senza corsia non ci si arriva mai; con la corsia ci si arriva contro Intel e non, o al limite, contro AMD. Il 4× della tabella, banco compreso, non lo dà nessun caso.
- **Un dato a favore:** Gemmini 16 × 16 con Rocket sta in una FPGA con 160 core e 3.368 cicli (`../../gemmini/RISULTATI-GEMMINI.md`, L6), cioè 74 kHz a 250 MHz. In GEM Verilator a 8 thread fa 9,6-10,6 kHz su un Gemmini (`lab/rtl-fpga/mercato/dati/velocita-commerciale-verilator.csv`): circa 7×. Non ho verificato che la configurazione sia la stessa, e la CPU è vecchia.
- **Limiti:** velocità su FPGA non misurate, macchine di Verilator diverse, clock 250 MHz supposto. La conclusione "da misurare" resta giusta: il medio non va chiuso.
- **Correzione:** nel §1: "**Medio: da misurare.** L'unica stima su un chip con un Verilator di confronto è il Rocket a 6 core (256 core in una FPGA): motore da solo 1,1-1,9× senza corsia, 2,2-4,0× con la corsia, secondo la CPU di Verilator; con il banco al 20%, 0,9-1,8× e 1,6-3,4×. La soglia è 2,1×: dipende dalla corsia, che sul motore non c'è ancora." Nella tabella, accanto al medio: "4× non stimato raggiungibile sul Rocket a 6 core". Allineare la riga in cima.

### 2. MEDIO. "Piccolo: non si vende" dice più di quanto è provato
- **Testo:** §1, "Piccolo: non si vende", e poche righe dopo "Contro un simulatore a pagamento non è stimato". Il §9 ripete "quindi non si vende". Non sta nella "Proposta, la decide Mirco".
- **Prova:** la stima 0,4-1,9× è solo contro Verilator. Contro un simulatore a pagamento le fonti di `../../mercato/MERCATO.md` §4 sui Rocket vanno in direzioni opposte: GEM (1,09-2,44 volte Verilator) ci darebbe 0,2-1,7×, sotto la soglia di 2,4×; ESSENT (0,095-0,92) da 0,5 a circa 20×. Il §3 dice che nessuna vale finché non si misura. Scegliere il cliente è una decisione di Mirco (`CLAUDE.md`, Autorizzazione, punto 3).
- **Correzione:** "Piccolo: contro Verilator oggi non conviene. Contro un simulatore a pagamento non si sa. Proposta: non partire da qui." Stesso cambio nel §9.

### 3. BASSO. "7,8× (stima di oggi, bassa)" non dice la sua condizione
- **Prova:** `../../tabella-di-marcia/SINTESI.md` r. 8: 7,8-10,5 vale se passa la revisione il programma che manda i dati prima; "senza: 5,2-6,9 volte". `../../PIANO-v4.md` r. 87 dice ancora 4,9-8,6×. A 5,2× il banco al 20% dà 3,82-4,17×: a cavallo dei 4×.
- **Correzione:** sotto la tabella del §5: "Senza l'invio anticipato dei dati la stima è 5,2-6,9×."

### 4. BASSO. Nell'inventario manca un bando già nel repository
- **Prova:** `studi/prezzi/PREZZI.md` §2.2: 6 licenze Synopsys, fra cui simulazione e debug, per 4,5 milioni di yuan in tutto (Sina, 24/12/2021). Il §3 elenca i bandi e dice di aver cercato in Cina, ma non lo riporta. Non dà il prezzo di una licenza, quindi la frase "nessuno mostra il prezzo" resta vera. La media, 750.000 yuan a licenza, è molto sopra i 2,40 $/h, ma la durata e il contenuto non sono detti.
- **Correzione:** una riga nel §3 con "Vale? no: prodotti diversi insieme, durata non detta".
