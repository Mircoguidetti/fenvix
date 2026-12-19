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
  core secondo la grandezza dei dati; ricetta di compilazione di Verilator provata anche sugli 8 tile.
- **STIMATO:** la causa (dati per ciclo dei lotti più grandi della parte di cache che la macchina ci lascia, §4): è un
  calcolo da `size`, NT e dalla curva della banda, non una misura delle mancate letture (`perf` non c'è).
- **NON verificato:** un server diverso (cache più grande o più piccola); 4 core occupati a 16 tile; la causa con un
  contatore della CPU.

## 1. Risposta breve

**No, a 16 tile il vantaggio non sale più, anzi scende: a macchina libera i lotti fanno 0,81-0,96× Verilator con 16
corsie (mediana 0,90) e 0,89-1,27× con 8 corsie (mediana 1,00); in tutte le corse di oggi 0,73-1,86× (MISURATO).
Gli 8 tile, rimisurati subito dopo, restano a 1,70-1,98×.** I lotti restano giusti: uguali all'interprete su tutte le
198.444 parole di registro dopo 40.011 cicli. Verilator varia poco dentro ogni serie di corse (al massimo 13%,
464-621 cicli/s in tutto); i lotti fino a 2,3 volte (477-1.114 nella stessa serie).

La causa più probabile (STIMATO, §4): a ogni ciclo i lotti con 16 corsie toccano 54 MB di stato (423.399 parole
distinte × 8 byte × 16 corsie, contate sul codice generato) e fanno girare tutti i 45 MB del loro codice: circa 100 MB.
La banda di un core su questa macchina crolla da circa 48 a 19 GB/s proprio fra 96 e 112 MB (MISURATO,
`risultati/banda-memoria.txt`). A 8 tile sono 27 + 23 = 50 MB, sotto la soglia. Verilator a 16 tile ha 29,9 MB di
codice e tiene i segnali stretti: 246.939 variabili da 1 byte, 22.953 da 2, 64.448 da 4, 11.538 da 8 e
4.853 larghe (MISURATO, `risultati/verilator-tipi-16g16.txt`). Le altre macchine virtuali che usano la stessa L3
spostano la soglia da un momento all'altro: per questo i lotti cambiano tanto da corsa a corsa e Verilator no.

**Conseguenza da dire chiara:** il vantaggio dei lotti dipende da quanto stato e codice entrano nella cache. Su un
server con meno L3 per core la soglia arriva prima, anche a 8 tile (STIMATO, non misurato).

**Soluzione:** parole strette (§5): il 74% delle parole toccate ha al massimo 8 bit ma oggi occupa 8 byte per corsia;
con 1, 2, 4 o 8 byte secondo la larghezza lo stato per ciclo a 16 tile scende da 54 a 13 MB (MISURATO sul codice,
`risultati/larghezze.txt`).

## 2. Chip e correttezza (MISURATO)

- Configurazione `FnxNGemmini16ProvaConfig(16)` (`Fnx16Gemmini16ProvaConfig`, `scala/FnxGemminiGrande.scala`).
  Generazione 45 s, 8,6 GB di memoria (`risultati/generazione.txt`); FIRRTL 615 MB, compresso in
  `generati/16g16.fir.xz` (3,9 MB, `SHA256SUMS`); FNX-IR 1.810.088 nodi, NT = 2.032.069 parole per corsia
  (`fnx-sha256.txt`).
- Programma (`programma/main_multi.c`) in Verilator: 16 hart su 16 con il valore giusto 0x6dbde01e, finito entro il
  ciclo 28.000 (`risultati/16g16-programma-verilator.txt`).
- Lotti contro interprete della fase 1, corsia 1, tutte le parole di registro, dopo 40.011 cicli (programma finito):
  198.444 parole uguali, 0 diverse, ESITO UGUALI (4.809 s) (`risultati/16g16-interprete-corsia1-40000.txt`); nel dump
  dei lotti tutti i 16 hart hanno `reg_wfi` = 1, cioè sono fermi dopo `main` (`risultati/fine-programma-wfi.txt`).
- Lotti B = 4 contro B = 8: stesse impronte dei registri su tutte le 16 corsie dopo 211 cicli
  (`risultati/b4-impronte-uguali-b8.txt`).

## 3. Compilazione di Verilator: la ricetta del giro 5 non entra in 15 GB (MISURATO, `risultati/compila-16g16.txt`)

g++ `-O3` di un file di Verilator (6,5 MB) ha superato 13,6-14 GB ed è stato fermato: contiene una sola funzione di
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
B = 4 39,7 MB.

| File | Condizioni | Verilator (cicli/s) | Lotti (cicli × test / s) | Lotti / Verilator |
| --- | --- | --- | --- | --- |
| `misura-16g16.txt` | B = 8, 4.000 cicli | 594-621 | 742-895 | 1,24-1,45 |
| `corsie-16g16.txt` | B = 8, 8 corsie / 16 corsie, 3.000 cicli | 575-600 | 477-1.114 / 438-640 | 0,82-1,86 / 0,76-1,09 |
| `b4-16g16.txt` | B = 8 / B = 4, 2.000 cicli, interprete in corsa su un altro core | 538-599 | 421-612 / 448-523 | 0,73-1,14 / 0,75-0,97 |
| `corsie-16g16-pulita.txt` | B = 8, 8 corsie / 16 corsie, 2.000 cicli, macchina libera (dopo l'interprete) | 464-525 | 415-647 / 420-491 | 0,89-1,27, mediana 1,00 / 0,81-0,96, mediana 0,90 |
| `misura-8g16-controllo-sera.txt` | **controllo: 8 tile** subito dopo, stessa ricetta di Verilator, 3.000 cicli | 1.098-1.191 | 2.013-2.175 | 1,70-1,98 |

Prove sulla memoria:
- **Pagine grandi** (`GLIBC_TUNABLES=glibc.malloc.hugetlb=1`): attive (400 MB su 465 MB in pagine da 2 MB, letto da
  `/proc/PID/smaps_rollup`), nessun guadagno (377 cicli × test / s con l'interprete in corsa). Le mancate traduzioni
  degli indirizzi non sono la causa.
- **Banda di un core** (`banda/banda.c`, `risultati/banda-memoria.txt`): 47-51 GB/s fino a 88 MB, instabile a 96-104 MB
  (22-48 GB/s), 18-22 GB/s da 112 MB in su.

Calcolo (MISURATO sul codice generato, `analisi/parole_toccate.py`, `risultati/parole-toccate.txt`): delle NT parole
per corsia il codice di `eval` e `fronte` ne tocca il 20,6-20,8% (le altre sono nodi tenuti in variabili locali). Con
B = 8 ogni parola di un blocco è 64 byte, cioè una riga di cache intera, quindi lo stato toccato a ogni ciclo con 16
corsie è: 4 tile 13,7 MB, 8 tile 27,0 MB, 16 tile 54,2 MB. Con B = 4 è lo stesso (metà byte per blocco, il doppio dei
blocchi): per questo B = 4 non aiuta. Il codice gira tutto a ogni ciclo, senza salti, una volta per blocco.

| Chip | Stato toccato (16 corsie) | Codice lotti | Totale per ciclo (STIMATO) | Lotti / Verilator |
| --- | --- | --- | --- | --- |
| 4 tile | 13,7 MB | 11,6 MB | circa 25 MB | 1,71-1,85 stabile |
| 8 tile | 27,0 MB | 22,8 MB | circa 50 MB | 1,98-2,01 stabile |
| 16 tile | 54,2 MB | 45,3 MB | circa 100 MB | 0,73-1,86 instabile |

Con 8 corsie a 16 tile il totale è circa 72 MB (27 + 45), sotto la soglia della prova di banda, ma i lotti fanno solo
0,89-1,27× (mediana 1,00), poco meglio delle 16 corsie (mediana 0,90). Quindi la soglia vera per i lotti è più bassa di
quella della prova di banda: la prova legge in fila (il processore indovina cosa leggere dopo), i lotti leggono parole
sparse. La causa resta STIMATA: la tendenza (25, 50, 100 MB → stabile, stabile, instabile e peggio) è chiara, ma senza
`perf` non posso contare le mancate letture.

La macchina non è cambiata nel frattempo: gli 8 tile, rimisurati subito dopo, fanno ancora 1,70-1,98×.

## 5. Soluzione concreta (a 0 €)

Dati (MISURATO, `analisi/larghezze.py`, `risultati/larghezze.txt`, uguali su 4, 8 e 16 tile): delle parole toccate a
ogni ciclo il 52% ha 1 bit, il 22% da 2 a 8 bit, il 6% fino a 16, il 15% fino a 32, il 5% fino a 64. Oggi ognuna occupa
8 byte per corsia. Con 1, 2, 4 o 8 byte secondo la larghezza lo stato toccato scende al 23%: a 16 tile da 54,2 a
12,7 MB con 16 corsie, e il totale per ciclo da circa 100 a circa 58 MB, poco più degli 8 tile di oggi (50 MB, 2×).

1. **Piano A: lotti con parole strette.** Una copia del generatore nella mia cartella (`genera_lotti_pezzi.py` non si
   tocca): i valori fino a 8, 16 e 32 bit in vettori di `uint8`, `uint16`, `uint32` (8 corsie = 8, 16 o 32 byte), le
   conversioni dove un'operazione mescola larghezze. Stima: 1,5 giorni di generatore (24 tipi di operazione in questo chip,
   `risultati/operazioni-16g16.txt`, ognuno per 4 larghezze), mezzo giorno di confronto con l'interprete sui 6 chip,
   mezzo giorno di misure: 2,5 giorni. Risultato atteso (STIMATO): a 16 tile tornare intorno al 2× degli 8 tile; anche sotto, chip più piccoli
   più veloci perché lo stato pesa meno.
2. **Piano B: meno codice** (giro 4 §7 punto 1, già scritto): il codice dei lotti a 16 tile è 45 MB, 1,5 volte quello
   di Verilator; dopo il piano A è il pezzo più grande dei 58 MB.
3. **Piano C: 8 corsie invece di 16 sui chip grandissimi.** Già misurato: aiuta poco (mediana 1,00 contro 0,90), da
   usare solo insieme ad A o B.
4. **Piano D (costa, serve il sì di Mirco):** una macchina con più cache per core. Non serve adesso: A e B sono gratis.

Il mio giudizio: il prodotto non è morto a 16 tile, ma il vantaggio di oggi (2× a 4-8 tile) dipende dalla cache. Il
piano A è il passo giusto prima di dire ai clienti "chip grandi": senza, su un chip a 16 tile i lotti pareggiano.

## Revisione

DA_FARE
