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

- **MISURATO:** quattro chip IA nuovi generati con Gemmini e rocket-chip usati come librerie; su ognuno il programma di
  prova finisce con il valore giusto in Verilator; i lotti uguali all'interprete della fase 1 su tutti i registri,
  anche dopo la fine del programma (con Gemmini che ha calcolato); velocità di lotti e Verilator sullo stesso core, con
  4 core occupati e con un secondo modo (tempo del processo preso da fuori); dimensione del codice; il controllo sul
  Gemmini 16×16 del giro 4 rifatto su questa macchina.
- **RIPORTATO** (dal revisore esterno del giro 1, sua misura non salvata nel repo): Verilator a 4 tile compilato con
  `-Os` va come con `-O3`.
- **STIMATO:** il legame fra grandezza del codice di Verilator e vantaggio dei lotti (§4): è una tendenza sui 6 chip,
  non una misura delle mancate letture della cache (`perf` non c'è su questa macchina).
- **NON verificato:** chip IA veri dei clienti (questi sono chip di Berkeley con il nostro programma di prova); un
  server da 192 core (la banda della memoria, come nel giro 4); B = 4 e B = 16 (misurato solo B = 8).

## 1. Risposta breve

**Sì, sui chip IA grandi fatti di tanti tile i lotti battono Verilator: 1,7-2,0× sullo stesso core e 1,7-1,9× con
tutti e 4 i core occupati (MISURATO).** Sul Gemmini 32×32 di serie (un solo acceleratore 4 volte più grande) i lotti
arrivano quasi alla pari ma perdono ancora un po': 0,76-1,08×, mediana 0,91 su 24 corse (contro 0,39-0,45× del 16×16).

Il vantaggio sale con la grandezza del codice di Verilator (STIMATO dalla tendenza, §4): con 2,4 MB i lotti perdono
(0,41×), con 4,0 MB sono quasi alla pari (0,91×), con 7,5 e 14,2 MB vincono (1,76× e 1,98×), con 22,3 MB (Rocket a 64
core, giro 4, misurato con più cicli a Verilator che ai lotti) 2,24×. Un'eccezione: il Gemmini 32×32 ridotto ha 2,87 MB
e perde più del 16×16 (0,34×), perché il codice dei suoi lotti cresce di più (§4).

## 2. I chip (MISURATO, file in `lab/rtl-fpga/luce-giro5-ia/`)

Strumenti installati da zero con gli script del repo (`installa.sh`, `installa-rocket.sh`,
`gemmini/installa-gemmini.sh`): stesse versioni del giro 4 (Verilator 5.054, CIRCT firtool-1.165.0, rocket-chip
052ab7b, Gemmini 25809f7). Maven Central ha rifiutato molti file con "429" (troppe richieste): li ho scaricati a mano
nel cache di coursier, gli stessi file con lo stesso indirizzo; nessuno script del repo è cambiato.

| Chip | Configurazione (`scala/FnxGemminiGrande.scala`) | FIRRTL | Nodi FNX-IR | Programma di prova in Verilator |
| --- | --- | --- | --- | --- |
| Gemmini 16×16 + Rocket (controllo, giro 4) | `FnxGemminiProvaConfig` (repo), file salvati in `n4-memoria/generati/` | 41,5 MB | 123.145 (sha `4fdde121…`, lo stesso del giro 4) | (giro 4) |
| **Gemmini 32×32 di serie** + Rocket | `FnxGemmini32SerieProvaConfig`: `defaultConfig` di Gemmini (il 16×16 di serie) con solo `meshRows = meshColumns = 32` | 79,9 MB | 237.314 | C = A × B 32×32 giusto: 0xf38a0994, entro il ciclo 48.500 |
| Gemmini 32×32 ridotto + Rocket | `largeChipConfig` di Gemmini così com'è (`Configs.scala` r. 233). Deriva da `chipConfig`: solo WS, accumulatore a una porta, funzioni tolte (r. 223-231), scratchpad 128 KB | 77,9 MB | 153.386 | giusto: 0xf38a0994, entro il ciclo 48.500 |
| **4 tile**, ognuno Rocket + Gemmini 16×16 | `Fnx4Gemmini16ProvaConfig` (BuildRoCC di Gemmini vale per ogni tile) | 154 MB | 461.177 | 4 hart su 4 con il valore giusto (0x6dbde01e), entro il ciclo 13.500 |
| **8 tile**, ognuno Rocket + Gemmini 16×16 | `Fnx8Gemmini16ProvaConfig` | 306 MB | 910.172 | 8 hart su 8 con il valore giusto, entro il ciclo 16.000 |

Generazione: 12-49 s e al massimo 5,5 GB di memoria (8 tile: 5.331.200 KiB; `risultati/generazione.txt`): il piano B delle copie del 16×16 non è servito.
Programma: `programma/main.c` (quello di `gemmini/programma/` con N = 32 possibile) e, per più tile,
`programma/main_multi.c` + `start_multi.S`: ogni hart ha la sua pila e i suoi dati, usa il suo Gemmini, e l'hart 0
controlla che tutti abbiano lo stesso valore. Tutte le uscite in `risultati/*-programma-verilator.txt` vengono da
`verifica_programma.py` con il valore atteso di `programma/atteso_n.py`. FIRRTL compressi in `generati/` (1,2-2,4 MB
ciascuno, `SHA256SUMS`; sha dei FNX-IR in `fnx-sha256.txt`).

## 3. Correttezza dei lotti (MISURATO)

Generatore e banco dei lotti del giro 4 usati così come sono (`luce-giro4/lotti_grandi/genera_lotti_pezzi.py`,
`banco_lotti_rocket.cpp`, `prova_interprete.py`): la corsia 1 dei lotti confrontata con l'interprete della fase 1 su
tutte le parole di registro.

| Chip | Dopo 311 cicli | Dopo la fine del programma |
| --- | --- | --- |
| Gemmini 32×32 di serie | - | 49.011 cicli: 28.156 uguali, 0 diverse |
| Gemmini 32×32 ridotto | 28.524 uguali, 0 diverse | 49.011 cicli: 28.524 uguali, 0 diverse |
| 4 tile | 50.244 uguali, 0 diverse | 14.011 cicli: 50.244 uguali, 0 diverse |
| 8 tile | 99.644 uguali, 0 diverse | 16.011 cicli: 99.644 uguali, 0 diverse |

Questo controllo è più forte di quello del giro 4 (lì solo i primi 111-311 cicli, con il chip che inizializzava la
memoria): qui il confronto è dopo che Gemmini ha caricato le matrici, calcolato e scritto il risultato. I due revisori
del giro 1 hanno controllato che alla fine dei confronti ogni hart della corsia 1 è fermo sull'istruzione `wfi` dopo
`main` (programma finito anche nei lotti): `reg_wfi` = 1 su tutti gli hart, `risultati/fine-programma-wfi.txt`.

## 4. Velocità (MISURATO)

Stesso metodo del giro 4 (`luce-giro4/lotti_grandi/misura.sh` e `misura_parallelo.sh` usati così come sono): 5 corse
alternate sul core 2; Verilator 5.054 `-O3 --x-assign 0 --x-initial 0 -DSYNTHESIS`, C++ `-O3 -march=native` per tutti e
due (`prepara_chip.sh`); lotti B = 8 con 16 corsie; Xeon 2,1 GHz, 4 core, L2 2 MB per core, L3 260 MB. Qui Verilator e
lotti fanno gli stessi cicli: il programma intero, con Gemmini che lavora. Tabella da `tabelle.py`
(`risultati/tabelle.txt`).

| Chip | Codice Verilator | Codice lotti | Verilator (cicli/s) | Lotti (cicli × test / s) | **Lotti / Verilator, stesso core** | Secondo modo (tempo da fuori) | 4 core occupati insieme |
| --- | --- | --- | --- | --- | --- | --- | --- |
| Gemmini 16×16 (controllo; 20.000 cicli) | 2,37 MB | 3,19 MB | 44.199-50.935 | 19.874-19.982 | 0,39-0,45 (giro 4: 0,40-0,47) | 0,37-0,42 | - |
| Gemmini 32×32 ridotto (49.000 cicli) | 2,87 MB | 5,04 MB | 30.042-34.261 | 10.816-11.025 | 0,32-0,36 | 0,36-0,40 | - |
| **Gemmini 32×32 di serie** (49.000 cicli; tutte le 24 corse sotto, da 15.000 a 49.000 cicli) | 4,03 MB | 6,27 MB | 8.197-10.608 (tutte: 8.197-12.463) | 8.811-9.548 (tutte: 8.811-9.699) | **0,90-1,08; tutte le corse 0,76-1,08, mediana 0,91** | 0,88-1,00 | 0,89-0,96 |
| **4 tile** (14.000 cicli) | 7,54 MB | 11,64 MB | 2.630-2.867 | 4.851-4.913 | **1,71-1,85 (mediana 1,76)** | 1,80-1,85 | 1,85-1,94 |
| **8 tile** (16.000 cicli) | 14,24 MB | 22,83 MB | 1.175-1.234 | 2.339-2.449 | **1,98-2,01 (mediana 1,98)** | 1,99-2,01 | 1,71-1,77 |
| Rocket a 64 core (giro 4, RIPORTATO) | 22,3 MB | 33 MB | 612-690 | 1.207-1.586 | 1,80-2,39 | - | 1,69-1,87 |

- **Secondo modo** (`misura_esterna.sh`, file `esterna-*.txt`): il tempo di tutto il processo, avvio compreso, preso
  da fuori con `date`, non dal cronometro dentro i banchi; 3 corse, cicli 2.000-20.000. Dà gli stessi numeri. Il
  rapporto fra le mediane che `tabelle.py` scrive accanto controlla solo il conto, non la misura.
- **Gemmini 32×32 di serie, 24 corse su un core**: le mie del primo giro (`misura-gemmini32serie-programma.txt`,
  `esterna-gemmini32serie.txt`), quelle del revisore esterno del giro 2 (RIPORTATO, `*-gemmini32serie-revisore.txt`:
  0,76-0,82 e 0,88-0,97) e quelle rifatte a macchina ferma (`*-gemmini32serie-rifatta.txt`, 20.000 cicli: 0,85-1,08 e
  0,88-0,91). Su questo chip Verilator varia molto da corsa a corsa (8.197-12.463 cicli/s), i lotti poco (8.811-9.699):
  il rapporto va da 0,76 a 1,08, mediana 0,91 (`tabelle.txt`). Il primo giro, con "pareggiano, mediana 1,03", era
  troppo ottimista.
- **4 core occupati** (`parallelo-*.txt`, 3 corse): Verilator e lotti con cicli diversi come nel giro 4 (4 tile:
  Verilator 8.000, lotti 3.000; 8 tile: 4.000 e 2.000; 32×32 di serie: 15.000 e 3.000). A 8 tile il vantaggio scende
  da 1,98 a 1,71-1,77, come sul Rocket a 64 core nel giro 4 (banda della memoria e L3 divise); a 4 tile no.
- **Primi cicli** (metodo del giro 4, Verilator più cicli dei lotti, `misura-*-a.txt` e `misura-gemmini32.txt`): 4 tile
  1,76-1,91, 8 tile 1,94-1,99, 32×32 ridotto 0,34-0,43; nelle due misure "a" accanto girava l'interprete su un altro core.
- Un revisore ha ricompilato Verilator a 4 tile con le opzioni di serie (`-Os`): stessa velocità (2.648-2.685 contro
  2.663-2.785 cicli/s), quindi `-O3` non svantaggia Verilator.

**Perché la grandezza conta (giudizio con i dati, STIMATO).** Verilator legge il suo codice per ogni ciclo di UN test;
i lotti leggono il loro (1,3-1,8 volte più grande) una volta per 8 test. Finché il codice di Verilator sta quasi nella L2
(2,4-2,9 MB), Verilator va veloce e i lotti perdono; da 4 MB in su Verilator rallenta molto (da circa 48.000 a
8.200-12.500 cicli/s passando dal 16×16 al 32×32 di serie, 4-6 volte, con il codice 1,7 volte più grande) e i lotti
arrivano quasi alla pari, poi vincono.
Eccezione da tenere: il 32×32 ridotto ha più codice del 16×16 (2,87 contro 2,37 MB) ma perde di più (0,34 contro 0,41),
perché il codice dei lotti cresce di più (1,75 volte quello di Verilator invece di 1,34). La tendenza è sulla grandezza
del codice (`size`), non su quanto codice gira davvero per ciclo: `perf` non c'è su questa macchina.

**Compilazione (MISURATO, con altre corse sulla macchina: indicativa, `risultati/compila-*.txt`).** 8 tile: g++ dei
lotti 12 min di CPU (6 min reali con 2 processi) contro 49 min di CPU di Verilator (25 min reali); in più per i lotti la
conversione dal FIRRTL (2,3 min di CPU) e la generazione (20 s); per Verilator firtool e verilator (81 + 87 s di CPU).
4 tile: 7 contro 26 min di CPU.

## 5. Cosa vuol dire per i clienti

I chip IA grandi di oggi sono spesso fatti di tanti tile uguali (core + acceleratore, ripetuti), o di un acceleratore
grande. Sui chip a tile i lotti vincono: **circa 2× Verilator sullo stesso core a 8 tile; con tutti i core occupati,
come in una regressione, 1,71-1,77×, cioè il 56-58% del costo di Verilator sulla stessa macchina** (STIMATO dal
MISURATO, su 4 core; su 192 core la banda della memoria non è misurata). Sul Gemmini 32×32 di serie sono quasi alla
pari ma non ancora sopra: con 4 core occupati 0,89-0,96×, cioè i lotti costano il 4-12% in più di Verilator.

**Limiti:** le corsie differiscono solo per il momento del reset (la ROM è dentro il chip); un solo programma di prova
piccolo; B = 8 solo; 4 core, non 192; il vantaggio è fragile se la macchina è condivisa con lavoro pesante sulla memoria
(giro 4). Già fatto da qualcuno? Il controllo del giro 3 e del giro 4 resta (RTLflow fa i lotti su GPU; sulla CPU con
test diversi nelle corsie SIMD non l'ho trovato).

## 6. Prossimo passo (a 0 €, con il piano B)

1. **Chip più grande ancora: 16 tile** (`FnxNGemmini16ProvaConfig(16)`): dice se il vantaggio continua a salire o si
   ferma intorno a 2×. Stima: generazione 2 min e circa 11 GB di memoria (8 tile: 5,5 GB), Verilator circa 1 ora di
   compilazione. Piano B se non entra nei 15 GB: 12 tile. **Fatto il 19/12: `RISULTATO-16tile.md`** (a 16 tile il vantaggio
   scende: mediana 0,90 a macchina libera; causa e soluzione lì).
2. **Gemmini 64×64 di serie**: dice se un acceleratore grande da solo fa vincere i lotti come i tile (con il 32×32 siamo
   quasi al pareggio, 0,91). Piano B: 2 tile con Gemmini 32×32.
3. **Lotti più piccoli** (giro 4 §7 punto 1: le ottimizzazioni di Verilator sul FNX-IR prima dei lotti): il codice dei
   lotti è 1,3-1,8 volte quello di Verilator; ridurlo sposta il pareggio verso i chip più piccoli.
4. **Banda di memoria per ciclo** (giro 4 §7 punto 2): stimare dove satura un server grande, prima di qualsiasi spesa.

## Revisione

**Giro 1** (skill gstack `review` 1.111.7.0 in full review con `--all-specialists`, eseguita da un'istanza di Claude
che ha letto la skill da `~/.claude/skills/gstack/review/`: gli script `bin/` di gstack non sono configurati, quindi
saltati preambolo, telemetria, log, gate e statistiche; gli specialisti applicati dalla stessa istanza, non come
sottoagenti; Codex non c'è + revisore esterno nuovo, un'altra istanza di Claude con solo file e domanda).
- gstack: **0 CRITICAL**, 1 ALTO, 3 MEDI, 1 BASSO, 2 informativi. ALTO: `largeChipConfig` non è il 16×16 allargato
  (deriva da `chipConfig`: solo WS, funzioni tolte; ogni PE ha 2 registri invece di 3), quindi "allargare un
  acceleratore fa perdere i lotti" non era sostenuto. MEDI: il file del programma 32×32 diceva "SBAGLIATO" (fatto con
  lo script del giro precedente con N = 16 fisso; rifatto dal revisore: giusto); la regola sulla L2 senza etichetta e
  contraddetta dal 32×32 ridotto; "il vantaggio cresce" e "metà del costo" valgono solo su un core. BASSO: i cicli delle
  misure con 4 core non scritti. Informativo: il "secondo modo" (rapporto fra le mediane) non è indipendente.
- Revisore esterno: **PULITO** (0 critici, 0 alti), 2 MEDI (gli stessi: configurazione ridotta, con i registri del PE a
  8 invece di 32 bit; file "SBAGLIATO"), 1 BASSO (le stesse due frasi). Ha rifatto misure (4 tile circa 1,87×, 32×32
  0,35×) e ricompilato Verilator con `-Os` (nessuna differenza).
- Correzioni, tutte fatte: **misura nuova** del Gemmini 32×32 di serie (`defaultConfig` con la sola mesh a 32): lotti
  0,90-1,08×, non 0,34× (il revisore aveva ragione, con la misura in mano); il 32×32 di prima resta in tabella come
  "ridotto"; file del programma rifatto con `verifica_programma.py`; regola sulla grandezza del codice etichettata
  STIMATO, con l'eccezione del 32×32 ridotto e il rapporto fra i due codici; costo in regressione con 4 core (56-58%);
  cicli delle misure con 4 core scritti; secondo modo di misura vero (`misura_esterna.sh`, tempo da fuori).

**Giro 2** (stessa skill gstack completa, eseguita da un'istanza di Claude come nel giro 1, + revisore esterno nuovo).
- gstack: **0 CRITICAL, 0 ALTI**, 1 MEDIO, 3 BASSI, 3 informativi. MEDIO: "sul 32×32 di serie i lotti non costano di
  più" smentito dalle corse con 4 core (0,89-0,96) e da 8 corse su 11 sotto 1 (sono 7, giro 3). BASSI: `prepara_chip.sh` si rompe con una
  cartella relativa (provato); nel §1 la tendenza senza l'eccezione del 32×32 ridotto e senza dire che il punto del
  Rocket a 64 core ha un altro metodo; il controllo `wfi` e i numeri con `-Os` senza file nel repo. Informativi: il
  commento "|c| ≤ 64" dei programmi non vale per N = 32 (valori veri da -16 a 39: nessuna saturazione); il confronto
  con l'interprete guarda i registri, non le memorie (il testo dice "registri"); una corsa teorica nell'azzeramento di
  FATTO (al massimo blocca il programma, non dà un falso GIUSTO).
- Revisore esterno: **NON PULITO**, 1 ALTO, 1 BASSO. ALTO: sul 32×32 di serie, con lo stesso script e gli stessi
  eseguibili, ha misurato 0,76-0,82 (Verilator 11.664-12.463 cicli/s, più veloce delle mie corse), quindi "pareggiano,
  mediana 1,03" non si riproduce. BASSO: i numeri della generazione non erano in un file del repo. Ha riprodotto i
  numeri a 4 e 8 tile (1,88-1,93 e 1,95-2,09) e il 16×16 (0,39).
- Correzioni: ho prima rifatto la misura a macchina ferma (carico 0,4) per decidere con i dati: 0,85-1,08 e, con il
  tempo da fuori, 0,88-0,91. Verilator su questo chip varia molto (8.197-12.463 cicli/s su 24 corse), quindi il punto
  vero è l'intervallo di tutte le corse: 0,76-1,08, mediana 0,91. Il revisore aveva ragione su "pareggiano" e "non
  costano di più": testo corretto in §1, §4, §5, §6. Le sue corse sono salvate in `risultati/` come RIPORTATO.
  `prepara_chip.sh` usa una cartella assoluta; §1 con l'eccezione e il metodo del Rocket; file nuovi
  `fine-programma-wfi.txt` e `generazione.txt`; `-Os` etichettato RIPORTATO; commento dei programmi corretto.
  Non corretti, con il motivo: confronto delle memorie (servirebbe cambiare il banco del giro 4, che si usa da fuori; il
  testo dice già "registri") e la corsa teorica su FATTO (non può dare un falso GIUSTO).

**Giro 3** (stessa skill gstack completa + revisore esterno nuovo, sulle correzioni del giro 2).
- gstack: **0 CRITICAL, 0 ALTI**, 3 BASSI, 3 informativi. BASSI: "8 corse su 11" sono 7; i cicli del secondo modo
  (fino a 20.000, non 15.000) e delle 24 corse (15.000-49.000, non tutte 49.000); `genera.sh` con un nome vuoto o `..`
  cancellerebbe la cartella degli strumenti (provato con echo). Informativi: `prepara_chip.sh` riusa una cartella già
  fatta senza confrontare lo sha (non è successo: sha uguali); i passi prima del g++ di Verilator non contati
  (81 + 87 s a 8 tile); 5.331.200 KiB sono 5,5 GB, non 5,3.
- Revisore esterno: **PULITO** (0 critici, 0 alti, 0 medi), 1 BASSO (gli stessi cicli). Ha rifatto il 32×32 di serie
  a macchina ferma: 0,99-1,03, dentro 0,76-1,08; e 8 tile: 1,97-2,06 (RIPORTATO dal revisore, senza file nel repo).
- Correzioni: tutte fatte (testo, nome controllato in `genera.sh`, 5,5 GB, passi di Verilator scritti). Non corretto:
  il controllo dello sha in `prepara_chip.sh` (informativo, nessun effetto su questi risultati).

**Rilettura delle correzioni del giro 3** (skill gstack completa + revisore esterno nuovo). Revisore esterno:
**PULITO**, nessun rilievo (ha ricontato cicli, corse e memoria; il controllo del nome respinge `""`, `..`, `/`, a capo,
spazi e lascia passare tutti i nomi del README). gstack: **0 CRITICAL, 0 ALTI, 0 MEDI**, 1 BASSO (i numeri rifatti dal
revisore del giro 3 senza etichetta) e 2 informativi (il registro del giro 2 diceva 8 e non 7; GB decimali). Corretti
con due etichette nel testo; questa ultima correzione di sole etichette non è stata riletta da un revisore nuovo.

**Esito finale: 3 giri più una rilettura. Rilievi per giro (gstack / revisore esterno): giro 1 1 alto, 3 medi,
1 basso / 2 medi, 1 basso; giro 2 1 medio, 3 bassi / 1 alto, 1 basso; giro 3 3 bassi / 1 basso; rilettura 1 basso /
nessuno. Ultimo giro pulito (zero critici e zero alti provati).**
