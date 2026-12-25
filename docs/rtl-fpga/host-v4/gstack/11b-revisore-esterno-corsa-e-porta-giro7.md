**Corsa: 0 CRITICO, 0 ALTO, 0 MEDIO, 0 BASSO. Porta: 0 CRITICO, 0 ALTO, 0 MEDIO, 0 BASSO. PULITO**

Commit guardato: 3de2eb68. "Corsa" = caricatore, run, backend, places. "Porta" = cl.c, aws.c e le loro prove.

## Cosa ha verificato / cosa NON ha verificato

### Verificato leggendo
- Tutto il C di `src/`, le prove principali, il circuito dietro i registri e lo scambio (`core-v4`, `core-v4-shell`, `exchange-shell`). Non ho trovato controesempi: nessun valore sbagliato senza errore, nessun falso errore su una macchina sana, nessun lotto o credito perso o doppio, nessun blocco, nessuna memoria toccata per sbaglio.
- La correzione `uint64_t nothing = 0` in `cl.c` ha un motivo vero: il sorgente del driver XDMA (`cdev_sgdma.c`, righe 323 e 336) chiede le pagine in scrittura e risponde `-EFAULT` se non le ottiene. Una costante in sola lettura quindi fallirebbe.

### Verificato con prove (semi e casi miei)
| Prova | Esito |
|---|---|
| `make` | nessun avviso |
| `map.py`, gruppi start, number, runs, clock, cl, rereads | giusto; clock perso a metà DMA: errore 8 volte su 8 in lettura e 8 su 8 in scrittura |
| `map.py --change` su V4_R_RUN, V4_CL_CLOCK, V4_CL_NO_CLOCK, V4_HOST, V4_QUEUE_MARGIN | 10 numeri cambiati, 10 visti |
| `faults.py`, i 4 guasti cambiati | 4 visti su 4, per il motivo giusto; senza guasto tutto giusto |
| `faults.py --only opening third late bell` | 7 visti su 7 |
| `cl.py`: 24 sequenze, più 20 con accessi persi, più 10 con clock perso | giusto |
| `cl.py --openings 45 --first 13 --fpgas 3` | giusto: 47 punti, 33 senza errore e 14 con errore |
| `reset.py`, 6 casi | giusto |
| `runs.py`, 700 sequenze; altre 60 con ASan/UBSan | giusto |
| `loader.py` con ASan/UBSan (2500 immagini rotte) | giusto, 88 controlli scattati su 88 |
| Coda da 256 posti sul circuito, 3 semi | un programma che arriva a 256 è giusto; uno da 257 viene rifiutato |
| Corse che finiscono a 0xFFFFFFFF o ci passano, 2 FPGA, 4 semi | giusto |
| 400 blocchi vicino al contatore tutto a uno | 330 giusti, 70 errori; ogni errore aveva un accesso perso apposta o il contatore già tutto a uno (caso scritto nei documenti) |
| 8 FPGA sul circuito intero (le prove del repo arrivano a 3) | giusto, 3 semi, collegate e da sole |

### Guasti messi da me in una copia
- **Visti (4):** `held` non riletto; clock non guardato dopo una lettura lunga; parola in più non contata; numero di corsa assente dallo start.
- **Non visti (3), e non sono rilievi:**
  - Maschera non riletta: il gruppo `start` esclude apposta la maschera e lo dichiara. Leggendo `run.c`, una maschera persa porta a un errore o a un tempo scaduto, non a un valore sbagliato zitto. Questo punto viene dalla lettura, non da una prova dedicata.
  - "Clock perso" non detto: in questo circuito i bit "perso" e "aperto" si escludono, quindi il guasto non cambia niente.
  - Registro 0x34 che vale 0xBAADC1DF: in questo circuito non può succedere.

### NON verificato
- La FPGA F2 vera e la shell vera: tempi, ordine di letture e scritture, allineamento chiesto dal driver (`addr_align`). Servono macchina e spesa.
- Il circuito di E2 con un solo clock: il commit b1b6b9a1 non è nell'esportazione.
- Le prove a lunghezza piena, tutti i guasti e tutti i numeri cambiati: girano altrove, come da incarico.
- `FNXK_JITTER`, misure grandi (8x8 core con W = 16384), il circuito CL con ASan/UBSan: non provati.
- La seconda metà di `machines/model.cpp` e le ultime regole di `contratti/CL.md`: lette solo in parte.
- Due lanci miei fermati dal mio limite di tempo, senza esito: `cl.py --openings 23 --first 11` con tutti i programmi, e `cl.py --sequences 40 --first 7760000`. Non contano né a favore né contro.

## Rilievi
Nessun rilievo provato.

## Osservazioni (non sono rilievi)
- `github/run.txt` dice che la coda da 256 esce "half of the time". `sequence()` sceglie da `[*CONFS, *CONFS, SMALL][seed % 5]`, quindi 2 volte su 5. Cambia solo il commento.
- Una prova dedicata alla maschera persa chiuderebbe l'unico guasto non visto che cambia davvero qualcosa.

## Nota di servizio
Il mio primo lancio di `map.py` non aveva `HOST_V4_CL_BUILD`: le sue librerie sono andate in `/tmp/host-v4/cl`, fuori dalla cartella assegnata. Può aver aggiunto file, non ha cancellato niente. `make` ha creato `build/` dentro l'esportazione. Nessun file del progetto modificato.
