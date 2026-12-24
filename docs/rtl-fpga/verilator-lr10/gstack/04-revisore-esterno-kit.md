# Revisore esterno del kit "Verilator su lr10" (24/12/2026)

**0 CRITICO, 0 ALTO, 1 MEDIO, 5 BASSO.**

Risposta breve:
- **(a) Numero giusto:** sì, con un buco. Se il tempo taglia qualche numero di thread, la riga finale dice lo stesso "non manca niente" (rilievo 1).
- **(b) Soldi:** non ho trovato un modo per superare il tetto dichiarato o lasciare la macchina accesa.
- **(c) Primo colpo sul server:** non ho trovato errori provati. Pacchetti veri, freni veri e compilazione di Verilator su quella macchina si vedono solo lì, come scrive il kit stesso.
- **(d) Piano:** il kit lo segue. Le frasi non esatte sono piccole (rilievi 2 e 5).

## Rilievi provati
| # | Voto | Dove | Prova | Correzione proposta |
| --- | --- | --- | --- | --- |
| 1 | **MEDIO** | `choose.py:56-57`, `choose.awk:42-44`; ordine in `bench.sh:125` (`threads`) | **"MISSING\|nothing" anche quando mancano numeri di thread.** `bench.sh` con gli strumenti finti, 5 numeri di thread, compilazione fermata dal tempo prima dell'ultimo (il 20, il più veloce): esce `NUMBER\|13.1300 kHz\|full-pgo\|24` e `MISSING\|nothing`. Con tutti compilati: `13.6500 kHz\|full-pgo\|20`. Il 5,5× passa da 75,08 a 72,22 kHz, a nostro favore. `scan` salta il modello mancante senza dirlo. Sul server resta solo la riga `ERROR\|time\|stage build stopped`, che non dice quali thread mancano. Su c8a l'ultimo della lista, quindi il primo a saltare, è il 64, cioè tutti i core veri. **Perché non ALTO:** una riga di errore c'è, e non ho provato che il tempo finisca davvero (l'ora limite della compilazione è il minuto 125) | Dare a `choose` l'elenco dei thread previsti. Per ogni thread senza una corsa giusta nel giro largo scrivere `MISSING\|threads 20 64\|the number is "at least"`. Lo stesso se un finalista non ha le sue 3 corse. Su c8a mettere il 64 fra i primi |
| 2 | BASSO | `bench.sh:90` (`run`), PIANO §2 "Fissato" | **Su c8a con 64 thread "fissato" e "automatico" sono la stessa cosa.** `numactl` con tutte le CPU non restringe niente. Qui, su 4 CPU: `taskset -c 0-3 ./h` → `hw 4 avail 4`; con `-c 0,1` → `hw 4 avail 2`. Verilator lascia stare i thread solo se `avail < hw` (`verilated_threads.cpp`, `numaAssign`), quindi con 64 su 64 li sistema lui in tutti e due i casi. Effetto: due dei 4 posti in finale possono andare alla stessa configurazione. Il numero non diventa sbagliato | Con `fissato` aggiungere `VERILATOR_NUMA_STRATEGY=none`, oppure fare il 64 una volta sola e scriverlo nel piano |
| 3 | BASSO | `bench.sh:134` (`scan`) | **Errore falso.** Se l'ultimo numero di thread non è compilato, `scan` finisce tutte le sue corse ma scrive `FNX\|ERROR\|stage\|scan stopped` (visto nella prova del rilievo 1). La funzione restituisce 1 per colpa dell'ultimo `[ -x ... ] &&` | `return 0` in fondo a `scan` e, per ogni modello mancante, una riga che dice quale |
| 4 | BASSO | `bench.sh:32` (`LINES`) | **`LINES` è una variabile di bash** (righe del terminale). In un terminale vero di 40 righe, `bash bench.sh prepare build` ha scritto i risultati in un file chiamato `40` nella cartella corrente, e `lines.txt` non esiste. **Sul server non succede:** lì gli errori vanno in un file e non c'è terminale. Riguarda solo l'uso a mano | Cambiare nome, per esempio `FNX_LINES`, in `bench.sh` e `on_machine.sh` |
| 5 | BASSO | PIANO, "Verificato qui", §4 e §7 | **Due numeri non esatti.** "7,2 GB" sono 7.181 MiB, cioè 7,53 GB (Verilator divide per 1.024): 8 preparazioni fanno 60 GB, non 58. "47 corse" vale per c7i e c8i; su c8a, col 64, sono 49 (18+12+12+5+2). Non cambia nessuna decisione | Correggere i due numeri |
| 6 | BASSO | `launch.sh:25` | Il commento nomina `test_fake_aws.sh`; il file è `test_fake_aws.py` | Correggere il nome |

## Controllato, senza rilievi
- **Prove del kit, rifatte da me:** `test_bench.sh`, `test_choose.py`, `test_fake_aws.py`, `test_machine.sh` (tutti i 7 casi): passano.
- **Costo:** i due modi danno le stesse righe, e la tabella del §4 torna. I tre prezzi sono quelli del listino pubblico di AWS del 24/12 (2,856, 3,44864 e 2,99872 $ l'ora).
- **Immagine:** `ami-0bc61800db4b2b4d5` è nell'elenco di Canonical: us-east-1, 24.04, amd64, 20261218.
- **Commit:** Verilator `bbb60a40` è il tag v5.054 e si scarica per commit come fa il kit; Parendi `46cb8a77` è la punta del suo ramo.
- **Freni (letti, mai eseguiti):** spegnimento a 330 minuti, spegnimento forzato, allarme da 66 punti di 5 minuti (sotto il limite di un giorno), macchina e disco che si cancellano. Se l'allarme non si crea, la macchina viene terminata.
- **Altra macchina accesa:** il filtro sul tag `fnx-prova` vede anche le sintesi, che usano lo stesso tag.
- **Confronto con Parendi:** stesse opzioni, stesso programma, stesso conto dei cicli del suo `VHarness.cpp`. Le opzioni "guida" sono quelle di `simulating.rst`.
- **Impronte e ciclo di lr10:** uguali a `corsa-s8192.txt`.
- **"26 giri di revisione" di `core-v4-shell`:** confermati, `core-v4/PIANO-sintesi-v4.md` r. 244.
- **Regola di scelta:** le 5 corse finali sono nuove, le corse sbagliate eliminano il programma, i due modi rispondono uguale.
- **Memoria:** qui un clang su lr10 arriva a 0,80 GB. 64 insieme più 8 Verilator fanno circa 112 GB su 128 GiB (STIMATO): ci sta, con poco margine.

## Non verificato
- **I numeri dell'articolo di Parendi:** arxiv.org è bloccato da questa rete (403).
- **La velocità e la durata vere, i pacchetti veri:** li dice solo il server.
- **I profili sul 3×3 vero (§6.2):** la prova non era ancora finita mentre guardavo.
- **Un possibile inciampo di apt, non provato, quindi senza voto:** `DPkg::Lock::Timeout` non copre il blocco delle liste usato da `apt-get update` (sorgente di apt, `acquire.cc` e `fileutl.cc`: prova una volta sola). Il kit ferma i timer di apt ma non `apt-daily.service`, se è già partito. In quel caso la preparazione fallirebbe, e la macchina resterebbe accesa fino alla raccolta, sempre sotto il tetto. Riprovare `apt-get update` 5 volte a distanza di 30 secondi non costa niente.

PULITO
