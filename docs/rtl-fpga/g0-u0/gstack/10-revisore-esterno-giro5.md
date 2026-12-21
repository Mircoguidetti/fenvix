# G0 e U0: revisore esterno, giro 5 (21/12/2026)

Cosa ho rivisto: `lab/rtl-fpga/g0-u0/` al commit `3da2abec` (HEAD `0152c4d3` è solo un merge; `git status` della
cartella pulito), soprattutto `RISULTATI.md`, `risultati/`, `traccia.sh`, `guscio/guscio_pico.cpp`, `costruisci.sh`,
`rifai.sh`, `uvm-pico/pico_pkg.sv`, `uvm-pico/tb_traccia.sv`, `analisi.py`, `analisi.awk`, `misura.sh`, contro
`docs/rtl-fpga/PIANO-v4.md` r. 453-475 (e r. 391) e `lab/rtl-fpga/testbench-clienti/velocita.py`. Ho usato in sola
lettura i binari di `/home/claude/g0u0-giro4`, collegati con link simbolici da cartelle mie sotto `/tmp`. Ho cancellato
quelle cartelle alla fine. Nessun file del repo è cambiato, tranne questo. Nessun commit.

## Esito: PULITO (0 CRITICO, 0 ALTO, 0 MEDIO, 1 BASSO)

Sì, i file dimostrano quello che dice `RISULTATI.md`. C'è una sola eccezione: una frase che descrive l'impronta del
banco UVM dice più di quello che l'impronta controlla (BASSO 1). La conclusione non cambia, perché quel bit lo copre la
traccia completa.

## (a) Ogni numero esce da un file o da un programma, con l'etichetta giusta: Sì

- Ho rilanciato `python3 -I analisi.py risultati/misure.csv` e `awk -F, -f analisi.awk risultati/misure.csv`. Danno
  file **identici** a `risultati/analisi.txt` e a `risultati/analisi_awk.txt` (`diff` vuoto).
- Ho confrontato tutte le righe delle tabelle G0 (medie, min-max, B nei due modi, G, quote, velocità a RT 0/2/10 con e
  senza G) con `analisi.txt`. Sono tutte uguali. Ho rifatto a mano due righe con la formula di `velocita.py`:
  (107,87+9,015)/(35,97+9,015) = 2,60 e (107,87+12,577)/(35,97+12,577+10) = 2,06. Uguali.
- Le righe "stima di prima" (20%: 2,14/2,08/1,85; 50%: 1,50/1,48/1,40) sono quelle che stampa `velocita.py` oggi.
  "1,4-2,1×" è la stessa forchetta. "20% DVCon, 50% senza fonte" corrisponde a `docs/rtl-fpga/testbench-clienti/STIMA.md`
  r. 143-144 (il 50% non ha una fonte).
- Le cinque forchette di B: 8,99-12,40 (`storico/analisi-prima-corsa.txt`), 9,07-12,63 (`storico/rifai-ae5fe100.txt`),
  9,02-12,58 (`analisi.txt`), 8,78-12,91 (`storico/rifai-7358a16a.txt`) e 9,18-12,61 (`rifai.txt`, con velocità 2,02-2,59
  e 2,01-2,52 con i modi mischiati). Il loro insieme dà 8,78-12,91. Giusto.
- "2,1-3 volte" e "8,6-12 volte", "16,4 µs → 2,37", "2,58 / 2,50 col banco semplice dentro B", "59 volte" e "1,2-5,7%"
  si trovano tutti in `analisi.txt`. "153.693 accessi" è in `riassunti.txt`. "621.533 cicli, ok, 3331305460" è in
  `fase1/risultati/picorv32-fine-firmware.txt` r. 4 e 8.
- Ho controllato le fonti citate. `uvm_tlm_fifos.svh`: `size()` alle r. 93-95 restituisce `m_size`, `used()` alle
  r. 102-104 restituisce `m.num()`. `p1_nm.txt` contiene 7 `fnxm_*`. `p1_nm_negativo.txt` ha 5 righe Verilator. L'ultimo
  tag di Verilator è ancora v5.054: l'ho rifatto oggi con `git ls-remote --tags`. I commit fissati di
  `installa.sh` r. 48 e 54 sono `bbb60a40` e `ef203c2b`.
- Etichette: B è MISURATO, T_VER è RIPORTATO, T_NOI e RT sono STIMATI, quota e velocità su lr10 sono STIMATE. È
  coerente con `velocita.py` e con `analisi.py`.
- Le uniche cifre che non escono da un file sono 11:55, 12:48:13, "53 minuti" e "11-15 h". `RISULTATI.md` lo dice
  già ("l'orario d'inizio non è in un file del repo"), e il giro 3 l'aveva già notato. Non lo conto come rilievo nuovo.

## (b) `traccia.sh` passa quando chip e guscio sono uguali e si ferma quando un guscio sbagliato non viene preso: Sì

Ho preparato una cartella mia per ogni caso, con link ai binari `obj-*-traccia` di `g0u0-giro4`, scambiati apposta.
Ogni volta ho lanciato `bash traccia.sh` del repo:

| Caso | Cosa ho messo al posto di cosa | Uscita di `traccia.sh` |
|---|---|---|
| normale | niente | **0** (`05a0b1b32028b015` = `05a0b1b32028b015`; `sottile` ERRORE; `istr` OK con `b642092267ecad95`), uguale a `risultati/traccia.txt` |
| guscio sbagliato al posto del guscio buono | `istr-traccia` come `gus-traccia` | **1** (`tutto` del guscio ≠ chip) |
| `istr` non preso | `gus-traccia` come `istr-traccia` | **1** (`tutto` di istr = chip) |
| `sottile` non preso | `gus-traccia` come `sottile-traccia` | **1** (uscita 0) |
| `istr` preso dal banco invece che dalla traccia | `sottile-traccia` come `istr-traccia` | **1** (uscita 1, niente "G0 base: OK") |
| `istr` mancante | nessun binario | **1** (uscita 127) |

`rifai.sh` (con `set -euo pipefail`) lancia `traccia.sh` da solo su una riga, quindi un'uscita 1 lo ferma. Il binario
`obj-istr-traccia` di `g0u0-giro4` è stato costruito con `-DGUSCIO_ISTR`: c'è in `Vtb.mk`. `obj-gus-traccia` non ha
nessuna `GUSCIO_*`. Fra `6fbc8165` e `3da2abec`, `guscio_pico.cpp` cambia solo con l'aggiunta del ramo `GUSCIO_ISTR`,
quindi il binario `gus-traccia` della quinta corsa è ancora quello del codice di oggi. Che `rifai.txt` non abbia la riga
`istr-traccia` è già scritto in `RISULTATI.md`.

## (c) La conclusione non dice più di quello che i dati mostrano: Sì

- Che B sia MISURATO è giusto: la differenza di tempo fra banco UVM e banco semplice, in due modi, su 35 corse
  valide. `misura.sh` dà OK solo con uscita 0 e `UVM_ERROR : 0` / `UVM_FATAL : 0`, e `analisi.py` si ferma se una
  corsa non è OK.
- 2,0-2,6× è il minimo e il massimo di tutte le combinazioni (2 UVM × 2 modi × con e senza G × RT 0/2/10): r. 61-66 di
  `analisi.py`. È etichettato STIMATO. Il testo dice che B viene da un banco piccolo (un agente, PicoRV32, un thread,
  questa macchina) e che T_VER viene da un'altra macchina.
- "Non confrontabile con la stima di prima" è giusto. Il 20% e il 50% sono ipotesi su un altro banco, e il testo non
  dice che la stima di prima fosse sbagliata. Dice solo quante volte più caro dovrebbe essere il banco per arrivarci.
- I limiti sono scritti: banco di un SoC e più agenti non misurati, Verilator multithread per il banco no, X no, più
  clock no, uscite combinatorie no, FPGA no.

## Rilievi

### BASSO 1: l'impronta del banco UVM non copre "tutti i bit che il banco legge": `mem_instr` resta fuori

**Dove:** `RISULTATI.md` r. 11-12 ("la stessa **impronta** di tutti i bit delle uscite che il banco legge, a ogni
ciclo") e r. 76-78. Le stesse parole sono nel commento di `uvm-pico/pico_pkg.sv` r. 5-6.

**Prova dal codice:** a ogni accesso il monitor UVM legge `mem_instr` e lo mette nella transazione
(`pico_pkg.sv` r. 128, `t.instr = vif.cb.mem_instr;`). L'impronta però mescola solo `trap`, `mem_valid`, `mem_addr`,
`mem_wstrb` e `mem_wdata` mascherato (r. 115 e 125). Lo scoreboard non usa `t.instr` (r. 163-170), e il test controlla
solo testo, fine, cicli e impronta (r. 216-220).

**Prova con una corsa:** ho copiato la cartella in `/tmp` e aggiunto un guscio che inverte `mem_instr` **nei cicli con
richiesta** (`if (u.valid) v.instr ^= 1;`, il contrario di `istr`). L'ho costruito con lo stesso `costruisci.sh`
(varianti `istrv-uvm17` e `istrv-traccia`) e l'ho lanciato:

```
istrv-uvm17 uscita 0
[G0] cicli 621533, accessi 153693, scritture 11075, testo "ok\n", fine 3331305460, impronta 68aff4b0567ced7e
UVM_ERROR :    0
istrv-traccia uscita 0
G0 base: OK
G0 traccia: tutto 520f5ae30a1ee389      (chip: 05a0b1b32028b015)
```

Quindi un guscio che sbaglia un bit letto dal monitor UVM in 153.693 cicli passa il banco UVM con la stessa impronta.

**Perché solo BASSO:** la traccia completa (`traccia.sh`, `tb_traccia.sv`) mescola `mem_instr` in tutti i cicli e
prende questo guscio (`520f…` ≠ `05a0…`). La frase "bit per bit e ciclo per ciclo sulle 6 uscite" della risposta in
breve resta vera, e il guscio vero dà la stessa traccia del chip. Sbagliata è solo la descrizione di cosa copre
l'impronta del banco UVM.

**Come si sistema (proposta):** si può scrivere "tutti i bit che il banco usa per rispondere (quelli di
`banco_pico.usate()`); `mem_instr` lo copia il monitor ma non lo controlla nessuno: lo copre la traccia completa".
Oppure si può aggiungere `mem_instr` all'impronta UVM nei cicli di accesso. Questo però cambia l'impronta attesa e va
rifatto.

### Note (non sono rilievi)

- La tabella "Revisioni" ha le righe dei giri 1-3. Il giro 4 c'è solo nel testo sotto, con i conteggi giusti (li ho
  controllati in `07-review-giro4.md` r. 17-19 e `08-revisore-esterno-giro4.md` r. 10).
- Il commento in cima a `costruisci.sh` elenca `{rtl,gus,rotto,sottile}-{base,uvm17,uvm20}` e non nomina `-traccia` e
  `istr`, che però il `case` accetta.

## Conteggi

| Voto | Numero |
|---|---|
| CRITICO | 0 |
| ALTO | 0 |
| MEDIO | 0 |
| BASSO | 1 (l'impronta UVM non copre `mem_instr`, che il monitor legge) |

Esito: **PULITO**.
