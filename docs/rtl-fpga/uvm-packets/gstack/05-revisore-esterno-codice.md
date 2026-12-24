# Revisore esterno sul codice dei pacchetti UVM (24/12/2026)

**Esito: PULITO. 0 CRITICO, 0 ALTO, 3 MEDIO, 2 BASSO.** Con messaggi regolari, e con quasi tutti quelli sbagliati, i due banchi dicono le stesse cose.
Le differenze trovate nascono solo **dopo** un primo errore che tutti e due i banchi hanno già dato uguale.

## Cosa ha verificato / cosa NON ha verificato
- **Verificato, leggendo:** tutti i file di `lab/rtl-fpga/uvm-packets/`, il workflow, il banco di riferimento, `PIANO.md` e il documento di controllo.
- **Verificato, con corse** (3×3 riletto da file, `v2/r3_today` contro `v3/r3_packets`; la logica di quest'ultimo è uguale a quella di oggi):
  - messaggi a caso su tutti i canali di tutti i core insieme, fino a 60.000 errori in una corsa, anche con età e finestre corte;
  - messaggi a caso sui bus della memoria e di mmio, con sorgenti riusate e `d_ready` a caso; risultati e fine del test in mezzo al traffico;
  - messaggi fino a 4.096 passaggi; errori fino all'ultimo ciclo prima e dopo la fine; `+MAX_CYCLES`, `+WINDOW`, `+MAX_OPEN` e `+DRAIN` di molti valori;
  - 1, 2, 3, 5 e 8 agenti. Uguali: messaggi, operazioni e risposte al chip, tranne i casi qui sotto e i `CAPACITY` già dichiarati.
- **Verificato, il conto:** `analyze.py` e `analyze.sh` danno gli stessi numeri su un file di misure inventato (5 numeri di agenti, 10 ripetizioni).
- **NON verificato:** il chip vero acceso, il 5×5 e lr10 (qui solo uscite rilette); la logica dentro la FPGA; le misure di tempo, che non ci sono ancora.
- `r3_today` è costruito prima dell'ultima modifica di `pk_log.svh`: scrive i dati anche nelle operazioni senza dati. Nel confronto li ho tolti. È la sola
  causa della differenza di `t10` in `v3/c8.txt`: non è un difetto del codice di adesso.

I file delle prove sono in `/tmp/rev` (`r.sh` = una prova, `gen*.py` = chi scrive i guasti).

## MEDIO
**M1. La memoria nuova risponde altri dati se la richiesta è storta o di misura 7** (`rtl/pk_slave.sv`: `bank`, `g_bank`, `row`).
Il riferimento va avanti di 8 byte per volta e passa al blocco dopo. La logica gira dentro lo stesso blocco da 64 byte. L'errore di protocollo è uguale nei due
banchi, ma poi il chip riceve dati diversi, e una scrittura storta finisce nel posto sbagliato e resta lì. `PIANO.md` dichiara solo che il *pacchetto* di misura 7
porta 8 parole; non parla della risposta, né degli indirizzi storti. `corrupt.py` non lo vede sugli indirizzi, perché `mem2` cambia solo il bit 0.

| Prova (8 agenti) | Riferimento | Pacchetti |
| --- | --- | --- |
| lettura, ciclo 30000, misura 6, indirizzo `80000008`: ultima parola, ciclo 30021 | `00140b13c15a8a93` | `020004b7f1402473` |
| scrittura, ciclo 30000, misura 6, `80010008`, 8ª parola `8888`: una lettura **regolare** più tardi, ciclo 64655 | `8888` | `d38170bf82b73ef0` |
| lettura, ciclo 30000, misura 7, `80000080` | parole 9-16 = blocco dopo | parole 9-16 = di nuovo lo stesso blocco (8 cicli diversi) |

`compare.py`: `ANSWERS TO THE CHIP DIFFER at cycle 30020`. Con il chip acceso, quella lettura regolare può dare errori `DATA` diversi (questo non l'ho visto: serve il chip acceso).
**Rimedio:** seguire l'indirizzo vero parola per parola, oppure dichiararlo nel piano come limite.

**M2. Il messaggio di una richiesta troppo vecchia sul bus può nominare un altro indirizzo** (`tb/pk_taps.sv`, `pk_slave.err[10]`).
L'indirizzo si legge da `head[o_slot[i]]`, ma quel posto può essere già stato dato a un'altra richiesta. Succede quando una sorgente riusata lascia aperta per
sempre una richiesta a cui la memoria ha già risposto.
- **Prova** (`leak.patch`, 8 agenti, `+MAX_OPEN=3000`): scrittura con sorgente 1; scrittura con sorgente 2 a `80010008` (ciclo 40301); lettura da 64 byte di
  nuovo con sorgente 1; risposte ferme fino a tutte e tre; poi 80 letture con sorgenti 5-8.
- Riferimento: `mem: request on channel A, address 80010008, open since cycle 40301`. Pacchetti: `... address 800121f0, open since cycle 40301`.
**Rimedio:** tenere l'indirizzo in un registro accanto a `since`, come fa già `pk_tile`.

**M3. `check_live.sh` dice "SAME", e il workflow diventa verde, anche se le corse sono fallite, uccise o non confrontate.**
Non guarda l'uscita dei due programmi, né che il chip buono finisca con 0 errori (prova 3 del documento di controllo). Il workflow vuole solo nessun `DIFFER` e almeno un `| SAME`.
- **Prova 1**, con un finto `Vtb` che scrive un `UVM_ERROR` e con 2 agenti viene ucciso (`exit 137`, `no end`), guasto 0:
  `same: 2  different: 0  of 2`, le quattro corse dicono `FAIL`, il passo del workflow esce con **0**.
- **Prova 2**, con 2 agenti i due banchi si fermano subito con lo stesso `UVM_FATAL`: `compare.py` muore perché manca la lista, la riga resta vuota,
  `same: 1  different: 0  of 2`, il passo esce ancora con **0**.
- Le righe `FAIL` restano scritte sotto, quindi chi legge lo vede; il verde da solo no. `corrupt.sh` invece è a posto: conta questi casi come `crashed`.
**Rimedio:** volere `exit 0` e una riga `[END]` in tutti e due; con guasto 0 volere `PASS`; nel workflow volere tante righe `SAME` quante corse.

## BASSO
**B1. Il contatore del canale A dei core ha 16 bit, quello del riferimento 32** (`a_beat` in `rtl/pk_tile.sv`). Dopo 65.536 passaggi dentro un messaggio che non
finisce mai, la logica ricomincia da capo. Prova (`wrap.patch`): uguali per 66.586 messaggi, poi al ciclo 66536 il riferimento dice `control changed inside a burst` e
i pacchetti `source 3 used again while open`. Servono 65.000 errori di fila; con il limite di serie la corsa si ferma a 50.

**B2. Il banco di oggi corretto non dà sempre le stesse liste con uscite guastate**, mentre il piano dice che deve (`uvm/pk_fixed_pkg.sv`, provato con `v2/f3`).
- Gli errori delle finestre arrivano in ritardo, quando il controllore si sveglia: `ag1`, `+WINDOW=1000`, stessi 10.434 messaggi ma in altro ordine dal numero 648.
- Se una finestra scade nel ciclo di "risposta senza richiesta", il conto è spostato di uno: `bz1`, riferimento `from cycle 112258 to 113258`, corretto `112257 to 113257`.
Non tocca la misura, che usa uscite buone. Basta scriverlo.

PULITO
