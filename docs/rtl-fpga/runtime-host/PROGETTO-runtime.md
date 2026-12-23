# Progetto: il programma dell'host per il motore v4, provato sul modello (fase 4, 23/12/2026)

Libreria C che comanda le FPGA: carica un programma, lo fa correre per N cicli o fino a una condizione, legge e scrive registri e
memorie **per nome**, fa e rimette una fotografia. Codice: `lab/rtl-fpga/runtime-host/`. Costo: 0 €.
Etichette: MISURATO, STIMATO, DICHIARATO, RIPORTATO. Le scelte sono "decise da Claude, da rivedere".

Base: `PIANO-v4.md` §3 ("la parte sul modello software può partire prima") e fase 4; contratto `isa-v4/ISA-v4.md` §2.6, §5.5, §5.6, §6, §8;
giorni in `core-v4/CONFRONTO-D4-stime.md` §4.

## Cosa ha verificato / cosa NON ha verificato
- **Verificato (cercato nel repository il 23/12, `grep` su `lab/` e `docs/`):** un programma host in C per la v4 non esiste. Ci sono
  `fase3/host/fnx_host.c` (CL di oggi, ISA v2: carica un core e fa un Vcycle alla volta, senza nomi), `core-v4/modello/carica4.py`
  (caricatore v4, Python), le funzioni per nome di `isa-v4/modello_v4.py` (Python) e `g1-g2/nomi.cpp` (ricerca dei nomi per il guscio, sul
  modello della fase 2).
- **Verificato (letto):** spazi e posti della porta dell'host sono gli stessi nella macchina della fase 3 e nella v4 per registri e memoria
  (`fnx_cl_mappa.h`, `carica4.py`): la parte comune può usarli senza sapere quale core c'è sotto.
- **NON verificato:** niente gira su una FPGA; la via con cui i lotti arrivano nella memoria dell'host (PCIM) è di un altro lavoro.
- **NON verificato:** nessun compilatore scrive ancora un file di programma v4 per più FPGA. I programmi delle prove vengono dai generatori a caso di
  `isa-v4` e `core-v4`. Il loro formato è quello di ISA §8 tranne i `derivati`, che lì usano le operazioni dell'ISA e non quelle FNX-IR: le prove li traducono (§8).
- **Limite, come per `carica4.py`:** i controlli statici non vedono le regole che si violano solo eseguendo (una lettura con una scrittura in volo, una copia che non vale come il
  padrone). Le controlla il modello Python nei primi Vcycle, prima che un programma arrivi qui (`PROGETTO-core-v4.md` §2.7).

## 1. Cosa fa e cosa no
**Fa:** tutto quello che ISA v4 chiede all'host con V = 1 (un Vcycle alla volta, l'unico che il core costruito sa fare).
**Non fa:** V = 2 (rifiutato con un messaggio), la parte che parla con la CL, il PCIM, `$display` e `$finish`, i chip veri su più FPGA.

## 2. Pezzi

```
          chi usa la libreria (riga di comando, guscio, prove)
                              |  include/fnx_rt.h
   NUCLEO   nomi, valori, deposito, pezzi, derivati, fotografia, corsa lunga divisa in corse
                              |  struct strada (src/interno.h)
   STRADA v4   posti alternati (posti.c) · caricatore (carica.c) · corsa e lotti (lotti.c)
                              |  include/fnx_porta.h
   MACCHINA    modello C++ (motore4)  |  RTL in Verilator  |  un giorno: CL + PCIM
```

| Pezzo | File | Se si sceglie la strada B |
| --- | --- | --- |
| Interfaccia per chi la usa | `include/fnx_rt.h` | resta |
| Lettore JSON stretto, sha256 | `src/json.c`, `src/sha256.c` | resta |
| Mappa dei nomi: registri, pezzi, uscite, ingressi, memorie, condizioni | `src/programma.c` | resta |
| Lettura, deposito, fotografia, file della fotografia | `src/stato.c` | resta |
| Registri derivati: operazioni FNX-IR sull'host | `src/derivati.c` | resta |
| Corsa di N cicli divisa in corse, stato della libreria | `src/corsa.c` | resta |
| **Posti alternati** | `src/v4/posti.c` | **si butta** |
| **Caricatore in C**: controlli e tabelle di agenda, raccolta, consegna | `src/v4/carica.c` | **si butta** |
| **Lotti**: ingressi, uscite, parola della fermata, crediti | `src/v4/lotti.c` | **si butta** |

I tre pezzi della v4 stanno in una cartella loro e si scrivono per ultimi. Una prova compila il nucleo **senza** quella cartella e lo fa girare su una strada
finta con posti singoli e senza lotti: un simbolo della v4 nel nucleo non compila, un posto alternato dà un valore sbagliato.

## 3. L'interfaccia (`fnx_rt.h`)
- **Valori:** parole da 32 bit, la prima è la più bassa, nell'ordine di `svBitVecVal` dello standard SystemVerilog. Un bit acceso sopra la larghezza è un errore, in lettura e in scrittura:
  il guscio, che riceve `svLogicVecVal` e può avere bit a caso lì sopra, converte e maschera, come fa già (`g1-g2/guscio_comune.cpp`).
- **Nomi:** `fnxrt_cerca(classe, nome)` dà un numero; poi si usa quello. Tre classi, perché un registro e un'uscita possono avere lo stesso nome:
  stato (registri, pezzi, memorie), ingressi, uscite. Un registro e una memoria con lo stesso nome si rifiutano (in FNX-IR non succede). Le condizioni della fermata hanno una funzione loro, che dà il
  bit della maschera; una maschera con bit senza condizione, o in un programma senza fermata, è un errore.
- **Uscite:** quella che non sta in nessun lotto si legge solo da fermo (ISA §8): `fnxrt_info` dice quali arrivano al banco, le altre non hanno un posto nei suoi dati. A ciclo 0 un'uscita non ha un valore: leggerla è un errore, e la
  fotografia non le ha.
- **Avvisi:** una funzione dà il testo di quello che non è un errore ma va detto (una parola di ingresso che nessun core usa, pause previste).
- **Corsa:** `fnxrt_corri(n, maschera, banco, esito)`. `n` a 64 bit; 0 non fa niente. `esito` dice i cicli fatti, se si è fermata per la maschera e la parola
  delle condizioni dell'ultimo ciclo. Tre modi:
  - *fermi*: gli ingressi restano quelli dati con `fnxrt_ingresso`. Se uno non è stato dato dopo un caricamento, un ripristino o una corsa con un banco, è un
    errore (ISA §5.5 e §6.4 chiedono di riscriverli);
  - *flusso*: una funzione dà gli ingressi del ciclo k, chiamata una volta sola per ogni k, in ordine, anche in anticipo;
  - *reattivo*: come il flusso, ma la funzione di k si chiama solo dopo che le uscite di k − 1 sono state consegnate. Con V = 1 ogni programma valido regge un host reattivo (ISA §2.2 e §5.5).
  Le uscite si consegnano una volta sola per ciclo, in ordine, e solo per cicli davvero fatti.
- **Gruppi avanzati:** se la corsa si ferma prima, gli ingressi già calcolati per i cicli dopo restano in coda e partono nella corsa dopo (ISA §5.5). Una
  corsa a ingressi fermi con gruppi in coda è un errore, non una perdita in silenzio; `fnxrt_scarta_gruppi` li butta se chi chiama lo vuole. Ogni gruppo ha il suo ciclo a 64 bit,
  controllato prima di mandarlo. **Caricamento e ripristino svuotano la coda** (ISA §6.4) e i cicli chiesti al banco ripartono da j: rimettere a posto la memoria del banco tocca a chi chiama.
  `fnxrt_gruppi_in_coda` dice quanti sono, per chi fotografa.
- **Deposito:** un gruppo di registri, pezzi e parole di memoria. Prima si controlla tutto, poi si scrive; poi si rifanno tutti i derivati. Depositare un
  registro derivato, o un suo pezzo, è un errore: il valore si perderebbe subito.
- **Fotografia:** oggetto in memoria, salvabile su file con l'impronta del programma. Ripristinarla in un altro programma è un errore.
- **Errori:** un codice e un testo, mai una stampa o un'uscita. Dopo un errore che lascia la macchina in uno stato non noto (porta, tempo, errore del motore)
  serve `fnxrt_carica`. Il primo gruppo si chiede al banco prima di avviare: se dà errore la corsa non parte e lo stato resta buono. Dopo, un errore del banco fa finire
  la corsa ripetendo l'ultimo gruppo (il motore non si può fermare a metà, ISA §2.6), e poi la libreria accetta solo un caricamento o un ripristino. Per questo una corsa con un banco si divide in pezzi da al più 65.536
  cicli. La misura del pezzo si può cambiare. La fermata si riconosce dalla parola delle condizioni, non dai cicli mancanti: può scattare all'ultimo ciclo di un pezzo.
- **Nessuna variabile globale,** nessuna dipendenza oltre alla libreria C, nessuna chiamata di rete (regola N9 del piano).

## 4. La porta verso la macchina (`fnx_porta.h`)
Nove funzioni in una struttura: scrivere e leggere parole contigue della porta N1; spedire un lotto di ingressi; ricevere un lotto per l'host (non aspetta);
rendere un credito; sapere quali crediti sono tornati; azzerare; orologio; attesa.
**Azzerare vuol dire macchine e trasporto insieme:** dopo, nessun lotto e nessun credito di prima può più arrivare. Non dice come viaggiano i byte: quello lo decide `CL.md` quando il PCIM è
scritto. Se la forma di `CL.md` non ci sta, cambia questa struttura e `lotti.c`, non il nucleo.

## 5. La corsa e i lotti
1. Da fermo: ingressi fermi nelle due copie, se serve; N, maschera e modo in ogni FPGA; poi l'avvio, con il numero di corsa nella stessa scrittura.
2. Giro: svuota sempre i lotti arrivati; manda un gruppo se ogni lotto di ingresso ha meno di Q copie in viaggio; guarda se le FPGA sono ferme.
3. Un ciclo è **completo** quando sono arrivati tutti i suoi lotti di uscita e, se c'è, la parola della fermata. I crediti di quei lotti tornano allora. Così bastano
   Q posti per lotto. Non può bloccare: una FPGA ferma per questo credito è almeno Q cicli avanti a quella che manca, che non aspetta niente da lei
   (ISA §5.4, stesso ragionamento). Si prova sull'RTL.
4. Finita: tutte ferme, tutti i cicli completi, stesso j ovunque uguale al conto dell'host, registro degli errori a 0.
5. **Errore di tempo:** per `attesa` nanosecondi non arriva un lotto né un credito **e** in nessuna FPGA cambiano stato, j o ciclo t (si leggono anche in corsa). Una corsa lunga a ingressi fermi e senza uscite quindi non lo fa scattare. Il tempo
   passato nelle funzioni del banco non conta. Il testo dell'errore dà lo stato di ogni FPGA.

Il conto dei cicli dell'host è a 64 bit; nella macchina vanno i 32 bassi. 2^32 è pari, quindi la copia giusta non cambia.

## 6. Il caricatore in C
Stesse regole e **stesse tabelle, bit per bit,** di `carica4.py`; e gli stessi controlli statici di `modello_v4.Programma` per V = 1. ISA §4 e §5.5 li danno al
caricatore, e un programma sbagliato su una FPGA vera dà valori sbagliati in silenzio. La prova è il confronto: stessa immagine della macchina, e
stessi programmi accettati e rifiutati. In più controlla lo sha256 del binario, le chiavi ripetute, e che padrone, copie e cassette partano uguali.

**L'ordine del caricamento** (ISA §5.6):
1. Se una FPGA non è ferma, o l'ultima corsa è finita con un errore: azzerare. Se la macchina non sa farlo, errore.
2. Se no: prendere e rendere i lotti rimasti, e aspettare che le copie in viaggio siano 0, nel conto dell'host e in quello di ogni FPGA (zona 5). Senza, un credito vecchio porta il conto sotto zero e la
   macchina si blocca (MISURATO dai revisori sull'RTL: 27 casi su 30 e 13 su 14 sbagliati con un reset a trasporto pieno; 0 con il trasporto vuoto).
3. Leggere le misure del core costruito (registri 18-20 e la memoria di ogni core) e confrontarle con il programma e con le tabelle: con altre misure i valori sarebbero sbagliati senza errore.
4. Scrivere tutto, poi rileggere il registro degli errori.

**Un buco del contratto, da dire al padrone dell'ISA:** nei `derivati` un argomento ["k", costante] non ha larghezza, ma `concat`, `repl`, `extract`, gli spostamenti e i confronti ne hanno bisogno. La libreria prende la larghezza dall'altro argomento dove la regola
FNX-IR le vuole uguali, e rifiuta gli altri casi: lì il compilatore usa un nodo `const`.

## 7. Le macchine di prova
- **`macchine/modello.cpp`:** `motore4.cpp` (incluso da fuori, non toccato) dietro la porta. Veloce: serve per il numero di prove. Consegna i lotti in ordine a caso fra lotti
  diversi, con crediti in ritardo a caso, e rifiuta un comando che la macchina vera rifiuterebbe.
- **`macchine/rtl.cpp`:** 1-3 `fnx4_macchina` in Verilator (file del core usati da fuori) con un trasporto a ritardi a caso. Qui si vedono crediti e blocchi, e
  qui il caricatore in C carica davvero la macchina, dalla porta.

## 8. Prove
Ognuna con un errore che prenderebbe; alla fine i **guasti**: si rompe una riga alla volta della libreria e una prova deve accorgersene.

| Prova | Confronto |
| --- | --- |
| Lettore JSON e sha256 | con quelli di Python, su testi giusti e rotti |
| Operazioni FNX-IR dei derivati | con `fase1/fnxir/ops.py`, larghezze da 1 a 200 bit |
| Sequenze di azioni a caso (corse nei tre modi, depositi, fotografie, ripristini, caricamenti) su programmi a caso, 1-3 FPGA | con `motore4.Macchina` guidata da Python, dopo ogni azione: fotografia, uscite, parola, tutto lo stato fisico |
| Le stesse contro l'interprete RTL di `genera_v4` | riferimento che non conosce l'ISA |
| Derivati, anche in catena | i circuiti passano da `genera_v4.anticipa`; alla libreria va il documento con i `nodi` tradotti in FNX-IR, al modello l'originale |
| Fotografia, corsa a flusso fermata con gruppi in coda, ripristino, corsa | con il modello e con l'interprete |
| Uscita tolta dai lotti | non arriva al banco, si legge da fermo |
| Valori larghi | i registri a 16 bit dei generatori vengono uniti a caso in registri fino a 80 bit, con copie e pezzi |
| N cicli = N corse da 1; N = 0; condizione vera al primo ciclo, mai, all'ultimo, all'ultimo di un pezzo e al primo del pezzo dopo (pezzi da 1 a 5), nei tre modi; corse a cavallo di 2^32 | stato uguale |
| Caricatore | immagine uguale a `carica4.py`; programmi rotti apposta accettati e rifiutati insieme; macchina che dichiara misure diverse, una alla volta |
| RTL, 1-3 FPGA, ritardi a caso, host lento, ricaricamento dopo una fermata e dopo un errore a metà corsa, anche con un altro programma | uguale al modello, nessun blocco |
| Porta che fallisce alla n-esima chiamata, macchina che non si ferma, banco che dà errore (anche al primo gruppo), banco lento | errore giusto, nessun accesso sbagliato (AddressSanitizer e UBSan) |
| Fotografia su file: rovinata, tagliata, di un altro programma | rifiutata |
| PicoRV32 con una FPGA (`core-v4/chip/chip4.py`) | nomi, larghezze e memorie vere |

## 9. Stima

| Lavoro | g da senior | Motivo |
| --- | --- | --- |
| Nucleo: JSON, nomi, valori, deposito con pezzi e derivati, fotografia | 2 | ISA §10 ne conta 1,5; in più JSON, sha256 e il file della fotografia |
| Corsa e lotti | 1,5 | ISA §10 |
| Corsa su più FPGA, errori, ripartenza | 1 | ISA §10 |
| Caricatore in C con i controlli | 1,5 | `CONFRONTO-D4-stime.md` ne conta 1 per le tabelle; i controlli in più 0,5 |
| Due macchine di prova | 1 | si riusano modello e RTL |
| Prove, guasti | 1,5 | |
| gstack e revisore | 1 | |
| **Totale** | **9,5** | 0 €. Sta dentro i 14,5 g del runtime v4. Che cosa ci sia nei 5 che restano nessun file lo dice riga per riga; la parte con la CL sì, il PCIM no (5 g a parte in `CONFRONTO-D4-stime.md` §4) |

In ore mie è molto meno: il contratto v4 era stimato 2,5 g ed è costato 5 ore e mezza (`ISA-v4.md` §14). Vale la regola: se finisce molto prima, si rilegge tutto
da capo, non solo le correzioni.

**Se si sceglie la strada B** si buttano `src/v4/` e le sue prove; il resto resta.

## 10. Piano B
| Se non va | Allora |
| --- | --- |
| Il caricatore in C non dà le stesse tabelle | le tabelle le scrive `carica4.py` in un file, e la libreria le carica |
| Restituire i crediti a ciclo completo rallenta o blocca | credito subito, e coda lunga per i lotti arrivati prima |
| L'RTL è troppo lento per molte prove | poche configurazioni piccole sull'RTL, il numero sul modello |

## 11. Scelte (decise da Claude, da rivedere)
1. C e non C++: come `fase3/host/`, e il guscio lo può collegare in qualunque simulatore senza la libreria C++.
2. La libreria legge il file del compilatore (ISA §8) così com'è, senza un formato in mezzo.
3. Il ripristino non ricarica il programma se è già caricato: costanti e istruzioni non cambiano mai durante una corsa (ISA §2.5).
4. Un errore in più di quanti ne chiede il contratto dove l'alternativa è perdere un dato in silenzio (gruppi in coda, derivati depositati, ingressi non dati).

## 12. Revisione
Un giro = skill gstack `plan-eng-review` su questo file e un revisore esterno (un'altra istanza di Claude, solo file e domanda; Codex non è installato). Poi, sul codice, `review` completa e
revisore esterno. Voti: critici / alti / medi / bassi.

| Giro | `plan-eng-review` | Revisore esterno | Dopo |
| --- | --- | --- | --- |
| 1 | 0 / 2 / 5 / 6 NON PULITO | 0 / 1 / 5 / 7 NON PULITO | corretti tutti: ordine del caricamento e trasporto vuoto, gruppi in coda dopo un ripristino, errore di tempo, misure del core, uscite senza lotto, derivati nelle prove, confini fra pezzi, frasi. Tolto il ramo "programma che non regge un host reattivo": con V = 1 non esiste |

La regola dei crediti a ciclo completo (§5, punto 3) l'hanno provata tutti e due: 1.496 programmi sul modello Python e 60 sull'RTL, 0 blocchi (MISURATO dai revisori, `gstack/01` e `01b`).
