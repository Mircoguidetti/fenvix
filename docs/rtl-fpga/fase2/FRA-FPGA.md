# Piano del livello fra FPGA del compilatore e del programma degli scambi (PROGETTO-fase2 T2, T3 passo 3, T7) (16/12/2026)

## Cosa ha verificato / cosa NON ha verificato
- **Verificato (MISURATO, 16/12, `fase2/analisi/misura_copia_fpga.py`, uscita in `fase2/risultati/copia-fpga.txt`):**
  un prototipo della divisione fra F FPGA con copia della logica (sezione 2, X2) su Rocket piccolo e grande. Copie
  (operazioni in più) e parole scambiate per ciclo:
  | chip | F = 2 | F = 4 | F = 8 |
  |---|---|---|---|
  | Rocket piccolo (12.477 operazioni) | 2,5%, 98 parole | 8,4%, 408 | 26,8%, 968 |
  | Rocket grande (32.565 operazioni) | 1,7%, 265 | 5,1%, 778 | 14,1%, 1.641 |
  Sul Rocket grande a F = 8 la FPGA più carica ha 5.333 operazioni contro 4.071 di una divisione perfetta (1,31
  volte). KaHyPar ci mette meno di 2 s. A F = 8 il numero delle copie del Rocket piccolo cambia di poco fra due corse
  (3.324 e 3.347: l'ordine degli insiemi Python non è fisso).
- **Verificato (MISURATO):** i coni dei pozzi si sovrappongono molto: la somma delle loro grandezze è 16,3 volte le
  operazioni sul Rocket piccolo e 27,5 sul grande (`/tmp/t7/coni.py`, scratch). Per questo la copia va contata, non
  supposta piccola.
- **Verificato (MISURATO):** sul Rocket a 64 core (62 MB di FNX-IR) il prototipo finisce la memoria (MemoryError sotto
  `ulimit -v` 8 GB) perché tiene i coni come insiemi Python: il codice vero usa una forma compatta (X2), e c'è il piano
  B del progetto (Rocket a 32 core).
- **Verificato (lettura dei contratti):** FNX-IR §1: le memorie partono a 0, una lettura fuori misura dà 0, una
  scrittura fuori misura si ignora, le scritture si applicano nell'ordine del testo. ISA §5-6: `XSEND`, tabella degli
  scambi, padrone e copie fra FPGA esistono già, e i due modelli (Python e C++) li eseguono e li provano (prove di
  `test_modello.py` con F = 2; `test_fuzz.py` del C++ con 2-6 caselle). Il compilatore oggi fa solo F = 1.
- **NON verificato:** che la copia resti così bassa sul Rocket a 64 core (lo misura il passo); il tempo dello scambio
  t_x (lo misura la fase 3a); la qualità del calendario quando i registri arrivano dallo scambio (lo misura il passo).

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
  di memorie del T2 funzionano da sole); poi, per ogni scrittura di M **nell'ordine del testo**,
  `dato = mux(en_p & (ind_p == A*) & (A* < profondità), dato_p, dato)` (le scritture del ciclo vanno prima della lettura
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
- **forma compatta** per i chip grandi: per ogni operazione la lista dei pozzi che la contengono si calcola una volta
  per pozzo con un array di marcature (numpy), e gli iperarchi (a) si raggruppano per insieme di pozzi con un
  dizionario di tuple; la memoria si misura sul Rocket a 64 core prima di andare avanti.
Ogni registro ha un padrone: la FPGA del suo pozzo (ISA §6). Ogni ingresso del chip va a tutte le FPGA che lo leggono.

**X3. Una FPGA = un FNX-IR suo, compilato dal compilatore di oggi.** Per ogni FPGA g si scrive un FNX-IR con le
operazioni dei suoi coni (le copie comprese), i suoi registri, memorie e uscite; ogni registro letto in g ma con il
padrone altrove diventa un ingresso `x:NOME` della stessa larghezza. Si compila con `compila.compila_k` come oggi
(legalizzazione, LUT, bilanciamento, divisione fra core, calendario, registri), con due aggiunte piccole:
- `compila_k(..., esporta={parola di stato: casella})`: per ogni parola esportata, un nodo `xinvio` nel core del padrone
  che legge il `next` della parola e la manda con `XSEND #casella` (stesse regole di tempo di un `copia`: `t + L` ≤
  VCPL);
- gli ingressi `x:NOME` sono posti scritti dallo scambio, non dall'host: nell'unione (X4) diventano destinazioni della
  tabella `scambi` e posti copia del registro, con il valore iniziale del registro in `init` (lo scambio arriva solo fra
  due Vcycle: prima del primo la copia deve già valere R_0).

**X4. Unione (`compilatore/compila_fpga.py`).** Gli F programmi diventano uno: stessi NX, NY (lo stesso k per tutte
le FPGA, perché l'ISA ha un solo NX × NY), VCPL = il più grande, core con il campo `fpga`; `scambi` = per (FPGA del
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
   originale); Rocket piccolo 2.000 cicli.
2. `test_compila_fpga.py`: i 35 casi della fase 1 compilati con F = 2, 4, 8 (dove hanno abbastanza pozzi) ed eseguiti
   in `modello_rif` e nel modello C++ (`DOPPIO`), stato per nome uguale all'interprete a ogni ciclo; nessun registro con
   padrone in due FPGA; caselle scritte una volta.
3. Rocket piccolo e grande con F = 2, 4, 8 nel modello C++ (`corri`): 24.000 e 26.000 cicli, sha256 dello stato per
   nome uguale all'interprete a ogni ciclo, programma di prova giusto (0xC0FFEE01). PicoRV32 con F = 2 col banco reattivo.
4. Guasti (ognuno deve far fallire una prova): `D` con valore iniziale 1; scritture del bypass in ordine inverso;
   bypass senza il controllo "fuori misura"; registro dell'indirizzo letto al posto del suo `next`; catena di letture
   non sostituita; `XSEND` tolto; casella sbagliata; copia senza `init`; peso di copia ignorato (una FPGA vuota);
   lettura non anticipabile lasciata in un'altra FPGA; una parola di un ingresso del chip non mandata a una FPGA che la
   legge.
5. Misure (`risultati/fra-fpga.txt`): per Rocket piccolo, grande e a 64 core, F = 1, 2, 4, 8: operazioni prima e dopo
   X1, copie, k scelto, VCPL, parole scambiate per coppia, tempo del compilatore, memoria di picco.

## 4. Rischi e catena (tutte a 0 €)
- **Memoria sul Rocket a 64 core** (in fase 1 k = 8 superava 10,7 GB): forma compatta di X2 e una FPGA compilata alla
  volta. B: Rocket a 32 core per i numeri a 8 FPGA (piano B di PROGETTO T7).
- **Troppe copie a F = 8** (26,8% sul piccolo, che però sta in una FPGA sola): B: alfa e epsilon diversi, misurati;
  C: anticipare solo le letture tagliate (meno operazioni); D: vertici più grossi (pozzi uniti per modulo RTL prima di
  KaHyPar); E: la voce D del progetto (copia anche fra core).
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
| Misure (prova 5) | 0,5 h | corse lunghe sui Rocket (circa 2 min l'una nel C++) |
| Revisioni (review completa e revisore esterno, 3-5 giri) | 3 h | come T4 |
| **Totale** | **8 h** (codice 5 h, revisioni 3 h) | fascia mezza-doppia: 4-16 h |
Se il tempo vero esce dalla fascia, il codice si rivede da capo (regola del progetto).

## 6. Cosa non cambia
F = 1: nessun cambio di comportamento (X1 non si applica; `esporta` vuoto). Tutte le prove di oggi devono restare uguali.
