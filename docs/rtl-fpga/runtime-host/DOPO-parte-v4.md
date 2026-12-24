# La parte del programma host che dipende dalla v4: disegno, in attesa

23/12/2026. **Non si costruisce adesso.** Aspetta l'esito della sintesi di prova del core v4: con la strada B si butterebbe (circa 5,5 g su 9,5, STIMATO). È il disegno
passato dal giro 1 di revisione (`gstack/01`, `01b`), tolto da `PROGETTO-runtime.md` quando il lavoro è stato ridotto al nucleo. Si riguarda quando si riparte:
- il codice nuovo si scrive in inglese (regola di Mirco del 23/12): i nomi qui sotto sono quelli del disegno, non quelli da usare;
- il collegamento con il nucleo ora è `fnx_backend.h` (`PROGETTO-runtime.md` §4), e questi pezzi stanno dietro a quello;
- chi porta i lotti da una FPGA all'altra e all'host lo scrive il lavoro sul PCIM: la porta qui sotto si adatta al suo contratto.

I pezzi: posti alternati (`src/v4/posti.c`), caricatore in C (`src/v4/carica.c`), corsa e lotti (`src/v4/lotti.c`), le due macchine di prova.

## 1. La porta verso la macchina (`fnx_porta.h`)
Nove funzioni in una struttura: scrivere e leggere parole contigue della porta N1; spedire un lotto di ingressi; ricevere un lotto per l'host (non aspetta);
rendere un credito; sapere quali crediti sono tornati; azzerare; orologio; attesa.
**Azzerare vuol dire macchine e trasporto insieme:** dopo, nessun lotto e nessun credito di prima può più arrivare. Non dice come viaggiano i byte: quello lo decide `CL.md` quando il PCIM è
scritto. Se la forma di `CL.md` non ci sta, cambia questa struttura e `lotti.c`, non il nucleo.

## 2. La corsa e i lotti
1. Da fermo: ingressi fermi nelle due copie, se serve; N, maschera e modo in ogni FPGA; poi l'avvio, con il numero di corsa nella stessa scrittura.
2. Giro: svuota sempre i lotti arrivati; manda un gruppo se ogni lotto di ingresso ha meno di Q copie in viaggio; guarda se le FPGA sono ferme.
3. Un ciclo è **completo** quando sono arrivati tutti i suoi lotti di uscita e, se c'è, la parola della fermata. I crediti di quei lotti tornano allora. Così bastano
   Q posti per lotto. Non può bloccare: una FPGA ferma per questo credito è almeno Q cicli avanti a quella che manca, che non aspetta niente da lei
   (ISA §5.4, stesso ragionamento). Si prova sull'RTL.
4. Finita: tutte ferme, tutti i cicli completi, stesso j ovunque uguale al conto dell'host, registro degli errori a 0.
5. **Errore di tempo:** per `attesa` nanosecondi non arriva un lotto né un credito **e** in nessuna FPGA cambiano stato, j o ciclo t (si leggono anche in corsa). Una corsa lunga a ingressi fermi e senza uscite quindi non lo fa scattare. Il tempo
   passato nelle funzioni del banco non conta. Il testo dell'errore dà lo stato di ogni FPGA.

Il conto dei cicli dell'host è a 64 bit; nella macchina vanno i 32 bassi. 2^32 è pari, quindi la copia giusta non cambia.

## 3. Il caricatore in C
Stesse regole e **stesse tabelle, bit per bit,** di `carica4.py`; e gli stessi controlli statici di `modello_v4.Programma` per V = 1. ISA §4 e §5.5 li danno al
caricatore, e un programma sbagliato su una FPGA vera dà valori sbagliati in silenzio. La prova è il confronto: stessa immagine della macchina, e
stessi programmi accettati e rifiutati. In più controlla lo sha256 del binario, le chiavi ripetute, e che padrone, copie e cassette partano uguali.

**L'ordine del caricamento** (ISA §5.6):
1. Se una FPGA non è ferma, o l'ultima corsa è finita con un errore: azzerare. Se la macchina non sa farlo, errore.
2. Se no: prendere e rendere i lotti rimasti, e aspettare che le copie in viaggio siano 0, nel conto dell'host e in quello di ogni FPGA (zona 5). Senza, un credito vecchio porta il conto sotto zero e la
   macchina si blocca (MISURATO dai revisori sull'RTL: 27 casi su 30 e 13 su 14 sbagliati con un reset a trasporto pieno; 0 con il trasporto vuoto).
3. Leggere le misure del core costruito (registri 18-20 e la memoria di ogni core) e confrontarle con il programma e con le tabelle: con altre misure i valori sarebbero sbagliati senza errore.
4. Scrivere tutto, poi rileggere il registro degli errori.

## 4. Le macchine di prova
- **`macchine/modello.cpp`:** `motore4.cpp` (incluso da fuori, non toccato) dietro la porta. Veloce: serve per il numero di prove. Consegna i lotti in ordine a caso fra lotti
  diversi, con crediti in ritardo a caso, e rifiuta un comando che la macchina vera rifiuterebbe.
- **`macchine/rtl.cpp`:** 1-3 `fnx4_macchina` in Verilator (file del core usati da fuori) con un trasporto a ritardi a caso. Qui si vedono crediti e blocchi, e
  qui il caricatore in C carica davvero la macchina, dalla porta.

## 5. Prove di questa parte
| Prova | Confronto |
| --- | --- |
| Sequenze di azioni a caso (corse nei tre modi, depositi, fotografie, ripristini, caricamenti) su programmi a caso, 1-3 FPGA | con `motore4.Macchina` guidata da Python, dopo ogni azione: fotografia, uscite, parola, tutto lo stato fisico |
| Le stesse contro l'interprete RTL di `genera_v4` | riferimento che non conosce l'ISA |
| Fotografia, corsa a flusso fermata con gruppi in coda, ripristino, corsa | con il modello e con l'interprete |
| Uscita tolta dai lotti | non arriva al banco, si legge da fermo |
| Caricatore | immagine uguale a `carica4.py`; programmi rotti apposta accettati e rifiutati insieme; macchina che dichiara misure diverse, una alla volta |
| RTL, 1-3 FPGA, ritardi a caso, host lento, ricaricamento dopo una fermata e dopo un errore a metà corsa, anche con un altro programma | uguale al modello, nessun blocco |
| PicoRV32 con una FPGA (`core-v4/chip/chip4.py`) | nomi, larghezze e memorie vere |
