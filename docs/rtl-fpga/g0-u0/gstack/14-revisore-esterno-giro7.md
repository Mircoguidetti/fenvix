# G0 e U0: revisore esterno, giro 7 (21/12/2026)

**Cosa ho rivisto:** `git diff a1216b89 c94316a7 -- lab/rtl-fpga/g0-u0` (2 file: `RISULTATI.md` +13 −3,
`uvm-pico/pico_pkg.sv` +1 −1), contro il rilievo BASSO del giro 6 (`11-review-giro6.md`, `12-revisore-esterno-giro6.md`):
la frase "l'impronta copre i bit che il banco legge" restava in tre punti.

Fra `c94316a7` e `HEAD` la cartella non cambia (`git diff --stat` vuoto) e `git status` è pulito.

**Dove ho lavorato:** solo in `/tmp/rev7ext` (copia del codice, una cartella di prova con link ai file di
`/home/claude/g0u0-giro4`, letti e non toccati), cancellata alla fine. Nel repo ho scritto solo questo file, senza commit.
`/tmp/rev7` non è mia e non l'ho toccata.

## Esito: PULITO (0 CRITICO, 0 ALTO, 0 MEDIO, 1 BASSO)

Il rilievo del giro 6 è corretto in tutti e tre i punti. Le frasi nuove sono vere rispetto al codice e alle corse.
Resta un BASSO nuovo, solo di posizione: una nota del giro 5 ora sta sotto il giro 6 (rilievo 1).

## Il rilievo del giro 6 è corretto?

| Punto | Prima | Ora (`c94316a7`) | Esito |
|---|---|---|---|
| `RISULTATI.md` r. 173-174 (traccia completa) | "copre i bit che il banco legge" | "copre i bit che il banco usa per rispondere (`banco_pico.usate`, non `mem_instr`)" | corretto |
| `RISULTATI.md` r. 207 (U0) | "impronta di ogni bit letto, a ogni ciclo" | "impronta dei bit che il banco usa per rispondere, a ogni ciclo, più la traccia completa delle 6 uscite" | corretto |
| `pico_pkg.sv` r. 199-200 | "sbaglia anche un solo bit letto dal banco" | "sbaglia anche un solo bit usato dal banco per rispondere (non mem_instr), in un solo ciclo" | corretto |

**Altri punti con la stessa frase?** Nessuno.
- `grep -n -i "legg\|lett\|impronta"` su `RISULTATI.md` (`c94316a7`): le altre frasi con "legge" (r. 36, r. 74 "le 6
  uscite che il banco legge"; r. 176 "`mem_instr` … nei cicli senza richiesta, un bit che il banco non legge") sono vere.
  Il monitor legge `mem_instr` solo con una richiesta nuova (`pico_pkg.sv` r. 123-129), e `istr` lo sbaglia solo con
  `!u.valid` (`guscio_pico.cpp` r. 97).
- `git grep "impronta"` su tutta la cartella, fuori da `RISULTATI.md` e `risultati/`: nessun commento dice che
  l'impronta copre i bit letti. `traccia.sh` r. 4, `costruisci.sh` r. 7 e `guscio_pico.cpp` r. 94-95 dicono cose vere.
- `git grep` di "bit letto/letti dal banco" fuori dalla cartella: solo frasi di altri lavori (piano B, N4, FNX-IR),
  che non parlano di questa impronta.

## Le frasi nuove sono vere? Prove

- **`pico_pkg.sv` cambia solo il commento.** Tolti i commenti `//…` e le righe vuote, le versioni `a1216b89` e
  `c94316a7` sono identiche (`diff` vuoto). Il file nuovo compila e gira (corsa qui sotto, variante UVM 2017).
- **"bit usato dal banco per rispondere (come `banco_pico.usate`)".** `pico_pkg.sv` r. 116 mescola `trap` e
  `mem_valid` a ogni ciclo dopo il reset; r. 126 mescola `mem_addr`, `mem_wstrb` e `mem_wdata & mask` per una richiesta
  nuova. `fase1/banco/banco_pico.py` r. 25-36 (`usate`) dà proprio questi bit. `mem_instr` compare solo a r. 129
  (`t.instr = …`). Vero.
- **"un solo bit sbagliato in un solo ciclo la cambia".** FNV-1a: ogni passo (xor con un byte, poi moltiplicazione per
  un numero dispari modulo 2^64) è una biiezione dello stato. Un byte diverso dà uno stato diverso, e i passi dopo, con
  gli stessi byte, lo tengono diverso. Se l'errore cambia anche i cicli dopo, la sequenza cambia e una collisione resta
  possibile solo per caso (circa 2^-64). Vero nel senso del commento.
- **La prova nella nota del giro 6** (guscio che sbaglia `mem_instr` in ogni ciclo con richiesta: passa il banco UVM
  con l'impronta del chip, la traccia lo prende con `520f5ae30a1ee389` contro `05a0b1b32028b015`). Rifatta da me: copia
  del codice di `c94316a7`, una sola riga cambiata in `guscio/guscio_pico.cpp` r. 97 (`if (u.valid) v.instr ^= 1;`),
  `bash costruisci.sh lav istr-traccia istr-uvm17` (59 s), corse con `+FIRMWARE` e `+FNXM` di `g0u0-giro4`:

  ```
  uscita traccia 0
  G0 base: cicli 621533, accessi 153693, scritture 11075, testo "ok\n", fine 3331305460, impronta 68aff4b0567ced7e
  G0 base: OK
  G0 traccia: tutto 520f5ae30a1ee389
  uscita uvm17 0
  [G0] cicli 621533, accessi 153693, scritture 11075, testo "ok\n", fine 3331305460, impronta 68aff4b0567ced7e
  UVM_ERROR :    0
  ```
  Chip in Verilator (`g0u0-giro4/traccia-rtl-traccia.log`): `tutto 05a0b1b32028b015`. I numeri della nota sono giusti.
- **Riga 6 della tabella delle revisioni:** `11-review-giro6.md` dice PULITO 0/0/0/1, `12-revisore-esterno-giro6.md`
  dice PULITO 0/0/0/1; il commit `a1216b89` ha il messaggio "correzioni del giro 5". Giusta.
- **Nota del giro 5 cambiata** ("Frase corretta in cima e nel commento di `pico_pkg.sv` r. 5-7 (al giro 6 restavano
  altri tre punti)"): in `a1216b89` sono cambiati proprio `RISULTATI.md` r. 14-16 e `pico_pkg.sv` r. 5-7; tre punti è il
  conteggio dell'esterno del giro 6. Vera.
- **"Note dei revisori, non rilievi"** su `u0_rotti.txt` e `verilator_tag.txt`: sono le note di `11` e `12`. Vere.
- **Segreti nel diff:** ricerca di chiavi e token, niente.

## Rilievi

### 1. BASSO: la nota "commenti di `costruisci.sh` e `traccia.sh` aggiornati" ora sta sotto il giro 6, ma è del giro 5

**Cosa c'è scritto:** `RISULTATI.md` r. 314-322, sezione "Correzioni del giro 6 (solo testi e un commento; nessun codice
che misura cambiato)". L'ultima riga della sezione (r. 322) è "- Note: commenti di `costruisci.sh` e `traccia.sh`
aggiornati con le varianti `-traccia` e `istr`."

**Prova:**
- In `a1216b89` quella riga era l'ultima della sezione del giro 5 (`git show a1216b89:…/RISULTATI.md | tail -12`).
  Il diff l'ha lasciata in fondo e ha messo la sezione nuova del giro 6 prima di lei.
- I due commenti sono cambiati in `a1216b89` (`git diff 3da2abec a1216b89 -- costruisci.sh traccia.sh`: una riga `#`
  per file), non in `c94316a7` (`git diff --stat a1216b89 c94316a7 -- costruisci.sh traccia.sh`: vuoto).
- Quindi chi legge il giro 6 trova scritto che in questo giro sono cambiati due script, e la stessa sezione dice "solo
  testi e un commento".

**Perché BASSO:** nessun numero e nessuna conclusione cambia; è una nota di storia in posizione sbagliata.

**Come si sistema:** spostare la riga r. 322 in fondo alla sezione del giro 5 (dopo r. 312), oppure scrivere
"Note (giro 5): …".

## Note (non sono rilievi)

- La nota del giro 6 dice "Ora dice 'i bit che il banco usa per rispondere (`banco_pico.usate`, non `mem_instr`)'":
  con queste parole c'è solo r. 174; r. 207 e `pico_pkg.sv` dicono la stessa cosa con parole un po' diverse.
- "Prova dei due revisori": ha misurato solo il revisore gstack del giro 6. L'esterno del giro 6 ha citato la corsa del
  giro 5 (`10-revisore-esterno-giro5.md` r. 86-96, stessi numeri). La nota dice già chi ha misurato.

## Conteggi

| Voto | Numero |
|---|---|
| CRITICO | 0 |
| ALTO | 0 |
| MEDIO | 0 |
| BASSO | 1 (nota del giro 5 finita sotto il giro 6) |

**Esito: PULITO.**
