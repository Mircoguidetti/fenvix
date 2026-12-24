# La corsia nel compilatore (C2), i riporti (C4) e i due chip contro Verilator (C5a), 24/12/2026

**Cosa vendiamo e a chi** (`../PIANO-v4.md` r. 40-42): ore di simulazione RTL più veloci di Verilator, dentro la CI, a startup di chip. Qui non ci sono numeri di mercato.
Piano: `PIANO.md`. Codice: `lab/rtl-fpga/lane-compiler/`. Uscite delle prove: `risultati/`. Costo 0 €. Nessun file di altri è cambiato. Sviluppato sul commit 3e218e8e; alla fine riverificato sul ramo di oggi (3b92586d; il commit dopo, 4d632f3d, non tocca nessun file letto): dei 71 file letti ne sono cambiati due, che non toccano quello che si usa qui; prove delle regole passate e i due programmi uguali byte per byte.

## Cosa ha verificato / cosa NON ha verificato
- **MISURATO:** il compilatore fa programmi `isa` = 5 completi, con le istruzioni codificate, e girano giusti: 2.749 programmi da 2.400 circuiti a caso (2.050 con la corsia, 699 senza) e due chip veri, PicoRV32 con tutto il firmware e Rocket piccolo, uguali a Verilator e all'interprete.
- **NON verificato:** il programma dentro il circuito intero della v4 (non c'è ancora): solo le parole della corsia sono entrate nel suo Verilog vero, in simulazione (P8). La velocità in secondi: qui ci sono solo cicli.
  Più di una FPGA: il programma si ferma e lo dice. La corsia con più FPGA è un lavoro a parte, dopo la seconda parte del compilatore v4 (lotti, scadenze, `XRCV`), che lascia fuori la corsia (`../compilatore-v4/PIANO-compilatore-v4.md` r. 141). lr10 e i Rocket grandi: è il passo C5b.
- **Limiti che restano:** una catena lunga riempie due posti della corsia, e la scelta del posto non guarda quante parole di programma restano: un circuito molto grande su pochissimi core (5.500 istruzioni su un core solo) si rifiuta con il motivo, non esce sbagliato.
- **Registri dei core normali:** se non bastano si prova un altro calendario, ma non si rallenta l'arrivo dei valori né si anticipano le scritture dello stato, quindi una parola di stato può occupare due registri. Si rifiuta con il motivo un chip con più di circa 900 parole di stato per core (visto: 900 contatori da 16 bit su un core solo), o dove un core legge più di circa 500 parole di ingresso (visto con 517). PicoRV32 e Rocket piccolo sono lontanissimi. **Per C5b:** se lr10 ci arriva, la strada c'è: scrivere prima lo stato. Un revisore l'ha provata su quel chip: 918 registri invece di 1.803, 20 cicli in più.
- **Non sempre il più corto possibile:** la ricerca si ferma al primo programma più corto di quello senza corsia. Fra le corsie più piccole a volte ce n'è uno migliore (visto 122 cicli contro 147 su un circuito inventato): sul Rocket provarle costa 3 secondi e non ne trova; per gli altri lo valuta C5b. Tante copie in uscita della stessa parola partono tutte da un core.
- **Altri limiti, tutti con un rifiuto che dice il motivo:** al più 8.160 parole in entrata e 8.160 in uscita (130.560 bit), e la stessa parola in più di circa 4.000 uscite; al più 256 parole di ingresso per core del toro. Una somma sola di molte migliaia di bit, letta tutta dagli ingressi, può non stare nei registri di un posto solo; il confine esatto non l'ho cercato. Se nessuna uscita dipende da un registro o da una memoria, il chip si rifiuta e dice di usare `--keep-dead-state`. Tori con centinaia di core in fila (800 × 1) sono lenti da compilare: il tempo è nel divisore (`o8.py`), che qui non si tocca.
- **Divisione e resto** si rifiutano con il motivo: è un limite del compilatore v4 (`LEGALIZZAZIONE.md`, L6), che qui si usa com'è.
- **Il confronto con e senza corsia può favorire un po' la corsia** quando un ingresso è letto e va anche in uscita: il programma senza corsia può essere fino al 9% più lungo del necessario (675 cicli contro 621, chip inventati). I due chip veri non sono toccati.
- **Limite del controllo finale:** confronta il programma con il chip già tradotto in parole da 16 bit. La traduzione prima (compilatore v4, non toccata) la coprono solo i confronti con l'interprete e con Verilator.

## In breve
1. **C2 è fatto.** Dal chip esce un programma con la corsia, controllato in due modi prima di scriverlo. È spento per difetto: nessun altro compilatore lo chiama.
2. **C5a è fatto.** PicoRV32: 621.533 cicli di firmware, stesso testo e stesso valore finale. Rocket piccolo: 24.000 cicli, con il secondo reset a metà. Zero differenze.
3. **C4 è fatto.** Zero riporti spezzati, su ogni calendario provato e sul programma finito. Se si toglie la regola, sul Rocket la compilazione si ferma; sul PicoRV32 no, perché lì la regola non cambia niente.

## 1. I due chip (MISURATO)
Toro 8 × 8, memorie in 1 core su 4, semi 1, 2 e 3, stato tenuto tutto.

| | PicoRV32 | Rocket piccolo |
| --- | --- | --- |
| Cicli per ogni ciclo del chip (VCPL), senza corsia: il migliore dei tre semi | 708 (seme 1) | 1.226 (seme 2) |
| VCPL con la corsia: il migliore dei tre semi | **187** (seme 1) | **551** (seme 1, che senza corsia fa 1.238) |
| Istruzioni nella corsia / in tutto (contando invii e scritture di stato) | 1.256 / 2.974 | 3.394 / 19.323 |
| Cicli confrontati (P7) | 621.533, tutto il firmware | 24.000 |
| Registri e memorie uguali all'interprete, ogni ciclo, ogni bit | 142 e 1 | 719 e 41 |
| Registri confrontati anche con Verilator | 142 | 702 |
| Bit uguali a Verilator / bit che dipendono da X e che Verilator non dice | 1.219.438.271 / 82.051.831 | 204.700.702 / 4.844.803.298 |
| Letture di riporto nella corsia, e volte in cui il riporto valeva 1 | 0 | 6, e 8.804 volte |
| Alla fine | `ok`, 3331305460, come nella fase 1 | firma 0xc0ffee01, valore 0x2d13de8, quello atteso |

- **Questi VCPL non si confrontano con quelli della rimisura** (`../riporti-corsia/RIMISURA.md`: 694 sul Rocket piccolo). Qui dentro ci sono gli ingressi e le uscite (`XRCV`, `XSEND`), là no; sono diversi anche la forma delle memorie, i semi e lo stato tenuto.
- "Senza corsia" è `--no-lane`: le stesse correzioni di priorità e gli stessi core. **Non è un guadagno di velocità del prodotto:** mancano la frequenza, il trasporto e più chip.
- **Sul Rocket Verilator dice solo il 4% dei bit** (gli altri dipendono da valori iniziali a caso). Per questo nello stesso giro c'è anche l'interprete del FNX-IR, che dice tutti i bit: è lui la prova piena.
- **Sul PicoRV32 la corsia non ha riporti,** quindi per C4 il chip vero che conta è il Rocket.

## 2. Le prove

**Su quale versione.** Regole, P3 e P4 sono sulla versione finale. P1, P2 e P5-P9 sono state fatte poco prima: dopo, nel codice che compila non è cambiato niente; sono cambiati il controllo a parte (`verify_program.py`, due rifiuti con il motivo in più), le prove e l'elenco dei cambi uguali. Per questo non sono state rifatte.

| # | Prova | Esito (MISURATO) |
| --- | --- | --- |
| Regole | `tests.py` | passa: 47 su 47; una ha 59 casi scritti a mano per il controllo a parte |
| P1 | il nostro calendario contro quello Python di riferimento, nodo per nodo | passa: 300 circuiti, 1.073 calendari (464 con la corsia), 139.947 nodi uguali; più i due chip (6 calendari, 63.729 nodi) |
| P2 | circuiti a caso, compilati ed eseguiti, contro l'interprete | passa: 2.400 circuiti, 2.749 programmi eseguiti, 16.494 cicli, 0 differenze. 37 circuiti li rifiuta il compilatore v4, 209 programmi non stanno nei banchi rimpiccioliti apposta. Riporto a 1 nella corsia in 782 programmi |
| P3 | programmi rovinati apposta | passa: 9.698 programmi rovinati da 400 circuiti. 1.035 accettati, tutti giusti quando si eseguono; 35 fermati solo dal contratto, quindi servono tutti e due i controlli; ogni tipo di errore è capitato almeno una volta |
| P4 | un guasto alla volta nel nostro codice | passa: 1.277 cambi, 0 sfuggiti. 1.180 visti, 7 non finiscono mai, 17 non si compilano, 73 dichiarati uguali con il motivo in `equal_changes.txt`. In due corse, sei file e tre file, tutti nella versione finale |
| P5 (C4) | riporti | passa: 300 circuiti, 7.839 legami controllati, 0 spezzati; più i due chip |
| P6 | l'esecutore veloce contro l'interprete `isa` = 5, registro per registro | passa: 200 circuiti, 13.168.640 registri uguali; sui due chip 40 cicli e 5.406.720 registri ciascuno, da metà corsa |
| P7 (C5a) | i due chip contro Verilator e interprete | passa, tabella del §1. I due programmi sono quelli della versione finale: ricompilati alla fine, sono uguali byte per byte a quelli eseguiti. |
| P8 | le parole della corsia dei due chip dentro `corsia.v` in Verilator | passa: PicoRV32 1.256 parole e 50.240 scritture e invii uguali in 40 cicli; Rocket 3.394 parole e 135.760. Il banco vede ogni campo spostato di un bit |
| P9 | chip grandi di nove forme: nessun rifiuto senza motivo. Un rifiuto è scusato solo se il chip usa più di un terzo di qualche posto della macchina | passa: 300 chip, 267 compilati ed eseguiti giusti, 33 rifiutati con un motivo vero |

**I riporti nel dettaglio (C4).** Un `SEND` perde il riporto, quindi le istruzioni di una catena devono stare tutte nella corsia o tutte in un core.
- **Durante la ricerca:** ogni legame si ricontrolla dopo ogni divisione, a ogni passo: 7.839 sui circuiti a caso, 528 sul PicoRV32, 2.673 sul Rocket. Spezzati: 0.
- **Nel programma finito:** il controllo a parte segue chi ha fatto ogni riporto: 16 sul PicoRV32, 81 sul Rocket, tutti giusti.
- **La prova vede il guasto?** Sì: tolta la regola delle catene intere, la compilazione si ferma su 48 circuiti e sul Rocket. Sul PicoRV32 la regola non cambia niente, quindi lì il guasto non si può provare.

## 3. Che cosa hanno trovato le revisioni e le prove
Nove giri sul codice (l'ultimo anche su questo documento) e due sul piano, ognuno con gstack completo e un revisore esterno nuovo (tabella in `PIANO.md` §7, rapporti in `gstack/`). **Nessun giro ha trovato un programma sbagliato scritto su disco,** né un programma sbagliato accettato dai due controlli insieme. Le cose più serie trovate, tutte corrette:
- **Un ingresso che è anche uscita poteva perdere il suo registro** (giri 1 e 7). Il compilatore faceva un programma sbagliato e il controllo finale lo fermava: il chip non si compilava. La seconda volta la parte che dà un posto agli ingressi è stata riscritta in modo più semplice.
- **Chip rifiutati senza un vero motivo** (giri 2-8): registri della corsia pieni, moltissime uscite, centinaia di ingressi, molto stato per core. Era sempre lo stesso tipo di difetto, quindi è cambiato il metodo: la prova P9 lo cerca da sola su nove forme di chip grandi. Per la sua soglia, P9 non vede il caso dello stato: quello è un limite scritto sopra.
- **Il numero senza corsia era gonfiato** su chip con molte copie di un ingresso in uscita (295 cicli invece di 91): la corsia sembrava più utile di quanto è. Non toccava i due chip veri.
- **Una prova poteva dire "tutto preso" con risultati vecchi** (P4): ora ogni risultato vale solo per la versione esatta dei file.
- **Il controllo a parte si interrompeva con un errore** invece di dire che cosa non andava, su 2 circuiti di P3 su 400: trovato da P3 stessa nell'ultima corsa, corretto, P3 rifatta tutta.
- **Un chip può ancora essere rifiutato** oltre i limiti scritti sopra: sono i casi trovati fin qui, non una lista chiusa. Il rifiuto dice sempre il motivo e non scrive niente.

## 4. Per chi viene dopo
- **C5b (lr10):** il compilatore è pronto per una FPGA; per lr10 serve prima la parte con più FPGA (voce sotto). Su lr10 non è mai stato provato. Da guardare per primi, nell'ordine: i registri dei core normali (§ limiti: scrivere prima lo stato), il tempo del divisore, se la ricerca trova di meglio provando anche le corsie più piccole. Il confronto giusto è con `--no-lane`, che ha le stesse correzioni di priorità.
- **La corsia con più FPGA:** è un lavoro a parte, dopo la seconda parte del compilatore v4 (lotti, scadenze, `XRCV`), che lascia fuori la corsia (`../compilatore-v4/PIANO-compilatore-v4.md` r. 141). Il messaggio di `compile_lane.py` r. 55 dice ancora "second part of the compiler v4": si cambia quando si riapre `lane-compiler`. Servono lotti, scadenze e `X` fra le FPGA in `emit_v5.py` e in `graph.py`; e il calendario deve sapere da che ciclo un `XRCV` può partire, perché il lotto arriva dopo (oggi non c'è questo dato). Registri della corsia e scelta delle istruzioni non cambiano.
- **Se si sceglie la strada B:** si buttano `emit_v5.py` e la parte `XRCV` / `XSEND` di `graph.py`. Il resto rimane.
- **Se un file letto cambia:** `python sources.py check` dice quale, e le prove si rifanno.
