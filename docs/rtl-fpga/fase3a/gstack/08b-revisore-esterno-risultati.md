# Revisore esterno: `lab/rtl-fpga/fase3a/RISULTATI.md` (corsa f2.6xlarge del 21/12/2026)

- Commit letto: `36aca047` (ramo `claude/agenti`).
- Conteggio dei rilievi provati: **CRITICO 0, ALTO 0, MEDIO 2, BASSO 3**. Aperti: 5.
- Giudizio: **PULITO** (zero CRITICI e zero ALTI provati). I due MEDI vanno corretti o motivati per scritto.

Revisore indipendente: ho ricevuto i file e la domanda, non le conclusioni di chi ha scritto il file. Non ho letto
`docs/rtl-fpga/fase3a/gstack/`. Prove solo in `/tmp/ris-esterno/` (`mio_conto.py`, `barr.c`). Nessun file del repository
modificato tranne questo.

## Come ho controllato

1. Righe grezze: `corsa-21-12.txt` ha 49 righe `FNX|` (`grep -c '^FNX|'` = 49) e sono le stesse incollate da Mirco nel
   progetto (confronto riga per riga con il testo della corsa).
2. Conto rifatto da capo in un modo mio (`/tmp/ris-esterno/mio_conto.py`): legge le righe con espressioni regolari,
   **ricalcola le bande dai cicli** (2.097.152 B / (cicli × 4 ns)) invece di usare il campo `GB/s`, ricalcola i byte
   per ciclo dalle parole per coppia di `a2-contatori-k96.txt` con l'arrotondamento a blocchi da 64 B, e i margini con
   `periodo = 1e6 / 27.810 Hz` di `fase2/numeri/dati.txt`. Lanciati anche `otto.py` e `otto.awk` (codice 0, stessi
   numeri di `RISULTATI.md`).
3. Orologio: controllato che `clk_main_a0` sia a 250 MHz (fonte e misura, sotto).
4. Codice: `misura.c` (M3/M4 r. 226-254, M8 r. 353-374), `sulla_macchina.sh`, `raccogli.sh`, `tetto.sh`, `costo.py`,
   `cl_tst.sv` (timer r. 674-678 e 1031-1035) e `cl_pcim_mstr.sv` di AWS al commit `c0671419`.

## Confermati

| Cosa | Prova |
| --- | --- |
| M1 288 cicli = 1,152 µs, p99 291 = 1,164; 4 KB 416 = 1,664 µs | righe `M1|beat=1` e `beat=64`; × 4 ns |
| M2 343 = 1,372 µs, p99 404 = 1,616; 4 KB 614 = 2,456 µs | righe `M2|beat=1` e `beat=64` |
| L_w = (343 − 288 − 3) × 4 = 208 ns | `taratura.txt`: b(1) = 3 |
| M3 12,60 GB/s (32 in volo, cresce); 2,46 con 1; 9,74 con 4; fisso e cresce entro 0,10 | dai cicli: 2.097.152 / (41.625 × 4) = 12,5955; 9,74 − 9,64 = 0,10 |
| M4 14,31 GB/s, i due indirizzi uguali | 2.097.152 / (36.644 × 4) = 14,3076; 36.643 cicli l'altro |
| M5 1,61 µs; M6 1,92 / 3,26 µs, 4.096 / 3.260 = 1,256 GB/s; OCL 0,97 µs; massimo 601.663.707 ns = 0,60 s | righe M5, M6 |
| M7 26,36 / 26,09 µs a 64 B; 32,88 / 36,06 a 64 KB; 140,7 / 150,64 a 1 MiB; 65.536 / 32.880 = 1,99 GB/s | righe M7 |
| M8 22.801 ns, 8 thread fissati sui vCPU 0-7 (`id % 24`) | riga M8; `misura.c` r. 358 |
| 1 ciclo = 4 ns | `hdk/docs/AWS_Shell_Interface_Specification.md` r. 199 ("Shell provides 250MHz clk_main_a0"); `cl_pcim_mstr` ha `.aclk(clk_main_a0)`; e dalla corsa: ns_host di M3 contro i cicli, righe 1 e 3 (fisso): (857.582 − 171.830) / (213.257 − 41.641) = **3,996 ns per ciclo** |
| Contatore della shell 32.768 = 512 × 64: conta a 64 B | 2.097.152 / 64 = 32.768 |
| Scrittore più carico: FPGA 3, 2.544 + 2.539 + 2.539 + 2.543 + 2.539 + 2.545 + 2.539 = 17.788 parole > 34.865 / 2 = 17.432,5; W_max = 7 × 80 × 64 = 35.840 B | `a2-contatori-k96.txt`; stesso traffico (34.865 parole, coppia (3,6) 2.545) in `t8-64core-k80-sposta.txt` e `t8-64core-k96-sposta.txt` |
| R_min = 34.865 × 2 / 8 = 8.716 B (è un limite basso valido: il lettore più carico legge almeno la media); R_max = 7 × 5.120 = 35.840 B | conto |
| PCIM diretto: scrittura 208 + 35.840 / 14,31 = 2.712,5 ns; lettura 1.152 + 8.716 / 12,60 = 1.844 e 1.152 + 35.840 / 12,60 = 3.996 ns; t_x = 5.709 ns e (2.712,5 + 2.304 + 3.996) × 1,5 + 404 = 13.923 ns | `mio_conto.py`: 5,709-13,926 µs (con le bande dai cicli); `otto.py` e `otto.awk`: 5,71-13,92 |
| Con l'host: BAR4 33,85-55,84 µs; XDMA 57,65-71,66 µs | `mio_conto.py` = `otto.py` = `otto.awk` |
| Margini: k96 250 MHz 1,07-1,47, 375 MHz 1,61-2,21; k80 250 MHz 0,91-1,24, 375 MHz 1,36-1,86; t_x per margine 1 a k80/250 MHz = 35,958 − 6.084 / 250 = 11,62 µs; 13,92 − 11,62 = 2,30 | `mio_conto.py` (0,905-1,243 ecc.) |
| La formula del margine è quella della fase 2 | con t_x = 2 e 10 µs a 250 MHz rida 1,40 / 1,65 e 1,07 / 1,26, i numeri di `docs/rtl-fpga/fase2/RISULTATI-fase2.md` r. 32 |
| Budget 14,68 µs RIPORTATO | `docs/rtl-fpga/PIANO-v3.md` r. 57 (35,96 − 21,28) |
| Costo di 25 min con disco da 120 GB: 0,833 $ = 0,94 € con IVA | `mio_conto.py`, prezzi di `costo.py` |
| R6: nessun avviso su 0x14 | `misura.c` r. 401 stampa `FNX|AVVISO|0x14 ...` se diverso da 31; nessuna riga AVVISO nella corsa |
| Etichette: M1-M9 MISURATO, b(1) MISURATO sul modello, byte per ciclo e budget RIPORTATO, k, Δ_s e t_x(8) STIMATO, costo STIMATO | giuste rispetto alla provenienza di ogni numero |

## Errori provati

### MEDIO 1. "La barriera dell'host da 22,8 µs (M8) lo esclude da sola" (riga 73-74; anche r. 52 "dominato dalla barriera M8")

M8 misura `pthread_barrier_wait` (`misura.c` r. 360), che in glibc fa dormire i thread con un futex: il numero è il
costo di quella barriera, non il costo di mettere d'accordo 8 thread. Prova su questa macchina
(`/tmp/ris-esterno/barr.c`, 4 thread fissati, 100.000 barriere, 3 corse):

```
thread=4 pthread_barrier ns_per_barriera=25299 / 26148 / 29708
thread=4 barriera_attiva ns_per_barriera=752 / 663 / 899
```

Con una barriera ad attesa attiva il costo scende di circa 30-40 volte (su questa macchina, Intel, 4 thread; sulla F2
non è misurato). Rifatto il modo con l'host con una barriera da 1 µs al posto di 22,8 (`mio_conto.py`):
**BAR4 da 12,05 a 34,04 µs**. Il caso leggero (12,05) sta sotto i t_x che danno margine 1: 15,42 µs (k96, 250 MHz),
19,73 (k80, 375), 22,27 (k96, 375). Quindi la frase "il modo con l'host non sta nel ciclo" e "M8 lo esclude da sola"
non è mostrata dai dati: dipende da come è scritta la barriera. La scelta del PCIM diretto non cambia (il PCIM diretto
resta più veloce in tutto l'intervallo), per questo MEDIO e non ALTO; ma il modo con l'host è un'alternativa della
catena e non va chiusa con questo numero.

Correzione: scrivere che M8 è `pthread_barrier` (con futex) e che una barriera ad attesa attiva non è misurata; il modo
con l'host via BAR4 con una barriera veloce sarebbe circa 12-34 µs (STIMATO), escluso nel caso pesante ma non nel
leggero. Oppure misurare una barriera ad attesa attiva alla prossima corsa (costo nullo da aggiungere a `misura.c`).

### MEDIO 2. "il valore stimato sta fra i due (5,7 nel caso leggero, 13,9 nel pesante)" (riga 59-60)

I due punti della fase 2 sono 2 e 10 µs (`RISULTATI-fase2.md` r. 27 e 32). 13,9 > 10: il caso pesante sta **sopra** il
punto pessimista della fase 2. Conseguenza: con t_x = 10 µs tutti i margini della fase 2 a 250 MHz erano sopra 1
(1,07-1,26), con 13,92 µs k80 a 250 MHz scende a 0,91. La tabella subito sotto lo mostra, ma la frase lo nasconde.

Correzione: "il caso leggero (5,7) sta fra i due; il caso pesante (13,9) supera di 3,9 µs il punto pessimista di
10 µs della fase 2".

### BASSO 1. "tutte e quattro le chiamate di misura con `errori=0`" (riga 9)

Le chiamate sono tre: `grep -c INIZIO_MISURA risultati/corsa-21-12.txt` = 3 (M8+M6; M5+M1-M4; M7), come in
`sulla_macchina.sh` r. 97, 98, 117 e nel commento di `misura.c` r. 402 ("sulla_macchina.sh fa tre chiamate").
Correzione: "tutte e tre".

### BASSO 2. "ogni latenza è la mediana di 10.000 campioni (M5, M6: 2.000) e p99 è vicino a p50" (riga 17-18)

M6 a 4 KB ha `n=200`, non 2.000; e per M6 p99 non è vicino a p50: 3.330 / 1.920 = 1,73 (64 B) e 7.060 / 3.260 = 2,17
(4 KB). M2 a 1 beat: 404 / 343 = 1,18. Vero per M1 (291 / 288). Correzione: dire per quali misure vale (M1, M5, M7) e
dare i rapporti per M2 e M6; M6 a 4 KB: 200 campioni.

### BASSO 3. "la differenza è l'attesa di `raccogli.sh`, che è stata più corta del previsto" (riga 30-31)

`costo.py` r. 12-14: i 60 min tipici sono avvio 5 + strumenti e driver 15 + immagine 2 + misure 10 + attesa 28.
Con i numeri del file stesso: avvio 1 min, lavoro sulla macchina 1-2 min (`FINE|1min` è il minuto intero, cioè fra 60
e 119 s), attesa circa 25 − 3 = 22 min. La differenza di 35 min viene per circa 29 min dal lavoro (32 previsti, 2-3
veri) e per circa 6 min dall'attesa. Correzione: "la differenza è soprattutto il lavoro sulla macchina, 2-3 min invece
dei 32 previsti".

## Aperti (senza prova sufficiente)

1. **Durata pagata.** `fine()` in `sulla_macchina.sh` fa `shutdown -h +15` dopo `FNX|FINE`; `FINE` è al più alle
   15:13:26 (INIZIO 15:11:27, `1min`), quindi lo spegnimento da sola era al più verso le 15:28:30. Se `raccogli.sh` è
   girato alle 15:35 come scritto, la macchina era già in spegnimento (lo stato `shutting-down` stampato è compatibile
   con le due cose) e la fattura conterebbe circa 18 min (0,67 €) invece di 25 (0,94 €). Non si può decidere senza la
   fattura o l'ora di `raccogli.sh`; la stima del file è comunque per eccesso. Anche "terminata da `raccogli.sh`" può
   essere "spenta da sola, terminazione confermata da `raccogli.sh`".
2. **L_w è la conferma locale della shell, non l'arrivo in memoria host.** Nel modo PCIM diretto la bandierina diventa
   visibile dopo il viaggio di sola andata della scrittura, che non è misurato. Con α = 0 (attesa fra 1 e 2 letture
   intere) il conto probabilmente lo copre (la richiesta di lettura fa la stessa strada), ma non è provato. Da scrivere
   come ipotesi.
3. **"un massimo isolato di 0,6 s"**: dai dati si sa solo che p99 = 3,33 µs (al più 20 campioni sopra); che sia uno
   solo non è nelle righe.
4. **Δ_s = 2 × 202 ns (AnandTech)**: non ho riletto la fonte; è RIPORTATO dal piano.
5. **Byte per coppia della FPGA 3 per k 80**: la ripartizione per coppia è letta dal file k 96 (`a2-contatori-k96.txt`,
   spostamento no); per k 80 coincidono il totale (34.865) e la coppia più carica (2.545), non ho una riga per coppia a
   k 80. Il margine k 80 usa quindi un W_max non riletto a k 80 (molto probabilmente uguale: stessa divisione).

## Risposta alle quattro domande

- Numeri contro le righe grezze: **giusti** (tutti quelli della tabella, salvo i due dettagli di BASSO 2).
- Conti: **giusti**, rifatti in un modo mio (bande dai cicli, byte dalle parole per coppia): 5,709-13,926 µs contro
  5,71-13,92; margini uguali al centesimo.
- Etichette: **giuste**.
- Conclusioni: dicono più dei dati in due punti (MEDIO 1: esclusione del modo con l'host per M8; MEDIO 2: "fra i due").
  La conclusione principale (PCIM diretto 5,7-13,9 µs STIMATO, sotto il budget di 14,68 µs, margine sopra 1 tranne
  k 80 a 250 MHz nel caso pesante) è sostenuta dai dati.
