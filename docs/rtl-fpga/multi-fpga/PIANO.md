# Piano: ritardi permessi e corsia nel compilatore, per 8 FPGA (25/12/2026)

**Cosa vendiamo e a chi** (`../PIANO-v4.md`): ore di simulazione RTL più veloci di Verilator, dentro la CI, a startup di chip. Qui non ci sono numeri di mercato.
**Sì di Mirco:** 25/12, 20:24, "Sì, tutte e due insieme". 0 €. Il circuito della corsia (C7) e la sintesi a 324 core restano fermi.
Etichette: MISURATO, STIMATO, DICHIARATO. Le scelte sono "decise da Claude, da rivedere".

## Cosa ha verificato / cosa NON ha verificato
- **Verificato (letto il codice):** il contratto (`../isa-v4/ISA-v4.md` §5, `../corsia-v4/CORSIA-v4.md`), i suoi interpreti (`modello_v4.py`, `modello_v5.py`), il caricatore (`carica4.py`), i due compilatori di oggi.
- **NON verificato:** che lr10 stia nei registri del core con questo compilatore; quanto costano davvero le istruzioni che ricevono i dati (oggi contate al 2,4%); lo scambio vero.

## 1. Il fatto che cambia il lavoro
Avevo stimato due lavori: scadenze nel compilatore v4 (3-4 giorni) e corsia per 8 FPGA (4-6). Sono **lo stesso lavoro**:
- `lab/rtl-fpga/compilatore-v4/` divide un chip fra 8 FPGA, ma scrive il formato vecchio (ISA v2): niente `XRCV`, niente scadenze.
- `lab/rtl-fpga/lane-compiler/` scrive già il formato nuovo, con `XRCV`, `XSEND`, lotti, con e senza corsia, e lo controlla. Ma per una FPGA sola.

Le parole che arrivano da un'altra FPGA si ricevono come gli ingressi, quelle che partono si spediscono come le uscite. Quindi: la divisione del primo, il formato del secondo, e in mezzo le scadenze.

## 2. Che cosa esce
`lab/rtl-fpga/multi-fpga/compile_multi.py CHIP.fnx --fpgas 8 --torus 18x18 --memories-every 4 --seeds 1 2 3 --exchange 1919 [--lane] [--L 5] --out NOME`: un programma `isa` = 4, o 5 con la corsia, per F FPGA, controllato. I file degli altri compilatori non cambiano: si usano da fuori.

## 3. Passo per passo
1. **Fino ai pezzi:** `morti.togli` (stato morto), poi `fronte.prepara` (divisione fra le FPGA, parole di 16 bit). Dà per ogni FPGA il programma, `arrivi` (parole lette da altre FPGA) ed `esporta` (parole da mandare). Poi `dividi4.dividi`, un seme per volta.
2. **Grafo** (`graph.Graph`, esteso): un `XRCV` per ogni parola che arriva e core che la legge, un `XSEND` per ogni parola che parte. Le caselle dello stato vengono prima, poi quelle delle uscite.
3. **Scadenze.** Ogni parola w che passa fra FPGA ha una scadenza D(w). Nel calendario:
   - un `XRCV` non parte prima di D(w);
   - un `XSEND` al ciclo t deve rispettare t + L + X ≤ ciclo + D(w) (`ISA-v4.md` §5.4), con D(w) la più stretta fra chi la riceve. Il suo effetto locale finisce comunque a t + L.
   Così **la lunghezza del programma è già il ciclo con lo scambio dentro**: se lo scambio vero **fra le FPGA** sta in X, il motore non fa pause. È una cosa che si prova (M2). Vale con gli ingressi fermi o a flusso, non con un banco che risponde a ogni ciclo (§3.10).
4. **Come si scelgono** (riscritto il 26/12, *deciso da Claude, da rivedere*). Giro 0 senza scadenze. Poi per ogni parola si calcolano due momenti, dato il ciclo voluto:
   - **il primo possibile:** quando chi la manda può averla spedita, se prima fa solo il lavoro che le serve, più lo scambio;
   - **l'ultimo utile:** il ciclo voluto meno il lavoro che ha dietro nelle FPGA che la leggono, scambi verso altre FPGA compresi.
   La scadenza sta in mezzo, alla stessa parte della strada per tutte le parole: si provano il 25, 15, 35, 50 e 75 % e si tiene il programma più corto. Con una scadenza per ogni parola le dipendenze sono sempre rispettate; con meno scadenze può mancare qualche ciclo, e il calendario si allunga da solo. Quante istruzioni può fare un core lo vede il calendario. Una FPGA ha al più 7 scadenze diverse per le parole che manda (`--levels` per averne meno), perché fra due FPGA ci stanno al più 7 lotti (`../compilatore-v4/PIANO-lotti-invii.md`): si scelgono i valori che lasciano ogni parola il più vicino possibile al suo posto. Se i lotti allungano il ciclo si riprova con 6, 5, … 1 scadenze e senza.
   **Perché è cambiato:** il primo modo ("l'ultimo utile, mai oltre metà ciclo", uguale per tutte le parole) lasciava lr10 fermo sullo scambio. Stessa divisione, stesso seme, con la corsia (MISURATO): 2.199 cicli con il primo modo, 2.073 con un limite per ogni FPGA (provato e tolto), 2.069 con questo. Con uno scambio di 2.560 cicli: 2.547, 2.547 e 2.079.
   **Il prezzo:** più scadenze vuol dire più lotti, e più lotti allungano lo scambio che il circuito può fare. Per questo su lr10 si usa `--levels 3`.
5. **Lotti:** uno per ogni terna (chi manda, chi riceve, livello), parole in ordine di partenza. Più quelli dell'host, come oggi.
   **Letture anticipate:** con più FPGA `fronte` può aggiungere registri che tengono una lettura di memoria già fatta. Senza immagini il documento non ha `loadable`, quindi il contratto rifiuta ogni deposito in memoria e `derivati` resta vuota: è un limite scritto nel rapporto, con quante sono. Le prova M1 (le uscite e gli altri registri dipendono da loro); `run_chip.py` (M5) rifiuta con un messaggio un programma che ne ha, perché a caso quei registri non andrebbero d'accordo con la memoria. Con le immagini (`isa` = 104 e 105) si usa `program_images`, come oggi. Su lr10 senza stato morto sono 0 (MISURATO, `early_reads` del rapporto). Un host che a macchina ferma scrive a mano i registri o le memorie di un programma che ne ha dovrebbe scrivere anche quei registri, e il programma non dice come: il rapporto lo avverte in `warnings`.
   **Credito** (`ISA-v4.md` §5.4): chi manda prende un posto al **primo** `XSEND` del lotto e lo riha quando torna la notizia della consegna. Un lotto con una parola presto e una tardi lo tiene a lungo, e il motore può rallentare anche se ogni scadenza è rispettata. Quindi per ogni lotto: ultimo invio − primo invio + L + X + ritorno ≤ Q · ciclo. Ritorno: di serie uguale a X, prudente. L'attesa dell'apertura si conta 0, un'ipotesi vera se le FPGA partono insieme: M2 la prova anche con partenze sfalsate. Fra Q = 2, 3 e 4 si prende quello che dà il ciclo più corto e sta nelle 1.024 righe; se non basta, **il ciclo si allunga** e il rapporto dice di quanto (`longer_for_the_batches`). Tagliare il lotto in due non è scritto: con l'allungamento il numero promesso è già vero (*deciso da Claude, da rivedere*). Lo scambio tollerato conta anche il credito.
6. **Corsia:** le istruzioni le sceglie la ricerca veloce di `corsia.cpp` (`lane_choice.py`), poi quella di `search.py` (catena critica, riporti interi) parte da lì, sul grafo con arrivi e partenze. La scelta è solo un consiglio: il calendario vero lo fa e lo controlla il compilatore. MISURATO su una FPGA di lr10 a 306 core: 2.209 cicli di calcolo, contro 2.382 con la sola ricerca di `search.py` (15 minuti). Una parola che arriva entra da un core normale e va alla corsia con un `SEND`.
7. **Registri:** `registri4.scegli`, e per la corsia `lane_registers.py`. Se un core non sta si usano gli stessi due rimedi di `registri4.sistema`: `SEND` ritardati, poi istruzioni spostate. Il primo si prova sempre. Il secondo (scritto il 28/12, `remedies.py`) **solo quando se no il compilatore direbbe di no**, cioè quando tutti i semi sono rifiutati con ogni numero di scadenze: così un programma che usciva prima esce uguale, byte per byte (`fingerprints.py`). Per la FPGA rifiutata, e solo per lei, nell'ordine:
   - istruzioni dei core troppo pieni spostate in core vicini, a partire dai posti già trovati;
   - gli stessi posti senza corsia: la corsia vuole copie di quello che legge, e le copie prendono registri della rete;
   - i semi da capo con le memorie sistemate in modo che i core che le tengono abbiano lo stesso lavoro (`level` di `dividi4`), con e senza corsia;
   - dopo il secondo e il terzo, di nuovo istruzioni spostate.
   Il rapporto dice che cosa è servito (`placed_again`). Se non basta niente, il motivo del rifiuto è quello di prima.
8. **Programma:** `emit_v5.py` una FPGA alla volta, poi un documento solo. S(0) delle parole che arrivano sta in `cassetta`.
9. **Controlli a ogni compilazione, tutti o non esce niente:** il contratto e il caricatore, che ci sono già; `verify_program.py` esteso, che segue il **nome** di ogni valore dentro ogni FPGA e fra le FPGA: la casella di una parola di stato deve portare il suo valore **nuovo** (il `next`, S(k + 1)), il posto della cassetta vale come quel registro all'inizio del ciclo, e il suo valore iniziale è l'`init`. Ogni parola letta altrove parte una volta sola per chi la riceve e arriva in tutti i suoi posti.
10. **X è vero?** X non è un numero libero: dipende da quanti lotti e quante righe ha **questo** programma. Il caricatore ha il conto prudente (`scambio_massimo`, con `--transport`, i cicli del solo trasporto). A ogni compilazione:
   - `lavoro_di_troppo` non vuoto (il motore si fermerebbe sempre), o più passi di raccolta che cicli: il ciclo si allunga quanto basta, al ciclo (cercato per bisezione);
   - il limite prudente sta in X, e nel ciclo c'è il tempo di consegnare tutti i lotti, ingressi compresi, anche guardandoli due volte: il rapporto dice "ciclo garantito, con ingressi fermi o a flusso"; se no dice **"ciclo non garantito: X chiesto, limite prudente"**. Non si rifiuta, perché il limite è alto di proposito (`../quota-scambio/RISULTATI.md`: 2.378-4.031, contro 1.890 e 2.847 come scambio più lungo visto sull'RTL);
   - **banco reattivo** (gli ingressi dipendono dalle uscite del ciclo prima): un secondo numero, il massimo fra il ciclo e ultimo invio delle uscite + L + 2X + 1 (il ciclo in cui il banco risponde) − prima scadenza degli ingressi (`ISA-v4.md` §5.5), più il passo di una pausa meno uno (`ISA-v4.md` §5.3) quando supera il ciclo. Può essere più del doppio. lr10 non ne ha bisogno: il suo programma sta nella memoria del chip, dal computer arrivano solo reset e caricamento;
   - se il ciclo si è dovuto allungare, o un core non ha abbastanza registri, si riprova con meno scadenze, fino a nessuna, e si tiene il più corto;
   - con la corsia il limite è STIMATO: le tabelle vere della corsia sono lavoro di C7.

**Fuori da questo lavoro, scritto anche nei risultati:** la parola che ferma il motore (`condizioni` vuota), due cicli in volo (V = 2), le memorie con un contenuto iniziale con più FPGA se `fronte` non le dà già pronte, le memorie più grandi di un core (32.768 parole: `compilatore-v4` le taglia, qui il chip è rifiutato con il motivo).

## 4. Prove
| # | Prova | Passa se |
| --- | --- | --- |
| M1 | Almeno 2.000 circuiti a caso su 1-8 FPGA, tori piccoli, X da 1 a oltre il ciclo, con e senza corsia, nell'interprete del contratto contro quello del FNX-IR, con ritardi di trasporto a caso anche più lunghi di X | uscite, registri e memorie uguali a ogni ciclo. Non passa se non capita mai: una scadenza sopra 0, uno scambio più lungo del ciclo, una parola mandata a due FPGA con due scadenze, una parola che entra nella corsia, un `XSEND` della corsia verso un'altra FPGA |
| M2 | Gli stessi programmi con un trasporto uguale a X e la notizia di ritorno che ci mette quanto detto al §3.5 | **zero pause** una volta avviato: 6 cicli in più costano esattamente 6 volte il ciclo promesso (con ingressi a flusso e FPGA in catena l'avvio può perdere una volta circa uno scambio). Con un trasporto più lungo di X le pause ci sono e i valori restano giusti. Con un host reattivo il ciclo non supera il secondo numero del §3.10 |
| M3 | Programmi rovinati (scadenza, casella, posto, mittente, valore iniziale della cassetta, **valore vecchio al posto del nuovo**) | presi da almeno un controllo, o uguali nei valori |
| M4 | Programmi senza corsia sul **circuito vero** del core v4 in Verilator, con più FPGA e scadenze sopra 0 | stessi valori dell'interprete; **zero pause** dopo il primo ciclo quando X è almeno lo scambio misurato lì (come `prove4.caso_senza_pause`), e lo scambio misurato sta sotto il limite del caricatore |
| M5 | **lr10 intero**, 8 FPGA, 5 stadi, X = 1.919 e X uguale al limite prudente: programma finito, nei limiti del caricatore, eseguito per almeno 100 cicli da stati a caso contro il chip di partenza | tutti i registri uguali. Il ciclo si confronta con i calendari senza istruzioni di ricezione: 2.316 (18 × 18, senza corsia) e 2.179 (18 × 17, con la corsia) |
| M6 | Guasti nel codice nuovo, uno per regola del §3 | tutti presi |

**Regola scritta prima, per M5:** il conto di oggi mette il 2,4% per ricevere i dati. Se il programma vero costa di più, vale il numero vero, e "5,3×" e "5,6×" si riscrivono con quello. Lo stesso vale per X: se lo scambio di questo programma supera 1.919, vale il ciclo con quello.

## 5. La prova sui 3 semi (C5b)
**Il 25/12 sera la prova provvisoria (`lab/rtl-fpga/lavori-lanciabili/short-wait/seeds.sh`) è stata fermata a metà, senza risultati:** i programmi veri sono pronti prima del previsto, e si fa direttamente la prova che decide, con le stesse regole.
 5 stadi, X = 1.919, scadenze, stesso seme su tutte le FPGA, semi 1, 2, 3. Corsia con 306 core contro nessuna corsia con **330** core. La regola dice 331, ma un toro pieno di 331 non esiste (331 è primo); accanto anche 324.
**Passa se** la corsia è più veloce di almeno il 5% come mediana, e in tutti e tre i semi. Il confronto senza corsia usa il migliore fra 330 e 324. **L'esito è provvisorio:** questi calendari non hanno i posti di `XRCV` e `SEND`, e un valore per la corsia ne usa uno in più, quindi l'errore è a favore della corsia. Decide la stessa prova rifatta con i programmi veri del passo 3, 3 semi, con e senza corsia. Se non passa non si chiude niente: si guarda dove si perde, e il circuito della corsia non si propone adesso.

## 6. Ordine e tempi (STIMATI)
1. Grafo, scadenze, programma e controlli senza corsia; M1-M4 senza corsia. 2. lr10 senza corsia (M5). 3. Corsia; M1-M3 e M5 con la corsia. 4. Guasti, revisori, risultati.
Due lavori in uno: 7-10 giorni diventano 5-8. Revisione alla fine dei passi 2 e 3.

| Rischio | Piano B |
| --- | --- |
| I 256 registri della rete non bastano: ogni arrivo per la corsia e ogni `SEND` ci passa | i due rimedi del §3.7; poi banco da 512 (`../n4-memoria/BANCO-DIVISO.md`), che è un circuito e va chiesto |
| Il grafo in Python è lento su lr10: la ricerca della corsia lo rifà decine di volte | la ricerca resta quella di `corsia.cpp`, già misurata; il grafo nuovo si fa una volta con le istruzioni scelte lì |
| Ricevere i dati costa molto più del 2,4% | una parola entra in un core solo e va agli altri con un `SEND`, come consiglia `ISA-v4.md` §9 |
| Troppe righe o code nel circuito, o crediti che non bastano | meno livelli di scadenza, o lotti tagliati anche per ciclo di invio |

## 7. Revisioni
| Giro | gstack | Revisore esterno | Dopo |
| --- | --- | --- | --- |
| 1, piano | 0 / 1 / 2 / 0 (`gstack/01`): il credito, trovato qui, è nel §3.5 | 0 / 1 / 3 / 2, non pulito (`gstack/01b`) | corretti tutti. Alto: X era un numero dato a mano e nessuna prova guardava se è vero (§3.10, M4). Medi: il valore spedito si segue per nome; C5b si rifà con i programmi veri; letture anticipate da rifare |
| 2, piano | | 0 / 1 / 1 / 3, non pulito (`gstack/01c`) | corretti tutti. Alto: con un banco che risponde a ogni ciclo servono due scambi per ciclo, e il rapporto non lo diceva. Le correzioni si rileggono nel giro 1 del codice, con piano e codice insieme (*deciso da Claude, da rivedere*) |
| 1, codice e piano | dopo lr10 senza corsia | 0 / 5 / 2 / 0, non pulito (`gstack/02b`). Nessun valore sbagliato | corretti tutti. Alti: ciclo falso quando il credito non basta; scambio tollerato senza credito; chip rifiutati che con meno lotti passano; caduta con memorie già piene, corsia e letture anticipate insieme; nessuna prova del "garantito". Aggiunti 7 guasti e le situazioni che mancavano |
| 2, codice | | 1 / 3 / 0 / 3, non pulito (`gstack/02c`). I numeri del rapporto sono veri | corretti tutti. Critico: la cartella di lavoro riusava file vecchi. Alti: prove che non guardavano la cartella, i rifiuti e i cicli in più; letture anticipate senza avviso |
| 3, codice e prova di lr10 | `gstack/03` | 0 / 0 / 5 / 1, **pulito** (`gstack/02d`) | corretti tutti; la regola sulla divisione nuova è cambiata prima di vedere i risultati |
| 4, correzioni e limite per ogni FPGA | | 0 / 2 / 2 / 1, non pulito (`gstack/02e`). Nessun programma sbagliato, numeri di lr10 giusti | corretti tutti. Alti: un chip raro rifiutato; la tabella dei risultati troppo fragile. Poi è cambiato il modo di scegliere le scadenze (§3.4): lo legge il giro 5 |
| 5, scadenze fra il primo momento e l'ultimo | | 0 / 1 / 4 / 3, non pulito (`gstack/02f`). Nel compilatore 0 critici e 0 alti, nessun programma sbagliato | corretti tutti meno uno, spiegato lì. Alto: la tabella dei risultati sceglieva la divisione anche senza averle tutte e 4 |
| 28/12, tutta la cartella | `review` completa (`gstack/06`). Nessun programma sbagliato | | corretti: il secondo rimedio per i registri, file di compilazioni diverse, "garantito" senza il tempo degli ingressi |
| 28/12, le modifiche | `review` completa: 2 critici (`gstack/07`), riletta: nessun rilievo | 0 / 0 / 1 / 0, **pulito** (`gstack/08`) | corretti tutti. Critici: un errore di Python al posto del motivo del rifiuto; nomi dei file che un'altra cartella legge |
