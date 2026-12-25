Rapporto del revisore così com'è arrivato (un'altra istanza di Claude, giro 2: ha ricevuto solo i file e la domanda). Che cosa si è corretto è in fondo a `../PIANO.md`.

**PULITO**: 0 critici, 0 alti, 1 medio, 3 bassi.

Il piano arriva all'obiettivo e copre le undici prove, da solo o rimandando all'incarico. Non ho trovato un modo provato in cui un circuito sbagliato, o una forma diversa da quella chiesta, arrivi alla sintesi pagata senza essere visto. Le correzioni del primo giro reggono.

## Medio
**M1. Memoria finita: il codice di uscita non la distingue (§4, ultimo punto; prova 8).**
- **Il piano dice:** l'arresto si riconosce "dal registro del sistema e dal codice di uscita".
- **Prova:** `sulla_macchina.sh` non lancia Vivado, lancia `aws_build_dcp_from_cl.py` del kit. Quando Vivado muore, quel programma scrive "Vivado exited with status ..." ed esce sempre con 1 (`print_error`, `exit(1)`). Rifatto con un processo ucciso con `kill -9`: scritta "status 137", codice esterno **1**, lo stesso di ogni altro errore di Vivado.
- Il 137 esterno viene invece dal tempo massimo: `timeout -k` su un processo che non si ferma ha dato 137.
- **Effetto:** se si cerca il 137 esterno, la memoria finita non si vede e un tempo finito può sembrare memoria finita.
- **Correzione:** decide il registro del sistema (processo ucciso per memoria); come conferma si legge "exited with status 137" in `build.log`, non `$rc`. Nella prova si uccide il Vivado finto **sotto** il programma vero del kit. Un caso con `timeout -k` deve restare "tempo finito".

## Bassi
**B1. La soglia del 90 % non è scritta nel piano, e nemmeno la forma da lanciare (prova 6, §4, §5.4).** La prova 6 chiede solo "al più 4 Block RAM", e `lancia.sh` si ferma solo oltre le LUT libere, cioè al 100 %. Con cassetta nelle LUT e coda da 512, a 324 core, le LUT sono (841.005 + 324 × 293) / 1.034.432 = **90,5 %**: sopra l'obiettivo, ma passa tutto. L'incarico lo permette se la coda deve restare da 512, purché si scriva. La bozza di `space_large.py` ha già il limite. **Correzione:** scrivere la soglia nella prova 6; in §5.4 scrivere `FNX_CASSETTA=lut` e `FNX_CODA=256`, e che cosa si lancia se la prova 2 lascia 512.

**B2. La prova 8 manca fra quelle da ripetere se l'orologio cambia (§1, seconda riga).** L'elenco è 1, 3, 4, 5, 6 e 7. Ma il lavoro dell'orologio ha già cambiato i file della prova 8: `sulla_macchina.sh` (15 righe), `rapporti.tcl` (88), `test_macchina.sh` (37), con `git diff 18214cd9...274a1fbe`. **Correzione:** aggiungere la 8 lì e nel passo 3 del §5.

**B3. "Il clock si legge lo stesso" non vale per `regola.py` (tabella dei rischi).** Ho dato a `regola.py --corsa` una corsa finta da 324 core, instradata, con la forma sbagliata (`errori=1`). Risponde "NON SI DECIDE NIENTE: ... i rapporti si sono fermati a metà o una ricerca è fallita" e **non stampa nessun clock**. Con `errori=0` li stampa tutti. Il clock resta nella riga `FNX|regola|finale`, quindi non si perde niente, ma il motivo scritto è sbagliato. **Correzione:** dire che in quel caso il clock si legge da quella riga. Oppure far riconoscere la forma a `regola.py`, come già fa con la taglia: allora va aggiunto ai file da chiedere al coordinatore.

## Controllato e giusto
- **Prova 1 con 256 posti (alto del primo giro):** la bozza confronta puntatori, quanti valori ci sono, ogni valore, e la testa solo quando al ciclo prima ce n'era uno. L'eccezione copre solo il caso della coda vuota. I guasti previsti ci sono.
- **Caricatore:** ora confronta il registro 19 con i posti che il programma usa. La prova parte anche da un caricatore fermo a 512, quindi vede la trappola.
- **Forma del circuito (Yosys, rifatto):** un nome sbagliato per la cassetta ferma la costruzione. Con 256 posti i puntatori hanno 9 bit in ogni core, contro i 10 di 512: contare la coda dai puntatori funziona.
- **Attributo dato da un parametro:** il core ora lo scrive come la libreria di AMD (`memstream.sv`), senza conti in mezzo.
- **Limiti di spazio e percorsi:** 4 e 4,5 Block RAM secondo la forma; percorsi della cassetta misurati a parte, con il loro guasto.
- **Conto di `lancia.sh`:** 4 × 385 + 102 = 1.642 su 1.644. Contare anche le LUT è necessario.
- **Un esito nuovo per la memoria finita:** `regola.py` lo legge già come "SENZA NUMERI, si rilancia solo con un sì di Mirco", come vuole l'incarico. Oggi un 137 darebbe "NON RIESCE".
- **File fuori elenco:** quelli che la bozza cambia e che l'incarico non permette sono tutti dichiarati nel piano.

**Non verificato:** che cosa fa Vivado davvero; le prove lunghe (in corso); i posti usati da lr10; la parte AWS, che non ha ancora una bozza. La pagina AMD sulla memoria non l'ho riaperta.
