# G0 e U0: revisore esterno, giro 3 (21/12/2026)

Cosa ho rivisto: `lab/rtl-fpga/g0-u0/` al commit `7358a16a` (uguale a HEAD `09eae6da` per questa cartella:
`git diff --stat 7358a16a HEAD` vuoto), soprattutto `RISULTATI.md`, `risultati/`, `analisi.py`, `analisi.awk`,
`prove_rotte.sh`, `rifai.sh`, contro `docs/rtl-fpga/PIANO-v4.md` r. 453-475 e
`lab/rtl-fpga/testbench-clienti/velocita.py`. Binari e log di `/home/claude/g0u0-giro3` usati solo in lettura. Le mie
prove sono in `/tmp/rev3/`. Nessun file del repo è cambiato, tranne questo. Nessun commit.

## Esito: PULITO (0 CRITICO, 0 ALTO, 2 MEDIO, 3 BASSO)

Le affermazioni principali reggono. Ho trovato un controllo di `rifai.sh` che non si ferma in un caso (MEDIO 1) e
una forchetta del costo del banco che non tiene conto della corsa più recente (MEDIO 2). Nessuno dei due cambia la
conclusione (2,0-2,6× STIMATO).

## Risposte alle domande

### (a) I controlli si fermano quando qualcosa è sbagliato e non quando è tutto giusto: Sì, tranne un caso (MEDIO 1)

- **`analisi.py` e `analisi.awk`** (prove in `/tmp/rev3/`, su copie di `risultati/misure.csv`). Escono con 1 in tutti
  questi casi: una corsa non OK, un esito scritto `ok` (minuscolo), un carattere dell'impronta cambiato, impronta
  mancante (`nessuna`), cicli 621532, manca `gus-base`, manca `solo`, solo l'intestazione, file vuoto. Sul file vero
  escono con 0 e rifanno identici `risultati/analisi.txt` e `risultati/analisi_awk.txt` (`diff` vuoto).
- **`prove_rotte.sh`** (cartella `/tmp/rev3/pr` con link ai binari di giro3):
  - `rtl-base` buono passato come rotto: `NON VALIDA`, uscita 1;
  - `rtl-uvm17` buono passato come rotto: `NON VALIDA`, uscita 1;
  - variante che non esiste: `NON VALIDA` (uscita 127 del binario), uscita 1;
  - `rotto-base`: `fallisce come deve`, uscita 0;
  - `rotto-base rtl-base rotto-base`: uscita 1.
  In `rifai.sh` (`set -e`) questa uscita 1 ferma tutto.
- **Confronto delle liste di U0 in `rifai.sh`: si ferma solo per metà (MEDIO 1, sotto).**
- Il caso "tutto giusto": `/home/claude/g0u0-giro3.log` finisce con `FINE 0`. Tolte le righe di costruzione, è uguale
  a `risultati/rifai.txt` (`diff`). Le liste di U0 di giro3 sono davvero uguali (`cmp` orig/rtl/gus: uguali, 9 e 10
  righe). Sono anche uguali a `risultati/u0_liste.txt`.

### (b) I numeri escono da file o programmi, con l'etichetta giusta: Sì per le tabelle, con due eccezioni (MEDIO 2, BASSO 2)

- Le tabelle G0 (µs/ciclo, min-max, B, G, quote, velocità RT 0/2/10, con G) sono uguali a `risultati/analisi.txt`. Gli
  "altri conti" sono uguali anche loro: scarti 1,2-5,7%, 59 volte, 2,03-2,60, 2,34-2,60, 13-32%, 2,14-2,99, 8,58-11,97,
  16,35 µs → 2,37, 2,58 e 2,50, 2,01-2,52.
- Le righe "stima di prima" (2,14/2,08/1,85 e 1,50/1,48/1,40) le dà `velocita.py`, che ho lanciato. La formula di
  `analisi.py` è la stessa: `rel(1, B, rt)`, quota s = B/(T_VER+B), banco = s/(1−s)·T_VER.
- Prove rotte (5 e 1 `UVM_ERROR`, impronte `7b7be821…` e `cc24953d…`) = `risultati/prove_rotte.txt`.
- U0:
  - 9/10 confronti, uscita 1 dei rotti = `risultati/u0.txt`;
  - `Null pointer dereferenced` in `sig_scoreboard.svh:24` = log di giro3;
  - `size()` r. 93-95 e `used()` r. 102-104 = `uvm_tlm_fifos.svh` di uvm-core `78c06547`.
- P1: 7 funzioni `fnxm_*` e 5 simboli nel controllo negativo = `risultati/p1_nm*.txt`.
- Macchina (4 core Xeon 2,30 GHz, 15 GB): `nproc`, `lscpu`, `free`.
- Etichette: B e G sono MISURATI; quota e velocità su lr10 sono STIMATE; T_VER è RIPORTATO; T_NOI e RT sono STIMATI.
  Tutte corrette.

### (c) La conclusione non dice più dei dati: Sì nella sostanza; la forchetta in µs è stretta (MEDIO 2)

- "2,0-2,6× STIMATO" regge in tutte e quattro le corse complete (2,00-2,61 nella più recente).
- "Non confrontabile con la stima di prima" è scritto con cautela: "non dice che la stima di prima era sbagliata".
- "Bit per bit e ciclo per ciclo sulle 6 uscite" è **vero**. L'ho rifatto (BASSO 1): `/tmp/rev3/traccia/tb_tr.sv`
  mescola tutti i bit delle 6 uscite a ogni ciclo, reset compreso. Chip e guscio danno `95af829001beb99e` tutti e due.
  Controllo negativo: con `GUSCIO_SOTTILE` la corsa si ferma.

## Rilievi

### MEDIO 1: in `rifai.sh`, se la lista dell'esempio originale è diversa da quella del registro in Verilator, lo script non si ferma e scrive "liste uguali"

`rifai.sh` r. 45: `cmp orig rtl && cmp rtl gus`. Con `set -e`, bash non esce se fallisce un comando di una lista `&&`
che non è l'ultimo. Quindi:
- se è diverso solo `orig` contro `rtl`, la riga dopo stampa `UVM 17: liste uguali fra orig, rtl e gus`;
- se è diverso `rtl` contro `gus` (l'ultimo comando), lo script si ferma.

Prova (`/tmp/rev3/frammento.sh`: le righe 43-47 di `rifai.sh` copiate tali e quali, sui log U0 di giro3, con una
riga "Sent length" tolta dal log `orig-17`):

```
cmp: EOF on /tmp/rev3/lav/liste-orig-17.txt after byte 304, line 8
UVM 17: liste uguali fra orig, rtl e gus (9 confronti)
UVM 20: liste uguali fra orig, rtl e gus (10 confronti)
rifai continua: P0, P1...
uscita 0
```

Il confronto più importante, registro in Verilator contro registro dietro il guscio, si ferma. Il risultato scritto è
giusto: nella corsa vera le tre liste sono uguali, l'ho controllato io con `cmp`. Ma `RISULTATI.md` dice che
`rifai.sh` confronta le tre varianti, e il controllo fra esempio originale e registro non ferma niente.

Correzione: `cmp a b; cmp b c` (due righe separate), oppure `cmp a b && cmp b c || exit 1`.

### MEDIO 2: la forchetta "9-12,6 µs MISURATO" viene da una sola corsa; la più recente (questo commit) dà 8,78-12,91, e `RISULTATI.md` si contraddice sul numero di corse

- r. 18-19: "9,0-10,4 … 11,3-12,6 µs … **tre** corse complete in tre cartelle diverse danno 8,99-12,63 µs di media".
- r. 123-125: "**Quattro** corse complete …". La quarta (`risultati/rifai.txt`, codice di questo commit) dà con
  `analisi.py`: `B da 8.78 a 12.91 us`.
- r. 38 e r. 217 (conclusione e proposta per il piano): "9-12,6 µs per ciclo".

Le medie di B nelle quattro corse vanno da 8,78 a 12,91 µs (min e max di `analisi.py` in `storico/` e
`rifai.txt`). Quindi:
- la frase "tre corse … 8,99-12,63" è vecchia;
- la forchetta della conclusione non comprende la corsa più recente.

Inoltre "8,78-13,10" (r. 124) mescola due programmi: 8,78 è la media più bassa di `analisi.py`, 13,10 è la mediana
più alta di `analisi.awk` (`B 13.103`; la media di `analisi.py` è 12,907). Le altre tre corse della stessa frase sono
medie di `analisi.py`.

Effetto sulla conclusione: nessuno sulla velocità (2,00-2,61 → "2,0-2,6×" resta giusto). Cambia la forchetta in µs, di
circa 0,2-0,3 µs per lato.

Correzione: scrivere "8,8-12,9 µs (medie, quattro corse)", oppure dire che 9-12,6 è la corsa delle tabelle. Togliere
"tre corse" e mettere 12,91 al posto di 13,10.

### BASSO 1: la prova "bit per bit, ciclo per ciclo, sulle 6 uscite" non è in nessun file del repo

L'impronta controllata dai programmi (`pico_pkg.sv`, `tb_base.sv`, `solo_motore.cpp`) mescola:
- `trap` e `mem_valid` a ogni ciclo;
- `mem_addr`, `mem_wstrb` e i byte scritti di `mem_wdata` solo nei cicli di accesso.

Non mescola mai `mem_instr`, che il monitor legge (`t.instr = vif.cb.mem_instr`). "Come è fatto" lo descrive bene. La
"Risposta in breve" e la prima voce ("tutti i bit delle uscite che il banco legge, a ogni ciclo") dicono di più di
quello che i programmi salvati controllano.

La frase è vera: la mia traccia completa (sopra) è uguale fra chip e guscio. Ma è vera per una prova dei revisori, non
per un file di `risultati/`. Correzione: aggiungere la traccia completa ai banchi o a `rifai.sh`, oppure scrivere "sui
bit che il banco usa".

### BASSO 2: alcuni numeri non escono da un programma salvato

- "Il modo 2 dà 1,3-1,4 µs in più" (12,577−11,312 = 1,265; 10,441−9,015 = 1,426: giusto, ma fatto a mano).
- "La differenza più grande fra i due è 0,17 µs" (12,749−12,577 = 0,172: giusto, a mano).
- "153.693 accessi": in `risultati/` c'è solo nelle righe dei gusci rotti (`sottile`) di `prove_rotte.txt`. Le corse
  buone non sono salvate. Il numero è giusto: la mia corsa di `rtl-base` dà `accessi 153693`.
- "Circa 53 minuti, 11:55-12:48 UTC": non c'è in nessun file (l'ora di `p0_slang.txt` è 12:48).

Il giro 2 dice che "ora li stampa `analisi.py`": vale per gli altri conti, non per questi.

### BASSO 3: "la stima di prima supponeva il 20-50%, cioè un banco di un SoC": la fonte non dice SoC

`velocita.py` e `STIMA.md` §2 r. 143 dicono:
- 20% = "esempio di van der Schoot e Yehia (DVCon): con l'80% del tempo nel chip e il 20% nel banco anche un emulatore
  infinitamente veloce non supera 5×";
- il 50% non ha fonte.

Nessuno dei due file dice che il 20-50% è il costo di un banco di un SoC. Era una quota supposta per il banco di lr10.
La conclusione "non è lo stesso banco, quindi non dice che la stima di prima era sbagliata" resta giusta. Ma
"cioè un banco di un SoC" dà alla stima di prima una base che non aveva. Correzione: "supponeva il 20-50%, una quota
presa da un esempio (DVCon), non misurata su un banco".

## Cosa ho lasciato fuori da questa revisione, e perché

- **Le misure dei tempi.** Non le ho rifatte. La corsa completa di questo commit c'è già (`/home/claude/g0u0-giro3`) e
  l'ho confrontata con `risultati/rifai.txt`. Con 4 core e un solo processo pesante alla volta, un'altra corsa
  completa non avrebbe cambiato nessun rilievo.
- **La costruzione da zero** (download, `prepara_pico.py`). Non l'ho rifatta: l'ha fatta giro3 con questo codice e il
  suo log finisce con `FINE 0`.
- **La fonte DVCon.** Non l'ho aperta. BASSO 3 riguarda solo quello che dicono i file del repo, non il contenuto della
  fonte.
- **La stima di 11-15 h.** Non l'ho controllata: è nel primo messaggio del thread, che io non ho.
