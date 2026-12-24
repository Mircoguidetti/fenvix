# Progetto: il nucleo del programma dell'host (fase 4, 23/12/2026)

Libreria C con la parte del programma host che **non dipende dal core**: legge il programma, trova i nomi, legge e scrive registri e memorie, ricalcola i registri
derivati, fa e rimette una fotografia, divide una corsa lunga e parla con il banco di prova. Codice: `lab/rtl-fpga/runtime-host/`. Costo: 0 €.
Etichette: MISURATO, STIMATO, DICHIARATO, RIPORTATO. Le scelte sono "decise da Claude, da rivedere".
**Nomi:** dal 23/12 sera il codice è in inglese e questo testo no. Qui "strada" è `backend`, "banco" `bench`, "fotografia" `snapshot`, "pezzo di corsa" `chunk`, "pezzo di registro" `part`, "ingressi fermi"
`held inputs`, "a flusso" `streaming`; le altre parole in `NOMI-inglese.md`.

**Perimetro (sì di Mirco del 23/12):** solo il nucleo, provato su una macchina finta. Fino all'esito della sintesi di prova della v4 restano fuori posti alternati, caricatore in C, lotti e le due
macchine di prova (modello C++ e RTL): il loro disegno è in `DOPO-parte-v4.md`. Base: `PIANO-v4.md` §3; contratto `isa-v4/ISA-v4.md` §2.6, §5.5, §6, §8.

## Cosa ha verificato / cosa NON ha verificato
- **Verificato (cercato nel repository il 23/12):** un nucleo così non esiste. Ci sono `fase3/host/fnx_host.c` (CL di oggi, senza nomi), le funzioni per nome di `isa-v4/modello_v4.py` (Python) e
  `g1-g2/nomi.cpp` (ricerca dei nomi per il guscio, sul modello della fase 2).
- **Verificato (letto):** spazi e posti della porta dell'host per registri e memoria sono gli stessi nella macchina della fase 3 e nella v4 (`fnx_cl_mappa.h`, `carica4.py`).
- **NON verificato, e non lo sarà in questo lavoro:** che il nucleo funzioni con una macchina vera, o con i modelli del motore. La macchina finta dice se il nucleo rispetta il contratto come l'ho capito io;
  se l'ho capito male, sbagliano tutti e due. Lo dirà la parte rimandata.
- **NON verificato:** nessun compilatore scrive ancora `pacchi`, `derivati` e `condizioni` di ISA §8.

## 1. Cosa fa e cosa no
**Fa:** le cose elencate sopra, per un programma nel formato di ISA v4 §8. Vale anche con la strada B, a una condizione da scrivere nel piano della B: che il suo compilatore scriva quel formato, con ogni uscita in un
posto suo. Oggi non lo fa: un'uscita della v2 può stare su un registro di arrivo dello scambio e si legge prima dello scambio; il nucleo la rifiuta (posto di stato in comune), non la legge sbagliata. Un'uscita sul registro di un
ingresso invece il nucleo non la può vedere (ISA §8 degli ingressi scrive solo la larghezza): la evita il compilatore della B.
**Solo V = 1,** come il core v4 di oggi: un programma con `voli` diverso da 1 lo rifiuta il nucleo. Con V = 2 la parola delle condizioni di k arriva dopo che serve il gruppo k + 1 (ISA §5.5), quindi andrebbe separata dalle uscite in `fnx_backend.h`.
**Non fa:** caricare le tabelle del core, muovere lotti o scambi, parlare con la CL, `$display` e `$finish`, misurare tempi e fermare una macchina bloccata (lo fa chi sta sotto).

## 2. Pezzi

```
          chi usa la libreria (riga di comando, guscio, prove)
                              |  include/fnx_rt.h
   NUCLEO   programma · nomi · valori · deposito · pezzi · derivati · fotografia · corsa
                              |  include/fnx_backend.h
   STRADA   macchina finta (prove)   |   dopo: v4, oppure B
```

| File | Cosa |
| --- | --- |
| `include/fnx_rt.h` | l'interfaccia per chi la usa |
| `include/fnx_backend.h` | quello che il nucleo chiede a chi sta sotto |
| `src/json.c`, `src/sha256.c` | lettore JSON stretto (chiavi ripetute = errore; interi di qualunque lunghezza, perché una costante di un indirizzo può essere larga) e impronta |
| `src/program.c` | i due file del programma, la mappa dei nomi e i suoi controlli |
| `src/state.c` | lettura, deposito, pezzi, fotografia e suo file |
| `src/derived.c` | le operazioni FNX-IR sull'host e il ricalcolo |
| `src/run.c` | la corsa divisa in pezzi, il banco, la coda dei gruppi |

Nessun pezzo del nucleo nomina lotti, cassette, crediti o il bit di j. Con la strada B, alla condizione di §1, non si butta niente di questo.

## 3. L'interfaccia (`fnx_rt.h`)
- **Valori:** parole da 32 bit, la prima è la più bassa, nell'ordine di `svBitVecVal` dello standard SystemVerilog. Un bit acceso sopra la larghezza, in un valore dato alla libreria, è un errore:
  il guscio, che riceve `svLogicVecVal` e può avere bit a caso lì sopra, converte e maschera, come fa già (`g1-g2/guscio_comune.cpp`).
- **Il riporto:** un registro della macchina ha 17 bit, {C, V}. Il valore è solo V: il nucleo butta C in lettura e scrive C = 0 (ISA §6.3). I bit di V
  sopra la larghezza devono essere 0 (ISA v2 §6, come controlla `modello_v4.py`): se non lo sono, è un errore della macchina.
  Lo stesso per le parole di memoria, anche quelle lette per i derivati.
- **Nomi:** `fnxrt_find(rt, classe, nome)` dà un numero; poi si usa quello. Tre classi, perché un registro e un'uscita possono avere lo stesso nome: stato (registri, pezzi, memorie), ingressi, uscite.
  Due nomi uguali nella stessa classe si rifiutano. Le condizioni della fermata hanno una funzione loro, che dà il bit della maschera; un bit senza condizione è un errore, e
  due condizioni con lo stesso nome si rifiutano.
- **Uscite:** `fnxrt_info` dice quali arrivano al banco durante la corsa; le altre si leggono solo da fermo e non hanno un posto nei suoi dati. A ciclo 0 un'uscita non ha un valore: leggerla è un errore, e la
  fotografia non le ha.
- **Avvisi:** una funzione dà il testo di quello che non è un errore ma va detto (per esempio un ingresso che nessun core usa: lo sa la strada, §4).
- **Corsa:** `fnxrt_run(rt, n, maschera, banco, esito)`. `n` a 64 bit; 0 non fa niente. `esito` dice i cicli fatti, se si è fermata per la maschera e la parola delle condizioni dell'ultimo ciclo. Il banco ha due funzioni, ingressi e uscite, e possono mancare. Tre modi:
  - *fermi* (manca la funzione degli ingressi; quella delle uscite può esserci): gli ingressi restano quelli dati con `fnxrt_set_input`. Se uno non è stato dato dopo un caricamento, un ripristino o una corsa a flusso o reattiva, è un errore (ISA §5.5 e §6.4 chiedono di riscriverli);
  - *flusso*: una funzione dà gli ingressi del ciclo k, chiamata una volta sola per ogni k, in ordine, anche in anticipo;
  - *reattivo*: la funzione di k si chiama solo dopo che le uscite di k − 1 sono state consegnate.
  Le uscite si consegnano una volta sola per ciclo, in ordine, e solo per cicli davvero fatti.
- **Pezzi di corsa:** N nella macchina ha 32 bit, quindi una corsa lunga si divide. Se il banco ha almeno una funzione il pezzo è al più di 65.536 cicli, perché il motore non si può fermare a metà; senza, è di 2^32 − 1. La
  misura si può cambiare, in tutti e tre i modi. La fermata si riconosce dalla parola delle condizioni, non dai cicli mancanti: può scattare proprio all'ultimo ciclo di un pezzo.
- **Gruppi avanzati:** se la corsa si ferma prima, gli ingressi già calcolati per i cicli dopo restano in coda e partono nella corsa dopo (ISA §5.5), ognuno con il suo ciclo a 64 bit. Una corsa a ingressi fermi
  con gruppi in coda è un errore, non una perdita in silenzio; `fnxrt_drop_groups` li butta se chi chiama lo vuole, e allora
  al banco si chiede di nuovo dal ciclo della macchina. `fnxrt_queued_groups` dice quanti sono.
- **Coda e fotografia:** la fotografia porta con sé i gruppi in coda, e il ripristino **mette la coda della fotografia al posto di quella che c'è**. Così al banco, rimesso com'era in quel momento da chi chiama, si chiede il
  primo gruppo che non aveva ancora dato, e nessun gruppo di un'altra storia arriva alla macchina (ISA §6.4). Un caricamento svuota la coda.
- **Errore del banco.** Sbaglia al ciclo k se la funzione degli ingressi o quella delle uscite di k torna errore, o se un ingresso è troppo largo.
  - **Ingressi di k:** l'errore entra in coda al posto del gruppo, e per la coda **è un gruppo come gli altri**: si conta, sta nella fotografia e nel suo file, si scarta con `fnxrt_drop_groups`, e una corsa a ingressi fermi con lui in coda
    è un errore. Dopo di lui non se ne chiedono altri. Conta solo quando la macchina arriva a k: così una corsa a flusso o reattiva dà lo stesso esito qualunque sia l'anticipo della strada.
  - Se k è il primo ciclo di una corsa o di un pezzo, la macchina non parte: errore, stato buono fermo a k. Se no finisce il pezzo con l'ultimo gruppo ripetuto, e poi serve un caricamento o un ripristino. Le uscite da k in poi non si
    consegnano. Dato l'errore, esce dalla coda: chi riprova si vede chiedere di nuovo k.
  - **Uscite di k:** da lì il banco non si chiama più, il pezzo finisce ripetendo l'ultimo gruppo, e poi serve un caricamento o un ripristino. Vale anche a ingressi fermi.
  - Se ce ne sono due, vale quello del ciclo più basso (nello stesso ciclo, quello sugli ingressi). `esito` conta i cicli prima di k; per un errore sulle uscite conta anche k. La parola delle condizioni è quella dell'ultimo ciclo contato.
- **Chiamate dal banco:** dentro le sue funzioni il banco può solo cercare nomi e leggere le informazioni. Ogni altra funzione della libreria torna errore e non cambia niente.
- **Tre condizioni, sempre dette:** *da caricare* (dopo l'apertura e dopo un errore della strada o della macchina: serve `fnxrt_load`), *buona*, *da rimettere* (dopo un errore del banco a macchina partita: serve un caricamento o un ripristino).
  Se la condizione non è buona, ogni funzione che tocca la macchina o la coda torna errore e non cambia niente; cercare nomi, leggere informazioni e leggere una fotografia da file si può in ogni condizione. Quindi una fotografia si rimette in un
  processo nuovo solo dopo `fnxrt_load`: senza, le costanti mancano e i valori sono sbagliati in silenzio.
- **Deposito:** un gruppo di registri, pezzi e parole di memoria. Prima si controlla tutto, poi si applicano nell'ordine del gruppo, ognuno vede quelli prima (due pezzi dello stesso
  registro si sommano); poi si rifanno tutti i derivati, nell'ordine del file. Depositare un registro derivato, o un suo pezzo, è un
  errore: il valore si perderebbe subito.
- **Fotografia:** oggetto in memoria, salvabile su file con l'impronta del programma. Il file ha anche lo sha256 di tutto il suo contenuto. Rimetterla in un altro programma è un errore. Il ripristino non ricarica il programma: costanti e istruzioni non cambiano mai (ISA §2.5).
- **Errori:** un codice e un testo, mai una stampa o un'uscita. Dopo un errore della strada lo stato non è noto e serve `fnxrt_load`. **Memoria finita:** ogni funzione prende la memoria che
  le serve prima di toccare la macchina: se manca, condizione, stato e coda restano com'erano. La sola presa a corsa avviata è il posto in coda del gruppo k: si prende prima di chiamare il banco, e se manca vale come un errore del
  banco sugli ingressi di k, con il codice suo; solo, non entra nella fotografia: il banco per k non è stato chiamato.
- **Nessuna variabile globale,** nessuna dipendenza oltre alla libreria C, nessuna chiamata di rete (regola N9 del piano).

## 4. Verso la macchina (`fnx_backend.h`)
Una struttura di funzioni. Il nucleo chiede: leggere e scrivere parole contigue della porta N1 a motore fermo; caricare tutto; scrivere il numero del ciclo; scrivere gli ingressi fermi; fare **una** corsa di N
cicli (N a 32 bit). Tre domande possono mancare, e allora vale il caso semplice:
- *in che registro fisico sta il posto r nel ciclo k?* (se manca: r);
- *quali altri posti hanno, nel ciclo k, una copia della parola q di questo registro?* La risposta è una lista di [FPGA, indirizzo della porta] (se manca: nessuno, oltre alle `copie` della mappa);
- *quest'uscita arriva durante la corsa?* (se manca: sì).

Con queste tre la v4 ha i suoi posti alternati e le sue cassette senza che il nucleo li conosca (provato con un prototipo in Python dal giro 2, `gstack/02`: 298 programmi, 4.172 corse, 0 differenze). Durante la
corsa la strada chiama due funzioni del nucleo: "dammi il gruppo del ciclo k" e "ecco le uscite del ciclo k". La seconda si chiama a **ogni** ciclo, con la parola delle condizioni, anche se nessuna uscita arriva. Il nucleo
controlla che lo faccia in ordine, una volta sola, e in modo reattivo solo dopo le uscite di k − 1: se no è un errore della strada.

**I testi:** ogni funzione della strada che fallisce scrive il suo testo in uno spazio dato dal nucleo, che lo mette nel suo errore. Dopo l'apertura il nucleo chiede alla strada i suoi avvisi, e li passa a chi usa la libreria: gli ingressi
senza voci (ISA §8) li conosce solo lei, perché stanno nei `lotti`. Il nucleo di suo non ne ha.

## 5. I derivati, e un buco del contratto
ISA §8 li scrive con operazioni FNX-IR: [operazione, larghezza, argomenti, interi]. L'host legge i registri che servono, calcola l'indirizzo, legge la parola e la deposita (0 se l'indirizzo è fuori). In una catena il secondo
usa il primo già rifatto.

**Buco, da dire al padrone dell'ISA:** un argomento ["k", costante] non ha larghezza, ma `concat`, `repl` e i confronti con segno la usano (`fase1/fnxir/ops.py`; le altre operazioni no). In un confronto con segno la libreria
prende quella dell'altro argomento, che la regola FNX-IR vuole uguale. Rifiuta solo `concat` e `repl` con una costante così, e i confronti con segno fra due costanti: lì il compilatore usa un nodo `const`. Rifiuta anche una costante che non
sta nella larghezza che la regola FNX-IR vuole per quell'argomento.

## 6. La macchina finta
In Python (`tests/fake.py`), collegata con `ctypes` dietro `fnx_backend.h`. Non ha istruzioni né core che calcolano: ha i **posti** (registri, memorie e, se accese, copie di fuori) e a ogni ciclo
1. all'inizio di ogni corsa controlla che **tutte** le copie di ogni registro abbiano lo stesso valore, e legge lo stato del chip: una copia dimenticata da un deposito è un errore subito, non solo se il caso la sceglie;
2. calcola il ciclo con `fase1/fnxir/interprete.py`, già provato contro Verilator;
3. riscrive tutti i posti, e riempie di valori a caso quelli che il contratto dice "non contano". Ogni registro ha 17 bit, con C a caso dopo ogni ciclo; dopo un deposito deve essere 0.

Due forme: *semplice* (posti singoli, come la strada B) e *alternata* (posti in due copie scelte dal ciclo e copie di fuori, come la v4). La seconda sono poche righe della macchina finta: serve a sapere adesso che le tre domande di §4 bastano.
Chiede i gruppi in anticipo a caso e consegna le uscite quando capita. Sceglie a caso alcune uscite che **non arrivano** durante la corsa: al banco devono mancare, e da fermo devono leggersi giuste. A caso ha un avviso da dare.
Parte con tutti i posti a caso e segnala ogni accesso prima del caricamento.
Un errore Python dentro una funzione chiamata dal C non ferma niente da solo (`ctypes` torna al C un numero qualunque, anche 0 = bene): ogni funzione lo cattura, lo conserva e torna errore, e la prova alla fine fallisce se ce n'è uno.

I circuiti sono FNX-IR a caso: registri, ingressi e uscite da 1 a 100 bit, memorie larghe e strette, più porte, ogni tanto una costante larga in un indirizzo. Quali letture anticipare e con che nomi lo decide il programma vero del
compilatore, `fase2/compilatore/anticipa.py`, anche in catena. Due cose che lui non scrive le scrive la prova: il cono di ogni indirizzo nel formato di ISA §8, preso dal circuito **prima** di `anticipa`; e i `pacchi`,
mettendo insieme registri a caso ma non derivati (il modello di riferimento li rifiuta), anche quelli che un cono legge. Ci sono anche i posti in comune di ISA §8: due uscite nello stesso posto, una copia larga che usa parole del padrone. Le costanti di un cono si scrivono a caso come nodo `const` o come ["k"], dove §5 lo permette.
**Riferimento:** l'interprete sul circuito **prima** di `anticipa`, che non sa niente di posti, copie, pezzi e derivati. Riceve le stesse azioni, per nome.
I registri derivati lì non ci sono: dopo ogni azione si confrontano con la parola di memoria che l'indirizzo del riferimento indica.

## 7. Prove
Ognuna con un errore che prenderebbe; alla fine i **guasti**: si rompe una riga alla volta della libreria e una prova deve accorgersene.

| Prova | Confronto |
| --- | --- |
| Lettore JSON e sha256 | con quelli di Python (resi stretti: chiavi ripetute, `NaN` e `Infinity` sono errori), su testi giusti e rotti |
| Operazioni FNX-IR | con `fase1/fnxir/ops.py`, larghezze da 1 a 200 bit. Valori di confine e non solo a caso: 0, 1, massimo, minimo negativo, argomenti uguali, spostamenti vicini a w e a 2^32, minimo / −1 a 32 e 64 bit |
| Sequenze di azioni a caso: corse nei tre modi con e senza maschera, letture, depositi (registri, pezzi, memorie; anche due pezzi dello stesso registro), fotografie, ripristini, caricamenti; le due forme della macchina finta, con uscite che non arrivano | dopo ogni azione tutto lo stato, il ciclo, le uscite consegnate, la parola: uguali al riferimento |
| Confini: N = 0 e 1; condizione vera al primo ciclo, mai, all'ultimo, all'ultimo di un pezzo e al primo del pezzo dopo (pezzi da 1 a 5), nei tre modi; ciclo a cavallo di 2^32 (la prova scrive un file di fotografia con quel ciclo); n = 2^32 + 5 con una fermata dopo più di 5 cicli e i pezzi di misura normale | con il riferimento |
| Corsa a flusso fermata, fotografia con gruppi in coda, altre corse, ripristino, corsa; il banco è un generatore a caso rimesso com'era alla fotografia. Anche passando dal file | con il riferimento, e nessun gruppo perso o chiesto due volte |
| Errori del banco: a ogni ciclo k (primo, a metà, primo di un pezzo, dopo la fermata), sugli ingressi, sulle uscite e su tutti e due; ingresso troppo largo; poi altre due corse, anche una a ingressi fermi (con prima `fnxrt_drop_groups` se la coda non è vuota; senza, errore); fotografia e ripristino con l'errore in coda | esito, cicli fatti, stato buono o no, uscite consegnate: uguali con ogni anticipo della macchina finta (corse a flusso, reattive, o ferme dopo lo scarto con un banco che dipende solo da k) |
| Chiamate al banco | in ordine, nessuna due volte tranne dopo un errore, uno scarto, un caricamento o un ripristino; in modo reattivo l'elenco esatto |
| Banco che chiama la libreria dalle sue funzioni | errore, e la corsa finisce uguale |
| Ogni funzione in ognuna delle tre condizioni; un bit acceso sopra la larghezza in un registro, in una memoria, nella parola di un derivato, in un'uscita (da fermo e in corsa: il banco non la riceve); fotografia su file rimessa in una libreria aperta da capo, senza e con caricamento | errore e niente accessi, oppure uguale al riferimento |
| Avvisi e testi della strada | presenti e assenti |
| Programmi rotti apposta, un errore alla volta | rifiutati con l'errore giusto |
| Strada che fallisce alla n-esima chiamata, per ogni n; memoria che finisce alla n-esima richiesta | errore giusto, nessun accesso sbagliato (AddressSanitizer e UBSan), nessun gruppo perso: il posto in coda si prende prima di chiamare il banco |
| Strada che chiede gruppi fuori ordine o consegna due volte | errore della strada |
| Fotografia su file: ogni byte rovinato, tagliata, di un altro programma | rifiutata |

## 8. Dove gira
**Deciso: contenitore di Claude, per tutto.** Strumenti: `gcc` e `python3`, che ci sono già (il nucleo non usa Verilator né CIRCT). Macchina: 4 processori, 15 GB. Durate MISURATE il 23/12 (le stime di prima fra parentesi).

| Prova | Durata qui, 4 processi | Si divide? | Memoria | Su GitHub Actions |
| --- | --- | --- | --- | --- |
| Tutte le prove una volta | 25 s (2-5 min) | sì, per seme | sotto 1 GB | 1-2 min in più per far partire la macchina e copiare il ramo; stessi 4 processori: nessun guadagno |
| Le stesse con AddressSanitizer | 134 s (5-10 min) | sì, per seme | sotto 2 GB | come sopra |
| Guasti, 1.092 invece degli 80 previsti (li sceglie un programma, uno per riga); ci si ferma alla prima prova che se ne accorge | 21-33 min (5-15) | sì, per guasto | sotto 2 GB | con 4 macchine circa 6 min: si risparmiano 15 minuti, ma si fanno poche volte e si leggono i risultati a mano |

**Stesso risultato nei due posti?** Sì per "passa o non passa": semi fissi e nessun tempo misurato. Un compilatore di versione diversa può solo dare avvisi diversi.
**Perché non GitHub:** le macchine standard sono gratis (il ramo è pubblico), ma il guadagno è di minuti e ogni giro di correzione chiede un commit e un'attesa. **Quando si rifà il conto:** se le durate vere di una
prova passano i 60 minuti; allora un file workflow solo per questa cartella, e prima un caso uguale nei due posti.

## 9. Stima

| Lavoro | g da senior | Motivo |
| --- | --- | --- |
| Nucleo: programma, nomi, valori, deposito, pezzi, derivati, fotografia | 2 | ISA §10 conta 1,5 per le funzioni per nome; in più JSON, sha256 e il file della fotografia |
| Corsa, coda dei gruppi, errori | 0,5 | la parte senza lotti |
| Macchina finta, prove, guasti | 0,75 | l'interprete e `anticipa` ci sono già |
| gstack e revisore | 0,75 | |
| **Totale** | **4** | 0 €, dei 9,5 stimati per tutta la parte sul modello |

In ore mie è molto meno: il contratto v4 era stimato 2,5 g ed è costato 5 ore e mezza (`ISA-v4.md` §14). Vale la regola: se finisce molto prima, si rilegge tutto da capo, non solo le correzioni.

## 10. Piano B
| Se non va | Allora |
| --- | --- |
| Le tre domande di §4 non bastano per la forma alternata | il nucleo passa alla strada la lista intera delle parole da scrivere, e la strada la completa |
| Il JSON di lr10 è troppo lento da leggere in C | lo stesso contenuto in un file binario nostro, scritto da un programma Python |
| La macchina finta in Python è troppo lenta per molte prove | circuiti più piccoli; poi la si riscrive in C |

## 11. Scelte (decise da Claude, da rivedere)
1. C e non C++: come `fase3/host/`, e il guscio lo può collegare in qualunque simulatore senza la libreria C++.
2. La libreria legge il file del compilatore (ISA §8) così com'è, senza un formato in mezzo. Le parti che non conosce (`lotti`, `cassetta`, ...) le passa alla strada.
3. Un errore in più di quanti ne chiede il contratto dove l'alternativa è perdere un dato in silenzio (gruppi in coda, derivati depositati, ingressi non dati).

## 12. Revisione
Un giro = skill gstack `plan-eng-review` su questo file e un revisore esterno nuovo (un'altra istanza di Claude, solo file e domanda; Codex non è installato). Poi, sul codice, `review` completa con
`--all-specialists` e revisore esterno. Voti: critici / alti / medi / bassi, solo con la prova.

| Giro | `plan-eng-review` | Revisore esterno | Dopo |
| --- | --- | --- | --- |
| 1 (progetto intero) | 0 / 2 / 5 / 6 NON PULITO | 0 / 1 / 5 / 7 NON PULITO | corretti tutti (`gstack/01`, `01b`). Poi il progetto è stato ridotto al nucleo: i rilievi su caricamento, trasporto e misure del core sono ora in `DOPO-parte-v4.md` |
| 2 (solo nucleo) | 0 / 0 / 2 / 7 PULITO | 0 / 0 / 4 / 5 PULITO | corretti tutti (`gstack/02`, `02b`); ci sono medi, quindi si rifà il giro |
| 3 | 0 / 0 / 3 / 3 PULITO | 0 / 0 / 3 / 3 PULITO | corretti tutti (`gstack/03`, `03b`); ci sono medi, quindi si rifà il giro |
| 4 | 0 / 0 / 1 / 3 PULITO | 0 / 0 / 1 / 2 PULITO | corretti tutti (`gstack/04`); c'è un medio, lo stesso per tutti e due, quindi si rifà il giro |
| 5 | 0 / 0 / 0 / 3 PULITO | 0 / 0 / 1 / 2 PULITO | corretti tutti (`gstack/05`); il medio corretto si fa rileggere |
| 6 | 0 / 0 / 1 / 3 PULITO | 0 / 0 / 1 / 4 PULITO | corretti tutti (`gstack/06`); tolte le regole speciali sull'errore in coda, che davano un medio a ogni giro. Si fa rileggere |
| 7 | 0 / 0 / 0 / 3 PULITO | 0 / 0 / 0 / 4 PULITO | solo bassi: corretti, piano chiuso senza un altro giro (`gstack/07`) |

Sul codice (`review` completa con `--all-specialists`):

| Giro | gstack `review` | Revisore esterno | Dopo |
| --- | --- | --- | --- |
| 1 | 0 / 0 / 2 / 7 PULITO | 0 / 0 / 1 / 4 PULITO | corretti tutti (`gstack/08`); ci sono medi, quindi si rifà il giro |
| 2 | 0 / 0 / 0 / 3 PULITO | 0 / 0 / 1 / 4 PULITO | corretti tutti (`gstack/09`); c'è un medio, quindi si rifà il giro |
| 3 | 0 / 0 / 0 / 3 PULITO | 0 / 0 / 0 / 4 PULITO | solo bassi: corretti, prove rifatte, revisione chiusa senza un altro giro (`gstack/10`) |
