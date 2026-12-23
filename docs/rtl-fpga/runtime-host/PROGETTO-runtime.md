# Progetto: il nucleo del programma dell'host (fase 4, 23/12/2026)

Libreria C con la parte del programma host che **non dipende dal core**: legge il programma, trova i nomi, legge e scrive registri e memorie, ricalcola i registri
derivati, fa e rimette una fotografia, divide una corsa lunga e parla con il banco di prova. Codice: `lab/rtl-fpga/runtime-host/`. Costo: 0 €.
Etichette: MISURATO, STIMATO, DICHIARATO, RIPORTATO. Le scelte sono "decise da Claude, da rivedere".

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
**Fa:** le cose elencate sopra, uguali con la v4 e con la strada B.
**Non fa:** caricare le tabelle del core, muovere lotti o scambi, parlare con la CL, `$display` e `$finish`, misurare tempi e fermare una macchina bloccata (lo fa chi sta sotto).

## 2. Pezzi

```
          chi usa la libreria (riga di comando, guscio, prove)
                              |  include/fnx_rt.h
   NUCLEO   programma · nomi · valori · deposito · pezzi · derivati · fotografia · corsa
                              |  include/fnx_strada.h
   STRADA   macchina finta (prove)   |   dopo: v4, oppure B
```

| File | Cosa |
| --- | --- |
| `include/fnx_rt.h` | l'interfaccia per chi la usa |
| `include/fnx_strada.h` | quello che il nucleo chiede a chi sta sotto |
| `src/json.c`, `src/sha256.c` | lettore JSON stretto (chiavi ripetute = errore) e impronta |
| `src/programma.c` | i due file del programma, la mappa dei nomi e i suoi controlli |
| `src/stato.c` | lettura, deposito, pezzi, fotografia e suo file |
| `src/derivati.c` | le operazioni FNX-IR sull'host e il ricalcolo |
| `src/corsa.c` | la corsa divisa in pezzi, il banco, la coda dei gruppi |

Nessun pezzo del nucleo nomina lotti, cassette, crediti o il bit di j. Se si sceglie la strada B non si butta niente di questo.

## 3. L'interfaccia (`fnx_rt.h`)
- **Valori:** parole da 32 bit, la prima è la più bassa, nell'ordine di `svBitVecVal` dello standard SystemVerilog. Un bit acceso sopra la larghezza è un errore, in lettura e in scrittura:
  il guscio, che riceve `svLogicVecVal` e può avere bit a caso lì sopra, converte e maschera, come fa già (`g1-g2/guscio_comune.cpp`).
- **Nomi:** `fnxrt_cerca(classe, nome)` dà un numero; poi si usa quello. Tre classi, perché un registro e un'uscita possono avere lo stesso nome: stato (registri, pezzi, memorie), ingressi, uscite.
  Due nomi uguali nella stessa classe si rifiutano. Le condizioni della fermata hanno una funzione loro, che dà il bit della maschera; un bit senza condizione è un errore.
- **Uscite:** `fnxrt_info` dice quali arrivano al banco durante la corsa; le altre si leggono solo da fermo e non hanno un posto nei suoi dati. A ciclo 0 un'uscita non ha un valore: leggerla è un errore, e la
  fotografia non le ha.
- **Avvisi:** una funzione dà il testo di quello che non è un errore ma va detto (per esempio un ingresso che nessun core usa).
- **Corsa:** `fnxrt_corri(n, maschera, banco, esito)`. `n` a 64 bit; 0 non fa niente. `esito` dice i cicli fatti, se si è fermata per la maschera e la parola delle condizioni dell'ultimo ciclo. Tre modi:
  - *fermi*: gli ingressi restano quelli dati con `fnxrt_ingresso`. Se uno non è stato dato dopo un caricamento, un ripristino o una corsa con un banco, è un errore (ISA §5.5 e §6.4 chiedono di riscriverli);
  - *flusso*: una funzione dà gli ingressi del ciclo k, chiamata una volta sola per ogni k, in ordine, anche in anticipo;
  - *reattivo*: la funzione di k si chiama solo dopo che le uscite di k − 1 sono state consegnate.
  Le uscite si consegnano una volta sola per ciclo, in ordine, e solo per cicli davvero fatti.
- **Pezzi di corsa:** N nella macchina ha 32 bit, quindi una corsa lunga si divide. Con un banco il pezzo è al più di 65.536 cicli (si può cambiare), perché il motore non si può fermare a metà. La fermata si
  riconosce dalla parola delle condizioni, non dai cicli mancanti: può scattare proprio all'ultimo ciclo di un pezzo.
- **Gruppi avanzati:** se la corsa si ferma prima, gli ingressi già calcolati per i cicli dopo restano in coda e partono nella corsa dopo (ISA §5.5), ognuno con il suo ciclo a 64 bit. Una corsa a ingressi fermi
  con gruppi in coda è un errore, non una perdita in silenzio; `fnxrt_scarta_gruppi` li butta se chi chiama lo vuole. **Caricamento e ripristino svuotano la coda** (ISA §6.4) e i cicli chiesti al banco ripartono da quello
  dello stato rimesso: rimettere a posto la memoria del banco tocca a chi chiama. `fnxrt_gruppi_in_coda` dice quanti sono, per chi fotografa.
- **Errore del banco:** il primo gruppo di una corsa si chiede prima di avviare: se dà errore la corsa non parte e lo stato resta buono. Dopo, la corsa (o il suo pezzo) finisce ripetendo l'ultimo gruppo, e poi la libreria
  accetta solo un caricamento o un ripristino.
- **Deposito:** un gruppo di registri, pezzi e parole di memoria. Prima si controlla tutto, poi si scrive; poi si rifanno tutti i derivati, nell'ordine del file. Depositare un registro derivato, o un suo pezzo, è un
  errore: il valore si perderebbe subito.
- **Fotografia:** oggetto in memoria, salvabile su file con l'impronta del programma. Rimetterla in un altro programma è un errore. Il ripristino non ricarica il programma: costanti e istruzioni non cambiano mai (ISA §2.5).
- **Errori:** un codice e un testo, mai una stampa o un'uscita. Dopo un errore della strada lo stato non è noto e serve `fnxrt_carica`.
- **Nessuna variabile globale,** nessuna dipendenza oltre alla libreria C, nessuna chiamata di rete (regola N9 del piano).

## 4. Verso la macchina (`fnx_strada.h`)
Una struttura di funzioni. Il nucleo chiede: leggere e scrivere parole contigue della porta N1 a motore fermo; caricare tutto; scrivere il numero del ciclo; scrivere gli ingressi fermi; fare **una** corsa di N
cicli (N a 32 bit). Tre domande possono mancare, e allora vale il caso semplice:
- *in che registro fisico sta il posto r nel ciclo k?* (se manca: r);
- *quali altri posti hanno una copia della parola q di questo registro?* (se manca: nessuno, oltre alle `copie` della mappa);
- *quest'uscita arriva durante la corsa?* (se manca: sì).

Con queste tre la v4 ha i suoi posti alternati e le sue cassette senza che il nucleo li conosca. Durante la corsa la strada chiama due funzioni del nucleo: "dammi il gruppo del ciclo k" e "ecco le uscite del
ciclo k". Il nucleo controlla che lo faccia in ordine, una volta sola, e in modo reattivo solo dopo le uscite di k − 1: se no è un errore della strada.

## 5. I derivati, e un buco del contratto
ISA §8 li scrive con operazioni FNX-IR: [operazione, larghezza, argomenti, interi]. L'host legge i registri che servono, calcola l'indirizzo, legge la parola e la deposita (0 se l'indirizzo è fuori). In una catena il secondo
usa il primo già rifatto.

**Buco, da dire al padrone dell'ISA:** un argomento ["k", costante] non ha larghezza, ma `concat`, `repl`, `extract`, gli spostamenti e i confronti ne hanno bisogno. La libreria prende la larghezza dall'altro argomento dove la
regola FNX-IR le vuole uguali, e rifiuta gli altri casi: lì il compilatore usa un nodo `const`.

## 6. La macchina finta
In Python (`prove/finta.py`), collegata con `ctypes` dietro `fnx_strada.h`. Non ha istruzioni né core che calcolano: ha i **posti** (registri, memorie e, se accese, copie di fuori) e a ogni ciclo
1. legge lo stato del chip dai posti, scegliendo a caso per ogni lettura una delle copie: una copia dimenticata da un deposito cambia il risultato;
2. calcola il ciclo con `fase1/fnxir/interprete.py`, già provato contro Verilator;
3. riscrive tutti i posti, e riempie di valori a caso quelli che il contratto dice "non contano".

Due forme: *semplice* (posti singoli, come la strada B) e *alternata* (posti in due copie scelte dal ciclo e copie di fuori, come la v4). La seconda sono poche righe della macchina finta: serve a sapere adesso che le tre domande di §4 bastano.
Chiede i gruppi in anticipo a caso e consegna le uscite quando capita.

I circuiti sono FNX-IR a caso: registri, ingressi e uscite da 1 a 100 bit, memorie larghe e strette, più porte. I derivati li fa il programma vero del compilatore, `fase2/compilatore/anticipa.py`, anche in catena.
**Riferimento:** l'interprete sul circuito **prima** di `anticipa`, che non sa niente di posti, copie, pezzi e derivati. Riceve le stesse azioni, per nome.

## 7. Prove
Ognuna con un errore che prenderebbe; alla fine i **guasti**: si rompe una riga alla volta della libreria e una prova deve accorgersene.

| Prova | Confronto |
| --- | --- |
| Lettore JSON e sha256 | con quelli di Python, su testi giusti e rotti |
| Operazioni FNX-IR | con `fase1/fnxir/ops.py`, larghezze da 1 a 200 bit |
| Sequenze di azioni a caso: corse nei tre modi con e senza maschera, letture, depositi (registri, pezzi, memorie), fotografie, ripristini, caricamenti; le due forme della macchina finta | dopo ogni azione tutto lo stato, il ciclo, le uscite consegnate, la parola: uguali al riferimento |
| Confini: N = 0 e 1; condizione vera al primo ciclo, mai, all'ultimo, all'ultimo di un pezzo e al primo del pezzo dopo (pezzi da 1 a 5), nei tre modi; ciclo a cavallo di 2^32 | con il riferimento |
| Fotografia, corsa a flusso fermata con gruppi in coda, ripristino, corsa | con il riferimento |
| Banco: una chiamata per ciclo, in ordine; errore al primo gruppo e a metà; ingresso troppo largo | elenco delle chiamate |
| Programmi rotti apposta, un errore alla volta | rifiutati con l'errore giusto |
| Strada che fallisce alla n-esima chiamata, per ogni n; memoria che finisce alla n-esima richiesta | errore giusto, nessun accesso sbagliato (AddressSanitizer e UBSan) |
| Strada che chiede gruppi fuori ordine o consegna due volte | errore della strada |
| Fotografia su file: ogni byte rovinato, tagliata, di un altro programma | rifiutata |

## 8. Dove gira
**Deciso: contenitore di Claude, per tutto.** Strumenti: `gcc` e `python3`, che ci sono già (il nucleo non usa Verilator né CIRCT). Macchina: 4 processori, 15 GB. Durate STIMATE, da sostituire con quelle vere.

| Prova | Durata qui, 4 processi | Si divide? | Memoria | Su GitHub Actions |
| --- | --- | --- | --- | --- |
| Tutte le prove una volta | 2-5 min | sì, per seme | sotto 1 GB | 1-2 min in più per far partire la macchina e copiare il ramo; stessi 4 processori: nessun guadagno |
| Le stesse con AddressSanitizer | 5-10 min | sì, per seme | sotto 2 GB | come sopra |
| Guasti, circa 80 | 5-15 min | sì, per guasto | sotto 1 GB | con 4 macchine 3-6 min: si risparmiano al più 10 minuti a corsa, ma ogni giro passa da un commit e da un'attesa |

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
2. La libreria legge il file del compilatore (ISA §8) così com'è, senza un formato in mezzo. Le parti che non conosce (`lotti`, `voli`, ...) le passa alla strada.
3. Un errore in più di quanti ne chiede il contratto dove l'alternativa è perdere un dato in silenzio (gruppi in coda, derivati depositati, ingressi non dati).

## 12. Revisione
Un giro = skill gstack `plan-eng-review` su questo file e un revisore esterno nuovo (un'altra istanza di Claude, solo file e domanda; Codex non è installato). Poi, sul codice, `review` completa con
`--all-specialists` e revisore esterno. Voti: critici / alti / medi / bassi, solo con la prova.

| Giro | `plan-eng-review` | Revisore esterno | Dopo |
| --- | --- | --- | --- |
| 1 (progetto intero) | 0 / 2 / 5 / 6 NON PULITO | 0 / 1 / 5 / 7 NON PULITO | corretti tutti (`gstack/01`, `01b`). Poi il progetto è stato ridotto al nucleo: i rilievi su caricamento, trasporto e misure del core sono ora in `DOPO-parte-v4.md` |
