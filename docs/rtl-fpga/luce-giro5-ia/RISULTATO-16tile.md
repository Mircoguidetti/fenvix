# Luce, giro 5 bis: i lotti SIMD sul chip a 16 tile (19/12/2026)

Richiesta: Mirco, 19/12 12:38 UTC, "Si va bene" alla proposta del punto 1 di `RISULTATO.md` §6 (16 tile, ognuno Rocket
+ Gemmini 16×16). Costo: 0 €. Tutto in `lab/rtl-fpga/luce-giro5-ia/`; nessun file del motore, del compilatore,
dell'interprete, del giro 4 o di altre fasi cambiato.

**Cosa vendiamo e a chi** (`PIANO-v4.md`): ore di simulazione RTL più veloci di Verilator, dentro la CI, a startup di
chip che usano Verilator. Qui non ci sono numeri di mercato.

Etichette: MISURATO (oggi, da noi), STIMATO (calcolo o modello nostro), RIPORTATO (fonte terza o altro file del repo).

## Cosa ha verificato / cosa NON ha verificato

- **MISURATO:** chip a 16 tile generato; programma giusto su 16 hart su 16 in Verilator; lotti uguali all'interprete
  (§2); velocità di lotti e Verilator sullo stesso core, con B = 8 e B = 4, 8 e 16 corsie; banda della memoria di un
  core secondo la grandezza dei dati; ricetta di compilazione di Verilator provata anche sugli 8 tile; 8 tile con 32
  corsie e 4 tile con 64 (stesso chip, più stato); larghezze delle parole toccate e operandi di larghezza diversa;
  quota del chip nei tile uguali (108.279 operazioni per tile a 4, 8 e 16 tile, `risultati/quota-tile-*.txt`).
- **RIPORTATO (revisore esterno del giro 4, programma non nel repo):** i 16 tile sono uguali anche nella struttura;
  bastano 2 pezzi di tile per ciclo. Da rifare nel passo (a) del piano A.
- **STIMATO:** la causa (dati per ciclo dei lotti più grandi della parte di cache che la macchina ci lascia, §4): è un
  calcolo da `size`, NT e dalla curva della banda, non una misura delle mancate letture (`perf` non c'è).
- **NON verificato:** un server diverso (cache più grande o più piccola); 4 core occupati a 16 tile; la causa con un
  contatore della CPU (`perf` non c'è); quanto codice resta con il codice dei tile condiviso e quanto cresce con le parole
  strette (piani A e B, non ancora scritti).

## 1. Risposta breve

**No, a 16 tile il vantaggio non sale più, anzi scende: a macchina libera i lotti fanno 0,81-0,96× Verilator con 16
corsie (mediana 0,90) e 0,89-1,27× con 8 corsie (mediana 1,00); in tutte le corse di oggi 0,73-1,86× (MISURATO).
Gli 8 tile, rimisurati subito dopo, restano a 1,70-1,98×.** I lotti restano giusti: uguali all'interprete su tutte le
198.444 parole di registro dopo 40.011 cicli. Verilator varia poco dentro ogni serie di corse (al massimo 13%,
464-621 cicli/s in tutto); i lotti fino a 2,3 volte (477-1.114 nella stessa serie).

La causa più probabile (STIMATO, §4): a 16 tile i lotti fanno girare a ogni ciclo tutti i 45,3 MB del loro codice (8
tile: 22,8 MB) e toccano 80 MB di stato con 16 corsie (8 tile: 40 MB). Le misure su più corsie dicono che pesano tutti
e due, ma a 16 tile pesa soprattutto il codice: con lo stesso stato (40 MB) gli 8 tile fanno 2,0× e i 16 tile, con il
doppio del codice, 1,0×; con lo stesso codice dei 16 tile, dimezzare lo stato porta solo da 0,90 a 1,00 (velocità
MISURATE, lettura STIMATO, tabella in §4). Verilator a 16 tile ha 29,9 MB di codice. Perché i lotti cambiano tanto da corsa a corsa e Verilator
no: probabilmente le altre macchine virtuali che usano la stessa L3 spostano la soglia da un momento all'altro
(STIMATO, non misurato: da qui non si vedono le altre macchine).

**Conseguenza da dire chiara:** il vantaggio dei lotti dipende da quanto codice e stato entrano nella cache. Su un
server con meno L3 per core il calo arriva prima, anche a 8 tile (STIMATO, non misurato).

**Soluzione (§5): scrivere il codice dei tile uguali una volta sola.** Il 95,71% delle operazioni del chip sta in 16
copie uguali del tile (108.279 operazioni ciascuna; MISURATO, `risultati/quota-tile-16g16.txt`, con lo script già nel
repo per la stessa idea, `n4-memoria/quota_ripetuta.py`). Con un solo codice per tutti i tile, il codice per ciclo
scende da 45,3 a circa 4,7-5,3 MB (STIMATO, §5). Insieme, in un secondo
momento, le parole strette (lo stato da 80 a 18 MB). Stima 5 giorni per il codice condiviso, 3 per le parole strette (STIMATO, §5).

## 2. Chip e correttezza (MISURATO)

- Configurazione `FnxNGemmini16ProvaConfig(16)` (`Fnx16Gemmini16ProvaConfig`, `scala/FnxGemminiGrande.scala`).
  Generazione 45 s, 8,6 GB di memoria (`risultati/generazione.txt`); FIRRTL 615 MB, compresso in
  `generati/16g16.fir.xz` (3,9 MB, `SHA256SUMS`); FNX-IR 1.810.088 nodi (`grep -c '^%' chip.fnx`), sha in
  `fnx-sha256.txt`; NT = 2.032.069 parole per corsia (`lotti.h`).
- Programma (`programma/main_multi.c`) in Verilator: 16 hart su 16 con il valore giusto 0x6dbde01e, finito entro il
  ciclo 28.000 (`risultati/16g16-programma-verilator.txt`).
- Lotti contro interprete della fase 1, corsia 1, tutte le parole di registro, dopo 40.011 cicli (programma finito):
  198.444 parole uguali, 0 diverse, ESITO UGUALI (4.809 s) (`risultati/16g16-interprete-corsia1-40000.txt`); nel dump
  dei lotti tutti i 16 hart hanno `reg_wfi` = 1, cioè sono fermi dopo `main` (`risultati/fine-programma-wfi.txt`).
- Lotti B = 4 contro B = 8: stesse impronte dei registri su tutte le 16 corsie dopo 211 cicli
  (`risultati/b4-impronte-uguali-b8.txt`).

## 3. Compilazione di Verilator: la ricetta del giro 5 non entra in 15 GB (MISURATO, `risultati/compila-16g16.txt`)

g++ `-O3` di un file di Verilator (6,4 MB) ha superato 13,6-14 GB ed è stato fermato: contiene una sola funzione di
circa 49.000 righe di asserzioni del convertitore TileLink → AXI4. Prove fatte e scartate:

| Prova | Risultato | Perché scartata |
| --- | --- | --- |
| `-O3` come agli 8 tile | oltre 13,6 GB, uscita 2 | non entra in memoria |
| `--output-split-cfuncs 5000` e 1000 | il file delle asserzioni resta oltre 13,9 GB | la funzione non si divide |
| `--no-assert` | il codice scende a 0,29 MB | Verilator toglie quasi tutto il chip: confronto falso |
| `-O2` sul solo file delle asserzioni | 13,1 GB nella prima divisione, oltre 13,9 GB nella seconda | non affidabile |
| `-O3` o `-Os` su tutto il resto | molti file da più di 15-20 minuti ciascuno | decine di ore |

Ricetta usata (`vl_grande.sh`): `--output-split-cfuncs 1000`; il file delle asserzioni con `-O1` da solo (1,8 GB, 58 s);
i file "Slow" (inizio) `-O1`; tutto il resto `-O3 -march=native`. 571 s reali, codice 29,9 MB.

**Taratura sugli 8 tile** (`misura-8g16-taratura-vl.txt` e `-vl3.txt`): con questa ricetta Verilator a 8 tile va come o
un po' più veloce di prima (1.122-1.241 contro 1.040-1.165 cicli/s). La ricetta quindi non svantaggia Verilator.

## 4. Velocità (MISURATO) e causa (STIMATO)

Tutte sul core 2, corse alternate, 16 corsie (salvo dove scritto). Codice: Verilator 29,9 MB, lotti B = 8 45,3 MB,
B = 4 39,6 MB.

| File | Condizioni | Verilator (cicli/s) | Lotti (cicli × test / s) | Lotti / Verilator |
| --- | --- | --- | --- | --- |
| `misura-16g16.txt` | B = 8, 4.000 cicli | 594-621 | 742-895 | 1,24-1,45 |
| `corsie-16g16.txt` | B = 8, 8 corsie / 16 corsie, 3.000 cicli | 575-600 | 477-1.114 / 438-640 | 0,82-1,86 / 0,76-1,09 |
| `b4-16g16.txt` | B = 8 / B = 4, 2.000 cicli, interprete in corsa su un altro core | 538-599 | 421-612 / 448-523 | 0,73-1,14 / 0,75-0,97 |
| `corsie-16g16-pulita.txt` | B = 8, 8 corsie / 16 corsie, 2.000 cicli, macchina libera (dopo l'interprete) | 464-525 | 415-647 / 420-491 | 0,89-1,27, mediana 1,00 / 0,81-0,96, mediana 0,90 |
| `misura-8g16-controllo-sera.txt` | **controllo: 8 tile** subito dopo, stessa ricetta di Verilator, 3.000 cicli | 1.098-1.191 | 2.013-2.175 | 1,70-1,98 |

Prove sulla memoria:
- **Pagine grandi** (`GLIBC_TUNABLES=glibc.malloc.hugetlb=1`, `risultati/pagine-grandi-16g16.txt`): attive sui dati (417-419 MB
  su 475-477 MB in pagine da 2 MB, letto in kB = KiB da `/proc/PID/smaps_rollup`), nessun guadagno: 374-387 cicli ×
  test / s con, 379-383 senza. Le mancate traduzioni degli indirizzi dei dati non sono la causa; il codice (45,3 MB secondo `size`; la zona
  mappata è 44.248 KiB) resta in pagine da 4 KB: `FilePmdMapped: 0 kB` in `/proc/PID/smaps`
  (`risultati/pagine-grandi-16g16.txt`; visto prima dal revisore esterno del giro 2), quindi per il codice la prova non dice niente.
- **Banda di un core** (`banda/banda.c`, `risultati/banda-memoria.txt`; il programma conta in MiB): 44-51 GB/s fino a
  88 MiB (92 MB), instabile a 96-104 MiB (101-109 MB: 22-48 GB/s), 18-22,5 GB/s da 112 MiB (117 MB) in su.

Calcolo (MISURATO sul codice generato, `analisi/parole_toccate.py`, `risultati/parole-toccate.txt`; MB = 10^6 byte):
delle NT parole di T per corsia il codice di `eval` e `fronte` ne tocca il 20,6-20,8% (le altre sono nodi tenuti in
variabili locali). In più `fronte` scrive e rilegge tutto R, i valori futuri dei registri (una parola per parola di
registro: 50.244, 99.644, 198.444). Con B = 8 ogni parola di un blocco è 64 byte, cioè una riga di cache intera,
quindi lo stato toccato a ogni ciclo con 16 corsie (T + R) è: 4 tile 13,7 + 6,4 MB, 8 tile 27,0 + 12,8 MB, 16 tile
54,2 + 25,4 MB. Con B = 4 i byte sono gli stessi (metà per blocco, il doppio dei blocchi), ma le righe di cache sono
di più: una parola è mezza riga e le parole toccate sono sparse, quindi T tocca 69,1 MB invece di 54,2 (MISURATO sul
codice, ultima riga di `risultati/larghezze.txt`): per questo B = 4 non aiuta. Il codice gira tutto a ogni ciclo,
senza salti, una volta per blocco.

**Quale pesa di più, stato o codice (velocità MISURATE, lettura STIMATO).** Stesso chip con più corsie (cresce solo lo stato, il codice resta
uguale), con `misura_corsie.sh`, `misura_corsie_n.sh` e i comandi scritti nei file:

| Chip e corsie | Stato toccato | Codice lotti | Lotti / Verilator | File |
| --- | --- | --- | --- | --- |
| 4 tile, 16 corsie | 20,1 MB | 11,6 MB | 1,83-1,98 | `corsie64-4g16.txt` |
| 4 tile, 64 corsie | 80,4 MB | 11,6 MB | 1,21-1,42 | `corsie64-4g16.txt` |
| 8 tile, 16 corsie | 39,7 MB | 22,8 MB | 1,76-2,03 (in tutte le serie di oggi 1,68-2,19) | `corsie32-8g16.txt` |
| 8 tile, 32 corsie | 79,4 MB | 22,8 MB | 1,13-1,30 | `corsie32-8g16.txt` |
| 16 tile, 8 corsie | 39,8 MB | 45,3 MB | 0,89-1,27, mediana 1,00 | `corsie-16g16-pulita.txt` |
| 16 tile, 16 corsie | 79,6 MB | 45,3 MB | 0,81-0,96, mediana 0,90 | `corsie-16g16-pulita.txt` |

Lettura (STIMATO dalla tabella; i rapporti di chip diversi hanno ognuno il suo Verilator):
- con poco codice (4 e 8 tile) quadruplicare o raddoppiare lo stato fino a circa 80 MB toglie il 30-37% del vantaggio;
- con lo stesso stato (circa 40 MB) passare da 22,8 a 45,3 MB di codice porta da circa 2,0 a 1,0: **a 16 tile pesa
  soprattutto il codice**;
- con il codice dei 16 tile, dimezzare lo stato porta solo da 0,90 a 1,00.
Il conto "MB totali per ciclo" da solo non ordina i risultati (85 MB danno 1,00, 102 MB 1,13-1,30): lo ha mostrato il
revisore esterno del giro 3. La banda di un core crolla fra 92 e 117 MB solo per letture in fila
(`risultati/banda-memoria.txt`); per il codice e per le parole sparse la soglia non è misurata.

La macchina non è cambiata nel frattempo: gli 8 tile, rimisurati subito dopo i 16, fanno ancora 1,70-1,98×
(`misura-8g16-controllo-sera.txt`).

## 5. Soluzione concreta (a 0 €)

Prima di proporla ho cercato nel repo: l'idea "una tile compilata una volta, copiata N volte" è già scritta per il
compilatore FPGA (`docs/rtl-fpga/aziende-ai/ANALISI.md` I1; `docs/rtl-fpga/n4-memoria/N4-MEMORIA.md` §4, O5, con
`lab/rtl-fpga/n4-memoria/quota_ripetuta.py`), e FoldSim fa lo stesso su FPGA (RIPORTATO in
`docs/rtl-fpga/capacita/CAPACITA.md`). Per i lotti sulla CPU non c'è: qui la uso.

**Dato (MISURATO, `risultati/quota-tile-16g16.txt`):** delle 1.810.088 operazioni del chip a 16 tile, 1.732.464
(95,71%) stanno nei 16 tile uguali, 108.279 per tile; fuori (bus, memoria, avvio) 77.624. Con un solo codice per tutti
i tile il codice per ciclo sarebbe circa 4,29% + 95,71% / 16 = 10,3% di oggi, cioè circa 4,7 MB invece di 45,3
(STIMATO: suppone il codice proporzionale alle operazioni). Con i byte per operazione ricavati dalle tre misure di
`size` (24,6 dentro i tile, 34,2 fuori; le operazioni fuori dai tile crescono con il bus: 28.061, 43.940, 77.624)
5,33 MB (STIMATO, `analisi/codice_condiviso.py`, `risultati/codice-condiviso.txt`; lo stesso numero dei revisori
esterni dei giri 4 e 5). In ogni caso meno codice dei 4 tile di oggi (11,6 MB di codice; vantaggio dei 4 tile 1,8-2,0×).

Controlli già fatti dal revisore esterno del giro 4 (RIPORTATO: suo programma, non nel repo; da rifare nel passo (a)
del piano A): i 16 tile sono uguali anche nella struttura (operazioni, larghezze, costanti, registri, memorie: 0
differenze fra il tile 0 e gli altri 15, nessun numero di hart cucito dentro); con l'ordine di calcolo bastano 2 pezzi
di tile per ciclo (il secondo con 38 nodi per tile), sotto la soglia del controllo a metà strada.

1. **Piano A: codice dei tile scritto una volta.** Una copia del generatore nella mia cartella (quello del giro 4 non
   si tocca): (a) le copie dei tile messe in corrispondenza con la mappa delle istanze e lo stato di ogni tile messo in
   T con la stessa disposizione, uno dopo l'altro; (b) l'ordine di calcolo: prima o dopo la parte fuori dai tile, e
   spezzato dove un segnale passa dal tile al bus e torna indietro nello stesso ciclo; (c) `eval` del tile chiamato 16
   volte con la base del tile. Stima: (a) 1,5 giorni, (b) 1,5 giorni, (c) 1 giorno, confronto con l'interprete sui 6
   chip e misure 1 giorno: **5 giorni** (STIMATO). Controllo a metà strada, dopo (b): se il confine tile-bus spezza
   il tile in più di 4 pezzi per ciclo, il codice condiviso diventa tanti pezzi piccoli; si misura subito con `size` e
   con una corsa breve prima di andare avanti.
   Risultato atteso (STIMATO): a 16 tile il codice torna sotto quello dei 4 tile di oggi, quindi il vantaggio dovrebbe
   tornare vicino a quello dei 4 tile con lo stesso stato (1,2-1,4× con 80 MB di stato, 1,8-2,0× con 20 MB); serve
   anche il piano B per lo stato. Vale per tutti i chip fatti di tile uguali, cioè i clienti dei chip grandi.
2. **Piano B: parole strette, insieme ad A** (dopo A). Dati (MISURATO, `analisi/larghezze.py`,
   `risultati/larghezze.txt`): delle parole di T toccate il 52% ha 1 bit, il 22% da 2 a 8, il 5,7-6,6% fino a 16, il
   15% fino a 32, il 5% fino a 64; per R quasi lo stesso. A 16 tile, 16 corsie, in righe di cache:

   | Disposizione | T | R | Stato |
   | --- | --- | --- | --- |
   | Oggi | 54,2 MB | 25,4 MB | 79,6 MB |
   | Parole strette (1, 2, 4, 8 byte), un vettore per larghezza, ordine di oggi | 20,2 MB | 5,6 MB | 25,8 MB |
   | Parole strette e compatte (solo le parole toccate, una dopo l'altra) | 12,7 MB | 5,6 MB | 18,3 MB |

   Rischio: il 35,3% dei nodi non costanti ha un operando in un'altra fascia di byte e chiede una conversione
   (MISURATO, `analisi/operandi_misti.py`, `risultati/operandi-misti.txt`), quindi il codice può crescere. Stima 3
   giorni (STIMATO: 1,5 di generatore per 24 tipi di operazione, `risultati/operazioni-16g16.txt`, e 4 larghezze;
   0,5 di nuova numerazione; 0,5 di confronto con l'interprete; 0,5 di misure).
   Da solo, senza A, non basta: con il codice dei 16 tile dimezzare lo stato ha dato solo da 0,90 a 1,00 (§4).
3. **Piano C: meno codice in generale** (giro 4 §7 punto 1, già scritto): le ottimizzazioni di Verilator sul FNX-IR
   prima dei lotti. Vale anche per i chip senza tile ripetuti.
4. **Piano D (costa, serve il sì di Mirco):** una macchina con più cache per core. Non serve adesso: A, B e C sono
   gratis.

Il mio giudizio: il prodotto non è morto a 16 tile, ma il vantaggio di oggi (2× a 4-8 tile) dipende dalla cache, e
sopra gli 8 tile il codice replicato lo mangia. Il piano A è il passo giusto prima di dire ai clienti "chip grandi":
senza, su un chip a 16 tile i lotti pareggiano o perdono.

## Revisione

Regole: skill gstack `review` completa (`--all-specialists`, sola lettura) + revisore esterno nuovo (un'altra istanza di
Claude, solo i file e la domanda; Codex non c'è). Solo rilievi provati, con voto.

**Giro 1** (diff `408bd234..a5350fb4`).
- gstack `review`: **non pulito**, 0 CRITICO, 1 ALTO, 1 MEDIO, 3 BASSI.
- Revisore esterno: **pulito**, 0 CRITICO, 0 ALTO, 2 MEDI, 2 BASSI.
- Confermati da tutti e due: tutti i rapporti, gli intervalli e le mediane; correttezza (198.444 parole, `reg_wfi`,
  impronte B = 4 = B = 8, rifatte); sha del FIRRTL; NT; tempi e memoria della compilazione; `vl_grande.sh`; i conteggi
  di T. Il revisore esterno ha rifatto 2 corse: 16 corsie 0,86-0,92×, 8 corsie 1,22-1,28×.
- Corretti (con la prova):
  - ALTO (gstack) e MEDIO (esterno), lo stesso: il conto dello stato non contava R (`lotti.h`: `Rn`, 198.444 parole a
    16 tile; `genera_lotti.py` del giro 3, righe 349-358). Gli script ora lo contano; totali 32 / 63 / 125 MB invece
    di 25 / 50 / 100.
  - MEDIO (esterno): i 12,7 MB con parole strette valevano solo con le parole compatte. Ora `larghezze.py` conta le
    righe di cache in tre disposizioni; il piano A include la nuova numerazione (stima da 2,5 a 3 giorni).
  - MEDIO (gstack): "8 tile 1,98-2,01 stabile" era una sola serie; ora 1,68-2,19 in tutte le serie di oggi.
  - BASSI: pagine grandi senza file (rifatta, `risultati/pagine-grandi-16g16.txt`); banda in MiB e intervalli
    (44-51 GB/s, 18-22,5 GB/s); la spiegazione delle altre macchine virtuali ora è STIMATO; 39,6 MB e 6,4 MB; i nodi
    citati da `grep -c '^%'`.
- Aperti: nessuno.

**Giro 2** (diff `408bd234..53a41279`, due revisori nuovi).
- gstack `review`: **pulito**, 0 CRITICO, 0 ALTO, 2 MEDI, 3 BASSI.
- Revisore esterno: **pulito**, 0 CRITICO, 0 ALTO, 2 MEDI, 1 BASSO.
- Confermati: gli script di analisi rieseguiti danno file identici; tutti i numeri delle tabelle; sha; impronte B = 4;
  le memorie del chip toccate a ogni ciclo pesano meno di 1 MB (6.614 accessi). Il revisore esterno ha proposto la
  prova a 32 corsie sugli 8 tile; l'ho rifatta (`risultati/corsie32-8g16.txt`).
- Corretti:
  - MEDIO (tutti e due): §1 diceva MISURATO per i 18 / 64 MB del piano A: ora STIMATO, a codice invariato.
  - MEDIO (gstack) e BASSO (esterno): "B = 4 è lo stesso" valeva in byte, non in righe di cache (69,1 contro 54,2 MB).
  - MEDIO (esterno): le pagine grandi coprivano solo i dati, non il codice: frase limitata ai dati.
  - In più, dal conto del revisore esterno: il 50,3% dei nodi (35,3% dopo il giro 3, con le fasce di byte) ha operandi di larghezza diversa (rifatto,
    `risultati/operandi-misti.txt`): rischio che il codice cresca, scritto nel piano A con un controllo a metà strada.
  - BASSI (gstack): kB = KiB nelle pagine grandi (417-419 su 475-477 MB); "5,7-6,6%"; commenti superati in
    `misura_corsie.sh` e `misura_b.sh` segnati come tali.
- Aperti: nessuno.

**Giro 3** (diff `53a41279..13da8289` nel contesto di tutto il lavoro, due revisori nuovi).
- gstack `review`: **pulito**, 0 CRITICO, 0 ALTO, 1 MEDIO, 2 BASSI.
- Revisore esterno: **non pulito**, 0 CRITICO, 1 ALTO, 1 MEDIO, 3 BASSI.
- ALTO (esterno): il modello "MB totali per ciclo" non ordina le misure (85 MB → 1,00; 102 MB → 1,13-1,30), e su
  quel modello stavano il risultato atteso delle parole strette (2×) e il controllo a metà strada. Prima di dargli
  ragione ho rifatto la sua prova (4 tile con 64 corsie, `risultati/corsie64-4g16.txt`: 1,21-1,42, lui 1,49-1,65) e
  messo tutte le misure in una tabella (§4): a stato uguale, il doppio del codice porta da 2,0 a 1,0. Ha ragione.
  Corretto: la causa principale a 16 tile è il codice; la soluzione principale è ora il codice dei tile condiviso
  (piano A, quota misurata 95,71%, `risultati/quota-tile-16g16.txt`); le parole strette scendono a piano B.
- MEDIO (esterno): le fasce di `operandi_misti.py` separavano 1 bit e 2-8 bit, che con le parole strette stanno nello
  stesso byte: ora 35,3% invece di 50,3%.
- MEDIO (gstack) e BASSO (esterno): i 69,1 MB di B = 4 non avevano un programma salvato: ora li conta
  `analisi/larghezze.py` (MISURATO sul codice).
- BASSI: "44 MB" di codice (ora 45,3 MB di `size`, 44.248 KiB di zona mappata) e il campo giusto per il codice
  (`FilePmdMapped`, rifatto da me); la prova a 32 corsie senza script (ora `misura_corsie_n.sh`, scritto nel file);
  README.
- Aperti: nessuno.

**Giro 4** (diff `13da8289..e2fdfa71` nel contesto di tutto il lavoro, due revisori nuovi).
- gstack `review`: **pulito**, 0 CRITICO, 0 ALTO, 0 MEDIO, 1 BASSO.
- Revisore esterno: **pulito**, 0 CRITICO, 0 ALTO, 0 MEDIO, 2 BASSI.
- Confermati: quota dei tile rifatta (95,71%); i due FNX-IR uguali dopo aver tolto i numeri dei nomi generati; tutte le
  tabelle; `misura_corsie_n.sh` provato; riga B = 4. Il revisore esterno ha in più controllato che i tile sono uguali
  nella struttura e che bastano 2 pezzi di tile per ciclo (scritto in §5 come RIPORTATO).
- Corretti: stima del piano B tornata a 3 giorni (gstack); codice condiviso 4,7-5,3 MB con un programma salvato
  (esterno); "pesa di più" etichettato come lettura STIMATO (esterno).
- Aperti: nessuno.

**Giro 5** (diff `e2fdfa71..f296d4ae` nel contesto di tutto il lavoro, due revisori nuovi).
- gstack `review`: **pulito**, 0 CRITICO, 0 ALTO, 1 MEDIO, 1 BASSO. Nessun segreto nel diff (42 file, anche dentro i
  `.xz` decompressi).
- Revisore esterno: **pulito**, 0 CRITICO, 0 ALTO, 1 MEDIO, 1 BASSO.
- Corretti: MEDIO (tutti e due), `codice_condiviso.py` teneva fisse le operazioni fuori dai tile: ora nodi − n ×
  108.279, risultato 5,33 MB invece di 4,75; BASSI: etichetta STIMATO sui giorni in §1; i controlli RIPORTATO ora
  anche in "Cosa ha verificato".

**Rilettura finale** (diff `f296d4ae..49b91d7e`, due revisori nuovi): gstack `review` **pulito** (0 CRITICO, 0 ALTO,
0 MEDIO, 1 BASSO); revisore esterno **pulito** (0 CRITICO, 0 ALTO, 0 MEDIO, 2 BASSI). Tutti e due hanno rifatto da soli
i conteggi a 4 e 8 tile (108.279 per tile, fuori 28.061 e 43.940) e il conto dei 5,33 MB in un secondo modo (coppie di
punti: 5,05-5,54 MB). BASSI corretti senza cambiare numeri: salvati `risultati/quota-tile-4g16.txt` e
`quota-tile-8g16.txt` (rifatti da me, stessi numeri dei revisori), la frase "11,6 MB, 1,8-2,0×" ora dice che il
secondo numero è il vantaggio.

Totale: 5 giri più la rilettura. Rilievi per giro (gstack / esterno): giro 1 0-1-1-3 / 0-0-2-2 (CRITICO-ALTO-MEDIO-
BASSO); giro 2 0-0-2-3 / 0-0-2-1; giro 3 0-0-1-2 / 0-1-1-3; giro 4 0-0-0-1 / 0-0-0-2; giro 5 0-0-1-1 / 0-0-1-1;
rilettura 0-0-0-1 / 0-0-0-2. Ultimo esito: pulito.

Rilettura dei ritocchi bassi (commit `3bb4d0e7`, due revisori nuovi): gstack `review` **pulito**, 0 rilievi; revisore
esterno **pulito**, 0 rilievi (tutti e due hanno rifatto `quota_ripetuta.py` a 4 e 8 tile: uscite identiche ai file).
