Esito: PULITO. 0 / 0 / 3 / 4

Revisore esterno, giro 1, sul piano `../PIANO.md`. Ho ricevuto solo i file e la domanda.
**Risposta:** sì, dal piano si può scrivere il codice, e il codice funziona: l'ho provato con un prototipo. Ci sono tre punti da correggere prima. Presi alla lettera fermano la compilazione, ma nessuno fa uscire un programma sbagliato.

## Cosa ho verificato
Ho scritto in `/tmp/rev01b` un prototipo del §3 (circa 200 righe di Python): grafo con `XRCV` e `XSEND`, `insieme_veloce`, `migliora`, `affina`, `con_catene`, registri, codifica, documento `isa` = 5. Usa i pezzi del repo da fuori.
- **1.640 circuiti a caso** (semi 0-39, 100-499, 1100-1499, 2100-2499, 3100-3499; tori, N, L, Lf, Sc a caso), 12 Vcycle l'uno: tutti accettati da `modello_v5.Programma` e `Limiti`. Registri e memorie alla fine sono uguali all'interprete del FNX-IR; le uscite, guardate a ogni ciclo, sono uguali negli ultimi 1.600 (nei primi 40 non le guardavo).
  Negli ultimi 1.600: ingressi letti dalla corsia in 1.369, `XSEND` dalla corsia in 1.118, riporti nella corsia in 842.
- **PicoRV32 vero**, toro 4 × 4 (seme 2) e 8 × 8 (semi 1 e 2): VCPL 182, 187 e 189, 0 errori di `verifica` e `verifica_banchi`, core normali al più 28 registri della rete su 256: nessun rimedio serve. Con 8 × 8, 400 Vcycle del firmware con il banco reattivo: uguale all'interprete.
- Casi al bordo: due registri che si scambiano, uscita costante, uscita uguale a un ingresso, nessun ingresso, due uscite uguali, toro 1 × 1: giusti.
- Contratto: ciclo 33 (14 + 14 + 4 + 1), `XSEND` che conta t + L, un `XSEND` per ciclo, scadenza al primo `XRCV`, costanti in `init` anche a 0: il piano è d'accordo con CORSIA §5, §7, §9 e ISA-v4 §2.5, §5.2, §5.5.
- Numeri citati: 597 e 1.517, 694 / 783 / 1.851, 621.533 e 12.000 cicli, righe di `PIANO-v4.md`: giusti. I 10-30 minuti di P7 tornano con i tempi della fase 1 (408 s per 621.533 cicli; 772 s per il Rocket).

## Cosa NON ho verificato
- Il Rocket piccolo nel prototipo: il suo FNX-IR non è su questa macchina. Verilator (P7) e `corsia.v` (P8): non lanciati.
- Il calendario in C++, `verify_program.py`, `fast_run.py`: non esistono ancora. Il firmware intero e lr10.
- Che le ore stimate bastino.

## Rilievi

### M1. MEDIO: `registri4.scegli` "com'è" conta anche la corsia, e scarta semi buoni (§2 r. 26, §3.6 r. 44)
- **Dove:** `compilatore-v4/registri4.py` r. 82-95 guarda ogni core che trova nei nodi, quindi anche il numero NX · NY, con i limiti di un core normale (1.792 e 256). Il piano dice: "se un core non sta, quel seme si scarta".
- **Prova** (`misc2.py`, caso C): circuito con 700 registri, toro 4 × 4. `scegli` dice fuori solo il core 16, cioè la corsia, con (701, 1020, 1). Lo stesso programma, con la corsia allocata a parte, è accettato da `modello_v5` e `Limiti` e dà i valori giusti.
- **Perché conta:** sul PicoRV32 non si vede (149 arrivi). Sul Rocket piccolo, chip di C5a, gli otto banchi degli arrivi hanno in tutto 587 registri (`riporti-corsia/risultati/rimisura/sr1_k64_Lf4_s4.json`): è probabile che superi 256 e che tutti i semi si scartino. Non l'ho potuto eseguire.
- **Correzione:** scrivere in §3.6 che la corsia si toglie dalla risposta di `scegli`, e che i suoi registri li scrive solo `lane_registers.py`. Una prova con più di 256 arrivi nella corsia.

### M2. MEDIO: `affina` "com'è, col nostro calendario al posto del suo" perde `XRCV` e `XSEND` (§2 r. 27)
- **Dove:** `calendario_corsia.py` r. 410-412: a ogni passo `affina` rifà divisione, grafo e regole con le funzioni del suo modulo (`divisione_con_corsia`, `piano_senza_calendario`, `Regole`). Cambiare solo il calendario non basta.
- **Prova** (`misc3.py`, PicoRV32 8 × 8, seme 1): prima di `affina` 18 `XRCV` e 28 `XSEND`. Dopo, cambiando solo il calendario: **0 e 0**, VCPL 181. Sostituendo anche grafo e regole: 16 e 28, VCPL 187. Il 181 è il numero "più bello di quello che è" che il §3.2 vuole evitare.
- In più `Regole.durata` (r. 227-231) dà a un `XSEND` della corsia Lf, non L: contro il §3.4.
- **Correzione:** in §2 dire che si sostituiscono quattro cose: calendario, `piano_senza_calendario` (il nostro `graph.py`), `Regole` (`XSEND` = L), `divisione_con_corsia` (`con_catene`). Prova: il grafo finale ha tutti gli `XRCV` e un `XSEND` per ogni parola di uscita.

### M3. MEDIO: il programma di `--no-lane` non passa il controllo del §3.9 e nessuna prova lo esegue (r. 47-48, §4)
- **Prova** (`misc2.py`, caso A): un documento `isa` = 4 dato a `modello_v5.Programma` è sempre rifiutato: "K1: isa 5, V = 1, zone doppie". `corsia-v4/LEGGIMI.md` lo dice: "Un programma `isa` = 4 si dà a `modello_v4.py`". Il §3.9 invece chiede `modello_v5` "a ogni compilazione", e "se uno non passa non si scrive niente".
- In §4 la corsia vuota c'è solo in P1, che guarda i cicli. P2 esegue solo `isa` = 5. Quindi il "confronto giusto" esce senza una prova.
- **Correzione:** §3.9: con `--no-lane` il controllo (a) è `modello_v4.Programma` e `carica4.Caricatore`, e `verify_program.py` legge anche `isa` = 4. P2: una parte dei circuiti compilata ed eseguita anche con `--no-lane`.

### B1. BASSO: "eseguire in ordine di ciclo dà lo stesso risultato" vale solo leggendo prima di scrivere (r. 66)
- Nello stesso ciclo un posto può leggere un registro che un altro riscrive (CORSIA §3; il riuso dei registri lo fa apposta). Sul PicoRV32 8 × 8 succede in 425 letture.
- **Prova** (`misc2.py`, caso B, 15 Vcycle): scrivendo subito, 27 registri sbagliati su 142; leggendo tutto il ciclo e poi scrivendo, 0.
- P6 lo prenderebbe. **Correzione:** aggiungere "in ogni ciclo prima tutte le letture, poi tutte le scritture".

### B2. BASSO: il piano B "`affina` si ferma prima" non è quello che `affina` fa (r. 80)
- `affina` non prende `ErroreTetto`: se un passo riempie un banco si perde anche la partenza buona.
- **Prova** (`tetto.py`, PicoRV32, banchi rimpiccioliti a 26, 28 e 30 registri): la partenza sta con VCPL 228, poi `affina` si ferma con l'errore. Con 256 non capita (massimo visto 109).
- **Correzione:** prendere l'errore a ogni passo e tenere il migliore trovato fino a lì.

### B3. BASSO: il tempo dell'interprete sul PicoRV32 non è "giorni" (r. 66)
- I 3 secondi sono per 14.000 operazioni. Il PicoRV32 compilato ha 2.972 istruzioni: 0,039 s per Vcycle (MISURATO, `firm.py`), quindi 621.533 cicli fanno circa 6,7 ore (STIMATO).
- L'esecutore veloce serve lo stesso. **Correzione:** cambiare il numero.

### B4. BASSO: con la corsia il programma può venire più lungo che senza, e il piano non lo dice (§3.7)
- **Prova** (`angoli.py`, t2, 2 × 2, un registro caricato da un ingresso): 33 cicli senza corsia, 50 con. Su 400 circuiti a caso (`peggio.py`) non capita mai, e sul PicoRV32 la corsia vince (187 contro 708).
- **Correzione:** scrivere nel rapporto anche il VCPL senza corsia, con un avviso se è più basso.
