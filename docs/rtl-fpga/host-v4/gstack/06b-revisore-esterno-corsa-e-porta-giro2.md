**Corsa: 0 critici, 0 alti, 0 medi, 0 bassi. PULITO. Porta: 1 critico, 1 alto, 1 medio, 1 basso. NON PULITO**

# Revisore esterno, corsa e porta, giro 2

Parole: **scheda** = una FPGA con la nostra CL; **OCL** = la strada lenta, un registro alla volta (BAR0); **DMA** = la strada per i blocchi; **accesso scaduto** = la CL non risponde in tempo e la shell chiude l'accesso da sola: una lettura torna tutta a uno, **una scrittura viene buttata**, e chi l'ha chiesta non riceve nessun errore.

## Cosa ha verificato / cosa NON ha verificato
**Verificato** (copia in `/tmp/rev6-ext`, i nostri `src/` identici all'export, controllato con `diff -r`):
- letti `src/cl.c`, `aws.c`, `run.c`, `backend.c`, `places.c`, la fine di `image.c`, `include/`, `machines/`, `chip.py`, `cl.py`, `reset.py`, `runs.py`, `faults.py`, `SCAMBIO.md` e le pagine di AWS sui tempi scaduti; solo in parte `map.py`, il circuito della CL e la shell finta della fase 3. Di `ISA-v4.md` non ho letto il testo: ho usato i commenti del circuito che lo citano;
- sulla CL intera in Verilator, 460 azioni a caso (letture, depositi, ripristini, caricamenti, corse); in 369 un accesso OCL è davvero scaduto, in tre modi: solo una scrittura, solo una lettura, oppure tutti gli accessi OCL per 4 ms;
- 54 caricamenti e 24 partenze di corsa in cui si perde una scrittura scelta da me;
- 80 aperture di un programma diverso, su 16 semi, dopo una corsa finita male e senza caricare in mezzo: tutte giuste;
- una pausa lunga dell'host dentro l'attesa delle parole del DMA;
- 6 guasti miei nei sorgenti, tutti visti (uno solo da `pause` e non da `runs`);
- `cl.py` com'è, 4 sequenze: RIGHT.

**Buono:** una sola *lettura* scaduta non ha mai dato un valore sbagliato in silenzio (0 casi). Nessun blocco senza fine, nessun lotto o credito perso o doppio.

**NON verificato:** la shell vera. Le pagine di AWS dicono che le scritture scadute si buttano parlando del PCIS (spec r. 239); per l'OCL dicono solo che il tempo scade anche lì, anche in scrittura, e che c'è un contatore (`How_To_Detect_Shell_Timeout.md` r. 30-85). Nel banco una scrittura OCL è finita quando la funzione torna; sulla macchina vera parte e basta. Se una lettura DMA possa superarla non lo so: `CL.md` lo dichiara non verificabile, quindi non è un rilievo. Non ho rifatto le prove lunghe, i sanitizer, `map.py`, `pico.py`. Il caricatore solo dove serve alla porta.

## Rilievi

### C1. CRITICO (porta). Una scrittura OCL scaduta dà valori sbagliati senza errore
**Dove:** `src/cl.c` r. 54-60 (`write_one`), r. 61-72 (`read_one`), r. 92 (meno di 4 parole: nessun controllo). Chi la usa: `src/backend.c` r. 107-139 (depositi, ripristini, ingressi fermi), `src/run.c` r. 233-237, i registri scritti in fondo al caricamento (`src/image.c`).

**Contratto:** spec della shell r. 239: *"write data will be accepted and thrown away"*. Il codice tratta già la metà che riguarda le letture (`backend.c` r. 98: *"a read that has not been answered in time comes back as all ones, and nobody says so"*) e conta le parole del DMA. Le scritture OCL non le controlla nessuno.

**Prova.** Nella mia copia del banco una sola `fpga_pci_poke` torna 0 e non arriva alla CL. Tutto il resto funziona.

`python3 /tmp/rev6-ext/lose.py 1 0 0 4 40` (una scrittura persa, scelta a caso):

| Azione | Sbagliato in silenzio | Errore | Giusto |
| --- | --- | --- | --- |
| lettura di un registro | 11 | 7 | 3 |
| deposito | 9 | 0 | 8 |
| ripristino | 9 | 5 | 13 |
| corsa con ingressi fermi | 4 | 2 | 18 |
| corsa | 0 | 10 | 12 |
| caricamento | 0 | 0 | 30 |

    seed 0 trial 9 read: lost 1 write of 0x10: read r1 0x4 instead of 0x50d1
    seed 2 trial 27 read: lost 1 write of 0x1c: read r3 0x8000 instead of 0x7fff
    seed 3 trial 3 deposit: lost 1 write of 0x1c: register r1: 0xa754, it should have been 0x0
    seed 0 trial 35 restore: lost 1 write of 0x10: register r3: 0xc375, it should have been 0x8000

- **Lettura:** se si perde l'indirizzo (0x10) si legge il posto di prima; se si perde il comando (0x1C) si rilegge il dato vecchio. Il valore sta nei 17 bit, quindi il controllo di `read_words` non lo vede.
- **Tutto l'OCL muto per 4 ms** (il tempo che la spec dà per il PCIS, r. 241), poi l'utente riprende: `lose.py 0 4000000 4 8 35` dà ancora 16 depositi e 3 ripristini sbagliati in silenzio.
- **Corsa e caricamento,** scrittura scelta (`loadlose.py 0 6`): persa quella di `V4_R_HELD`, la corsa finisce con codice 0 e uscite sbagliate (seme 4: `u1` = 0 invece di 19887). Persa quella di `V4_R_NAGENDA`, il caricamento dice "tutto bene" e in 3 programmi su 6 la corsa dopo è sbagliata (seme 0: `r2` = 0xff80 invece di 0xfe80).
- **Danno fuori dalla scheda:** persa la scrittura dell'indirizzo basso dei campanelli dell'host, a FPGA appena accesa, `fnx_cl_open` torna 0 e l'arbitro del banco dice `FPGA 0: write out of place at 0x40aec0aed5` (`misc4.py`): la FPGA scrive in un punto a caso della memoria fisica. Il codice che scrive quel registro è in `fnxs_host.h`, di un altro lavoro, ma chi apre la porta può rileggerlo.

**Conseguenza:** fotografie, depositi e corse sbagliati con codice 0. Le prove non lo vedono: il banco conosce solo la scheda morta per sempre (`DEAD`), mai un accesso solo.

**Come si sistema:**
1. in `write_one` rileggere quello che si è scritto: i registri 0x10, 0x14 e 0x18 si possono rileggere, poi si rilegge la parola; per i registri diretti si rilegge il registro;
2. in `read_one` rileggere 0x10, e assicurarsi che il comando sia arrivato;
3. rileggere N, maschera e modo prima dell'avvio, i registri del caricamento, e gli indirizzi dello scambio prima di accendere;
4. in alternativa ai punti 1-3, o in più: leggere `ocl-slave-timeout-count` con l'SDK all'apertura e poi prima di dare per buono ogni risultato. Se cresce, errore;
5. mettere nel banco "un accesso scaduto" (scrittura e lettura, uno solo e per 4 ms), in ogni azione.

### A1. ALTO (porta, prove). La prova 3 non prova "un altro programma dopo un errore a metà corsa"
**Dove:** `tests/chip.py` r. 371: `trouble()` ricarica **sempre lo stesso programma** prima di finire. Lo stesso `tests/reset.py` r. 84 e `tests/cl.py` r. 252, 285, 320.

**Contratto:** `CONTROLLO-24-12-e2.md` §3, prova 3: *"anche con host lento e con un altro programma caricato dopo una fermata e dopo un errore a metà corsa"*. Lo ripete `PIANO.md` §7.

**Prova.** In una copia (`/tmp/rev6-f`) ho tolto il reset e lo svuotamento quando si apre un programma nuovo dopo una corsa finita male, e ho fatto scrivere `SKIPPED` ogni volta che si passa di lì.
- Le loro prove non ci passano mai: `runs.py` 300 sequenze, 0 `SKIPPED`, RIGHT; `cl.py` 25 sequenze, 0 `SKIPPED`, RIGHT. Con il solo reset tolto: 500, 50 e 6 casi di `reset.py`, sempre 0 e RIGHT.
- Il mio `other.py` (errore, chiusura, altro programma, senza caricare in mezzo) ci passa ogni volta, e al seme 1 vede il guasto: `FPGA 0 sends batch 1 of 1 rows, which is not in the program`.

**Conseguenza:** il codice di oggi è giusto (80 aperture su 80), ma chi domani rompe quel passo vede tutte le prove verdi.

**Come si sistema:** in `cl.py` e `runs.py`, a volte, chiudere subito dopo l'errore e aprire l'altro programma sulla stessa macchina. Aggiungere questo guasto a `faults.py`.

### M1. MEDIO (porta). Una pausa dell'host fa dire "parole perse" su una scheda sana
**Dove:** `src/cl.c` r. 81-87. Si legge il contatore, **poi** si guarda l'orologio. Se il processo resta fermo più di 100 ms fra le due cose, è errore anche se le parole intanto sono arrivate.

**Contratto:** `PIANO.md` §4.6: scaduto il tempo si fa ancora un giro prima dell'errore, perché può essere stato fermo l'host. `run.c` lo fa (`late`), qui no.

**Prova** (`misc.py`): le parole arrivano poco dopo la prima lettura del contatore, poi l'host sta fermo 200 ms.

    RESTORE, a pause of 200 ms, card well -> 7: writing to the machine:
    FPGA 0 (slot 0): 16 words written to 0x240027, 0 have arrived

**Conseguenza:** un ripristino o un deposito buono diventa un errore, e bisogna ricaricare: lo stato è perso. Nel caricamento ci sono 3 tentativi, quindi pesa meno. Serve anche che il driver torni prima che le parole siano arrivate: il commento a r. 73 lo ammette, AWS non lo dice.

**Come si sistema:** scaduto il tempo, leggere il contatore ancora una volta prima dell'errore.

### B1. BASSO (porta). Il conto delle riletture può essere troppo basso senza dirlo
**Dove:** `src/cl.c` r. 165: una lettura tutta a uno vale "niente da contare". E a r. 191 un conto che fallisce prima di un reset si perde in silenzio.

**Contratto:** `SCAMBIO.md` §7: il contatore si scrive **sempre** accanto al risultato.

**Prova** (`misc.py`): `rereads: true 970 with one read timed out: 654`, codice 0.

**Come si sistema:** dire che il conto non è completo, oppure rileggere.

## Le quattro domande
1. **Valori sbagliati senza errore:** sì, C1. Con scheda morta o con una lettura scaduta: no.
2. **Blocchi, errori falsi, lotti o crediti persi:** un errore falso, M1. Nessun blocco e nessun lotto o credito perso o doppio.
3. **Banco fedele:** quasi. Gli mancano l'accesso scaduto uno alla volta (nasconde C1) e le parole del DMA che arrivano dopo il ritorno del driver (nasconde M1).
4. **Prove di chiusura:** quelle che ho provato con guasti miei vedono bene. La prova 3 non copre una delle cose che dice (A1).

I programmi usati sono in `/tmp/rev6-ext`: `lose.py`, `loadlose.py`, `misc.py`, `misc4.py`, `other.py`, `mut.py`; il banco cambiato è `cl.rev.cpp`.
