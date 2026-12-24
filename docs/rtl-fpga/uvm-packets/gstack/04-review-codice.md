# Pacchetti UVM: revisione del codice con gstack `review`, tutti gli specialisti (24/12/2026)

**Esito: 0 CRITICO, 1 ALTO, 2 MEDIO, 2 BASSO.** La logica fa quello che deve: in circa 25.000 errori provocati a caso dà gli stessi messaggi, nello stesso
ordine, e la stessa lista di operazioni del banco di oggi. L'alto non è nella logica: è lo script di confronto, che quando trova una differenza può stampare dati del chip nei log pubblici.

Revisione fatta sul commit 5a721764, `git diff 48655716` su `lab/rtl-fpga/uvm-packets/` e `.github/workflows/uvm-packets.yml`.

## Cosa ha verificato / cosa NON ha verificato
- **Letto per intero:** tutti i 36 file del cambiamento; `uvm-reference-bench/uvm/` e i suoi script; `PIANO.md`; `CONTROLLO-24-12-banco-uvm.md`; `CLAUDE.md`.
- **Fatto girare** (Verilator, 3×3 registrato, un processo alla volta, tranne due momenti in cui due miei giri si sono accavallati: le corse toccate le ho rifatte da sole):
  - 71 guasti mirati di `corrupt.py`, 8 agenti, oggi contro pacchetti: **70 uguali, 1 diverso** (`mem1`, misura 7, vedi M1);
  - un mio generatore più duro (`/tmp/rv/fuzz.py`): messaggi a caso su tutti i canali insieme, per centinaia di cicli.
    Sui bus: 12 corse con 8 agenti e 3 con 1 agente, **tutte uguali**. Sui core, e sui core insieme ai bus: 12 corse, 4 uguali fino alla fine e 8 uguali fino al primo `CAPACITY`
    (limite dichiarato: 8 `Probe` aperti), con 584-6.132 messaggi uguali prima di quel punto;
  - fermata per richiesta vecchia con altri messaggi in volo nel ciclo dopo: 8 corse, uguali;
  - risultato su mmio attorno al ciclo in cui scade una finestra, spostato di un ciclo alla volta: uguali, anche nel ciclo esatto
    (la memoria dà ancora l'errore, il core no, nei due banchi);
  - banco corretto (`fixed`) contro oggi: 5 corse a caso, uguali;
  - `analyze.py` e `analyze.sh` su un CSV inventato: stessi numeri, e la regola è quella scritta nella sezione 5 del piano;
  - `ports_test.sh` e `convert.sh` con 0 e 2 core: passano. `uvm_verdict.py` è identico all'originale.
- **Letto nei log di GitHub:** 3×3 (12 corse), 3×3 con i 7 guasti (28 corse) e 5×5 con 14, 22 e 24 agenti (9 corse): tutte `SAME`. Nei log dei guasti nessun dato del chip.
- **NON verificato:** lr10 e i guasti a caso su GitHub (ancora in corso); i 300 guasti a caso di `corrupt.py` in locale (ho usato i miei); la misura vera, che non c'è ancora;
  nessun banco UVM ricostruito. Il banco di oggi che ho usato (`v2/r3_today`) è costruito prima dell'ultima modifica di `pk_log.svh`: ho tenuto conto della differenza nel confronto.
- **Passi di gstack non fatti:** script di aiuto, telemetria, secondo modello (il revisore esterno è un lavoro a parte). Gate edits: none, i file sono tutti nuovi.

## ALTO
**A1. `compare.py` stampa dati del chip, e il file di GitHub Actions li pubblica.** `compare.py` r. 34 (`print('   ', x[i][:220] ...)`), poi `check_live.sh`, `corrupt.sh` e `cat "$HOME/result.txt"` nel workflow.
- In testa il file dice "Prints only counts and hashes". Il piano (sezione 5, punto 7) vuole nei log "solo impronte, conteggi e il numero della prima riga diversa".
- *Prova:* registro vero del guasto `t10`; ho tolto un errore `DATA` da uno dei due e ho lanciato `compare.py`:
  `ERROR uvm_test_top.env.sb DATA write to memory, cycle 60150, block 80014a00: <124 cifre esadecimali, tolte qui apposta>, last written`.
  Quelle cifre sono un blocco uscito dal chip. Il repository è pubblico (`private=false`), e lo stesso codice gira per lr10.
- Succede solo quando i due banchi sono diversi proprio su un errore di dati. Finora non è successo, ma un log pubblicato non si riprende.
- *Rimedio:* stampare numero del messaggio, tipo, componente e impronta del testo; mai il testo. In locale il testo si legge dai log.

## MEDIO
**M1. Richiesta a più parole con indirizzo non allineato: la memoria della logica risponde altro.** `rtl/pk_slave.sv`: tutti gli otto banchi usano la stessa riga `w_addr[16:6]` e il numero del banco
ricomincia da 0. Il banco di oggi fa `indirizzo + 8 × parola` e passa al blocco dopo (`slave_agent.svh`, `ram_sequence`).
- *Prova:* lettura da 64 byte a 80000100 spostata a 80000108 (patch `46041 14 32 80000108`). Stesso errore ai due banchi, allo stesso ciclo, poi
  `ANSWERS TO THE CHIP DIFFER at cycle 46066`. Con misura 7 (`46041 7 3 7`) lo stesso, al ciclo 46067; e `mem1` di `corrupt.py` differisce al ciclo 82193.
- Vale anche per le scritture. *Prova:* scrittura di 80002c80 spostata a 80002c88 (righe 56841-56848), poi una lettura **regolare** di 80002c80 (riga 56960):
  `ANSWERS TO THE CHIP DIFFER at cycle 56981`. L'ultima parola è finita all'inizio dello stesso blocco invece che nel blocco dopo.
- Il piano dichiara solo la misura 7, e solo per il pacchetto (8 parole e non 16), non per la risposta al chip.
- Non è un alto perché la richiesta è vietata e il primo errore è identico nei due banchi. Da lì in poi però un chip vero riceve dati diversi.
- **Le prove non lo vedono:** `mem2` cambia solo il bit 0 dell'indirizzo. Con un blocco pieno di zeri la stessa patch dà `SAME` (l'ho provata a 80014000).
- *Rimedio:* riga del banco `b` = `w_addr[16:6] + (b < w_addr[5:3])`, con il controllo di fine memoria; dichiarare la misura 7 anche per le risposte; in `corrupt.py` una patch con `| 8` su un blocco con dati diversi da zero.

**M2. Una prova che non è stata fatta può passare per buona.** Stessa causa in tre script: nessuno chiede che le corse siano arrivate in fondo.
- `compare.py`: due registri con la sola riga `UVM_FATAL … missing vif` e liste vuote danno `SAME: 1 messages, 1 errors or warnings, 0 operations`, uscita 0. Con un file di risposte di 1 ciclo contro 115.200:
  `SAME … 1 cycles of answers`, uscita 0.
- Workflow, ultima riga: basta un `| SAME` e nessun `DIFFER`. *Prova:* con un finto simulatore, su 3 semi 2 muoiono subito in tutti e due i banchi; `compare.py` non trova le liste, la riga resta vuota,
  `check_live.sh` scrive `same: 1  different: 0  of 3` e la condizione del workflow è verde.
- `corrupt.sh`: "same" è il numero di righe **senza** certe parole, non di righe con `SAME`. Una riga vuota conta come uguale: con il suo `grep`, `a | r3_packets  | x` e una riga `SAME` danno `same: 2`.
- *Rimedio:* `compare.py` vuole `END` e `CHECKS` in tutti e due i registri, almeno un'operazione, e file di risposte lunghi uguali a meno di pochi cicli, salvo corse chiuse dal limite di errori.
  Il workflow e `corrupt.sh` contano le righe `SAME` e le vogliono pari al totale; senza guasti vogliono anche `PASS` nei due banchi.

## BASSO
**B1. Mancano due casi che il piano chiede apposta.** Sezione 5, punto 4: "un risultato nello stesso ciclo in cui scade una finestra" e "risposta senza richiesta" nel ciclo di finestra o età.
`corrupt.py` non li costruisce: `grep` di `finished` e `result` non trova niente, e `t34_*` cambia solo la lunghezza della finestra. Il primo l'ho provato io ed è uguale; per il secondo ho solo 4 corse a caso
sui bus con finestre di 120 e 180 cicli, uguali. *Rimedio:* aggiungere le due patch, così restano fra le prove.

**B2. `analyze.py` non dice se la macchina era occupata.** `measure.sh` scrive il carico in ogni riga e `analyze.py` lo legge (`'load'`), ma non lo stampa e non lo controlla. *Prova:* CSV con carico 9,5 in tutte le righe:
esce "At least 2.45x … agents 1, 4, 8, 14, 22" senza un avviso. Il piano vuole la macchina ferma. *Rimedio:* stampare il carico più alto e rifiutare le ripetizioni sopra una soglia scritta prima.

## Sospetti, senza prova
- Il workflow stampa le righe `%Error` di Verilator tagliate a 160 caratteri: possono contenere nomi di segnali del chip.
- Il primo riempimento di attese e `a_ready` è fuori dall'orologio di U: circa un viaggio su 150 nelle corse lunghe.
- I contatori delle parole in un core sono a 16 bit, oggi a 32: servirebbero più di 65.536 parole di un messaggio rotto.
- `t10` risultava diverso nel file `v3/c8.txt`: è il banco di oggi costruito prima dell'ultima modifica di `pk_log.svh`, non un difetto. Prima dei risultati finali va ricostruito.
- I lavori `patches-*` su GitHub finiscono verdi anche con differenze: è scritto nel file, ma vanno letti a mano.

## Specialisti
| Passata | Esito |
| --- | --- |
| Correttezza della logica, ordine dei messaggi | M1 |
| Prove e casi limite | M2, B1 |
| Sicurezza e dati pubblici | A1 |
| Contratti degli script (uscite, conteggi) | M2 |
| Prestazioni e misura | B2; regole della sezione 5 rispettate |
| Manutenzione, trasversale | nessun altro rilievo |

Pre-Landing Review: 5 issues (1 alto, 2 medi, 2 bassi). Gate edits: none.

NON PULITO
