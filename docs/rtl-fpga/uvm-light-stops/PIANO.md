# UVM più leggero alle fermate: piano corto (26/12/2026)

**Che cosa si fa:** prima si misura dove va il tempo del programma UVM attaccato al motore, poi si alleggerisce solo la parte nostra, quella che legge gli anelli e parla con il motore.
Nessun controllo si toglie. Scoreboard, modello, agenti e test UVM non cambiano: sono del cliente. Tutto nel modello, nel container, 0 €, zero macchine GitHub.

Incarico: `../lavori-lanciabili/CONTROLLO-26-12-sera-uvm.md` §2. Si scrive solo in `lab/rtl-fpga/uvm-light-stops/` e `docs/rtl-fpga/uvm-light-stops/`.

## Cosa ha verificato / cosa NON ha verificato
- **RIPORTATO:** con 22 agenti il programma UVM attaccato costa 1,29 µs per ciclo (`../uvm-attach/RISULTATI.md` §5), 1,43 con la somma il giorno dopo (`../uvm-ring-sum/RISULTATI.md` §5); UVM che legge i pacchetti da un file 0,47.
- **CONTATO dai file già salvati:** le due misure hanno registrazioni diverse. Per operazione consegnata sono circa 11,7 µs contro 4,1 (1,29 × 133.635 / 14.711; 0,47 × 506.137 / 57.799). Lo scarto è 2,8 volte, come per ciclo: la registrazione diversa da sola non lo spiega.
- **LETTO nel codice:** `pk_attach.cpp` cerca per nome, a ogni fermata, circa 17 registri per agente e 9-10 posti per ogni pacchetto; ogni ricerca costruisce una stringa e scende in una mappa di stringhe con inizi uguali.
- **NON verificato, ed è il primo passo:** quanto pesa. Possono pesare anche: la memoria veloce del processore, fredda dopo ogni attesa (UVM da solo non aspetta mai); le chiamate di sistema del socket; l'inizio e la fine della corsa, divisi su meno cicli.

## 1. La misura di dove va il tempo, prima di cambiare
Sul 5×5, 22 core, con 1, 8 e 22 agenti, il programma di `uvm-ring-sum` com'è, tranne i contatori:
1. **Le voci**, con il contatore di cicli del processore letto ai confini, in una copia di `pk_attach.cpp` che si compila solo per questa misura:
   preparare la domanda; somma dei messaggi; spedire e ricevere (senza l'attesa); registri di stato per nome; elenco dei posti da leggere; pacchetti dati a `pk_host.cpp`; somma degli anelli; e **tutto il resto, cioè UVM**. La prima fermata, l'ultima e la chiusura a parte.
   Le voci devono fare insieme il tempo di processore totale, entro il 5%. Con i contatori accesi e spenti il totale deve restare uguale entro il disturbo.
2. **Il nastro** (`tape.cpp`): un programma in mezzo registra domande e risposte di una corsa vera; poi le ridà a UVM senza motore, e si ferma se una domanda è diversa anche di un solo byte. Serve a tre cose: misure in secondi e non in minuti; dire quanto pesa la memoria fredda (nastro senza attese, nastro con le stesse attese); provare che il programma nuovo fa le stesse identiche domande.
3. **`callgrind`** sul nastro: istruzioni per funzione, per confermare le voci con un secondo strumento.

**Che cosa dice la misura:** la parte nostra è la somma delle voci tranne UVM. Se è meno del 15% del totale, il guadagno chiesto è impossibile senza toccare UVM: si scrive dove va il tempo e si chiude.

## 2. Che cosa si cambia (nell'ordine del peso misurato; quello che non pesa non si tocca)
- **Nomi cercati una volta sola:** alla partenza ogni registro e ogni memoria diventa un numero, dentro una tabella per agente. Alle fermate nessuna stringa. I nomi restano nei messaggi di errore e in `errors()`, che si usa solo quando c'è un errore.
- **Memoria riusata:** domande, elenchi e risposte non si allocano di nuovo a ogni fermata; niente copia in più per spedire.
- **Domanda dei posti scritta direttamente,** senza passare da un elenco intermedio.
- **Somma degli anelli più svelta,** se pesa: stessa somma, stessi valori.
- `pk_host.cpp` (nostro, non UVM) solo se pesa, in una copia.

**Non si cambia:** `link.h` e i messaggi, che restano uguali byte per byte; il programma del motore; la logica nel chip; l'ordine dei controlli e le loro frasi. Così le prove vecchie valgono senza cambiarle. Le opzioni di compilazione restano quelle: cambiarle aiuterebbe anche UVM e il banco di oggi, e il confronto non sarebbe onesto.
Domande più corte (un intervallo di posti invece di un elenco) sono fuori: cambiano il messaggio e il motore, e nel conto valgono 0,005 µs per ciclo.

## 3. Regola scritta prima
Tempo di processore di **tutto** il programma UVM dalla fine del reset alla fine (`cpu_ns`), come in `uvm-attach`: motore vero sui processori 0-2, UVM sul 3, chip 5×5, **5 ripetizioni alternate, vecchio e nuovo insieme**, 1, 8 e 22 agenti.
Il guadagno è la mediana, sulle 5 coppie, di 1 − nuovo/vecchio. **Decide il caso a 22 agenti.** Sopra il 15%: si tiene. Sotto: si scrive dove va il tempo e si chiude. Gli altri due si scrivono comunque.
Vecchio e nuovo sono costruiti dallo stesso script, con le stesse opzioni, dallo stesso `tb_attach.sv`; il vecchio è `uvm-ring-sum/pk_attach.cpp` senza modifiche. Le voci del §1 non sono in nessuno dei due.
**Prima si finisce il codice, poi si misura:** se dopo la misura il programma cambia, la misura si rifà intera e si tiene l'ultima, non la migliore.

## 4. Il conto del 4×
Come `cost4.py`: si parte dal costo di `uvm-attach` §5 (mediana 1,29, più alto 1,34) più la differenza della somma, e si moltiplica per nuovo/vecchio **misurato qui, coppia per coppia**: mediana nel caso di mezzo; nel peggiore il rapporto più alto fra le 5 coppie. Rapporto fra le macchine 1,768, come prima.
In più il conto con 1,92, il rapporto più alto visto. Due programmi senza codice in comune (`light4.py`, `light4.sh`), uguali. Senza guadagno (rapporto 1) devono ridare i numeri di `uvm-ring-sum` §6.
Il numero basso dà a Verilator gli stessi pacchetti con la logica gratis. **Anche Verilator con i pacchetti pagherebbe meno se la lettura diventa più leggera?** Nella formula il numero basso usa `min(banco di oggi, UVM)` dalla sua parte: ci si mette il costo di UVM **nuovo**, che è la scelta contro di noi.

## 5. Prove
1. La misura del §1, prima.
2. **Stesse domande e stesse operazioni:** il nastro di una corsa vecchia ridato al programma nuovo, byte per byte: 1, 8, 22 agenti sul 5×5, 8 agenti sul 3×3 buono e con guasti che danno errori.
3. **Stessi errori:** 12 corse buone e 28 con i 7 guasti sul 3×3, 3 sul 5×5 (1, 8, 22 agenti), fermate a ogni ciclo e a caso (4): `check.sh` di `uvm-attach`, non cambiato.
4. **Nessun controllo tolto:** `link_faults.sh`, 128 e 95, tutti visti, e per la stessa ragione di prima, riga per riga contro `uvm-ring-sum/results/`; `sum_test` (falsi allarmi e guasti a caso) con il lettore nuovo; `taps_test`, uguale, e con un bit cambiato se ne accorge; i 19 sbagli di `sum_mutants.sh` ancora trovati nel codice nuovo.
5. **Tempo** (§3) e **conto** (§4).
6. gstack `review` completa e revisore esterno nuovo, fino a zero critici e alti.

## 6. Trappole
- Chip e modello del motore ai commit fissati di `uvm-ring-sum/base.sh`; le impronte dei programmi compilati devono essere quelle di `uvm-ring-sum/results/build.txt`, se no non è lo stesso chip.
- Una tabella di numeri sbagliata leggerebbe il registro di un altro agente: lo vedono il nastro (domande diverse) e `taps_test` (valori a caso in ogni registro). Memoria riusata: un resto della fermata prima lo vedono le fermate a ogni ciclo e `sum_test`.
- `sum_mutants.sh` cerca righe precise del sorgente: se una riga cambia, si cambia il testo cercato e non lo sbaglio, e ogni sbaglio cambiato si elenca.
- Chip, programmi compilati, nastri e registrazioni restano fuori dal repository e dai log.

## 7. Limiti già noti
- Il motore è un modello: si misura UVM, non il motore. Il margine vale per la forma di oggi.
- Il costo è del nostro banco: uno scoreboard del cliente più pesante ha un costo suo, che qui non si tocca.
- Le tre macchine diverse del conto restano (`../uvm-attach/RISULTATI.md` §6).
