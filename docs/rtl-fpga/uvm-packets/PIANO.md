# Pacchetti UVM, prima parte: piano corto (24/12/2026)

**Che cosa si fa:** una seconda versione del banco di riferimento. La parte che tocca il chip a ogni ciclo diventa logica
sintetizzabile; UVM riceve un pacchetto per ogni operazione finita. Poi si misura quanto costa il banco sul computer con e senza
pacchetti. Tutto in Verilator, 0 €. Guscio, motore e FPGA non si toccano.

Base: `../lavori-lanciabili/CONTROLLO-24-12-banco-uvm.md`. BU = `lab/rtl-fpga/uvm-reference-bench/` al commit 079876b0, letto e mai cambiato.

## Cosa ha verificato / cosa NON ha verificato
- **Verificato, leggendo il codice:** che cosa fa il banco di oggi a ogni ciclo; i suoi 44 controlli di protocollo (34 sulla porta di un
  core, 9 sui due bus, 1 per le richieste aperte alla fine); dove nascono i numeri a caso; che la libreria dell'host legge e scrive
  registri e memorie per nome (`runtime-host/PROGETTO-runtime.md`).
- **NON verificato:** tutti i numeri della sezione 6, che sono stime da confermare con la misura; che il convertitore accetti la logica
  nuova (è la prima prova che si fa, prima di scrivere il resto).

## 1. Che cosa va nella logica e che cosa resta in UVM
| Nella logica (`pk_logic`) | In UVM, sul computer |
| --- | --- |
| ricostruire le operazioni dai fili, 5 canali per core e 2 per bus | scoreboard di oggi, **stesso file**: coerenza, dati, risultati |
| i 43 controlli di protocollo a ogni ciclo, le 5 età delle richieste (A, B, C, D di un core, A di un bus), le finestre del traffico | il testo degli errori: ogni controllo scattato diventa un `UVM_ERROR` con le stesse parole di oggi |
| guidare i due bus: attese, `a_ready`, risposte in ordine | la scelta a caso delle attese e delle fermate, mandate in anticipo |
| la memoria da 128 KiB, che risponde da sola | il programma da caricare all'inizio; il modello di che cosa deve uscire |
| quando un agente può tacere: un core dopo il suo risultato su mmio, la memoria dopo il primo | (lo decide anche lo scoreboard; le righe `QUIET` e `CHECKS` devono restare uguali) |
| con 1 agente, il modulo semplice che serve mmio (oggi è in `tb.sv`) | |
| contatore dei cicli, fermata | inizio, fine, 44° controllo (richieste aperte), riassunto |

**Perché la memoria va nella logica.** Se rispondesse UVM, ogni lettura aspetterebbe un viaggio da 10 µs. È la soluzione usata di solito con gli emulatori.
UVM continua a vedere ogni lettura e scrittura della memoria, a cose fatte. Si scrive anche quanti viaggi servirebbero facendo rispondere UVM.

## 2. I pacchetti
- **Dalla logica a UVM, uno per operazione:** ciclo, tipo, codice, misura, indirizzo, permesso prima e dopo, quanti dati, e fino a 8 parole da
  64 bit. Per i bus anche il ciclo della richiesta (il testo degli errori usa quello, l'ordine usa il ciclo della risposta), la sorgente e la
  maschera dei byte di ogni parola, che lo scoreboard legge. Testa da 16 byte (20 per i bus), più 8 o 9 per parola. Le operazioni di un agente stanno in una memoria ad anello della logica: 16 posti per canale di
  un core, 64 per un bus.
- **Errore:** la logica tiene quali controlli sono scattati in quel ciclo e i campi della porta che servono al testo; il resto del
  testo (indirizzo della richiesta aperta, da quando) si legge dalle tabelle della logica, ferme. Un errore ferma subito, quindi basta un posto.
- **Da UVM alla logica:** per ogni bus le attese delle prossime operazioni e i bit di `a_ready` dei prossimi cicli.
- **Ordine:** la parte C mette in fila per ciclo, poi agente (memoria, mmio, core 0, 1, …), poi, dentro un agente, l'ordine di `tile_agent.svh`:
  errori B, A, C, operazione di C, errori D, operazione di D, errore E, traffico, età. È l'ordine del banco di oggi, da controllare con le liste.

## 3. Come si raggruppano i viaggi
Un viaggio porta **tutti gli agenti insieme**, nei due versi. Il chip si ferma e si fa un viaggio solo quando:
1. un anello è quasi pieno; 2. stanno finendo attese o bit di `a_ready` già mandati (4.096 cicli); 3. c'è un errore; 4. finisce
un'operazione su mmio (24 in tutto il test sul 5×5: 22 risultati, il totale, la fine; con 1 agente la fine la dice il modulo semplice); 5. il test è alla fine o al limite di cicli.

In Verilator "fermare il chip" vuol dire fare il lavoro di UVM fra un fronte del clock e il successivo.
**Che cosa chiede al guscio e al motore, dopo:** "vai avanti fino a N cicli o fino a quando l'uscita `stop` è 1" e leggere o scrivere memorie per
nome a chip fermo. Se la fermata esatta non ci fosse, i pacchetti restano giusti perché portano il loro ciclo, ma il test finirebbe più tardi.

**Viaggi e letture si contano separati.** Oggi `fnxrt_read` della libreria dell'host legge una memoria per chiamata: con 22 agenti sono 42 anelli. Se ogni
lettura costasse 10 µs da sola, un viaggio ne varrebbe fino a 42. Il conto finale si fa quindi due volte: con la lettura raggruppata (requisito per il guscio) e
senza, dove si paga ogni anello non vuoto.

La parte C usa solo `svdpi.h`.

## 4. Pezzi (`lab/rtl-fpga/uvm-packets/`)
| Pezzo | Cosa |
| --- | --- |
| `rtl/` | `pk_tile`, `pk_slave`, `pk_logic`: sintetizzabili |
| `host/` | collegamento con la logica e parte C |
| `uvm/` | agenti nuovi con gli stessi nomi di classe, così `scoreboard.svh`, `bench_cfg.svh` e `traffic_model.svh` di BU si includono come sono; `oplog`, che scrive la lista delle operazioni, usato uguale nei due banchi |
| `replay/` | registratore delle porte e finto chip `FnxTop` che le rilegge; controlla a ogni ciclo che gli ingressi siano quelli registrati; può guastare un campo; stampa un'impronta di tutti gli ingressi, ciclo per ciclo |
| script | costruzione, corse, confronti, misure, conto |

**Quattro banchi sulle stesse uscite registrate:** *senza banco*; *di oggi* (file di BU); *di oggi corretto*, che non si sveglia nei cicli in cui
sulla porta non succede niente, perché quel guadagno non è dei pacchetti (deve dare le stesse liste degli altri due); *a pacchetti*, con UVM oppure con la sola logica.

## 5. Prove, nell'ordine del documento di controllo
1. **Questo piano**, rivisto.
2. **Peso del banco di oggi**, 5×5, 1, 4, 8, 14, 22 agenti, uscite rilette da file. Costo = con banco − senza banco.
3. **Stesso esito.** Chip vero: 3×3 con 1, 2, 4, 8 agenti e 5×5 con 14, 22, 24, semi 1-3; lr10 con 22 agenti, un seme, su GitHub Actions. Uguali:
   ciclo finale, riga `CHECKS`, `REQUESTS`, `QUIET`, e la lista delle operazioni riga per riga, dati compresi. Attese e `a_ready` del banco
   di oggi si registrano e si danno alla logica.
4. **Stessi guasti.** I 7 guasti con 1, 2, 4, 8 agenti: stessi messaggi del banco di oggi, non solo "visto". Poi, sulle uscite registrate del 3×3:
   - per ognuno dei 43 controlli un campo guastato apposta che lo fa scattare; il 44° con una richiesta senza risposta alla fine;
   - lo stesso per le 5 età e per le finestre del traffico;
   - in più **qualche centinaio di guasti a caso**, perché i 43 scelti da me provano solo i casi a cui ho pensato.
   I due banchi devono dare le stesse righe di errore (testo, agente, ciclo, ordine), la stessa lista di operazioni e la stessa impronta di quello che
   rispondono al chip: se la memoria nuova sbagliasse una maschera, gli errori sarebbero uguali e solo l'impronta no. Il limite di 50 errori, che chiude la
   corsa a metà di un ciclo, qui si alza in tutti e due i banchi; con il limite di serie si controlla solo che il guasto sia visto. Casi da provare apposta:
   due `Probe` vecchi insieme (oggi si nomina l'indirizzo più basso), un risultato nello stesso ciclo in cui scade una finestra, "risposta senza richiesta" (oggi in
   quel ciclo salta finestre ed età). I controlli che non si riescono a far scattare si elencano.
5. **La misura.** I banchi della sezione 4, a corse alternate con ordine bilanciato, 1, 4, 8, 14, 22 agenti, 10 ripetizioni, macchina ferma, logica
   costruita con il numero esatto di agenti, stesse opzioni del compilatore per tutti. Il tempo si prende dal primo ciclo all'ultimo; l'avvio di UVM si
   scrive a parte, perché in un test da 8 ore non conta. Per i pacchetti si pescano davvero anche i numeri a caso, poi si usano quelli registrati.
   Escono **L** (logica) e **U** (UVM).
   **U è più piccolo del rumore di una differenza fra due corse**, quindi si misura in due modi: (a) un orologio attorno al lavoro di UVM a ogni fermata;
   (b) la differenza fra le corse, su una registrazione più lunga (programma con più giri). Prima si fa la prova a vuoto: lo stesso programma dalle due
   parti, per sapere quanto è largo il rumore. **Regola scritta prima di misurare:** valore di mezzo = il più alto fra le due mediane; valore peggiore = il più alto
   fra la ripetizione più alta di (a) e la mediana di (b) più il rumore della prova a vuoto, cioè il 95° percentile della differenza fra due gruppi di 10 corse dello stesso programma. Accanto si
   scrive il conto con (a) da solo. Durante la misura lista e impronta sono spente. Un U negativo in (b) si scrive, e vale (a).
6. **Costo nel chip.** Logica dal nostro convertitore, da sola con 1, 4, 8, 14, 22 agenti e insieme al 5×5: operazioni e registri in più. Per lr10
   si somma ai 2.416.819 già misurati. Viaggi e byte per ciclo contati nelle corse.
7. **Il conto** con `uvm_verdict.py`, copiato: valori di mezzo e valori peggiori, motore a 3× e 5,5×. Risultato: **fino a quanti agenti si arriva a
   2,45×**. Accanto si scrive che i 107,87 µs di Verilator su lr10 vengono da un'altra macchina. Su GitHub mai righe del Verilog di lr10 né liste con dati: nei log solo impronte,
   conteggi e il numero della prima riga diversa.
8. gstack e revisore esterno puliti.

**Limiti già noti, da scrivere nei risultati:**
- una richiesta su un bus con misura 7 (vietata, 128 byte) dà l'errore giusto, ma il pacchetto porta 8 parole e non 16;
- gli anelli e la tabella dei `Probe` (8 posti) sono finiti: se si riempiono c'è un `UVM_ERROR` apposta, mai un'operazione persa in silenzio;
- il traffico è quello del nostro programma sul 5×5: su lr10 i numeri sono una stima.

## 6. Che cosa ci aspettiamo (STIMATO, prima di misurare)
- **Operazioni:** circa 0,1 per ciclo sul 5×5 con tutti gli agenti (8.900 passaggi di permesso, più memoria e letture semplici, in 133.587 cicli).
- **U:** 2-5 µs per operazione, quindi 0,2-0,5 µs per ciclo. Il banco di oggi, a 2-5 µs per agente e per ciclo, ne costa 40-100 con 22.
- **Viaggi:** uno ogni 500-1.500 cicli, cioè 0,01-0,02 µs per ciclo.
- **Dove cade il 2,45×, con 22 agenti e il banco di oggi più pesante dei pacchetti.** U e grandezza della logica si sommano. Con il motore a 3×: logica +5% e U quasi 0
  basta appena; logica +3% e U 3 µs no (2,43×); logica +0% e U 4,9 µs no (2,44×). Il 5% sono 120.000 operazioni, circa 5.500 per agente. Con il motore a
  5,5× c'è molto più posto: logica quasi doppia, o U fino a circa 36 µs.

## 7. Quanto tempo (STIMATO)
| Pezzo | Ore | Quando |
| --- | --- | --- |
| questa parte: logica, banco, prove, misura | 15-30 | adesso |
| attaccare i pacchetti al guscio e al motore: fermata su `stop`, letture raggruppate, stesse liste | 20-40 | dopo G4 e U3 |
| prova su FPGA con il core v4 | 10-20 | fase 4 |
| **Tutti i pacchetti** | **45-90** | il piano diceva 80-160 |

Scende perché la logica, la parte UVM e i confronti nascono qui e non si rifanno. Si rivede nei risultati con le ore vere.

## 8. Revisione
| Giro | gstack `plan-eng-review` | Revisore esterno | Che cosa è cambiato |
| --- | --- | --- | --- |
| 1 | PULITO: 0 critici, 0 alti, 6 medi, 5 bassi (`gstack/01-plan-eng-review.md`) | NON pulito: 0 critici, 1 alto, 3 medi, 5 bassi (`gstack/02-revisore-esterno.md`) | tutti corretti. Alto: U più piccolo del rumore, ora si misura in due modi |
| 2 | revisore nuovo che ha seguito `plan-eng-review`: **PULITO**, 0 critici, 0 alti, 3 medi, 4 bassi (`gstack/03-plan-giro2.md`) | lo stesso, riceve solo file e domanda | tutti scritti qui sopra o nella logica |
