# Aggiunta al piano: la misura con tutti i 97 core al lavoro (25/12/2026)

**Sì, si può aggiungere senza toccare il numero di prima e senza alzare il massimo.** Dopo le 5 corse finali, con la macchina già accesa, Verilator esegue anche il programma che fa lavorare tutti i 97 core. In più circa 19 minuti e 1,21 € (STIMATI); il massimo resta 22,39 €. Queste regole sono scritte prima della misura. **Misura fatta il 25/12:** 19,42 kHz con tutti i core contro 19,96, mediana delle coppie −2,2%, "non deciso" (`RISULTATI-MISURA.md`).

**Cosa vendiamo e a chi:** ore di simulazione di chip più veloci di Verilator, ad aziende che fanno chip e oggi usano Verilator. Qui si misura solo Verilator.

**La domanda:** quando lavorano tutti i core, Verilator va più veloce o più piano? Il motore ci mette sempre lo stesso tempo a fare un ciclo del chip, Verilator no. Con 4 thread, su macchine gratuite, è andato il 6% più veloce, ma corse uguali ballavano del 18,8% (MISURATO, `lr10-all-cores/`): non è un risultato.

## Cosa ha verificato / cosa NON ha verificato
- **Verificato:** il programma nuovo esiste e su lr10 finisce al ciclo 491.403, con impronte salvate (`lab/rtl-fpga/lr10-all-cores/results/expected.txt`, commit 460904c7); tempo e spesa in più rifatti in due modi (`lab/rtl-fpga/lavori-lanciabili/allcores_cost.py` e `.awk`).
- **NON verificato, lo dice solo la corsa:** la velocità con tanti thread e quanto ballano corse uguali su quel server.

## 1. Che cosa si aggiunge (fisso)
- **A** = `mt-mm_32`, il programma di prima (451.524 cicli). **B** = il programma nuovo (491.403 cicli). Stesso eseguibile, stessi thread, stesso modo di metterli.
- Una **coppia** = una corsa di A e una di B, una dopo l'altra. 5 coppie in ordine alternato: AB, BA, AB, BA, AB.
- **Con quali configurazioni:** prima quella del numero (`NUMBER`), poi la migliore senza profili (`NO_PROFILES`), perché i profili imparano sul programma A. Se sono la stessa, bastano 5 coppie; se no sono 10.
- Una corsa vale solo se finisce al ciclo giusto con le impronte giuste. Dopo una corsa sbagliata o fuori tempo quella configurazione si ferma e si passa all'altra.
- Se il numero di prima non c'è, la tappa non parte.

## 2. Il numero di prima non si tocca
- `choose.py` e `choose.awk` non cambiano. Le corse nuove stanno in un file a parte e le loro righe cominciano con `ALLCORES`, mai con `RUN`, `NUMBER` o `ERROR`.
- Il rapporto di prima si stampa **prima** che la tappa cominci. Qualunque cosa succeda dopo, è già sulla console.
- Gli errori della tappa nuova si contano a parte nella riga finale.
- Il programma nuovo si salva già pronto nel repository, con la sua impronta: sul server mancano gli strumenti per costruirlo. `launch.sh` e `on_machine.sh` si cambiano insieme: ai 6 file obbligatori se ne aggiungono 3 che possono mancare. Se non arrivano, la misura di prima si fa lo stesso.

## 3. Come si legge il risultato (fisso)
Per ogni coppia: rapporto = velocità di B diviso velocità di A. Con 5 coppie intere, per ogni configurazione:
| Esito | Quando |
| --- | --- |
| **non cambia** | tutti i rapporti stanno fra 0,97 e 1,03 |
| **cambia davvero** | non vale la riga sopra, i 5 rapporti stanno tutti dalla stessa parte di 1, **e** la mediana dista da 1 più di quanto distano fra loro il rapporto più alto e il più basso |
| **non deciso** | tutto il resto: è rumore, e si scrive |

Accanto all'esito si stampa sempre la percentuale. Con meno di 5 coppie si stampano i rapporti, senza esito. La regola è severa: se i due programmi vanno uguali dice "cambia davvero" meno di una volta su 100, ma un 6% vero lo vede sempre solo se corse uguali ballano di circa mezzo punto, e meno di una volta su due se ballano del 2% (MISURATO dal revisore, 40.000 casi a caso). Quindi "non deciso" non vuol dire "non cambia".

**Quale velocità vale per il 5,5×** (*raccomandazione di gstack, da rivedere con Mirco*): **la più alta fra i due programmi**, cioè la più alta fra il confronto di prima (`REFERENCE`) e le mediane di questa tappa, ognuna con almeno 3 corse giuste. Come nel piano di prima (`PIANO.md` §3, punti 6 e 10): una corsa fuori tempo non toglie le mediane già fatte; una corsa **sbagliata** le toglie tutte a quella configurazione, e si stampa un avviso: è lo stesso eseguibile, quindi se è quello del numero va ricontrollato anche il numero. Vale anche se l'esito è "non deciso": è la più dura per noi. Si stampa in una riga nuova; `REFERENCE` resta com'è.

## 4. Il tempo
- Nessuna tappa di prima perde minuti. La nuova può usare solo quello che resta fino al minuto 283, che era già il limite delle corse finali. Il tetto (330 minuti dall'avvio) e i tre freni non cambiano.
- Una coppia parte solo se ci sta: si guarda quanto è durata l'ultima (per la prima, quanto dovrebbe durare alla velocità appena misurata), più il 10%.
- La raccolta aspetta anche questa tappa. Durata tipica da 180 a 199 minuti (in `limits.sh` i 19 minuti stanno in una riga a parte, così nessun conto li somma due volte); la prima ora utile per raccogliere passa da 2 ore a 2 ore e 20.

## 5. Una misura sola
Ci sono in giro i comandi vecchi. Il lancio nuovo si ferma da solo, prima di chiamare AWS, se nella cartella di CloudShell c'è già una misura (`$HOME/fnx-vl-*/machine.txt`, o `unknown.txt`: scritto prima di chiedere l'accensione, resta se AWS non risponde o la pagina si chiude), e dice di incollare il messaggio in chat. Per ripartire davvero serve `| FNX_ANCORA=si bash`, che si dà solo dopo averne parlato: è una seconda spesa.
**Limiti:** i comandi vecchi questo blocco non ce l'hanno, e non si può aggiungere: sono fissati a un commit. Incollati dopo una raccolta farebbero pagare una seconda misura, fino ad altri 22,39 €. Quindi: prima di dare i comandi nuovi si ricontrolla che la misura non sia partita; il messaggio nuovo e `COME-SI-LANCIA.md` cominciano con "se hai già lanciato i comandi vecchi, non lanciare questi"; il messaggio vecchio si corregge, così resta una coppia sola. E la cartella è di una regione. Chi lancia da un'altra regione di CloudShell non la vede. Le istruzioni dicono us-east-1.

## 6. Le prove che la chiudono (0 €)
1. Con e senza la tappa, a parità di corse, `NUMBER`, `REFERENCE`, `NO_PROFILES`, `PAPER`, `UNSTEADY` e `MISSING` sono identiche. Guasto apposta: le corse nuove scritte nel file di prima; la prova lo deve vedere. I tempi delle tappe di prima e il tetto restano uguali.
2. Impronta sbagliata (in A e in B), programma caduto, programma assente o sbagliato, tempo finito, coppia che non ci sta e quindi non parte: il numero di prima arriva intero e si dice che manca solo il caso con tutti i core.
3. Il programma vero su lr10, qui: ciclo 491.403 e impronte di `expected.txt`. Una impronta attesa cambiata si vede.
4. La corsa intera, dalla prima tappa all'ultima, sul 3×3 vero; server e AWS finti.
5. Regola del §3 scritta in due modi, uguali su centinaia di casi a caso.
6. Spesa tipica rifatta in due modi. Il lancio nuovo si ferma se una misura c'è già stata, senza chiamare AWS, e riparte solo con `FNX_ANCORA=si`. Comandi nuovi scaricati per prova; nelle istruzioni resta un commit solo. gstack e revisore esterno: zero critici e alti.

## Revisioni
| Giro | gstack | Revisore esterno | Dopo |
| --- | --- | --- | --- |
| 1 (piano) | `plan-eng-review`: 0 critici, **1 alto**, 2 medi, 1 basso: NON PULITO (`gstack/21`) | 0 critici, 0 alti, 4 medi, 2 bassi: **PULITO** (`gstack/22`) | corretti tutti. Alto: i comandi vecchi restano senza freno, ora è scritto con i rimedi (§5) |
| 2 (codice, prove, testi) | `review` completa: 0 / 0 / 0 / 0: **PULITO** (`gstack/23`) | 0 critici, 0 alti, 0 medi, 2 bassi: **PULITO** (`gstack/24`) | corretti: il blocco vale anche se AWS non dice il nome della macchina; prove sulla regola del tempo |
| 3 (correzioni) | 0 critici, 0 alti, 1 medio, 2 bassi: **PULITO** (`gstack/26`) | 0 critici, 0 alti, 1 medio, 2 bassi: **PULITO** (`gstack/25`) | corretti: il blocco si scrive **prima** di chiedere l'accensione, quindi vale anche se la risposta si perde; `FNX_ANCORA` solo per quel lancio |
| 4 (lancio) | 0 critici, 0 alti, 1 medio, 1 basso: **PULITO** (`gstack/28`) | 0 critici, **1 alto**, 0 medi, 3 bassi: NON PULITO (`gstack/27`) | Alto: un errore 5xx di AWS passava per un rifiuto, ma la macchina poteva essere accesa. **Cambiato metodo:** non si elencano più le risposte dubbie, si elencano i rifiuti sicuri; tutto il resto blocca. Prova su tutta la classe |
| 5 (lancio, risultati) | 0 critici, 0 alti, 1 medio, 1 basso: **PULITO** (`gstack/30`) | 0 critici, 0 alti, 1 medio, 1 basso: **PULITO** (`gstack/29`) | corretti: l'accensione si chiede una volta sola (AWS CLI riprova da sola e mostra solo l'ultima risposta); prova su più rifiuti |
| 6 (ultime correzioni) | 0 critici, 0 alti, 0 medi, 1 basso: **PULITO** (`gstack/32`) | 0 critici, 0 alti, 0 medi, 1 basso: **PULITO** (`gstack/31`) | lasciato: cinque rifiuti rari della lista non hanno una prova loro. Se uno sparisse, il lancio si bloccherebbe senza spendere |
| 7 (istruzioni e messaggio) | 0 critici, 0 alti, 0 medi, 3 bassi: **PULITO** (`gstack/34`) | 0 critici, 0 alti, 1 medio, 1 basso: **PULITO** (`gstack/33`) | corretti con le frasi proposte dai revisori: la raccolta nuova va bene anche per la misura vecchia, attesa sulla pagina, quando lanciare la raccolta dopo un errore. Rilettura delle correzioni: 0 / 0 / 0 / 1, **PULITO** (`gstack/35`); messa la riga proposta dal revisore |
