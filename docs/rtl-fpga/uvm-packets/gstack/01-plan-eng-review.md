# Revisione del piano "Pacchetti UVM, prima parte" con gstack `plan-eng-review` (giro 1, 24/12/2026)

Bersaglio: `docs/rtl-fpga/uvm-packets/PIANO.md`. Requisito: `CONTROLLO-24-12-banco-uvm.md`, "PUÒ PARTIRE" (qui CD). BU = `lab/rtl-fpga/uvm-reference-bench/`.

**Esito: PULITO. 0 CRITICO, 0 ALTO, 6 MEDIO, 5 BASSO.** La divisione fra logica e UVM regge. I sei medi vanno corretti nel piano prima
del codice: sono poche righe, ma tre toccano il formato dei pacchetti e tre il modo di provare e misurare.

## Cosa ha verificato / cosa NON ha verificato
- **Verificato, leggendo il codice riga per riga:** tutto `BU/uvm/`; i controlli di protocollo sono davvero 34 + 9 + 1; l'ordine dentro un ciclo;
  il driver, che si può rifare con registri; i numeri a caso (in Verilator 5.054 ogni processo ha la sua serie, `verilated_types.h` r. 332 e 426).
- **Verificato, con un calcolo:** i numeri della sezione 6, con la formula di `uvm_verdict.py` (le sue 9 prove passano).
- **Verificato:** le 8 prove e le trappole di CD, una per una, contro il piano.
- **NON verificato:** niente è stato compilato o fatto girare (Verilator era in costruzione). Quindi non so: se il convertitore accetta la logica;
  l'ordine vero degli agenti in Verilator; se "senza banco" perde anche un pezzo del finto chip, perché Verilator toglie le uscite
  che nessuno usa (da guardare: gonfierebbe tutti i costi); quanto cambia il costo con il C++ a `-O1`, il valore di serie di `BU/build.sh`.
- **NON verificato:** i 2.416.819 di lr10 (il commit non è in questa copia); i 10 µs per viaggio, che sono una stima del progetto.
- **Passi di gstack non fatti:** script di supporto, memoria, telemetria e ricerca web (non installati o non chiesti); nessuna domanda a Mirco.

## Rilievi MEDI
**M1. Al pacchetto mancano due campi** (fiducia 10/10). Piano r. 29: "ciclo, tipo, codice, misura, indirizzo, permesso prima e dopo, quanti dati, e fino a 8 parole".
- *La maschera dei byte.* Lo scoreboard, che resta "stesso file" (r. 19), la legge: `scoreboard.svh` r. 90, `r.mask[0] != 8'hff` → errore. Con la lista
  vuota il valore è 0: errore falso su ognuno dei 23 risultati. Dalla misura non si ricava: una scrittura parziale può avere qualunque maschera.
- *Il secondo ciclo, per i bus.* Lo scoreboard scrive nell'errore il ciclo della **richiesta** (`scoreboard.svh` r. 81, `slave_agent.svh` r. 113), ma riceve
  l'operazione alla **risposta** (r. 126), da qualche ciclo a più di 20 dopo. Con un ciclo solo è sbagliato o l'ordine (r. 35) o il testo (r. 70).
- *Correzione:* aggiungere maschera e ciclo della richiesta; nella testa da 16 byte c'è posto (ciclo e indirizzo ne usano 8).

**M2. Manca il comando "smetti di guardare il traffico"** (10/10). Piano r. 34: da UVM alla logica vanno solo attese e bit di `a_ready`. Ma le finestre stanno nella
logica (r. 20), e a spegnerle è lo scoreboard a ogni risultato (`scoreboard.svh` r. 95-96: `mem_mon.watching = 0`, `tile_mon[i].watching = 0`).
Senza, un core che ha finito continua a essere controllato: errori `TRAFFIC` falsi, e `QUIET` e `CHECKS` diversi (prova 3).
*Correzione:* un bit per agente nel viaggio, e una prova con la finestra che scade nello stesso ciclo del risultato.

**M3. Un viaggio con tutti gli agenti non è quello che il piano chiede alla libreria** (9/10). Piano r. 39 "tutti gli agenti insieme", r. 44-45 "leggere e scrivere memorie
per nome". Oggi `fnxrt_read` legge **una** memoria per volta (`fnx_rt.h` r. 81) e sotto si leggono solo parole di fila dello stesso core (`fnx_backend.h`, `read`).
Con 22 agenti gli anelli sono 20 × 2 + 2 = 42, quindi almeno 42 letture a fermata. Se ognuna costa 10 µs, sono 0,28-0,84 µs per ciclo e non 0,01-0,02 (r. 88).
Il conto conterebbe un viaggio al posto di 42; a 3× lo spazio per la logica scende da +5,9% a +3,9%.
*Correzione:* una sola memoria di uscita, oppure chiedere al guscio la lettura a gruppo; contare fermate **e** letture, e fare il conto nei due casi.

**M4. Cinque controlli spostati nella logica non hanno la loro prova** (9/10). CD prova 4: "per ogni controllo spostato nella logica si guasta un campo". Il piano sposta anche
"le età delle richieste" (r. 20), ma la prova (r. 68) copre "i 43 controlli", che non le contano. I casi sono 5: A, B, C, D dei core (`tile_agent.svh` r. 174-179) e A dei bus
(`slave_agent.svh` r. 130). Dei 7 guasti solo il primo ne fa scattare uno, il canale C, con 4 e 8 agenti (`3x3-faults.txt`: fermo al ciclo 105.728).
I guasti a caso (r. 69) possono prenderne altri, ma non è garantito. *Correzione:* un guasto per ognuno dei 5, con `+MAX_OPEN` piccolo, e due richieste vecchie insieme per provare quale esce prima.

**M5. La misura di U può essere più piccola del rumore** (7/10). Piano r. 71-74 e 87: U = 0,2-0,5 µs per ciclo. Una corsa sul 5×5 ha 133.587 cicli: tutto U dura **27-67
millesimi di secondo**, ricavati da una differenza fra due corse che rileggono circa 160 MB di uscite. Nella misura di riferimento le 10 corse di una variante stanno
"entro il 17%" (`g0-u0/agenti/RISULTATI.md`): su una base di 2,9 µs per ciclo sono 0,5 µs, quanto U. Il piano non dice quando il numero è buono.
*Correzione:* uscite già in memoria, rilette molte volte (corsa di almeno 10-20 s); scrivere prima la regola, per esempio
"U vale se l'intervallo è sotto la metà di U"; contare anche le istruzioni della CPU come secondo modo.

**M6. I limiti per far cadere l'idea sono sbagliati** (10/10). Piano r. 91: "U sopra 5 µs per ciclo, o logica sopra il 5%". Con `uvm_verdict.py`, caso peggiore:
- a 3× i due limiti si sommano: U 4,9 e logica +0% dà 2,44×; U 3 e logica +3% dà 2,43×. Nessuno dei due limiti è passato, ma il "sì" non c'è.
  U massimo: 4,5 µs con +0%, 2,4 con +3%, 1,0 con +5%;
- a 5,5× sono troppo severi: con U a 0,35 la logica può crescere del 94%, e con +0% U può arrivare a circa 36 µs. Lì l'idea **non** cade.
*Correzione:* togliere i due numeri fissi e scrivere questa tabella, una per 3× e una per 5,5×.

## Rilievi BASSI
- **B1.** Piano r. 93-95: la stima nuova di tutto il lavoro è rimandata ai risultati. CD prova 1 la vuole in questo piano.
- **B2.** Piano r. 40-41: "23 operazioni su mmio, e uno chiude il test". Sono **24**: 22 core, il totale e la scrittura finale (`traffic.S`, `sw t2,0(t0)`). Lo
  scoreboard ne conta 23 perché esce prima di contare l'ultima (`scoreboard.svh` r. 89 e 94).
- **B3.** Con **1 agente** l'agente mmio non c'è: risponde un modulo semplice, e fine e finestre arrivano da lì (`tb.sv` r. 22-42, `bench_test.svh` r. 90-93). Le regole di
  fermata (r. 39-41) non lo dicono, ma le prove 3, 4 e 5 usano 1 agente.
- **B4.** L'ordine (r. 35) vale solo per i pacchetti. Nello stesso ciclo il banco di oggi alterna errori e operazioni (C: errore, invio; poi D: errore, invio), e alcuni testi
  usano dati vecchi, non i fili di quel ciclo (r. 32): `d_req.address` in `tile_agent.svh` r. 147, ciclo d'inizio in `TIMEOUT`.
- **B5.** Mancano tre cose di CD: il risultato finale "fino a quanti agenti si arriva a 2,45×"; il limite accanto a 107,87 µs (altra macchina, RIPORTATO); la trappola della
  licenza. L'ultima conta alla r. 64-65: su GitHub la lista di lr10 con i dati si confronta sulla macchina e non si pubblica, nemmeno nel log.

## Le quattro sezioni di gstack
- **Portata:** più di 8 file e 3 moduli nuovi, ma ognuno serve a una prova di CD. Nessun taglio (deciso da Claude, da rivedere).
- **Architettura:** l'altra forma possibile, memoria servita da UVM, costa un viaggio per lettura: la scelta del piano è giusta. Rilievi M1, M2, M3, B3.
- **Qualità:** riusare `scoreboard.svh`, `bench_cfg.svh` e `traffic_model.svh` è giusto e possibile, con M1 e M2 corretti. Rilievo B4.
- **Prove:** 3 e 4 si reggono sul confronto fra i due banchi, come chiede CD. Rilievo M4. **Prestazioni:** M3, M5, M6.
- **Che cosa può rompersi senza che si veda:** solo M3 (viaggi contati in meno) e M5 (numero coperto dal rumore). Gli altri li prendono le prove 3 e 4.
- **Fuori da questo lavoro, ed è giusto:** guscio, motore, FPGA. **Ordine:** prima il convertitore su un `pk_tile`, poi M1-M2 nel formato, poi il resto.
