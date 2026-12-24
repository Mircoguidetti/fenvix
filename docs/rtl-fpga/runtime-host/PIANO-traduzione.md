# Piano: il programma dell'host in inglese (23/12/2026)

Compito: `runtime-host`, primo pezzo della traduzione del codice in inglese (regola di Mirco del 23/12: un pezzo alla volta, quando è
chiuso, con le prove rifatte). Costo 0 €. Etichette: MISURATO, STIMATO, RIPORTATO.

## Cosa ha verificato / cosa NON ha verificato
- **Verificato:** nessun programma fuori da `lab/rtl-fpga/runtime-host/` usa questi file (`git grep` di `runtime-host`, `fnxrt`, `fnx_strada` in
  tutto il ramo: solo documenti e, in `gstack/08-prove/`, quattro programmi dei revisori che leggono copie in `/tmp`, già non rilanciabili).
- **Verificato:** `guasti.py` sceglie quale guasto fare con un numero a caso che dipende **dal testo della riga**. Tradotta la riga, sceglierebbe
  un altro guasto e i conti non sarebbero confrontabili.
- **NON verificato:** niente di nuovo sul comportamento della libreria. Questo lavoro non lo cambia e non lo riprova oltre alle prove che ci sono.

## Cosa cambia e cosa no
**Cambia:** nomi di file e cartelle, funzioni, tipi, campi, variabili, commenti, messaggi d'errore, uscite delle prove, `Makefile`, `LEGGIMI.md`
(diventa `README.md`). `prove/` diventa `tests/`, `fnx_strada.h` diventa `fnx_backend.h`, `fnxrt_apri` diventa `fnxrt_open`.
**Non cambia:**
- il formato del programma (ISA v4 §8): le chiavi del JSON (`registri`, `padrone`, `copie`, `derivati`, ...) restano in italiano, anche nelle prove;
- il file della fotografia, con la sua firma `FNXFOTO1`;
- i numeri dei codici d'errore, l'ordine dei campi delle strutture, le firme delle funzioni;
- i nomi presi da `fase1/fnxir` e `fase2/compilatore` (`Interprete`, `larghezze`, `anticipa`, ...): quei pezzi si traducono dopo;
- i rapporti in `gstack/`: sono storia. Una tabella dei nomi vecchi e nuovi li tiene leggibili.

## Come
1. Un programma applica le tabelle dei nomi e dei testi (commenti e messaggi) pezzo per pezzo della grammatica: il codice fra un nome e l'altro non si riscrive
   a mano. I nomi vanno **per ruolo**, perché la stessa parola può essere nostra, di `fase1`/`fase2` o una chiave del JSON anche nella stessa funzione (`self.ingressi`, `f.ingressi`
   e `ingressi=` in `finta.py`): la prima si traduce, le altre due no.
2. **Controllo che il codice sia lo stesso,** fatto da un secondo programma che legge solo i file vecchi e quelli nuovi, non le tabelle:
   - il programma è `gstack/11-traduzione/compare.py`; va lanciato con `--faults`, che compila ogni guasto;
   - C: tolti i commenti, ogni riga di codice ha gli stessi simboli, numeri e parole del linguaggio; i nomi corrispondono uno a uno (due nomi diversi non
     diventano mai lo stesso); i testi hanno gli stessi `%` nello stesso ordine; le chiavi del JSON e la firma della fotografia sono uguali. In più, tolti i testi, `gcc` produce lo stesso codice macchina.
   - **Formati:** la libreria vecchia e la nuova aprono gli stessi programmi, danno gli stessi nomi e posti, e scrivono e rileggono gli stessi file di fotografia, byte per byte.
   - **Testi cercati dalle prove:** un pezzo di messaggio cercato da una prova non deve comparire in più messaggi di prima, se no la prova accetterebbe un errore sbagliato.
   - Python: stesso albero, tolti i testi di spiegazione. Per ogni ruolo (variabile, attributo, argomento per nome) i nomi corrispondono uno a uno; dove un nome vecchio
     ne ha due nuovi **nello stesso ambito** (funzione, e per gli attributi stesso oggetto) è un errore.
   - **Testi che fanno da nome** (`'arriva'`, `'programma'`, i nomi delle prove): un testo uguale a un nome tradotto deve diventare la stessa traduzione. Eccezioni: `manca` ("missing" cercato
     da solo, "is missing" nel messaggio), `non` (una cartella che non esiste in `run_tests.py`; in `faults.py` le prime tre lettere di "non finisce", ora "does not finish"), `w` (vedi giro 1 sul codice). Ogni prova nominata in `faults.py` deve esistere (oggi un nome sbagliato la salta in silenzio).
   - Elenco di tutte le parole rimaste in nomi, commenti e testi, confrontato con "non cambia": letto da me e, per conto suo, da un revisore (non sta in `compare.py`).
3. **I guasti restano gli stessi 1.092.** Per ogni riga si scrive in `tests/fault-choices.txt` il cambio **effettivo**, cioè quello che compila (in 4 righe il primo scelto non
   compila e se ne usa un altro): file, impronta della riga tradotta, numero del cambio. `faults.py` lo prova per primo al giro 0. Una riga cambiata in futuro non è più nel file e
   torna alla scelta a caso, come oggi. Gli altri giri restano a caso. Un programma controlla che i 1.092 guasti effettivi nuovi siano la traduzione dei vecchi, uno per uno.
4. `guasti-noti.txt` e la lista `MIRATI` si traducono con le stesse tabelle.
5. Nei documenti di `docs/rtl-fpga/runtime-host/` si aggiornano percorsi e nomi citati, e si aggiunge la tabella dei nomi.
6. **I commenti li guarda una persona, non un programma:** nei due `.h` c'è il contratto per chi usa la libreria, e un "non" perso passa tutte le prove. La revisione del codice rilegge
   fianco a fianco tutti i commenti dei `.h` e dei `.c`.

## Quando è riuscito
`prove.py` stampa solo il testo del pezzo finito per primo, quindi i suoi numeri cambiano da una corsa all'altra a codice uguale. Il confronto prima/dopo usa un piccolo programma
che chiama le stesse prove (`lavori`, `esegui`) e scrive il testo di **tutti** i 58 pezzi, in ordine.

| Prova | Prima | Dopo |
| --- | --- | --- |
| Tutte le prove, 4.000 semi, 58 pezzi | rifatte oggi sul commit 86e3ac6a | **stessi numeri in ogni pezzo**, non solo "passa" |
| Le stesse con AddressSanitizer e UBSan | come sopra | come sopra |
| Guasti, corsa completa | rifatta oggi: attesi 1.092 = 1.041 presi (contando chi non fa finire le prove) + 48 noti + 3 che non compilano | uguali; stesso esito per ogni guasto fra quelli stampati |
| Controllo del codice (punto 2) | - | 0 differenze non spiegate |
| Parole italiane rimaste | - | solo quelle dell'elenco "non cambia" |
| Commenti | - | riletti fianco a fianco in revisione, nessun significato cambiato |

**Com'è andata (MISURATO il 23/12, stessa macchina):** prove 58 pezzi su 58 passati prima e dopo, normali e con AddressSanitizer, con gli stessi numeri in ogni pezzo. Guasti: 1.092 prima e dopo, con le stesse cinque voci
(1.022 presi dalle prove normali, 8 da AddressSanitizer, 11 che non fanno finire le prove, 48 noti, 3 che non compilano), e gli 11 sono le stesse righe. `compare.py --faults`: 0 differenze.

Se un conto non torna si cerca la causa: non si aggiunge un guasto a quelli noti per far tornare il numero.

## Dove gira
Contenitore di Claude. Tempi MISURATI nel lavoro di prima: prove 25 s, con ASan 134 s, guasti 21-33 minuti su 4 processori; memoria sotto 2 GB. Sono risultati
"passa o non passa". Su GitHub i guasti divisi su 4 macchine durerebbero circa 6 minuti, ma se ne fanno due corse in tutto (prima e dopo): il
guadagno è mezz'ora e chiederebbe un file workflow e un commit in più. Prima e dopo si misurano sulla stessa macchina, e durante la corsa "dopo" non girano
altri lavori (i guasti hanno un tempo massimo).

## File
Scrive solo `lab/rtl-fpga/runtime-host/` e `docs/rtl-fpga/runtime-host/`. Legge `fase1/fnxir` e `fase2/compilatore` senza cambiarli.
Prima di ogni push: `git pull`; un conflitto con file di altri ferma il lavoro.

## Piano B
Se il controllo automatico del punto 2 non regge su qualche costrutto, quel file si confronta a mano riga per riga e lo si scrive. Se i conti dei guasti non
tornano per il tempo (macchina lenta), si rifanno da soli i guasti che non finiscono.

## Stima
1 g da senior (STIMATO, dal controllo dei lavori lanciabili del 23/12 sera, nei file del progetto): circa 5.200 righe da tradurre con un programma, 1.000 testi e commenti
da scrivere a mano, più le prove. Dopo, uno alla volta: `riscv-tests-pico`, poi `cocotb-k0` con gli
import di `cocotb-k1`; ognuno con il suo piano corto.

## Revisione
Un giro = skill gstack `plan-eng-review` (1.114.0.0) e un revisore esterno nuovo (altra istanza di Claude, solo file e domanda; Codex non è installato). Voti: critici / alti / medi / bassi.

| Giro | `plan-eng-review` | Revisore esterno | Dopo |
| --- | --- | --- | --- |
| 1 | 0 / 0 / 4 / 3 PULITO | 0 / 1 / 3 / 3 NON PULITO | corretti tutti. L'alto: i numeri stampati da `prove.py` non si possono confrontare. Gli stessi quattro punti per tutti e due: numeri, scelta effettiva dei guasti, nomi per ruolo, testi che fanno da nome |
| 2 | 0 / 0 / 3 / 0 PULITO | 0 / 0 / 1 / 3 PULITO | corretti tutti. Riguardavano il lavoro già cominciato: a `compare.py` mancavano i controlli sulle chiavi del JSON, sui nomi delle prove e sui testi cercati; `fault-choices.txt` aveva la prima scelta e non quella effettiva in 4 righe. La correzione la rilegge la revisione del codice, che ha davanti gli stessi file |

Sul codice (`review` completa con `--all-specialists`, e un revisore esterno nuovo):

| Giro | gstack `review` | Revisore esterno | Dopo |
| --- | --- | --- | --- |
| 1 | 0 / 0 / 1 / 3 PULITO | 0 / 0 / 2 / 2 PULITO | corretti tutti. I due medi: quattro prove cercavano solo "w" nel messaggio, che in inglese sta in molte parole (ora cercano il campo); `faults.py` diceva che un cambio di commento non cambia il guasto scelto, e non è vero. `compare.py` ora guarda anche i testi corti e i messaggi che la libreria dà davvero. Ci sono medi, quindi si rifà il giro |
| 2 | 0 / 0 / 0 / 2 PULITO | 0 / 0 / 2 / 3 PULITO | corretti tutti. Nella libreria e nelle prove non hanno trovato niente: i rilievi erano sulle promesse di `compare.py`. Due giri di fila sullo stesso tipo di difetto: **metodo cambiato**, ora `compare.py` confronta simbolo per simbolo tutti i cambi possibili di ogni riga e i guasti scritti a mano, segnala i testi scesi sotto il 40% della lunghezza di prima, e dice che cosa resta da leggere a una persona |
| 3 | 0 / 0 / 0 / 4 PULITO | 0 / 0 / 0 / 3 PULITO | solo bassi, tutti su frasi di `compare.py` e di questo piano che promettevano più del vero: corretti, controllo rifatto, revisione chiusa |
