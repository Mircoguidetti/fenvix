# Luce, giro 5: i lotti SIMD su chip IA più grandi di Gemmini 16×16 (19/12/2026)

Richiesta: Mirco, 19/12 07:32 UTC ("Non riusciamo a fare un chip ai piu grande? Il risultato è buono visto che i
nostri clienti dovrebbero essere chip grandi"), 07:45 UTC ("Falli partire"). Domanda: il vantaggio dei lotti del giro 4
(1,7-2,4× Verilator sul Rocket a 64 core, ma 0,44× su Gemmini 16×16) vale anche sui chip IA grandi? Costo: 0 €.
Nessun file del motore, del compilatore, dell'interprete, del giro 4 o di altre fasi cambiato: tutto è in
`lab/rtl-fpga/luce-giro5-ia/` e li usa da fuori.

**Cosa vendiamo e a chi** (`PIANO-v4.md`): ore di simulazione RTL più veloci di Verilator, dentro la CI, a startup di
chip che usano Verilator. Qui non ci sono numeri di mercato.

Etichette: MISURATO (oggi, da noi), STIMATO (calcolo o modello nostro), RIPORTATO (fonte terza o altro file del repo),
DICHIARATO (venditore).

## Cosa ha verificato / cosa NON ha verificato

- **MISURATO:** tre chip IA nuovi generati con Gemmini e rocket-chip usati come librerie; su ognuno il programma di
  prova finisce con il valore giusto in Verilator; i lotti uguali all'interprete della fase 1 su tutti i registri,
  anche dopo la fine del programma (con Gemmini che ha calcolato); velocità di lotti e Verilator sullo stesso core e con
  4 core occupati; dimensione del codice; il controllo sul Gemmini 16×16 del giro 4 rifatto su questa macchina.
- **STIMATO:** perché il codice di Verilator del Gemmini 32×32 cresce poco (§4).
- **NON verificato:** chip IA veri dei clienti (questi sono chip di Berkeley con il nostro programma di prova); un
  server da 192 core (la banda della memoria, come nel giro 4); B = 4 e B = 16 (misurato solo B = 8).

## 1. Risposta breve

**Sì, sui chip IA grandi fatti di tanti tile i lotti battono Verilator: 1,7-2,0× sullo stesso core (MISURATO).**
**No, se il chip cresce solo allargando un acceleratore: Gemmini 32×32 perde, 0,32-0,43×.**

Quello che conta non è "chip IA" o "chip CPU", è quanto codice fa Verilator per un ciclo: sopra la cache L2
(2 MB per core qui) i lotti vincono, vicino alla L2 perdono. Con i chip a 4 e 8 tile il codice di Verilator è 7,5 e
14,2 MB; con Gemmini 32×32 solo 2,9 MB.

## 2. I chip (MISURATO, file in `lab/rtl-fpga/luce-giro5-ia/`)

Strumenti installati da zero con gli script del repo (`installa.sh`, `installa-rocket.sh`,
`gemmini/installa-gemmini.sh`): stesse versioni del giro 4 (Verilator 5.054, CIRCT firtool-1.165.0, rocket-chip
052ab7b, Gemmini 25809f7). Maven Central ha rifiutato molti file con "429" (troppe richieste): li ho scaricati a mano
nel cache di coursier, gli stessi file con lo stesso indirizzo; nessuno script del repo è cambiato.

| Chip | Configurazione (`scala/FnxGemminiGrande.scala`) | FIRRTL | Nodi FNX-IR | Programma di prova in Verilator |
| --- | --- | --- | --- | --- |
| Gemmini 16×16 + Rocket (controllo, giro 4) | `FnxGemminiProvaConfig` (repo), file salvati in `n4-memoria/generati/` | 41,5 MB | 123.145 (sha `4fdde121…`, lo stesso del giro 4) | (giro 4) |
| **Gemmini 32×32** + Rocket | `largeChipConfig` di Gemmini così com'è (`Configs.scala` r. 233: 1.024 PE, solo WS, scratchpad 128 KB, accumulatore 64 KB) | 77,9 MB | 153.386 | C = A × B 32×32 giusto: 0xf38a0994, finito entro il ciclo 48.500 |
| **4 tile**, ognuno Rocket + Gemmini 16×16 | `Fnx4Gemmini16ProvaConfig` (BuildRoCC di Gemmini vale per ogni tile) | 154 MB | 461.177 | 4 hart su 4 con il valore giusto (0x6dbde01e), entro il ciclo 13.500 |
| **8 tile**, ognuno Rocket + Gemmini 16×16 | `Fnx8Gemmini16ProvaConfig` | 306 MB | 910.172 | 8 hart su 8 con il valore giusto, entro il ciclo 16.000 |

Generazione: 12-49 s e al massimo 5,3 GB di memoria (8 tile): il piano B delle copie del 16×16 non è servito.
Programma: `programma/main.c` (quello di `gemmini/programma/` con N = 32 possibile) e, per più tile,
`programma/main_multi.c` + `start_multi.S`: ogni hart ha la sua pila e i suoi dati, usa il suo Gemmini, e l'hart 0
controlla che tutti abbiano lo stesso valore (`verifica_programma.py`, uscite in `risultati/*-programma-verilator.txt`).
FIRRTL compressi in `generati/` (1,2-2,4 MB ciascuno, `SHA256SUMS`; sha dei FNX-IR in `fnx-sha256.txt`).

## 3. Correttezza dei lotti (MISURATO)

Generatore e banco dei lotti del giro 4 usati così come sono (`luce-giro4/lotti_grandi/genera_lotti_pezzi.py`,
`banco_lotti_rocket.cpp`, `prova_interprete.py`): la corsia 1 dei lotti confrontata con l'interprete della fase 1 su
tutte le parole di registro.

| Chip | Dopo 311 cicli | Dopo la fine del programma |
| --- | --- | --- |
| Gemmini 32×32 | 28.524 parole uguali, 0 diverse | 49.011 cicli: 28.524 uguali, 0 diverse |
| 4 tile | 50.244 uguali, 0 diverse | 14.011 cicli: 50.244 uguali, 0 diverse |
| 8 tile | 99.644 uguali, 0 diverse | 16.011 cicli: 99.644 uguali, 0 diverse |

Questo controllo è più forte di quello del giro 4 (lì solo i primi 111-311 cicli, con il chip che inizializzava la
memoria): qui il confronto è dopo che Gemmini ha caricato le matrici, calcolato e scritto il risultato.

## 4. Velocità (MISURATO)

Stesso metodo del giro 4 (`luce-giro4/lotti_grandi/misura.sh` e `misura_parallelo.sh` usati così come sono): 5 corse
alternate sul core 2; Verilator 5.054 `-O3 --x-assign 0 --x-initial 0 -DSYNTHESIS`, C++ `-O3 -march=native` per tutti e
due (`prepara_chip.sh`); lotti B = 8 con 16 corsie; Xeon 2,1 GHz, 4 core, L2 2 MB per core. Tabella da
`tabelle.py` (`risultati/tabelle.txt`; il secondo modo, il rapporto fra le mediane delle velocità, dà gli stessi numeri
a ±0,04).

| Chip | Codice Verilator | Codice lotti | Verilator (cicli/s) | Lotti (cicli × test / s) | **Lotti / Verilator, stesso core** | 4 core occupati insieme |
| --- | --- | --- | --- | --- | --- | --- |
| Gemmini 16×16 (controllo) | 2,37 MB | 3,19 MB | 44.199-50.935 | 19.874-19.982 | 0,39-0,45 (giro 4: 0,40-0,47) | - |
| Gemmini 32×32, programma intero (49.000 cicli) | 2,87 MB | 5,04 MB | 30.042-34.261 | 10.816-11.025 | **0,32-0,36** | - |
| 4 tile, programma intero (14.000 cicli) | 7,54 MB | 11,64 MB | 2.630-2.867 | 4.851-4.913 | **1,71-1,85 (mediana 1,76)** | 1,85-1,94 |
| 8 tile, programma intero (16.000 cicli) | 14,24 MB | 22,83 MB | 1.175-1.234 | 2.339-2.449 | **1,98-2,01 (mediana 1,98)** | 1,71-1,77 |
| Rocket a 64 core (giro 4, RIPORTATO) | 22,3 MB | 33 MB | 612-690 | 1.207-1.586 | 1,80-2,39 | 1,69-1,87 |

Qui Verilator e lotti fanno gli stessi cicli (il programma intero, con Gemmini che lavora). Il giro 4 dava a Verilator
più cicli dei lotti; rifatto così anche qui sui primi cicli, i numeri sono vicini: 4 tile 1,76-1,91, 8 tile 1,94-1,99,
Gemmini 32×32 0,34-0,43 (`misura-*-a.txt`, `misura-gemmini32.txt`; nelle due misure "a" accanto girava l'interprete su
un altro core). Con 4 core occupati il vantaggio resta 1,7-1,9×: a 8 tile scende da 1,98 a 1,71-1,77, come sul Rocket a
64 core nel giro 4 (la banda della memoria e la L3 si dividono).

**Perché Gemmini 32×32 perde (giudizio con i dati).** Passando da 16×16 a 32×32 i PE sono 4 volte, ma il codice di
Verilator cresce solo del 21% (2,37 → 2,87 MB) e resta vicino alla L2, mentre il codice dei lotti cresce del 58% (3,19 →
5,04 MB) e le parole dei valori del FNX-IR del 34% (137.886 → 184.419, `NT` del generatore). Verilator mette tutto in una sola classe (MISURATO: un solo `___024root` nella
cartella generata), quindi non riusa il codice di un modulo; che il suo `-O3` unisca le funzioni uguali dei PE è una
STIMA, non l'ho misurato con le statistiche di Verilator. Con più tile invece il codice di Verilator cresce quasi in
proporzione (2,4 → 7,5 → 14,2 MB per 1, 4, 8 tile) e l'effetto del giro 4 torna: Verilator legge molti MB di
istruzioni per ogni ciclo di UN test, i lotti li leggono una volta per 8 test.

**Compilazione (MISURATO, con altre corse sulla macchina: indicativa, `risultati/compila-*.txt`).** 8 tile: g++ dei
lotti 12 min di CPU (6 min reali con 2 processi) contro 49 min di CPU di Verilator (25 min reali); in più per i lotti la
conversione dal FIRRTL (2,3 min) e la generazione (20 s). 4 tile: 7 contro 26 min di CPU.

## 5. Cosa vuol dire per i clienti

I chip IA grandi di oggi sono fatti di tanti tile uguali (core + acceleratore, ripetuti). È il caso in cui i lotti
vincono: **circa 2× Verilator sullo stesso core sui chip a 8 tile**, cioè circa metà del costo di Verilator in una
regressione (STIMATO, con il limite della banda di memoria sotto). Il vantaggio cresce con il chip: 1,76× a 4 tile,
1,98× a 8 tile, in linea con l'1,8-2,4× del Rocket a 64 core.

Un chip IA che cresce solo allargando un solo acceleratore (Gemmini 32×32) resta piccolo per Verilator e lì i lotti
perdono: per quel caso serve la strada del giro 4 §7 punto 1 (lotti dal C++ già ottimizzato da Verilator, o le stesse
ottimizzazioni sul FNX-IR prima dei lotti).

**Limiti:** le corsie differiscono solo per il momento del reset (la ROM è dentro il chip); un solo programma di prova
piccolo; B = 8 solo; 4 core, non 192; il vantaggio è fragile se la macchina è condivisa con lavoro pesante sulla memoria
(giro 4). Già fatto da qualcuno? Il controllo del giro 3 e del giro 4 resta (RTLflow fa i lotti su GPU; sulla CPU con
test diversi nelle corsie SIMD non l'ho trovato).

## 6. Prossimo passo (a 0 €, con il piano B)

1. **Chip più grande ancora: 16 tile** (stessa configurazione, `FnxNGemmini16ProvaConfig(16)`): dice se il vantaggio
   continua a salire. Stima: generazione 2 min e circa 11 GB di memoria (8 tile: 5,3 GB), Verilator circa 1 ora di
   compilazione. Piano B se non entra nei 15 GB: 12 tile.
2. **Il caso Gemmini 32×32**: misurare con le statistiche di Verilator (`--stats`) perché il suo codice cresce poco, e
   provare le stesse ottimizzazioni sul FNX-IR prima dei lotti (giro 4 §7 punto 1). Piano B: lotti dal C++ di Verilator.
3. **Banda di memoria per ciclo** (giro 4 §7 punto 2): stimare dove satura un server grande, prima di qualsiasi spesa.

## Revisione

(in corso)
