# H1, risultati: il programma che comanda le FPGA (25/12/2026)

**Sì, funziona in simulazione.** Il programma host carica un programma v4, lo fa correre con lotti e crediti, legge e scrive registri e memorie, fa fotografie e ripristini. In tutte le prove, da 1 a 3 FPGA, dà gli stessi risultati del modello. Se una scheda smette di rispondere, perde l'orologio o butta via una scrittura, c'è un errore chiaro, non un numero sbagliato.
**Che cosa manca:** una F2 vera. Shell, driver e tempi di AWS qui sono imitati.

Codice: `lab/rtl-fpga/host-v4/` (in inglese, il `README.md` dice come si lancia). Piano: `PIANO.md`. Costo: 0 €. Nessun server acceso, nessuna sintesi, nessun file degli altri cambiato. `runtime-host` non ha avuto bisogno di modifiche.
Le scelte sono "decise da Claude, da rivedere".

**Dal 26/12 sera** accetta anche i programmi con la corsia (`isa` 5). Quel lavoro ha cambiato `host-v4`, `runtime-host` e l'elenco dei numeri della mappa (oggi 73): prove e limiti in `../host-lane/RISULTATI.md`. I numeri qui sotto sono di prima; i guasti sono 133 da quando ci sono le memorie da file.

Parole: **CL** è la parte nostra dentro la FPGA di AWS; **shell** è la parte di AWS che le sta attorno; **lotto** è un pacco di dati, **credito** il permesso di mandarne un altro; **anello** è la memoria dell'host dove passano i lotti; **guasto** è un errore messo apposta per vedere se le prove lo trovano; **DMA** è la strada veloce per i blocchi di dati.

## Cosa ha verificato / cosa NON ha verificato
- **MISURATO in simulazione (Verilator 5.054), sul circuito che sta oggi su `claude/agenti`** (due orologi, innesto dei 324 core, commit 121dcd01): tutte le prove del §1 che passano dalla CL. Caricatore e sequenze del modello (prove 1 e 2) e il firmware intero (prova 5) girano invece sulla porta di prova o sul modello C++ del core. Dopo quel commit sul ramo è cambiato solo `small-cl`, che qui non entra.
- **MISURATO anche sul circuito di E2** (b1b6b9a1, un orologio solo): sequenze a caso, reset, mappa.
- **LETTO nel codice:** il driver XDMA di AWS (come tratta le pagine di memoria e gli errori a metà), le funzioni della shell, `CL.md`, `SCAMBIO.md`, ISA v4.
- **NON verificabile gratis:** la F2, la shell e il driver veri: tempi, ordine degli accessi, allineamento della memoria che il driver chiede per il DMA, quanto va veloce.
- **NON provato qui con prove nostre:** da 4 a 8 FPGA sulla CL intera (le prove arrivano a 3; un revisore ne ha provate 8 con 3 semi, tutto giusto, `gstack/11b`); un programma host fermato dal sistema nel mezzo di un DMA; un orologio che si ferma mentre il circuito dice ancora che va bene.

## 1. Le prove di chiusura
Ogni prova guarda il circuito o la libreria costruiti, mai il testo di un file.

| # | Prova | Esito |
| --- | --- | --- |
| 1 | il caricatore in C contro `carica4.py`, bit per bit, stessi sì e stessi no | **8.659 programmi, 0 differenze**: 5.974 rotti apposta, 1.680 con misure del core diverse, il resto buoni o al limite. **Altri 201 hanno apposta una risposta diversa, o Python non li prova:** 12 li accetta Python e noi no, mai il contrario; l'elenco è nel `README.md`. Dei 90 controlli di Python 88 sono scattati almeno una volta, gli altri 2 qui non possono scattare. In più 297 volte la memoria negata: errore pulito |
| 2 | sequenze a caso sul modello, 1-3 FPGA | **3.000 sequenze giuste** (5.220 programmi), 2.990 fotografie prese con ingressi già chiesti al banco e non ancora usati |
| 3 | la CL intera, solo dalle porte della shell, 1-3 FPGA, host svelto e lento, altro programma dopo una fermata e dopo un errore | **200 sequenze giuste**, più 100 con accessi persi e 60 con l'orologio perso. Sul circuito di E2 altre 200 |
| 3 | un accesso perso in ogni punto fra l'apertura e la prima corsa | **4.016 casi** (2.008 punti, ognuno con un accesso perso e con 4 ms di silenzio): 2.555 finiscono giusti, 1.461 con un errore chiaro, 0 con un valore sbagliato |
| 4 | `reset` con lo scambio pieno | **48 `reset` giusti** in 24 casi, e altrettanti sul circuito di E2. Passi saltati: vedi sotto |
| 5 | PicoRV32, una FPGA | firmware intero sul modello; **3.000 cicli sulla CL intera**, uscite uguali all'interprete a ogni ciclo |
| 6 | mappa dei registri, in un file solo (`include/fnx_v4_map.h`) | 67 numeri provati sul circuito; **131 cambi apposta su 131 visti** |
| 7 | memoria (ASan e UBSan) su caricatore, sequenze e CL | 0 errori |
| 7 | guasti nel nostro codice, uno alla volta | **131 su 131 visti**. Altri 9 tipi nessuna prova li può vedere: non cambiano i risultati, al più un errore arriva più tardi, con un testo più povero, o è un errore falso dopo due pause lunghe. Per uno (l'ordine in cui si leggono stato e ciclo) vale solo in simulazione: su AWS potrebbe contare, e il codice legge già nell'ordine sicuro. L'elenco con i motivi è in fondo ai guasti in `tests/faults.py` |
| 8 | 3, 4 e 6 rifatte sul circuito di oggi, con il banco a due orologi | fatto: sono i numeri di questa tabella |
| 9 | gstack e revisore esterno | §5 |

**I passi del `reset`.** Lasciare acceso lo scambio, non fermare i core, lasciarli fermi, non azzerare gli anelli, non pulire gli errori, non aspettare il millisecondo: ognuno, saltato da solo, fa fallire la prova. L'unico che non cambia niente è non guardare `fermo` prima di fermare i core: il passo dopo lo guarda di nuovo da solo.

**L'ultima volta che le prove hanno girato su GitHub** (corsa 51796745728, 25 lavori) 24 erano giusti e uno no: un guasto non era visto. Il codice era giusto, la prova no. La prova è stata rifatta e adesso lo vede; insieme è stato aggiunto il guasto numero 131. Questi pezzi sono stati rilanciati nel container, sui due circuiti.

## 2. Che cosa deve sapere chi usa questo programma
- **I limiti si leggono dalla macchina** quando si apre: core, posti, lotti, coda degli XSEND (256 o 512). L'innesto dei 324 core non ha chiesto nessuna modifica.
- **Orologio dei core (registro 0x34).** Quando apre, il programma aspetta fino a 1 ms che ci sia. Se manca, si perde, o è diverso fra due FPGA, c'è un errore che dice di ricaricare l'AFI. Nessun reset nuovo da togliere.
- **Un registro che dà tutti 1 non è creduto:** è quello che la shell risponde quando un accesso scade. Si rilegge fino a 8 volte.
- **Le scritture si controllano:** una scrittura scaduta la shell la butta senza dirlo. I registri si rileggono, i blocchi si contano con il contatore 0x0C.
- **Un altro programma vuole sempre un `reset`,** e lo fa la libreria. Il motivo è nel §4.
- **Un caso raro di errore falso:** se una scheda ha già il contatore 0x0C a 4.294.967.295 quando si apre, il programma dice che non risponde e chiede di ricaricare l'AFI. Non dà mai valori sbagliati.
- **Fuori da questo lavoro, come deciso:** memorie riempite da file, stampe, fine del test, accensione su AWS.

## 3. Quanto costa aspettare i crediti (MISURATO in simulazione, `tests/credits.py`)
Cicli veri dei core divisi per il periodo del programma: 1,00 vuol dire che non si aspetta mai. Una FPGA, 200 cicli del chip, ingressi e uscite a ogni ciclo. Il programma host qui riguarda gli anelli subito, quindi il numero dice solo quanto pesa il viaggio. È tolto il tempo fisso per partire e per finire, da 200 a 5.700 cicli a corsa.

| Memoria dell'host | Periodo | Q = 1 | Q = 2 | Q = 4 |
| --- | --- | --- | --- | --- |
| risponde subito | 80 | 2,11 | 1,14 | 1,00 |
| risponde subito | 1.000 | 1,00 | 1,00 | 1,00 |
| legge in 200-800 cicli, scrive in 0-100 | 80 | 11,14 | 5,44 | 2,98 |
| legge in 200-800 cicli, scrive in 0-100 | 1.000 | 1,04 | 1,00 | 1,00 |
| legge in 200-800 cicli, scrive in 0-1.500 | 80 | 24,16 | 12,20 | 6,12 |
| legge in 200-800 cicli, scrive in 0-1.500 | 1.000 | 1,89 | 1,06 | 1,00 |

**In breve:** con un periodo di 1.000 cicli e Q = 4 si perde meno dell'1 %. Con periodi cortissimi e l'host che parla a ogni ciclo si va molto più piano. I tempi veri di AWS si sapranno solo sulla F2.

## 4. Che cosa abbiamo trovato nel lavoro degli altri (non toccato)
1. **`core-v4/rtl/fnx4_raccolta.sv`, il conto `rel`.** Con un programma che non manda lotti (`n_passi` = 0) il conto sale a ogni ciclo e non scende. Se poi si carica un altro programma senza `reset`, la raccolta parte mentre lo si scrive e manda lotti falsi (MISURATO, `gstack/04b` M1). Correzione proposta: tenerlo fermo quando `n_passi` è 0. Finché non c'è, basta il `reset` che facciamo.
2. **`carica4.py`, margine della coda degli XSEND.** È più largo di un posto del necessario (con L = 3 ne basta uno in meno). Si perde un posto su 256 o 512, niente di sbagliato. Noi facciamo uguale, perché i due caricatori devono dire la stessa cosa.

## 5. Le revisioni
Ogni giro ha due revisori: la skill gstack completa e un revisore esterno nuovo, che riceve solo i file e la domanda. Rapporti in `gstack/`. Numeri: critici / alti / medi / bassi.

| Pezzo | Rapporti | gstack | esterno |
| --- | --- | --- | --- |
| Piano, giro 1 | 01 | 0/2/3/7 | 0/0/3/4 |
| Piano, giro 2 | 02 | 0/0/1/5 **pulito** | 0/0/1/2 **pulito** |
| Caricatore | 03 | 0/0/1/5 **pulito** | 0/0/0/5 **pulito** |
| Corsa | 04 | 0/1/3/1 | 0/0/3/1 |
| Corsa e porta, giro 1 | 05 | 1/1/2/1 | 1/0/1/4 |
| giro 2 | 06 | 1/0/1/3 | 1/1/1/1 |
| giro 3 | 07 | 1/0/1/1 | 1/0/1/2 |
| giro 4 | 08 | 0/0/1/1 | 1/0/0/2 |
| giro 5 | 09 | 1/1/0/2 | 0/1/1/2 |
| giro 6 | 10 | 0/0/1/1 **pulito** | 0/0/1/0 **pulito** |
| giro 7 | 11 | 0/0/0/3 **pulito** | 0/0/0/0 **pulito** |
| giro 8, ultime correzioni e questo documento | 12 | 0/0/2/5 **pulito** | 0/0/0/3 **pulito** |
| rilettura delle correzioni del giro 8 | 13 | un revisore nuovo con la skill gstack: 0/0/1/3 **pulito** | |

I critici erano tutti nella porta e quasi sempre dello stesso tipo: un accesso perso dalla shell che poteva dare un valore sbagliato senza errore. Per questo c'è anche una prova che perde un accesso in ogni punto dell'apertura e del caricamento. I rilievi provati sono corretti, o scritti qui con il motivo.

Gli ultimi due giri hanno trovato quasi solo frasi e numeri del documento. Per questo le ultime correzioni (la tabella del §3 e tre frasi) non hanno avuto un altro giro uguale: la tabella è stata confrontata da un programma con quello che stampa `tests/credits.py`, e coincide.
