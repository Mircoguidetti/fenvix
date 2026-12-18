# Piano del livello fra FPGA del compilatore e del programma degli scambi (PROGETTO-fase2 T2, T3 passo 3, T7) (16/12/2026)

## Cosa ha verificato / cosa NON ha verificato
- **Verificato (MISURATO, 16/12, `fase2/analisi/misura_copia_fpga.py` con `anticipa_prototipo.py`, uscita in
  `fase2/risultati/copia-fpga.txt`; programmi scritti dal revisore della plan-eng-review, giro 1):** X1 + X2 come
  scritti sotto, sui Rocket piccolo e grande. Operazioni totali nelle FPGA (copie e letture anticipate comprese) e
  FPGA più carica, contro il chip originale:
  | chip | F = 2 | F = 4 | F = 8 |
  |---|---|---|---|
  | Rocket piccolo (12.477 operazioni; 13.545 dopo X1) | 1,13 volte; più carica 7.231 (ideale 6.238); 177 parole | 1,30; 4.928 (3.119); 682 | 1,57; 4.691 (1.560); 1.253 |
  | Rocket grande (32.565; 35.532 dopo X1) | 1,16; 19.604 (16.282); 863 | 1,38; 13.931 (8.141); 2.065 | 1,56; 12.915 (4.071); 3.490 |
  **Il limite è il gruppo di memorie legate**, che non si divide: 4.428 operazioni sul piccolo, 12.847 sul grande (i
  coni delle scritture e degli indirizzi `A*`, cioè i `next` dei registri degli indirizzi, di 4 e 8 memorie in
  catena). Nessuna FPGA può portare meno di questo, qualunque divisione faccia KaHyPar. **Questi due chip stanno in
  una FPGA sola**: per loro F > 1 serve solo a provare che il compilatore fra FPGA è giusto, non a guadagnare tempo.
  Sul piccolo il limite è quasi tutto una sola lettura anticipata (il suo pozzo ha 4.365 operazioni delle 4.428),
  sul grande il pozzo più grande ne ha 9.144 (MISURATO dal revisore esterno, giro 2): dividere il gruppo non basta.
  I chip per cui servono più FPGA sono il Rocket a 64 core (T6) e lr10. **Rocket a 64 core (SUPERATO: misurato sul FNX-IR
  di prima del convertitore C0, 1.517.711 operazioni; quello di oggi ne ha 1.470.854 e non ha la catena di 8.191 mux,
  `CATENE-MUX.md`; i numeri nuovi in §7 dopo T6) (MISURATO, stessi
  programmi in forma compatta, `misura_copia_64_scrivi.py` e `misura_copia_64_dividi.py`, stessa uscita):** X1 porta le
  operazioni da 1.517.711 a 1.655.839 (+9,1%); il vertice più grande, memorie comprese, è 39.525 operazioni (un registro con una memoria da 35.516; MISURATO dai
  revisori del giro 3, non stampato dai programmi: lo stampa il passo), contro
  circa 207.000 per FPGA a F = 8: lì il limite non morde. Operazioni totali nelle FPGA 1,124 volte il chip a F = 4
  (più carica 442.031, ideale 379.428; 15.452 parole scambiate, coppia più carica 3.548) e **1,169 volte a F = 8**
  (più carica 229.629, ideale 189.714, cioè 1,21 volte; 35.351 parole, coppia più carica 2.919). Ipergrafo in 168 s con
  picco di 2.760 MiB (picco del prototipo con numpy, non del compilatore: per il compilatore vero vedi §7); KaHyPar circa 5 min per ogni F.
  Il primo prototipo (prima della revisione) non faceva X1 e dava numeri troppo bassi (sul grande a F = 8 copie
  14,1%, FPGA più carica 5.333): era sbagliato, corretto qui (rilievo 1 dei due revisori).
- **Verificato (MISURATO dal revisore della plan-eng-review, prototipi in `/tmp/per7`):** X1 è giusto: 1.500 circuiti a
  caso (catene, più scritture, profondità non potenze di 2, letture non anticipabili), 3.699 letture anticipate, 0
  differenze con l'interprete; Rocket piccolo 2.000 cicli e grande 300 uguali; 6 guasti presi. X3 + X4 con i pozzi
  divisi a caso fra 2-4 FPGA: 300 circuiti, 1.078 registri scambiati, 0 differenze; guasti presi. Il revisore esterno
  ha rifatto X1 da solo: Rocket piccolo 2.000 cicli e grande 1.000 uguali.
- **Verificato (MISURATO):** i coni dei pozzi si sovrappongono molto: la somma delle loro grandezze è 16,3 volte le
  operazioni sul Rocket piccolo e 27,5 sul grande (`/tmp/t7/coni.py`, scratch). Per questo la copia va contata, non
  supposta piccola.
- **Verificato (MISURATO):** sul Rocket a 64 core il primo prototipo, con i coni come insiemi Python, finiva la
  memoria (MemoryError sotto `ulimit -v` 8 GB; corsa del 16/12 non tenuta nei risultati): per questo la forma compatta.
- **Verificato (lettura dei contratti):** FNX-IR §1: le memorie partono a 0, una lettura fuori misura dà 0, una
  scrittura fuori misura si ignora, le scritture si applicano nell'ordine del testo. ISA §5-6: `XSEND`, tabella degli
  scambi, padrone e copie fra FPGA esistono già, e i due modelli (Python e C++) li eseguono e li provano (prove di
  `test_modello.py` con F = 2; `test_fuzz.py` del C++ con 2-6 caselle). Quando il piano è stato scritto il compilatore faceva solo F = 1; ora fa
  F > 1 (§7).
- **Verificato dopo (MISURATO, §7):** il VCPL vero dopo la compilazione di ogni FPGA, sui Rocket piccolo e grande e
  sul PicoRV32.
- **NON verificato:** il tempo dello scambio t_x (lo misura la fase 3a); Rocket a 64 core diviso (sul FNX-IR di oggi
  F = 8 dà VCPL 4.193, §7): la corsa nel modello, F = 4 e il tentativo a F = 2 chiesti da §3 (§7: passano a T6).

**Revisioni del piano:** giro 1: plan-eng-review completa (`gstack/14-plan-eng-review-fra-fpga.md`: 0 critici, 1 alto,
2 medi, 4 bassi) e revisore esterno nuovo (NON PULITO, 1 alto: lo stesso rilievo 1). Giro 2: plan-eng-review
(PULITO, 6 bassi) e revisore esterno nuovo (PULITO, 2 bassi). Tutti corretti qui.

## 1. Cosa fa
Compila un chip per F FPGA (F = 2, 4, 8; F = 1 resta il compilatore di oggi, senza nessun cambio): divide il chip fra
le FPGA con la copia della logica che serve a più FPGA, compila ogni FPGA con il compilatore di oggi, aggiunge gli
`XSEND` dei registri che servono ad altre FPGA, unisce tutto in un solo programma (`F` > 1, tabella `scambi`), e conta
le parole scambiate per ogni coppia di FPGA. Lo stato per nome deve restare uguale all'interprete della fase 1 a ogni
ciclo, come per F = 1.

## 2. Le scelte

**X1. Letture anticipate come trasformazione del FNX-IR (`compilatore/anticipa.py`).** Prima della legalizzazione, solo
con F > 1. Per ogni lettura `d = memr M A` il cui indirizzo non dipende da un ingresso del chip:
- un registro nuovo `D` (interno, largo come M, valore iniziale 0: al ciclo 0 tutte le memorie valgono 0, FNX-IR §1,
  quindi la lettura del ciclo 0 dà 0 anche fuori misura);
- `next(D)` = il dato che la lettura avrà al ciclo dopo: `memr M A*`, dove `A*` è il cono dell'indirizzo copiato con
  ogni registro sostituito dal suo `next` e ogni lettura anticipata sostituita dal `next` del suo `D` (così le catene
  di memorie del T2 funzionano da sole); la copia di ogni operazione si fa **una volta sola** e serve a tutte le
  letture (meno 3,4% di operazioni sul piccolo e 8,0% sul grande rispetto a una copia per lettura, MISURATO dal
  revisore, rilievo 3); poi, per ogni scrittura di M **nell'ordine del testo**,
  `dato = mux(en_p & (ind_p == A*) & (A* < profondità), dato_p, dato)` (la costante `profondità` e `A*`, estesa con zeri, larghe quanto serve a contenere la profondità, perché `ult`
  vuole due argomenti della stessa larghezza: `const` del FNX-IR taglia senza errore, e con profondità 2^w il bypass non scatterebbe mai;
  rilievo 1 del giro 2), con `ind_p` e `A*` estesi con zeri alla
  larghezza più grande se sono diversi (FNX-IR lo permette, `eq` vuole la stessa larghezza; tagliare alla più piccola
  sbaglia in 91 circuiti su 1.500, MISURATO dal revisore, rilievo 2) (le scritture del ciclo vanno prima della lettura
  del ciclo dopo; una scrittura fuori misura si ignora, quindi non deve passare);
- ogni uso di `d` diventa un uso di `D`.
Una lettura con un ingresso nell'indirizzo non si anticipa: chi la legge resta nella FPGA della memoria (X2). Sui chip
delle prove non ce ne sono (MISURATO, `letture-anticipate.txt`). Si anticipa ogni lettura anticipabile, non solo quelle
tagliate dalla divisione (più semplice e provabile da sola; il costo si misura; anticipare solo le tagliate è la voce B).
Prova da sola: il FNX-IR trasformato, nell'interprete della fase 1, dà gli stessi registri, memorie e uscite
dell'originale a ogni ciclo, e ogni `D` vale la lettura originale.

**X2. Divisione fra FPGA con copia (`compilatore/dividi_fpga.py`), come RepCut.** Sul FNX-IR dopo X1:
- **vertici** = pozzi: ogni registro (con il cono del suo `next`), ogni memoria (con i coni delle sue scritture e
  degli indirizzi `A*` delle sue letture anticipate), ogni uscita (con il suo cono). I coni si fermano ai registri e
  agli ingressi. Un pozzo il cui cono contiene una lettura di M non anticipata si unisce al vertice di M;
- **peso** di un vertice = somma, sulle operazioni del suo cono, di 1 / (numero di coni che la contengono): la somma
  dei pesi è il numero delle operazioni, e una FPGA porta il suo peso più le copie;
- **iperarchi:** (a) per ogni insieme di pozzi che condividono operazioni, un iperarco con peso = numero di quelle
  operazioni (tagliarlo vuol dire copiarle); (b) per ogni registro letto da altri pozzi, un iperarco fra il suo pozzo
  e i lettori, con peso = alfa × parole di 16 bit (tagliarlo vuol dire scambiarlo). Alfa = 1 (*deciso da Claude, da
  rivedere*: una copia costa cicli del core in ogni Vcycle, una parola scambiata costa banda dell'host, che sul ciclo
  di 35,96 µs pesa poco; il passo misura anche alfa = 0,25 e 4);
- KaHyPar 1.3.7 non modificato, stessa configurazione della fase 1 (km1, `km1_kKaHyPar_sea20.ini`), epsilon 3%, seme 1;
  ordine fisso di vertici e iperarchi (niente insiemi Python nell'ordine: il prototipo cambiava fra due corse);
  senza iperarchi (circuito piccolo) non si chiama KaHyPar, che in quel caso cade (segmentation fault, MISURATO dal
  revisore in 11 circuiti su 1.500): ogni vertice va, uno dopo l'altro, alla FPGA meno carica, come fa già `dividi.py` (guardia esistente; la
  prova 2 ha un circuito senza iperarchi);
- **forma compatta** per i chip grandi: per ogni operazione la lista dei pozzi che la contengono si calcola una volta
  per pozzo con un array di marcature, e gli iperarchi (a) si raggruppano per insieme di pozzi (come
  `misura_copia_64_scrivi.py`: firma di 128 bit dell'insieme). Il compilatore gira tutto nel venv, che non ha numpy:
  si usa `array` della libreria standard, niente pacchetti nuovi (*deciso da Claude, da rivedere*; la misura usa
  numpy 2.5.3 del python3 di sistema in un processo a parte). Picco MISURATO sul 64
  core: 2.760 MiB.
Ogni registro ha un padrone: la FPGA del suo pozzo (ISA §6). Ogni ingresso del chip va a tutte le FPGA che lo leggono, e in più la FPGA 0 li riceve tutti, anche quelli che nessuna
FPGA legge (ISA §6 vuole un posto per ogni parola; rilievo 4; codice `compila_fpga.pezzo`, `p == 0 or i in d.letti[p]`;
corretto il 17/12 alla revisione di fine fase: prima qui c'era scritto solo "un ingresso che nessuna FPGA legge").

**X3. Una FPGA = un FNX-IR suo, compilato dal compilatore di oggi.** Per ogni FPGA g si scrive un FNX-IR con le
operazioni dei suoi coni (le copie comprese), i suoi registri, memorie e uscite; ogni registro letto in g ma con il
padrone altrove diventa un ingresso `x:NOME` della stessa larghezza. Si compila con la stessa catena di oggi:
legalizzazione e bilanciamento come in `mgen.py`, poi `compila.compila` (che fonde le LUT e chiama `compila_k`; da solo
`compila_k` non fa LUT, rilievo 5 del giro 2; `esporta` passa da `compila` a `compila_k`), con due aggiunte piccole:
- `compila_k(..., esporta={parola di stato: casella})`: per ogni parola esportata, un nodo `xinvio` nel core del padrone
  che legge il `next` della parola e la manda con `XSEND #casella` (stesse regole di tempo di un `copia`: `t + L` ≤
  VCPL);
- gli ingressi `x:NOME` sono posti scritti dallo scambio, non dall'host: nell'unione (X4) diventano destinazioni della
  tabella `scambi` e posti copia del registro, con il valore iniziale del registro in `init` (lo scambio arriva solo fra
  due Vcycle: prima del primo la copia deve già valere R_0).

**X4. Unione (`compilatore/compila_fpga.py`).** Gli F programmi diventano uno: stessi NX, NY (lo stesso k per tutte
le FPGA, perché l'ISA ha un solo NX × NY), VCPL = il più grande, W = la più grande (oggi W dipende dalla memoria più grande del pezzo, `compila.py`
`parole_per_core`), core con il campo `fpga`; `scambi` = per (FPGA del
padrone, casella) la lista dei posti di `x:NOME` (parola giusta) in ogni altra FPGA; `registri`: padrone nella sua FPGA,
copie = quelle dentro la sua FPGA più una copia per ogni core che tiene `x:NOME` altrove (completata con i posti del
padrone per le parole che quel core non legge, come per F = 1); `ingressi`, `uscite`, `memorie` con la loro FPGA.
Caselle numerate da 0 per FPGA (al più 65.536, campo `#slot`). Il controllo è il caricamento di `modello_rif`
(tutti i controlli dell'ISA), poi l'esecuzione.

**X5. Scelta di k.** Per F dato: k della serie 1, 2, 4, ... fino a 256 per tutte le FPGA, e il più piccolo con VCPL al
più 1,05 volte il migliore (la regola di C5a).

**X6. Conti dello scambio (per T8).** Per ogni coppia (da, a): parole di 16 bit per Vcycle; totale; il massimo che entra
ed esce da una FPGA. Il tempo di scambio t_x resta un parametro di T8 (0, 2, 5, 10 µs) finché la fase 3a non lo misura.

## 3. Prove (regola: nessuna prova senza un errore che prenderebbe)
1. `test_anticipa.py`: i 27 casi di `test_memorie.py` della fase 1 e circuiti a caso con memorie (letture in catena,
   più porte di scrittura sullo stesso indirizzo, indirizzi fuori misura, letture che non si anticipano), trasformati
   con X1 e confrontati con l'originale nell'interprete a ogni ciclo (registri, memorie, uscite, e `D` = lettura
   originale); Rocket piccolo 2.000 cicli. Fra i circuiti a caso anche indirizzi di lettura e scrittura di
   larghezze diverse.
2. `test_compila_fpga.py`: i 35 casi della fase 1 compilati con F = 2, 4, 8 (dove hanno abbastanza pozzi) ed eseguiti
   in `modello_rif` e nel modello C++ (`DOPPIO`), stato per nome uguale all'interprete a ogni ciclo; in più circuiti a
   caso con valori iniziali dei registri diversi da 0 (i Rocket non ne hanno: senza questi il guasto "copia senza
   `init`" non si vede, rilievo 5) e una divisione dei pozzi anche a caso; nessun registro con
   padrone in due FPGA; caselle scritte una volta; due corse danno la stessa divisione e lo stesso programma
   (stesso sha256); con F = 1 le istruzioni di ogni chip sono le stesse di `compila()` di oggi.
3. Rocket piccolo e grande con F = 2, 4, 8 nel modello C++ (`corri`): 24.000 e 26.000 cicli, sha256 dello stato per
   nome uguale all'interprete a ogni ciclo, programma di prova giusto (0xC0FFEE01). PicoRV32 con F = 2 col banco reattivo.
4. Guasti (ognuno deve far fallire una prova): `D` con valore iniziale 1; indirizzi tagliati alla larghezza più
   piccola; scritture del bypass in ordine inverso;
   bypass senza il controllo "fuori misura"; costante della profondità troppo stretta; registro dell'indirizzo letto al posto del suo `next`; catena di letture
   non sostituita; `XSEND` tolto; casella sbagliata; copia senza `init`; peso di copia ignorato (una FPGA vuota);
   lettura non anticipabile lasciata in un'altra FPGA; una parola di un ingresso del chip non mandata a una FPGA che la
   legge.
5. Misure (`risultati/fra-fpga.txt`): per Rocket piccolo e grande F = 1, 2, 4, 8; per il Rocket a 64 core F = 4 e 8
   (con F = 1 e 2 sono circa 2 milioni di istruzioni, più di 4.096 per core anche a k = 256: STIMATO dal revisore,
   rilievo 6; si prova comunque F = 2 e si scrive perché non sta); operazioni prima e dopo
   X1, copie, k scelto, VCPL, parole scambiate per coppia, tempo del compilatore, memoria di picco.

## 4. Rischi e catena (tutte a 0 €)
- **Memoria sul Rocket a 64 core** (in fase 1 k = 8 superava 10,7 GB): forma compatta di X2 e una FPGA compilata alla
  volta. B: Rocket a 32 core per i numeri a 8 FPGA (piano B di PROGETTO T7).
- **Gruppo di memorie che non si divide** (limite sui chip piccoli, sopra): non tocca il 64 core e lr10. Se un chip
  grande avesse un gruppo più grande di una FPGA divisa per F: B: per ogni lettura scegliere fra anticiparla (il cono
  `A*` va con la memoria) e tenere con la memoria chi legge il dato (va con la memoria il cono di chi legge), il più
  piccolo dei due (è l'unica voce che toglie il cono `A*` di una lettura grossa: sul piccolo una lettura sola fa
  4.365 operazioni del gruppo); C: scritture ritardate di un ciclo con il loro bypass (riduce solo la parte delle
  scritture, non `A*`).
- **Troppe copie** (1,56 volte a F = 8 sui Rocket piccoli; 1,17 sul 64 core, MISURATO): B: alfa ed epsilon diversi,
  misurati; C: anticipare solo le letture tagliate (meno operazioni); D: vertici più grossi (pozzi uniti per modulo
  RTL prima di KaHyPar); E: la voce D del progetto (copia anche fra core).
- **VCPL peggiore perché i registri dallo scambio arrivano solo a inizio Vcycle:** atteso piccolo (sono valori del
  ciclo prima, pronti dal ciclo 0); si misura contro F = 1 con lo stesso k.
- **Un chip che non si anticipa** (ingresso nell'indirizzo): la memoria tira con sé chi legge; resta corretto, solo
  meno bilanciato.

## 5. Stima (da senior, lavoro per lavoro, STIMATO)
Base: i passi già fatti della fase 2 (MISURATO, `REGISTRO-GSTACK.md`): C5a 1 h stimata, 125 min veri con le
revisioni; C5 1,5 h, 152 min; T4 6 h stimate, 44 min di codice più 3 h 35 min di revisioni. Le stime del codice erano
troppo alte, quelle delle revisioni troppo basse: qui le separo.
| Lavoro | Stima | Motivo |
|---|---|---|
| X1 `anticipa.py` + prova 1 | 1 h | trasformazione di un grafo già noto, prova con l'interprete esistente |
| X2 `dividi_fpga.py` (forma compatta) | 1 h | il prototipo c'è; la forma compatta e l'ordine fisso sono il lavoro nuovo |
| X3-X4 sotto-circuiti, `xinvio`, unione | 1,5 h | tocca il calendario e il formato del programma: la parte che si rompe |
| Prove 2-4 e guasti | 1 h | riuso di `test_compila_fase1`, `prova_rocket_cpp` e `test_guasti` |
| Misure (prova 5) | 1,5 h | corse lunghe sui Rocket (circa 2 min l'una nel C++); sul 64 core solo X1 prende 91 s e
2,7 GB (MISURATO dal revisore), e la divisione e 4-8 compilazioni di circa 200.000 operazioni l'una sono di più |
| Revisioni (review completa e revisore esterno, 3-5 giri) | 3 h | come T4 |
| **Totale** | **9 h** (codice 6 h, revisioni 3 h) | fascia mezza-doppia: 4,5-18 h |
Se il tempo vero esce dalla fascia, il codice si rivede da capo (regola del progetto).

## 6. Cosa non cambia
F = 1: nessun cambio di comportamento (X1 non si applica; `esporta` vuoto). Tutte le prove di oggi devono restare uguali.

## 7. T7 fatto (16/12/2026)
- **Codice** (`lab/rtl-fpga/fase2/compilatore/`): `anticipa.py` (X1), `dividi_fpga.py` (X2, forma compatta con `array`),
  `compila_fpga.py` (X3-X5), nodo `xinvio` in `calendario.py` e `XSEND` in `compila.py` (`esporta`, vuoto con F = 1);
  `--F` in `modello/prova_rocket_cpp.py` e `prova_pico_cpp.py`; `analisi/misura_fra_fpga.py` (prova 5).
- **Differenza dal piano: X1 voce B attivata (deciso da Claude, da rivedere).** Anticipare tutte le letture allunga il
  cammino critico: Rocket piccolo, k = 32, cammino 83 -> 122 istruzioni, VCPL 1.531 -> 1.978 (MISURATO,
  `/tmp/t7/vcpl_ant.py`, scratch). Il piano diceva "il costo si misura; anticipare solo le tagliate è la voce B": dopo
  X2 si rifà X1 solo per le letture il cui registro D è letto in un'altra FPGA, più la catena dei loro indirizzi, e si
  ricalcolano i coni con la stessa divisione dei pozzi (`dividi_fpga(..., fissa=...)`, che si ferma se due pozzi dello
  stesso vertice finiscono in due FPGA). Letture anticipate: piccolo 10, 20, 29 su 43 a F = 2, 4, 8; grande 53, 54, 64
  su 95.
- **Prove (MISURATE):**
  1. `test_anticipa.py`: 1.500 circuiti a caso, 3.764 letture anticipate (857 in catena), 1.835 non anticipabili, 0
     differenze; Rocket piccolo 2.000 cicli uguale (43 letture su 43); con `--fase1` i 35 casi della fase 1 uguali
     (6 letture anticipate).
  2. `test_compila_fpga.py`: 300 circuiti a caso (F 2-8, k 1-4, L 1-14; 150 con la divisione a caso; 286 con scambi e
     valori iniziali diversi da 0) uguali all'interprete, anche nel modello C++ (`DOPPIO`, come fa `modello/test/test_compilati.py --fpga`); 102
     compilazioni dei casi della fase 1 con F = 2, 4 e 8 uguali (3 non stanno: `F_LARGO`, più di 2.048 registri in un
     core, come con F = 1); ingresso `x:` fermato; DivisioneFpga data uguale alla funzione che la fa; circuito senza iperarchi (la prova controlla che la divisione passi dalla guardia e non da
     KaHyPar); due compilazioni uguali; con F = 1 lo stesso programma di oggi.
  3. Rocket piccolo (24.000 cicli) e grande (26.000) con F = 2, 4, 8 nel modello C++ (`corri`): stato per nome uguale
     all'interprete a ogni ciclo, e l'interprete sul FNX-IR con le letture anticipate uguale a quello sull'originale a
     ogni ciclo; programma di prova giusto (0xC0FFEE01, 0x2D13DE8) in tutte e 6. PicoRV32 con F = 2 col banco
     reattivo: 621.533 cicli uguali, firmware 'ok\n' (`risultati/fra-fpga.txt`).
  4. `test_guasti_fpga.py`: 23 guasti, tutti presi (fra i nuovi: guardia senza iperarchi tolta, presa perché KaHyPar
     cade con segmentation fault, cioè il caso che la guardia evita; controllo degli ingressi `x:` tolto; DivisioneFpga
     data ignorata) (prima controlla che senza guasti le prove passino). Il guasto
     "peso delle copie ignorato" del piano non c'è: cambia la qualità della divisione, non il risultato, quindi nessuna
     prova di correttezza lo può prendere; la qualità la mostrano le misure.
  5. Misure: sotto e in `risultati/fra-fpga.txt`. **alfa** (peso di una parola scambiata contro un'operazione
     copiata; i pesi degli iperarchi sono moltiplicati per 4 prima di arrotondare, così alfa = 0,25 non diventa 1),
     F = 4 con k fisso: Rocket piccolo (k 16) alfa 0,25 / 1 / 4: VCPL 1.498 / 1.987 / 1.987, operazioni 1,200 / 1,247 /
     1,256 volte il chip, parole 720 / 624 / 606; Rocket grande (k 32): VCPL 2.215 / 1.789 / 1.747, operazioni 1,264 /
     1,233 / 1,253, parole 2.185 / 1.935 / 1.941. Nessuna tendenza chiara oltre il rumore della divisione: resta
     alfa = 1 (il seme di KaHyPar cambia il VCPL più di alfa: piccolo, 4 semi, VCPL 1.471-2.040 con ogni alfa,
     MISURATO dal revisore A del giro 2). **Memoria** (picco del processo, MISURATO): 63-66 MiB sul piccolo e 142-151
     MiB sul grande con k fisso. Con il k scelto dalla regola il compilatore teneva i programmi di tutti i k: ora di
     ogni k tiene solo il VCPL e ricompila il k scelto; a F = 4 il picco scende poco (piccolo 116 -> 101 MiB, grande
     269 -> 241 MiB, MISURATO dal revisore A). **Rocket a 64 core a F = 8 (MISURATO, solo compilazione; SUPERATO: il FNX-IR era di prima del convertitore C0,
     con una catena di 8.191 mux che C0 non fa più, vedi `CATENE-MUX.md`; si rifà in T6):** finisce
     in 44 minuti (dividere 504 s, compilare 2.099 s) con picco 5.999 MiB: la memoria non viene dai k ma dalle 8 FPGA
     da circa 200.000 operazioni ciascuna. k = 256, operazioni 1,079 volte il chip, 34.959 parole scambiate, km1
     152.799. **VCPL 115.982, ma solo per la FPGA 7: le altre 7 sono fra 30.138 e 31.811** con lo stesso numero di
     operazioni. **Rifatto sul FNX-IR di oggi (MISURATO, `risultati/fra-fpga.txt` in fondo):** 1.470.854
     operazioni, k = 256, **VCPL 4.193** (FPGA 2; le altre 2.613-2.683), operazioni 1,055 volte il chip, 34.770 parole
     scambiate, picco 5.795 MiB, 37 minuti. Il VCPL con F = 1, F = 4 e il tentativo a F = 2 (chiesti da §3, non fatti), la
     riduzione della memoria e la corsa nel modello passano a T6 (Rocket a
     64 core), con il Rocket a 32 core come piano B.
- **Numeri (MISURATI, k uguale in ogni FPGA, scelto dalla regola di C5a; F = 1 da `risultati/modello-cpp.txt`):**
  | chip | F = 1 | F = 2 | F = 4 | F = 8 |
  |---|---|---|---|---|
  | Rocket piccolo: k, VCPL | 32, 1.531 | 16, 1.546 | 16, 1.987 | 8, 1.490 |
  | copie (operazioni in più), parole scambiate per ciclo | - | 519, 168 | 2.760, 624 | 5.210, 1.220 |
  | Rocket grande: k, VCPL | 64, 1.847 | 32, 1.855 | 32, 1.789 | 32, 2.174 |
  | copie, parole scambiate | - | 2.277, 835 | 7.135, 1.935 | 11.296, 3.291 |
  Il grande a F = 8 è rifatto col codice dopo il giro 1 (pesi degli iperarchi x 4), corsa lunga compresa (26.000 cicli
  uguali, programma di prova giusto): prima era VCPL 2.168, copie 11.279, 2.935 parole; le altre colonne non cambiano (rifatte dai revisori del giro 2 col codice nuovo, stessi numeri).
  PicoRV32 F = 2: k = 4, VCPL 731 (come F = 1), 102 parole. Sui due Rocket, che stanno in una FPGA sola, più FPGA non
  abbassano il VCPL: il cammino critico resta, e le FPGA più cariche hanno il gruppo di memorie (§ in cima). Il Rocket
  a 64 core è il caso per cui servono più FPGA (T6).
- **Revisione del codice, giro 1** (`gstack/17-review-fra-fpga-codice.md`): review completa con tutti gli specialisti
  (A: PULITO, 2 medi e 2 bassi; B: PULITO, 1 medio e 5 bassi) e revisore esterno nuovo (PULITO, 1 basso). Corretti:
  guardia senza iperarchi davvero provata e guasto nuovo; pesi degli iperarchi x 4; misure con alfa e di memoria;
  `divisione` accetta anche una DivisioneFpga; errore chiaro per un ingresso del chip che comincia con `x:`; `--fase1`
  in `test_anticipa`; F = 8 nei casi della fase 1; alfa passato anche alla divisione fissa della voce B; lista inutile
  tolta; ricerca O(R²) del padrone tolta; commento sbagliato corretto. Scritto e non cambiato: la FPGA 0 riceve tutti
  gli ingressi del chip (le altre solo quelli che leggono), come nel piano (rilievo 4).

## 8. T6: Rocket a 64 core con F = 1, 2, 4 (16-17/12/2026, MISURATO, `risultati/fra-fpga.txt` in fondo)
- **Il `k` del compilatore fra FPGA è per FPGA:** F = 8 con k 256 vuol dire 2.048 core in tutto (rilievo del
  revisore esterno di T8, 17/12; la tabella del §7 va letta così: il Rocket grande a F = 8 con k 32 ha 256 core).
- Stesso FNX-IR (sha cc58e7341675cf68), k 256 per FPGA: **F = 1** si ferma in KaHyPar per memoria (tetto 8 GB);
  **F = 4** non entra nei registri (un core con 3.082 registri, il massimo è 2.048); **F = 2** si ferma in KaHyPar per
  memoria sia con 8 GB sia con 11,5 GB (macchina libera). Solo F = 8 si compila (VCPL 4.193, §7).
- Piano B per F = 1, 2, 4 (non necessario per il traguardo, che usa 8 FPGA): meno core per FPGA (k 128 o 64), o
  KaHyPar con una configurazione che usa meno memoria. Si fa solo se serve un confronto fra numeri di FPGA.
- **Corsa del 64 core a F = 8 nel modello C++ (17/12, MISURATO, `risultati/catene-mux.txt` in fondo):** con le catene
  ad albero, k 256 per FPGA (2.048 core), VCPL 3.394, 2.212.748 istruzioni per Vcycle. 2 Vcycle uguali fra
  `modello_rif` e modello C++; 300 cicli con `corri` uguali all'interprete della fase 1 a ogni ciclo (sha256 di
  uscite, registri e memorie), e il FNX-IR con le letture anticipate uguale all'originale a ogni ciclo (finestra
  corta: reset alto in [0, 20) e [150, 170), programma di prova non controllato). `corri` 6,0
  Vcycle/s con l'hash, 9,1 senza; compilazione 2.058 s; corsa intera 2.474 s con `ulimit -v` 13 GB. Memoria: la prima
  corsa si è fermata (MemoryError) alla costruzione dell'interprete con compilazione e `modello_rif` ancora vivi;
  `prova_rocket_cpp.py` ora li libera prima. Il picco non è stato misurato con uno strumento (RSS visto a mano fino
  a 6,6 GB durante la compilazione).
- **Cosa ferma le FPGA dopo le catene (17/12, MISURATO, `analisi/attese.py`, `risultati/attese.txt`):** sulla catena
  di nodi che decide il VCPL, la FPGA più lenta (3.394) perde 2.187 cicli in attesa (1.865 di operazioni che
  aspettano un core occupato da altro lavoro, 178 di un invio, 144 dello scambio finale); la più veloce (2.521) ne
  perde 1.643 (versione di `attese.py` che non contava il ritardo del primo nodo della catena, 1 ciclo su 1.121 sul
  Rocket grande; il 64 core non è stato rifatto). Le dipendenze vere pesano circa un terzo. È il caso della voce C di `COMPILATORE.md` §5 (calendario a
  lista lontano dal cammino critico). Un primo prototipo (priorità rifatte dai cicli persi sulla catena, 8 giri,
  `analisi/calendario_ripetuto_prova.py`) guadagna poco: Rocket grande F = 8 k 8 da 2.427 a 2.427 (singole FPGA fino
  a −11%), F = 1 da 1.465 a 1.458, Rocket piccolo da 1.232 a 1.230. Serve un'idea migliore (per esempio spostare
  istruzioni fra core o dividere tenendo conto del calendario): si pianifica come voce C, con plan-eng-review.
- **Perché la FPGA 2 è lenta (17/12, MISURATO, `analisi/fpga_lenta.py --cammino` e `analisi/catene_mux_misura.py`,
  uscita in `risultati/fpga-lenta.txt`):** a F = 8, k 256, la FPGA 2 ha un cammino critico di 273 istruzioni, le
  altre sette di 125. Il carico dei core è simile (core più carico 1.246 istruzioni sulla FPGA 2, 1.251-1.296 sulle
  altre), quindi i 4.193 cicli contro 2.613-2.683 vengono dal cammino, non dal carico. Il cammino è fatto di 262 `MUX`
  su 273. Nel FNX-IR è una catena di priorità di 259 `mux` da 64 bit che continua nel terzo argomento
  ("altrimenti"), con condizioni `eq` (259 su 261), ogni mux intermedio letto una sola volta: è esattamente la forma
  di `CATENE-MUX.md` §1. La FPGA 2 è quella con la memoria `mem/srams/mem` (la più grande, 524.288 bit). Il passo
  di `CATENE-MUX.md` torna necessario (vedi il suo "Stato" del 17/12).
- **Dopo le catene ad albero (17/12, MISURATO, `risultati/catene-mux.txt`):** F = 8, k 256: VCPL 4.193 -> 3.394; la
  FPGA con `mem/srams/mem` resta la più lenta (3.394, cammino 104), le altre 2.521-2.734 (cammino 93, 114 sulla FPGA 6).
- **Dopo lo spostamento di alberi (voce C, 17/12, MISURATO, `risultati/sposta-64core-cpp.txt`, SPOSTA.md §4):**
  3.394 -> 2.927; la FPGA 3 resta la più lenta, le altre uguali; modello C++ uguale all'interprete per 300 cicli,
  5,2 Vcycle/s con l'hash e 8,0 senza (una corsa sola).
