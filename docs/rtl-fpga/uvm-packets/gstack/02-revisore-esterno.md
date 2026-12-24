# Revisore esterno sul piano dei pacchetti UVM (24/12/2026)

**Esito: NON pulito. 0 CRITICO, 1 ALTO, 3 MEDIO, 5 BASSO.** L'idea regge. Il numero **U** invece, misurato come è scritto, non si distingue dal rumore.
La prova di equivalenza ha tre buchi, che si chiudono con poche righe nel piano.

Sigle: SA = `slave_agent.svh`, TA = `tile_agent.svh`, SB = `scoreboard.svh` (in `lab/rtl-fpga/uvm-reference-bench/uvm/`); CTRL = `CONTROLLO-24-12-banco-uvm.md`.

## Cosa ha verificato / cosa NON ha verificato
- **Verificato, leggendo il codice:** i controlli sono 34 + 9 + 1 come dice il piano; che cosa legge lo scoreboard dai pacchetti; chi spegne la finestra del traffico.
- **Verificato, con un conto:** il rumore delle 10 ripetizioni di `g0-u0/agenti/risultati/misure_alterna2.csv` (`/tmp/rev-plan-ext/noise.py`); la soglia del 5% con
  `uvm_verdict.py` (torna: 1,056 dà sì, 1,06 no).
- **NON verificato:** niente è stato fatto girare con Verilator, che qui è ancora in costruzione. Non so quanto rumore avrà la misura vera: i dati vengono
  da un altro banco (8 copie di PicoRV32). Non ho provato il convertitore, né l'ordine vero degli agenti nello stesso ciclo.

## ALTO
**A1. U è più piccolo del rumore con cui lo si misura (§5 prova 5, §6).** Il piano aspetta U = 0,2-0,5 µs per ciclo e lo ricava per differenza fra due corse
intere, 10 ripetizioni.
- **Prova:** ho preso lo **stesso** programma da tutte e due le parti (`rip-base`, 8 copie, uscite rilette da file, ordine bilanciato), quindi la differenza
  vera è 0. Le 10 corse vanno da 3,96 a 6,33 µs per ciclo. Ricampionandole 20.000 volte, la differenza finta delle mediane sta fra −0,77 e +0,77 µs nel 90% dei casi,
  supera 0,35 µs nel 41% ed è negativa nel 47%. Mediana dispari meno mediana pari, senza ricampionare: −0,32 µs.
- Quelle corse avevano 621.533 cicli; una sul 5×5 ne ha 133.587, 4,6 volte meno.
- **Che cosa rovina:** con U negativo `uvm_verdict.py` si ferma ("times and trips cannot be negative"). Il valore peggiore di 10 coppie è +1,85 µs di mediana
  quando il vero è 0. Con logica +4,5%, U = 0,35 dà "sì" e U = 0,35 + 1,85 = 2,2 dà "open" (banco 40, L 5, viaggi 0,0015): il "fino a quanti agenti" lo decide il rumore.
- **Rimedio:** misurare direttamente il tempo passato nel lavoro di UVM a chip fermo (sono poche centinaia di fermate a corsa, dalla stima di §6) e tenere la differenza come
  controllo; oppure rileggere la registrazione molte volte di fila. Prima, una prova a vuoto (stesso programma contro se stesso) che dica il rumore.

## MEDIO
**M1. Il formato dei pacchetti (§2) non basta allo scoreboard "stesso file".** Mancano tre cose:
- **la maschera dei byte:** SB riga 90 dà errore se `r.mask[0] != 8'hff`. Senza, la coda è vuota, vale 0, e ogni risultato giusto diventa "unexpected write". Se per
  rimediare si mette `ff` fisso, una scrittura parziale (codice 1, maschera `0f`, dato giusto) è lecita per il protocollo (SA r. 108): oggi dà errore, con i pacchetti no.
  Nessuno dei 7 guasti tocca la maschera;
- **un secondo ciclo:** sul bus la consegna avviene alla fine della risposta (SA r. 126), ma l'errore sui dati scrive il ciclo della richiesta (SA r. 113, SB r. 81). Il piano ne ha uno solo;
- **lo spegnimento della finestra:** al primo risultato SB (r. 95-96) mette `watching = 0` alla memoria e a quel core. La finestra adesso sta nella logica, ma i messaggi
  da UVM alla logica sono solo attese e `a_ready`. Senza, un core che ha finito e tace per una finestra dà un errore TRAFFIC falso.
  Le prove sul 3×3 e 5×5 difficilmente lo vedono: finiscono a circa 171.000 e 134.000 cicli, lontano dai confini di finestra (circa 150.000 e 100.000).

**M2. Le età delle richieste passano nella logica ma non hanno una prova loro.** §1 le sposta; CTRL prova 4 chiede un guasto "per ogni controllo spostato nella
logica". §5 prova 4 conta solo i 43 `bad(...)` e il 44°. Restano fuori i 5 `too_old` (TA r. 175-178, SA r. 130) e la finestra (SA r. 48-59).
- Dei 7 guasti, 1 e 5 fanno scattare la finestra, e 1 fa scattare l'età sul canale C (fermo al ciclo 105.728 = 413 × 256). **Le età su A, B, D e sul bus non le prova nessuno di proposito.**
- I guasti a caso non bastano: con il limite di 100.000 cicli su 171.056, può scattare solo un guasto nei primi 71.000 circa.
- **Esempio:** due Probe persi. Oggi esce quello con l'indirizzo più basso (`foreach` in ordine di indirizzo); una tabella a 8 posti letta per posto fa uscire il primo arrivato.
- **Rimedio:** aggiungere questi 6 all'elenco, con `+MAX_OPEN` piccolo; quelli che non scattano si elencano.

**M3. Nei guasti non si confronta che cosa i due banchi rispondono al chip.** Il criterio è "le stesse righe di errore". La lista delle operazioni non contiene i dati letti dalla
memoria: `tl_req` porta solo i dati del canale A (SA r. 3-9).
- **Esempio:** guasto su un bit di `a_mask` di una scrittura in memoria. I due banchi scrivono la stessa riga "mask ...". Quello di oggi salta quel byte (SA r. 175);
  se la memoria nuova lo scrive, cambia solo una risposta successiva, che nessuno confronta. Lo stesso per letture fuori dai 128 KiB (oggi 0, SA r. 181).
- Il controllo del finto chip guarda la registrazione, e CTRL prova 4 dice che nei guasti non va usata.
- **Rimedio:** nelle corse con guasti, confrontare ciclo per ciclo gli ingressi del chip dei due banchi **fra loro**.

## BASSO
- **B1. Le operazioni mmio sul 5×5 sono 24, non 23 (§3):** 22 core, il totale e la scrittura finale (`traffic.S`); quest'ultima non entra nel conto "results (23)" (SB r. 89).
- **B2. Manca la "stima nuova di tutto il lavoro"** che CTRL prova 1 chiede nel piano: §7 ripete 80-160 ore e rimanda ai risultati.
- **B3. Misura 7 su un core:** il piano tiene i **primi** 64 byte, il banco di oggi gli **ultimi** (`d_beat % 8`, TA r. 104 e 159). Basta fare uguale e il limite sparisce per i core.
- **B4. Con 1 agente** il banco di oggi non usa un agente mmio ma il modulo semplice di `tb.sv` r. 22-42, che chiude il test da solo. Il piano non lo dice: con la logica dei due
  bus il ciclo finale cambia (171.033 contro 171.056 sul 3×3, seme 1). La prova 3 se ne accorge; la registrazione per 1 agente va fatta a parte.
- **B5. Il "banco di oggi corretto"** entra nel conto se è più veloce, ma nessuna prova di §5 dice che dà lo stesso esito di quello di oggi. Va messo nella prova 3 o 4.
