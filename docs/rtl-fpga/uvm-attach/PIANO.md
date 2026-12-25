# Pacchetti UVM attaccati al motore: piano corto (25/12/2026)

**Che cosa si fa:** il chip e la parte veloce del banco (`pk_logic`) girano nel modello del nostro motore, in un programma. UVM gira in un altro
programma e si parlano con i pacchetti. Si prova che gli errori trovati sono gli stessi del banco di oggi, e si misura quanto costa UVM da solo.
Tutto nel container, 0 €, zero macchine GitHub. **Da solo non prova il 4×.**

Incarico: `../lavori-lanciabili/CONTROLLO-25-12-prossimi-lavori.md`, paragrafo 2. Si legge al commit 73e28dc2: `uvm-packets/` (UP), `uvm-reference-bench/` (BR),
`lr10-program/`, `lr10-fnxir/`, il modello `fase3/modello/motore.cpp`. Convertitore a 8581e1fc, compilatore a a5e90ee0. Niente di questo cambia.
Si scrive solo in `lab/rtl-fpga/uvm-attach/` e `docs/rtl-fpga/uvm-attach/`.

## Cosa ha verificato / cosa NON ha verificato
- **MISURATO qui:** `probes/pk_feasible.sh` rifatto: chip a 6 core e `pk_logic` per 6 core insieme, 188.842 operazioni, 14.507 registri, 831 memorie, programma controllato con 0 errori;
  stesse impronte del 25/12 mattina, quindi la costruzione è ripetibile.
- **MISURATO qui, prova di fattibilità della sezione 3:** il modello tradotto fa 2.761 cicli al secondo sul 3×3 con 4 processori (`run_model.cpp`: circa 480, `lr10-program/results/3x3-mt-mm_32.txt`),
  con registri, uscite e memorie uguali a `Macchina::vcycle()` per 200 cicli.
- **MISURATO dai revisori:** `stop` dipende da 70 registri, 0 memorie, e dagli ingressi `limit` e `draining`; nessuna delle 132 letture anticipate dal compilatore tocca `pk_logic`.
- **NON verificato:** che i valori siano giusti (è la prova 1); se il 5×5 sta nel container; se il convertitore accetta il chip guasto riscritto; i tempi della sezione 7.

## 1. I due programmi
```
programma UVM (Verilator, senza chip e senza clock)            programma del motore (C++)
 scoreboard, agenti, test: file di UP, non cambiati             chip + pk_logic compilati per 8 FPGA
 pk_host.cpp: file di UP, non cambiato                          "vai fino a stop", leggi e scrivi per nome
 pk_attach.cpp: legge gli anelli, controlla il collegamento <-- socket --> non sa niente di UVM né dei pacchetti
```
A ogni fermata: **viaggio 1**, UVM manda attese, `a_ready`, `limit`, `draining` e "vai": un ciclo con `ack` = 1, poi `ack` = 0 fino a `stop_next` = 1, che si guarda anche nel primo ciclo; torna un blocco
fisso di registri di stato. **Viaggio 2**, UVM chiede solo i posti nuovi degli anelli. **Viaggio 3** solo se c'è un errore: i campi per il testo. Sulla FPGA gli ingressi stanno fermi per tutta la corsa, quindi il
ciclo con `ack` può costare un viaggio in più: nella prova 6 si conta.
**Nomi.** Una tabella scritta da un programma lega ogni registro e memoria di FNX-IR al suo nome in Verilator (`g_ac_0.req` è `g_ac[0].req`; sono 456 dei 900 registri di `pk_logic`). Le tabelle che `pk_taps.sv` legge e che
nel chip convertito sono fili (`oa_req`, `ob_addr`, `o_cycle`...) si leggono dai registri che le compongono. Quattro registri di `u_mmio` (`row_q` e, in `u_watch`, `longest`, `windows`, `from`) valgono sempre 0 e il convertitore li ha tolti: elenco
chiuso, si controlla in Verilator che siano 0. **Ogni altro nome che manca ferma tutto**, e la prova 1 stampa quanti ne ha confrontati. Chi legge per nome fa quello che farà il programma host su FPGA; i byte di ogni viaggio si contano (prova 5).

## 2. La fermata esatta
`stop` in `pk_logic` si vede **dopo** il fronte, ma il motore calcola le uscite **prima** del fronte: vedrebbe la fermata un ciclo tardi, e il registro degli errori, che dura un ciclo, andrebbe perso.
**Scelta:** un passo sul testo FNX-IR (`lookahead.py`) aggiunge l'uscita `stop_next`: la stessa logica di `stop` con ogni registro sostituito dal suo valore futuro. Vale 1 nel ciclo dopo il quale
ci si deve fermare, ed è la forma che serve alla maschera della fermata del programma host (`runtime-host/PROGETTO-runtime.md`). Se nel cono di `stop` c'è una memoria, il passo si ferma con un messaggio.
Prova: a ogni ciclo, `stop_next` = `stop` di Verilator dopo il fronte e prima che l'host cambi `limit` e `draining`.
Scartate: cambiare `pk_logic` (non si può, e sarebbe a mano); far ricalcolare `stop` al programma leggendo i registri a ogni ciclo (su FPGA vorrebbe dire un viaggio a ciclo).

## 3. Il modello più svelto
Con `run_model.cpp` la sola prova 2 durerebbe 4,3 ore e la misura sul 5×5 circa 12. Lo stesso programma `.fnxm`, letto dal caricatore di `motore.cpp`, si traduce in C++ (`native.cpp`), un file per FPGA, e si
compila. Restano i controlli che dipendono dai dati: indirizzo fuori dalla memoria e lettura con una scrittura in volo; ogni 100 cicli quelli di `Macchina::fine()`.
Si accetta solo se: stesso stato completo di `Macchina::vcycle()` a ogni ciclo per almeno 2.000 cicli con traffico; e poi prova 1. Se non va, si torna a `run_model.cpp` e si riducono le corse, scrivendolo.

## 4. Il chip guasto
`faults.py` di BR si lancia com'è su una copia, poi `faults_convertible.py` cambia quattro cose nel chip: `nth` diventa la costante 20 (nel package la variabile resta, perché i banchi ci scrivono); la scelta diventa un ingresso del chip (`fnx_fault_sel`), portato giù fino ai moduli guasti; le dichiarazioni vanno
prima dell'uso; il contatore `hits` resta solo con una macro, che il convertitore non definisce. Così un solo programma vale per tutti e 7 i guasti.
I banchi di oggi non cambiano: il collegamento `fnx_fault_sel` = `fnx_fault_pkg::sel` si aggiunge, dopo `prepare.sh`, in `tiles_connect.svh`, che `prepare.sh` scrive nella cartella del chip e che `tb.sv` e `tb_pk.sv` includono dentro `FnxTop dut (...)`.
1. In Verilator, con il contatore: stesso esito, ciclo di fine, numero e tipo di errori e volte che il guasto agisce di `uvm-reference-bench/results/3x3-faults.txt`, 32 righe su 32, con il limite di serie di 50 errori.
2. Senza contatore: stessi messaggi e stesse operazioni.
3. Solo allora si converte.

## 5. Prove
1. **Modello = Verilator.** Lo stesso `PkTop` in Verilator dentro il programma del motore, passo per passo, con gli stessi ingressi e le stesse scritture: tutte le uscite e tutti i registri per nome a ogni ciclo;
   tutte le memorie, parola per parola, ogni 1.000 cicli, a ogni ciclo per i primi 3.000 dopo il reset, e alla fine (una parola sbagliata resta finché non la si riscrive). 3×3 con 1, 2, 4, 8 agenti, chip buono; con i 7 guasti e 8 agenti; poi 5×5 con 22.
   Un bit cambiato apposta nel modello deve fermare il confronto.
   **Anche chi legge gli anelli:** `pk_attach.cpp` rifà a mano quello che fa `pk_taps.sv`, e i 7 guasti accendono pochi dei 52 tipi di errore. `taps_test` mette valori a caso in tutti i registri e le memorie di `pk_logic` in Verilator, accende
   a turno ogni bit di errore, e confronta i pacchetti che escono da `pk_taps.sv` com'è e da `pk_attach.cpp`: tutti uguali, testo degli errori compreso.
2. **Stessi errori.** Banco di oggi in Verilator (UP, `PACKETS=0`) che registra attese e fermate; poi motore e UVM separati con le stesse. `compare.py` di UP, non cambiato: messaggi, riassunti, fine, operazioni
   riga per riga. 3×3, 1, 2, 4, 8 agenti, semi 1-3 (12 corse); 7 guasti per 1, 2, 4, 8 agenti (28), con `+MAX_CYCLES=300000 +QUIT=1000000` come in `check_live.sh`; in più una corsa che UVM chiude da solo a 50 errori: il motore non la chiama guasto. Se il 5×5 ci sta: 14, 22, 24 agenti, seme 1.
3. **Fermate.** Fermata a **ogni** ciclo per una corsa intera, e a cicli a caso, con la stessa tabella di attese (`+STIM`; senza, i numeri a caso cambierebbero con le fermate): stesso risultato. Motivo di ogni fermata contato: ognuno deve capitare (anello pieno, tabella quasi
   piena, attese finite, errore, mmio, fine con 1 agente, svuotamento finito, limite di cicli).
   Il limite di cicli con i guasti 1 e 5. Una corsa interrotta a metà dal programma del motore o da UVM: l'altro si chiude con un errore, non resta appeso.
4. **Guasti nel collegamento**, messi nel programma del motore: messaggio perso, doppio, fuori ordine, rovinato; pacchetto perso, doppio, scambiato con un altro; letto prima che sia pronto (dati della fermata prima).
   Ognuno in più momenti. Tutti devono dare `UVM_FATAL [LINK]`. Tre difese: un tempo massimo di attesa dai due lati (60 s; fra due fermate ci sono al più circa 4.100 cicli); numero, ciclo e somma di controllo in ogni messaggio; e, senza la somma, ogni pacchetto deve avere un ciclo dopo la fermata prima, non oltre questa, e
   crescente nel suo anello. Si prova la seconda anche con la prima spenta, perché su FPGA la somma dell'anello non c'è; quello che resta scoperto si scrive.
   (Nota dopo le prove: restano scoperti le parole di dati sbagliate e i pacchetti scambiati fra due core con i cicli che tornano; `RISULTATI.md` §4.)
5. **Il tempo di UVM da solo.** 5×5, 1, 4, 8, 14, 22 agenti, 5 ripetizioni a ordine alternato (UP ne aveva 10: qui ogni corsa dura minuti; se la più alta supera la mediana di oltre il 30% se ne fanno altre 5), un processore riservato a UVM, il chip che gira nell'altro programma. Due numeri: (a) orologio dal messaggio arrivato alla risposta pronta, viaggi esclusi;
   (d) tempo di processore di **tutto** il programma UVM dalla prima fermata alla fine: se Verilator risvegliasse processi inutili, come in (b) di UP, qui si vedrebbe.
   **Regola scritta prima:** nel conto entra (d), il più prudente; valore di mezzo = mediana, peggiore = la ripetizione più alta con il banco di oggi alla sua ripetizione **più bassa**. Accanto (a), e i numeri di UP §6. `uvm_verdict.py` di UP, non cambiato, 3× e 5,5×, a 2,45× e 4×; il banco di oggi e la logica sono i numeri di UP §4, non si rimisurano.
   Il traffico è quello corto (3 giri), non quello lungo di UP (0,110 e 0,114 pacchetti per ciclo con 22 agenti). **Macchine diverse, regola scritta prima:** qui si rifà "UVM da solo" di UP §4 (c), un orologio di paragone, non una misura
   nuova; se la macchina di UP era più lenta di questa (rapporto sopra 1) il nostro numero si moltiplica per il rapporto, se no non si tocca. Il conto si fa due volte, con due programmi.
   Se il 5×5 non ci sta: il programma del motore rimanda i pacchetti registrati del 5×5 mentre il 3×3 gira accanto, e si scrive che è una registrazione.
   Il tempo del modello non si riporta come velocità del motore.
6. **Byte e viaggi** a ogni fermata, contati: per 1-22 agenti; accanto, quanto costerebbe leggere tutti gli anelli in un viaggio solo.
7. gstack e revisore esterno.

## 6. Trappole tenute
- Una memoria scritta a chip fermo può essere già stata letta in anticipo dal compilatore. Le attese nuove vanno solo in posti che il chip non sta guardando (`pk_need` di UP); la prova 1 guarda le scritture vere, e uno script elenca le letture anticipate (0 su `pk_logic` nel 3×3): se nel 5×5 una tocca una memoria scritta da UVM, ci si ferma. Si rilancia su ogni programma compilato, perché cambia con la divisione fra le FPGA.
- Un vettore dichiarato `[N]` ha gli elementi al contrario in FNX-IR (`fase1/banco/confronto.py`).
- Il chip non ha licenza: Verilog, programmi, registrazioni e liste di operazioni restano fuori dal repository. Nei risultati solo conteggi e impronte.
- lr10 intero non sta nel container: aspetta macchine GitHub, chieste al coordinatore.

## 7. Quanto tempo
La tabella dice 20-40 ore. Tempo macchina, STIMATO dai 2.761 cicli al secondo sul 3×3 e, in proporzione alle operazioni, 700 sul 5×5 con 3 processori:

| Prova | Chip | Cicli | Tempo |
| --- | --- | --- | --- |
| 1 | 3×3 | 11 corse, 2,1 milioni, con Verilator accanto | 30-60 min |
| 1 e 2 | 5×5 | 4 corse, 0,5 milioni | 15-25 min |
| 2 | 3×3 | 40 corse, 7,5 milioni | 45 min |
| 3 e 4 | 3×3 | circa 1,5 milioni | 15 min |
| 5 | 5×5 | 25 corse, 3,3 milioni | 80 min |
| orologio di paragone (UP §4 c), sulla registrazione corta del 5×5 | – | – | 20 min con le costruzioni |

Se il 5×5 va sotto i 300 cicli al secondo, le ripetizioni della prova 5 scendono a 3 e si scrive.

## 8. Revisione
| Giro | gstack `plan-eng-review` | Revisore esterno | Che cosa è cambiato |
| --- | --- | --- | --- |
| 1 | NON pulito: 0 critici, 1 alto, 6 medi, 5 bassi (`gstack/01-plan-eng-review.md`) | pulito: 0 critici, 0 alti, 3 medi, 3 bassi (`gstack/02-revisore-esterno.md`) | tutti corretti. L'alto: i nomi dei registri nei blocchi `generate` non erano gli stessi, e un confronto che salta i nomi mancanti sarebbe passato |
| 2 | revisore nuovo che segue `plan-eng-review`: **pulito**, 0 critici, 0 alti, 1 medio, 3 bassi (`gstack/03-plan-giro2.md`) | lo stesso, riceve solo file e domanda | tutti scritti qui sopra: `taps_test`, il quarto registro tolto, `nth` nel package, il tempo dell'orologio di paragone |
