# Quali lavori possono partire adesso (24/12/2026, 11:00 in Italia)

> **Aggiornato alle 12:27:** la traduzione dello scambio è chiusa. Per E2, E3, K1 e QK vale `CONTROLLO-24-12-scambio.md`. I lavori 1, 2 e 3 sono partiti. **Alle 14:20:** i lavori 1 e 2 sono chiusi; vale `CONTROLLO-24-12-lr10-kit.md`. **Alle 15:01:** è chiuso anche il lavoro 3; vale `CONTROLLO-24-12-banco-uvm.md`. **Dopo la sintesi del core v4:** E2 può partire; vale `CONTROLLO-24-12-sintesi.md`. **Alle 22:11:** le memorie riempite da file, riaperte da Mirco, possono partire; vale `CONTROLLO-24-12-memorie.md`. **Alle 23:03:** E2 è chiuso; partono riporto con K1, E3 e H1, e vale `CONTROLLO-24-12-e2.md`. **Il 25/12 alle 06:15:** per lr10 con 97 core vale `CONTROLLO-25-12-lr10-97-core.md`, per l'innesto delle memorie da file `CONTROLLO-25-12-memorie.md`, per K1 e la prossima sintesi `CONTROLLO-25-12-k1-sintesi.md`. **Con l'orologio innestato:** per il circuito piccolo (QK) e la corsa breve (il lavoro 4 di qui) vale `CONTROLLO-25-12-orologio.md` (sospeso e da rileggere).

**Sì: tre lavori possono partire adesso in thread nuovi, a 0 €.** Un quarto, sempre a 0 €, lo fa il thread della tabella di marcia appena Mirco risponde alla sua scheda.
1. **Programma vero dentro lr10**, il chip del 5,5×.
2. **Kit per misurare Verilator su lr10**: solo la preparazione, niente server acceso.
3. **Banco UVM di riferimento**: scelta e prima versione, solo in Verilator.
4. **Kit per usare le 32 vCPU di AWS** (corsa breve Q1): solo la preparazione, niente server acceso. **Niente thread nuovo:** quel thread ha scritto a Mirco che lo prepara appena risponde alla scheda sulle 32 vCPU.

Tutto il resto della tabella di marcia aspetta un altro lavoro, la sintesi del 25/12 o un sì di Mirco. Qui non è stato lanciato niente.

Ramo `claude/agenti` al commit bb60b458. TM = `tabella-di-marcia/TABELLA-DI-MARCIA.md`, P4 = `PIANO-v4.md`, W = `lab/rtl-fpga/tabella-di-marcia/works.csv`. Codice, script e dati stanno in `lab/rtl-fpga/`, i documenti in `docs/rtl-fpga/`. "g" = giorni stimati nella tabella di marcia.

**Regola usata** (la stessa dei controlli del 23/12, più la regola di Mirco: non lasciare mai lavori indietro): un lavoro parte se è nel piano o nella tabella di marcia, i suoi ingressi sono sul ramo, nessuno cambia i file che scrive, quelli che legge sono fermi a un commit fissato, non è già fatto, non costa, non cancella e non tocca una scelta di Mirco. Un lavoro aspetta un altro solo se ne usa il risultato (P4 §3).

## Cosa ha verificato / cosa NON ha verificato
- **Verificato:** dipendenze lette in P4, TM e W; stato dei thread letto dalle loro liste alle 10:50, senza scrivere a nessuno; cartelle toccate dai lavori in corso e cartelle nuove con `grep` e `git log`; le cartelle nuove non esistono; i push su cartelle nuove non fanno partire GitHub Actions (`paths` dei tre workflow).
- **NON verificato:** le durate; quanto tempo e memoria servono a Verilator e al modello su lr10 con la memoria del programma (primo controllo del lavoro 1); se Verilator con molti thread si costruisce per lr10 in 15 GB (primo controllo del lavoro 2); se esiste un banco UVM pubblico adatto (è la domanda del lavoro 3).

## Chi sta lavorando e quali file cambia
| Lavoro | Scrive in | A che punto è (dalle liste dei thread) |
| --- | --- | --- |
| Traduttore | `traduttore-radice/` | critici e alto corretti, rifà i casi noti, poi quinta corsa e giro 12 |
| Compilatore v4 | `compilatore-v4/` | giro 10 in corso, poi lotti e ordine degli invii |
| UVM G1-G2, poi G3-G4 | `g1-g2/`, forse `g0-u0/` | prove da zero, poi giro 31 |
| Traduzione dello scambio | `scambio-pcim/`, `exchange-shell/` | codice tradotto, confronto vecchio e nuovo |
| Tabella di marcia | `tabella-di-marcia/`, `PIANO-v4.md`, poi il kit della corsa breve (lavoro 4) | finita la strada per la quota AWS (`QUOTA-AWS.md`); aspetta la risposta di Mirco sulle 32 vCPU |

I quattro lavori nuovi non scrivono in nessuna di queste cartelle, né in `PIANO-v4.md`, `TABELLA-DI-MARCIA.md`, `converti.py`, `fase1/`, `fase2/`, `fase3/`, `core-v4/`, `core-v4-shell/`, `isa-v4/`, `fase3a/`.

## POSSONO PARTIRE

### 1. Programma vero dentro lr10 (M1, tappa 3). È il primo
- **Obiettivo:** lr10 con la sua memoria e un programma, acceso dal reset, eseguito nel modello del motore, uguale a Verilator. Oggi lr10 intero gira già nel modello su 8 FPGA insieme, uguale all'interprete, ma per 60 cicli e **da stati e ingressi a caso**: 172.138 registri, 9.768 memorie, 20 uscite, 4,87 GB al massimo (MISURATO, `compilatore-v4/RISULTATI-compilatore-v4.md` §3). Manca la partenza dal reset con un software, che quel documento dichiara non provata.
- **Perché adesso:** in W non aspetta niente (r. 12). Con un intoppo è sulla strada che decide la data del numero (`calendar.txt`, riga `trouble,critical`). Lo aspettano la compilazione finale di lr10, la misura di Verilator e il numero su 8 FPGA.
- **Ingressi:** sul ramo, la conversione di lr10 (`lr10-fnxir/` di oggi, che usa `fase1`, `luce-giro4` e `fase2` fissati a 8581e1fc), il compilatore v4 e `esegui_grande.py` **letti al commit a5e90ee0**, i risultati di `n4-memoria/RISULTATI-A4-A2.md`: con 64 KiB di memoria il programma finisce al ciclo 451.524 (MISURATO, non si rifà). **Fuori dal ramo:** il Verilog di lr10 e il programma `mt-mm_32.hex`, dal repository pubblico `epfl-vlsc/parendi-paperspace-demo`, commit 46cb8a77c078a2ff19369894f2f8b80c55cd0037 (raggiungibile, controllato).
- **Scrive solo in:** `lab/rtl-fpga/lr10-program/` e `docs/rtl-fpga/lr10-program/`, cartelle nuove.
- **Perché non si scontra:** legge `lr10-fnxir/`, `n4-memoria/`, `fase1/`, `fase2/` e `luce-giro4/` senza cambiarli. Del compilatore v4, che un altro thread sta ancora rivedendo, usa una copia ferma a un commit: se poi il compilatore cambia, qui si rifà solo la compilazione. La forma finale è il lavoro dopo (L1).
- **Velocità già misurate, che fissano le prove:** modello e interprete fanno 60 cicli di lr10 intero in 114-115 s ciascuno, caricamento compreso; una FPGA da sola fa 7,8-20,7 cicli al secondo; sul 64 core, che è più piccolo, il compilatore v4 con il confronto a ogni ciclo ne fa 3,7-4,1. A queste velocità 451.524 cicli di lr10 intero, confrontati a ogni ciclo, vogliono fino a circa 10 giorni (STIMATO). **Quindi la corsa intera del programma lungo non si chiede.**
- **Prove che lo chiudono:**
  1. sul 3×3 con la memoria e un programma: stesse uscite di Verilator (i segnali dei due bus e "test finito") a ogni ciclo, dal reset alla fine del programma; alla fine uguali anche stato e memoria;
  2. su lr10 intero, compilato per 8 FPGA: un programma corto dal reset fino a "Test passed", uguale a Verilator a ogni ciclo. Allo stesso commit ci sono `mt-mm_2`, `_4`, `_8` e `_16`, lo stesso programma con matrici più piccole. **Primo passo:** contare in Verilator quanti cicli durano su lr10 (oggi non lo sa nessuno). Se anche il più corto è troppo lungo, si confrontano N cicli dal reset, con N scritto nel piano dopo aver misurato la velocità, e si dichiara che la prova non è intera;
  3. in più, sul programma lungo `mt-mm_32`, finestre che partono da stati salvati da Verilator lungo la corsa, compresa l'ultima fino a "Test passed" al ciclo 451.524. Si possono fare una alla volta. Si dichiara quanti cicli sono coperti e quanti no;
  4. un guasto messo apposta viene visto; si scrive quanti registri e memorie cambiano davvero;
  5. gstack e revisore esterno puliti.
- **Limite da dire:** con questi programmi lavora solo il core 0; gli altri 96 stanno fermi su un salto (MISURATO, `n4-memoria/N4-MEMORIA.md` r. 45 e 136). La corsa prova poco degli altri core e della rete: quelli li copre la prova da stati a caso già fatta.
- **Fine del test:** il banco di Parendi ha una sola uscita, `io_success`, fissa a 0 (`TestHarness.sv` r. 231), e "Test passed" è una stampa di `SimMMIOToHostSnooper.sv` (r. 45) sul bus mmio, che nel FNX-IR non c'è. Convertito così com'è, il compilatore lo rifiuta. Nel motore vanno la memoria **e** chi risponde sul bus mmio; restano uscite i segnali dei due bus, più una "test finito" con il valore scritto. Non si costruiscono `$display` e `$finish`, fermati da Mirco. Il ciclo atteso si fissa con Verilator sullo stesso Verilog che si converte.
- **Trappole:** il convertitore rifiuta le memorie riempite da file (`contratti/FNX-IR.md` r. 134) e per contratto le memorie partono a 0 (FNX-IR r. 28, `contratti/ISA.md` r. 57-58). I contratti non si cambiano: il programma si scrive nella memoria prima del via, allo stesso modo in modello, interprete e Verilator, oppure da una porta di scrittura durante il reset. Non si costruisce "memorie da file" del lavoro fermato da Mirco il 22/12. L'interprete di serie su lr10 è stato fermato a 12,94 GB: serve il modo `tabella`, quello di `esegui_grande.py`. `esegui_grande.py` parte solo da stati a caso e confronta con l'interprete: serve un programma di corsa nuovo, nella cartella del lavoro. Il compilatore ad a5e90ee0 ha un difetto noto: può rifiutare chip validi con poche memorie grandi (`compilatore-v4/non-finito/CONSEGNA.md` r. 21). Se dice che le memorie non stanno, si passa al commit che chiude quel giro. Salvare tutto lo stato a ogni ciclo può riempire il disco: si misura prima. Le corse lunghe si spezzano e si salvano, perché un comando in sottofondo può fermarsi quando il thread aspetta.
- **Stima:** 4 g, 9 con un intoppo.

### 2. Kit per misurare Verilator su lr10 (la parte gratis di V1, tappa 4)
- **Obiettivo:** tutto pronto perché, con il sì di Mirco ai circa 19 €, la misura parta con un comando. Versione, opzioni, thread, programma, cicli e regola per scegliere il migliore sono scritti **prima** di misurare (TM §3).
- **Perché adesso:** il confronto oggi usa un numero preso da un articolo, 9,27 kHz. La misura è prevista dopo la raccolta della sintesi (TM §4): se il kit è pronto, dopo il sì aspetta solo il lavoro 1, che conferma programma e cicli, e che non ci siano sintesi accese (TM r. 79). Con un intoppo anche V1 è sulla strada che decide la data.
- **Ingressi:** sul ramo, i comandi e i risultati della corsa già fatta (`n4-memoria/a4/`), il metodo a più thread (`verilator-veloce/`), gli script AWS con spegnimento automatico e prova con AWS finto (`core-v4-shell/aws/`). Verilog e programma si scaricano dallo stesso repository pubblico del lavoro 1.
- **Scrive solo in:** `lab/rtl-fpga/verilator-lr10/` e `docs/rtl-fpga/verilator-lr10/`, cartelle nuove.
- **Perché non si scontra:** legge e copia, non cambia. Non tocca `verilator-veloce/`: un push su `misura.sh`, `rapporto.*` o `multithread.py` farebbe partire una corsa su GitHub.
- **Prove che lo chiudono:** il piano di misura rivisto; lr10 costruito qui con 2 e 4 thread, che finisce al ciclo 451.524 con le impronte già salvate; lo script provato con AWS finto, con spegnimento a tempo e tetto di spesa; il costo rifatto in due modi; gstack e revisore esterno puliti. Se qui la memoria non basta per più thread, si scrive e si prova quel pezzo sul 3×3.
- **Limiti:** nessun server acceso, nessun comando dato a Mirco prima del suo sì. Le velocità viste qui non sono il numero di confronto. Quando chiude il lavoro 1 si controlla che programma e cicli siano gli stessi. Con `mt-mm_32` lavora un core su 97: il piano di misura deve dire perché si usa quel programma e che cosa non dimostra.
- **Stima:** in W la misura intera vale 2 g di lavoro. Quanto pesa la sola preparazione non è stimato.

### 3. Banco UVM di riferimento: scelta e prima versione in Verilator (prima metà di BR, tappa 7)
- **Obiettivo:** decidere quale banco e quale chip usare per il test di riferimento, e averlo che gira in Verilator, senza guscio. Se un banco pubblico adatto non c'è, si scrive il nostro e si dichiara (P4, "Chip e banco di riferimento").
- **Perché adesso:** TM lo chiama "il pezzo più incerto della tappa 7". W lo mette dopo G4 (r. 34) e P4 (r. 757 e 767) ne fa il primo passo dei pacchetti, dopo la chiusura del lavoro UVM. Ma l'attesa serve a non usare in due lo stesso guscio e gli stessi file (P4 r. 140), e scegliere il banco e farlo girare in Verilator non usa né l'uno né gli altri. **Qui mi scosto dalla tabella e dal piano: deciso da Claude, da rivedere.**
- **Ingressi, tutti sul ramo:** requisiti in `obiettivo-uvm/OBIETTIVO.md`; tre banchi pubblici già provati, che non si rifanno (`g0-u0/u5/banchi/RISULTATI.md`); costo per agente già misurato (`g0-u0/agenti/RISULTATI.md`).
- **Scrive solo in:** `lab/rtl-fpga/uvm-reference-bench/` e `docs/rtl-fpga/uvm-reference-bench/`, cartelle nuove.
- **Perché non si scontra:** legge `g0-u0/` e i chip a un commit fissato. Non usa e non cambia `g1-g2/`. **Si ferma prima del guscio:** collegarlo al guscio è la seconda metà e aspetta G4. Anche i pacchetti UVM restano fuori.
- **Prove che lo chiudono:** documento con i candidati, i criteri scritti prima e la scelta; il banco gira in Verilator 5.054 su un chip piccolo della stessa famiglia di lr10 con `UVM_ERROR 0`, e con il chip rotto apposta dà errori; lo stesso banco si collega anche a lr10, mostrato porta per porta; è scritto dove si attaccano gli agenti oltre ai due bus; il numero di agenti è un parametro; gstack e revisore esterno puliti.
- **Trappole:** lr10 ha solo due bus esterni, `mem_tl_0` e `mmio_tl_0`, e P4 vuole provare 1, 4, 8 e circa 14-22 agenti: il primo passo è decidere dove si collegano. P4 (r. 769-771) indica il Rocket a 64 core per la misura gratis, ma il nostro ha una sola uscita, `vivo`, e i bus chiusi dentro (`fase1/rocket/FnxRocket.scala` r. 55-63): un banco non ci si attacca. Si usa un chip della famiglia di lr10 (il 3×3 e l'8×8 hanno le stesse porte), oppure si rigenera il 64 core con i bus fuori. **Anche questo si scosta da P4: deciso da Claude, da rivedere.**
- **Soglia:** 2,45× con UVM, decisa da Mirco il 24/12.
- **Stima:** 6 g per tutto BR, 12 con un intoppo; la prima metà da sola non è stimata.

### 4. Kit per usare le 32 vCPU di AWS (la parte gratis di Q1, tappa 4b)
- **Obiettivo:** tutto pronto perché, con il sì di Mirco, la seconda corsa breve su una FPGA parta con un comando. Misura due cose mai misurate su una F2 vera: la barriera veloce fra i programmi dell'host, e se i numeri del 21/12 si ripetono su un'altra macchina.
- **Perché adesso:** in W Q1 non aspetta niente (r. 19) e la data è il 27/12. AWS dà più quota solo dopo che si usano le 32. Oggi manca un pezzo: `fase3a/aws/lancia.sh` (r. 22) manda sei file e `banco/barriera.c` non c'è.
- **Aggiornato alle 12:27:** lo script che crea la nostra immagine FPGA (AFI) non è più in questo lavoro. Passa a quello descritto in `CONTROLLO-24-12-scambio.md`.
- **Ingressi, tutti sul ramo:** `fase3a/` (comandi, programma di misura, `barriera.c`, prova con AWS finto), `tabella-di-marcia/QUOTA-AWS.md`.
- **Scrive solo in:** `lab/rtl-fpga/f2-short-run/` e `docs/rtl-fpga/f2-short-run/`, cartelle nuove.
- **Perché non si scontra:** copia `fase3a/`, che nessuno sta cambiando, e non la tocca.
- **Chi lo fa:** il thread della tabella di marcia, che l'ha già detto a Mirco. Un thread nuovo farebbe il lavoro due volte. Oggi quel thread aspetta il sì alla spesa, ma preparare non spende: può partire anche subito. Per dirglielo serve il sì di Mirco, perché è un thread in corso, oppure basta che risponda alla scheda.
- **Prove che lo chiudono:** `barriera.c` compilata e provata qui con 8 thread, come la misura M8 del 21/12 (senza argomenti ne usa 4); giro completo con AWS finto, con spegnimento a tempo, tetto di spesa e un guasto apposta; costo rifatto in due modi (atteso circa 2,30 €, tetto 5,10 €); elenco dei numeri del 21/12 da confrontare e quanto possono scostarsi, scritto prima; gstack e revisore esterno puliti.
- **Limiti:** nessun server acceso, nessun deposito creato, nessun comando a Mirco prima del suo sì.
- **Stima:** 2 g, 3 con un intoppo, per tutta Q1.

**Ordine se non si possono aprire tutti insieme:** 1, 4, 2, 3. Il lavoro 1, con un intoppo, è sulla strada che decide la data; il 4 ha la scadenza più vicina. **Fra loro** non si scontrano: quattro cartelle diverse, nessuno aspetta gli altri per partire. Ogni thread ha la sua macchina.

## DEVONO ASPETTARE
| Lavoro | Che cosa aspetta |
| --- | --- |
| Compilatore: lotti e ordine degli invii (A2), poi resto di O8 | la prima parte; stesso thread, parte da sé |
| Compilatore: `XRCV`, formato v4, prove sul circuito (A3) | A2 e il risultato della sintesi |
| Scambio collegato alla CL, memorie nelle URAM (E2), clock più lento (E3), coda degli invii nelle LUT (K1) | il risultato della sintesi e la fine della traduzione; poi in fila, stessi file |
| Programma host per la v4 (H1) | E2; con la strada B si butterebbe (`runtime-host/DOPO-parte-v4.md`) |
| lr10 nella forma finale (L1) | A3 e il lavoro 1 |
| Corsia su lr10 (C5b) | la scelta fra v4 e strada B, il compilatore per 8 FPGA e la corsia con più FPGA (P4 r. 127) |
| Corsia con più FPGA in `lane-compiler` | la seconda parte del compilatore v4 (A2 e A3; `lane-compiler/RISULTATI.md` r. 76) e la decisione di Mirco sulla corsia: TM §6 propone di farla solo se manca poco al 5,5× |
| Circuito della corsia (C7) | C5b e poi il sì di Mirco (P4 r. 128) |
| Tempo "da modifica a test finito" (N8), pacchetto che non chiama casa (N9) | le tappe 6 e 8, di cui sono un pezzo (TM r. 153) |
| Segnali interni (G5) | G4 e, per i fili, il sì di Mirco alla sonda (P4 r. 141); prima vengono i pacchetti |
| Banco della UART (U5c parte 2) | G4, G5, N5 e una correzione del convertitore (P4 r. 139) |
| UVM G3 e G4 con P0 e P1 | G1-G2; stesso thread, parte da sé |
| U3, U4, U5b, U5 con il guscio, reset asincrono e più clock, seconda metà del banco di riferimento | G4: stessi file o stesso guscio |
| Pacchetti UVM | la chiusura del lavoro UVM (P4, "Quando") e il banco di riferimento |
| Innesto del traduttore, chip interi (R2) | traduttore pulito e fine di UVM: `converti.py` è in uso |
| Gemmini rimisurato | il compilatore v4 finito |
| Riga di comando e CI | le sintesi per 8 FPGA (W r. 41) |
| Guscio su FPGA, prova di un estraneo | FPGA, motore finale, pacchetti |
| cocotb, debug su FPGA, Lotus | dopo il numero (TM §6) |
| Traduzione della corsia in inglese | si fa un pezzo alla volta e ora c'è lo scambio; `lane-compiler` si riapre e le prove andrebbero rifatte due volte |
| Sintesi alla taglia di lr10 (L2), poi le 30 sintesi | lr10 nella forma finale, clock più lento, coda nelle LUT, misura di Verilator e decisione sulla corsia (W r. 14, P4 r. 129) |
| Circuito piccolo con lo scambio per una FPGA (QK) | lo scambio collegato e il clock (E3) |
| Circa 20 ore su una FPGA (Q2) | QK, la misura di Verilator e il sì di Mirco |
| Nuova domanda ad AWS per le 192 (QR) | Q1 e Q2 |
| Scambio misurato su 8 FPGA | le 192 vCPU di AWS: oggi ne abbiamo 32 |

**Quando rifare questo controllo:** dopo la raccolta della sintesi (26/12), e ogni volta che chiude uno dei lavori in corso.

## SERVE MIRCO
**Soldi**
- **Adesso:** usare le 32 vCPU, cioè Q1 e Q2: circa 57-68 €, tetto 93 €, di cui 9-20 € di sintesi già approvata (`QUOTA-AWS.md`). La scheda è già aperta nel thread della tabella di marcia. Il kit del lavoro 4 non spende.
- Lanciare la sintesi il 25/12 e raccoglierla il 26/12: già approvata.
- Misurare Verilator su un server: circa 19 €. Il kit del lavoro 2 non spende.
- Sintesi alla taglia di lr10: già approvata, dentro le 5, ma non parte adesso. Se si passano i 75 € in tutto, o con la corsia, serve un altro sì (TM r. 116).
- Misura dello scambio su 8 FPGA: approvata, ma aspetta le 192 vCPU e si riconferma il giorno stesso (TM r. 119).
- **Serve ancora un sì:** le 30 sintesi e le FPGA vere (TM §4).

**Scelte**
- **Volendo:** un sì perché il thread della tabella di marcia prepari subito il kit del lavoro 4, senza aspettare la risposta sulla spesa.
- Riaprire stampa, fine del test e prove RISC-V sul modello, fermate il 22/12. Dhrystone e CoreMark sono lì dentro. **Consiglio:** non adesso, perché il pezzo principale aspetta il programma host.
- Non urgenti: la correzione del convertitore per il banco della UART e la sonda per i segnali interni (P4 §9).
- Soglia per far partire le 30 sintesi: 5,5× invece di 3×.
- P2, prova UVM nel simulatore di Vivado: serve un account AMD o 4-7 €, e servono G4 e un banco di U5.
- La corsia, prima della sintesi di lr10. P3, le licenze dei simulatori a pagamento.
- Pagine del sito: le bozze le può fare Claude, pubblicare serve il sì di Mirco. La prossima bozza è ferma perché quella della pagina Simulation aspetta il suo sguardo, e il repository del sito non è collegato a questo progetto.

**Cancellazioni:** nessuna richiesta.

## Che cosa dipende dalla domanda sul 5,5×
**Niente è più fermo.** Mirco ha deciso il 24/12 (TM r. 12 e 90): il 5,5× vale per il motore da solo, più UVM ad almeno 2,45×, con i due numeri scritti insieme.
- Lavori 1, 2 e 4: non cambiano.
- Lavoro 3: la soglia da provare con il banco è **2,45×**.
- Cancello prima delle 30 sintesi e corsia: si guarda il motore da solo.

## Testi di incarico pronti
Ogni testo sta in piedi da solo. I testi 1, 2 e 3 sono per thread nuovi. Il 4 è per il thread della tabella di marcia, solo con il sì di Mirco.

> **1.** Esegui lr10 (`BigRocket10x10CoreMeshConfig`) con la sua memoria da 64 KiB e un programma vero, dal reset, nel modello del motore, e confrontalo con Verilator. Verilog e programmi: `epfl-vlsc/parendi-paperspace-demo`, commit 46cb8a77c078a2ff19369894f2f8b80c55cd0037. Parti da `lab/rtl-fpga/lr10-fnxir/`, da `lab/rtl-fpga/n4-memoria/a4/` e dal compilatore v4 letto al commit a5e90ee0, senza cambiarli. Nel motore vanno la memoria e chi risponde sul bus mmio, con un'uscita "test finito": "Test passed" nel Verilog è solo una stampa. Primo passo: conta in Verilator i cicli di `mt-mm_2` e `mt-mm_4` su lr10 e misura memoria e tempo del modello. lr10 da stati a caso è già provato: non rifarlo. Repository Mircoguidetti/fenvix: passa subito al ramo `claude/agenti` (quello di partenza è vecchio) e leggi `CLAUDE.md` e il paragrafo 1 di `docs/rtl-fpga/lavori-lanciabili/LAVORI-24-12.md`, che contiene ingressi, trappole e prove di chiusura. Scrivi solo in `lab/rtl-fpga/lr10-program/` e `docs/rtl-fpga/lr10-program/`. Primo comando: `bash lab/rtl-fpga/installa.sh`. File scaricati, FNX-IR e programmi compilati restano fuori dal repository, che è pubblico: si salvano solo script, log e impronte. Piano corto rivisto prima del codice. Codice e commit in inglese, documenti per Mirco in italiano semplice. Niente spese, niente cancellazioni, nessuna misura già fatta da rifare, nessun messaggio agli altri thread. gstack e revisore esterno a ogni passo, fino a zero critici e alti. `git pull` prima del push, mai `--force`; se c'è un conflitto fuori dalle tue cartelle, fermati.

> **2.** Prepara, senza spendere, la misura di Verilator su lr10 descritta in `docs/rtl-fpga/tabella-di-marcia/TABELLA-DI-MARCIA.md` §3. Prima di misurare fissa per iscritto versione, opzioni, numeri di thread, programma, cicli e regola di scelta. Copia da `lab/rtl-fpga/n4-memoria/a4/`, `lab/rtl-fpga/verilator-veloce/` e `lab/rtl-fpga/core-v4-shell/aws/`, senza cambiarli; Verilog e programma da `epfl-vlsc/parendi-paperspace-demo`, commit 46cb8a77c078a2ff19369894f2f8b80c55cd0037. Prova qui con 2 e 4 thread, e lo script con AWS finto. Non accendere server e non dare comandi a Mirco: il sì ai circa 19 € si chiede a kit chiuso. Repository Mircoguidetti/fenvix: passa subito al ramo `claude/agenti` (quello di partenza è vecchio) e leggi `CLAUDE.md` e il paragrafo 2 di `docs/rtl-fpga/lavori-lanciabili/LAVORI-24-12.md`, che contiene ingressi, trappole e prove di chiusura. Scrivi solo in `lab/rtl-fpga/verilator-lr10/` e `docs/rtl-fpga/verilator-lr10/`. Primo comando: `bash lab/rtl-fpga/installa.sh`. File scaricati, FNX-IR e programmi compilati restano fuori dal repository, che è pubblico: si salvano solo script, log e impronte. Piano corto rivisto prima del codice. Codice e commit in inglese, documenti per Mirco in italiano semplice. Niente spese, niente cancellazioni, nessuna misura già fatta da rifare, nessun messaggio agli altri thread. gstack e revisore esterno a ogni passo, fino a zero critici e alti. `git pull` prima del push, mai `--force`; se c'è un conflitto fuori dalle tue cartelle, fermati.

> **3.** Scegli il banco UVM e il chip del test di riferimento, e fallo girare in Verilator 5.054 senza guscio. Requisiti in `docs/rtl-fpga/obiettivo-uvm/OBIETTIVO.md` e nella parte "Pacchetti UVM" di `docs/rtl-fpga/PIANO-v4.md`. Scrivi i criteri prima di cercare; i tre banchi di `lab/rtl-fpga/g0-u0/u5/banchi/` sono già provati. Se nessun banco pubblico va bene, scrivi il nostro e dichiaralo. Primo passo: decidi dove si collegano gli agenti, perché lr10 ha solo due bus esterni e il nostro Rocket a 64 core nessuno. Il numero di agenti è un parametro; la soglia con UVM è 2,45× (decisa da Mirco il 24/12). Non toccare `g1-g2/` e `g0-u0/`; fermati prima del guscio e dei pacchetti. Repository Mircoguidetti/fenvix: passa subito al ramo `claude/agenti` (quello di partenza è vecchio) e leggi `CLAUDE.md` e il paragrafo 3 di `docs/rtl-fpga/lavori-lanciabili/LAVORI-24-12.md`, che contiene ingressi, trappole e prove di chiusura. Scrivi solo in `lab/rtl-fpga/uvm-reference-bench/` e `docs/rtl-fpga/uvm-reference-bench/`. Primo comando: `bash lab/rtl-fpga/installa.sh`. File scaricati, FNX-IR e programmi compilati restano fuori dal repository, che è pubblico: si salvano solo script, log e impronte. Piano corto rivisto prima del codice. Codice e commit in inglese, documenti per Mirco in italiano semplice. Niente spese, niente cancellazioni, nessuna misura già fatta da rifare, nessun messaggio agli altri thread. gstack e revisore esterno a ogni passo, fino a zero critici e alti. `git pull` prima del push, mai `--force`; se c'è un conflitto fuori dalle tue cartelle, fermati.

> **4.** Prepara, senza spendere, la seconda corsa breve su una f2.6xlarge (Q1 di `docs/rtl-fpga/tabella-di-marcia/QUOTA-AWS.md`). Copia i comandi e il programma di misura da `lab/rtl-fpga/fase3a/`, senza cambiarla, e aggiungi `barriera.c`, lanciata con 8 thread (senza argomenti ne usa 4). Fissa prima quali numeri del 21/12 si confrontano e quanto possono scostarsi. Prova tutto con AWS finto. Non accendere server, non creare depositi e non dare comandi a Mirco: serve il suo sì a Q1. Repository Mircoguidetti/fenvix: passa subito al ramo `claude/agenti` (quello di partenza è vecchio) e leggi `CLAUDE.md` e il paragrafo 4 di `docs/rtl-fpga/lavori-lanciabili/LAVORI-24-12.md`, che contiene ingressi, trappole e prove di chiusura. Scrivi solo in `lab/rtl-fpga/f2-short-run/` e `docs/rtl-fpga/f2-short-run/`. Primo comando: `bash lab/rtl-fpga/installa.sh`. File scaricati, FNX-IR e programmi compilati restano fuori dal repository, che è pubblico: si salvano solo script, log e impronte. Piano corto rivisto prima del codice. Codice e commit in inglese, documenti per Mirco in italiano semplice. Niente spese, niente cancellazioni, nessuna misura già fatta da rifare, nessun messaggio agli altri thread. gstack e revisore esterno a ogni passo, fino a zero critici e alti. `git pull` prima del push, mai `--force`; se c'è un conflitto fuori dalle tue cartelle, fermati.

## Revisioni
Skill gstack: `plan-eng-review` (`gstack/01-plan-eng-review.md`). Revisore esterno: ogni giro un'altra istanza di Claude, che vede solo i file e la domanda.

| Giro | Critici / alti / medi / bassi | Esito |
| --- | --- | --- |
| 1 | 0 / 2 / 4 / 7 | corretti tutti |
| 2 | 0 / 3 / 5 / 4 | corretti tutti; aggiunto il lavoro 4 |
| 3 | 0 / 0 / 2 / 4 | pulito; corretti anche medi e bassi, e aggiunta la decisione sul 5,5× |
| 4 | 0 / 0 / 2 / 6 | pulito; corretti anche medi e bassi |

Due giri di fila puliti, solo con dettagli: le ultime correzioni non hanno rifatto un giro uguale. Le ha controllate un programma, `lab/rtl-fpga/lavori-lanciabili/check_paths.py`: percorsi e regole comuni dei testi; le cartelle dei lavori che esistono già le segnala soltanto.
