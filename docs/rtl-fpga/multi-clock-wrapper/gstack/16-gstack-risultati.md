# Revisione gstack `review` di RISULTATI.md (multi-clock-wrapper), commit ac167842
Letti: i 4 commit dopo 6772b6fe, il foglio dei risultati, il piano, il paragrafo 1 dell'incarico, i 15 fogli di revisione, i log in /tmp/fin, /tmp/finC, /tmp/finD.
Skill `review` seguita in modalità completa. Lo specialista unico (`cross-cutting`) e il passaggio avversario li ho fatti io: non potevo lanciare altre istanze, quindi non c'è una seconda opinione. Saltati registro, `git fetch` e strumenti gate di gstack: scrivono fuori dalla mia cartella.

## Rilievi: 0 CRITICI, 0 ALTI, 1 MEDIO, 4 BASSI

### 1. MEDIO: nei Limiti manca una fermata su un banco molto comune, `reg rst = 1;`
Un reset **attivo alto** già a 1 nella dichiarazione ferma il guscio al primo fronte, se il valore di reset è diverso da quello iniziale. I limiti 1, 2 e 3 non lo dicono: il 3 parla solo di `rst_n` che parte da 1 e scende.
Prova (`/tmp/rev-res-g/decl`): chip `if (rst) q <= 8'h55; else q <= q + d;`, banco `reg rst=1; ... #22 rst=0;`, `--clock clk=2`:
- chip: va fino in fondo, `end q=5a`;
- guscio: `[5] %Fatal ... the asynchronous reset rst is 1 from its declaration, or it rises in the same instant ...`
- con `reg rst=0; initial #1 rst=1;` il guscio va fino in fondo, `end q=5a`.
Nessun valore sbagliato: si ferma con un messaggio. Ma chi legge il foglio non lo sa.
Rimedio: aggiungerlo al limite 3, con il modo di evitarlo (partire da 0 e salire dopo `#1`).

### 2. BASSO: prova 1, la spiegazione delle fermate è falsa per 3 su 19
Il foglio dice che le fermate vengono da "un ingresso con `=` nel fronte che lo legge (limite 1)". Ho rilanciato i programmi già costruiti `/tmp/finC/out/{tre,fifo}-w*/Vtb` (`/tmp/rev-res-g/st/stops.txt`):
- `async_fifo`: 12 su 12 per quel motivo;
- `tre.v`: 4 su 7. Le altre 3 (banco 3, semi 2, 3, 4) si fermano per `rst is 1 from its declaration`; in `/tmp/finC/out/tre-3.sv` c'è `reg [0:0] rst = 1;`.
I numeri 9 e 7 sono giusti; è lo stesso caso del rilievo 1.

### 3. BASSO: "quattro prove sul commit prima" non è vero, sono di più
Il foglio elenca 1, 3, 9 e ordini mescolati. Anche `-D` (riga 7), i banchi C++ e `-Wall` sono stati fatti solo su 9c4b6b72:
- `/tmp/laneC2.sh` li lancia da `/home/claude/final`, che è a 9c4b6b72;
- `defs.log` è delle 08:36, `eval.log` delle 08:34, `wall.log` delle 08:38; addbe0ac è delle 09:14; in /tmp/finD non ci sono.
`-Wall` prova anche 3 gusci con `--clock` e `--backdoor`, proprio quelli cambiati. **L'ho rifatta sul codice di oggi: 6 gusci su 6 giusti**, quindi il risultato regge. Va corretta la frase.

### 4. BASSO: la misura "1,4 ms invece di 3,9" non si può rifare dal repository
Il programma (`/tmp/rd/one.py`) e il chip (`/tmp/rd/mem.v`) stanno solo in /tmp: `grep` nel repository non trova niente. CLAUDE.md chiede "un programma salvato con i dati".
Il numero è giusto: rifatto con le due versioni insieme, 3,8 ms contro 1,3 ms, 5.005 letture.

### 5. BASSO: "l'uso è nella prima riga di ognuna" è falso
`head -1 FILE | grep -c Usage` dà 0 su tutti e 9 i file elencati. L'uso è alla fine del commento iniziale.

## Controllato e giusto
- **Prova 1:** 6 chip, corse e fermate come in `out.log`.
- **Prova 2:** 57 righe uguali, 3 semi, 0 errori. I 18 errori con il chip guasto sono usciti alle 11:50, **dopo** il commit del foglio (11:46): ora sono confermati su 3 semi, nel chip e nel guscio.
- **Prova 3:** 46 forme; delle 25 di N5, 13 uguali e 12 ferme.
- **Prova 4:** rifatta la somma in due modi: 378 uguali, 66 fermate, 316.907 istanti, 56 chip, 3 rifiutati, 1 fermato.
- **Prova 5:** 943 scritture, 640 registri, 35 memorie, i 3 registri asincroni con il nome. Il guscio del Rocket è uguale nei due commit, a parte cartella e ordine delle righe.
- **Prova 7:** 8 su 8, e 7 su 7 per `-D`. **Prova 8:** 23 su 23.
- **Prova 9:** 17 passi, 216 casi, 73 guasti, 60 prove di G3, P0 e P1 su 9 gusci.
- **In più:** 16.000 corse (4.455 + 11.545, 0 diverse), 20 corse C++.
- **Tabella delle revisioni:** tutti i voti uguali a quelli dei fogli 04-15.
- **File cambiati:** righe uguali a `git diff --numstat 32d3599e`; `programma.py`, `nomi.cpp` e `uvm-registers/` non toccati.
- **Limite 4:** provate 5 forme (`!rst_n || clr`, `<= #1`, reset interno, orologio interno, registro senza reset): `genera.py` le rifiuta tutte.
- **Codice (addbe0ac, e4895ede):** sposta solo le dichiarazioni; slang dà 0 errori su 9 gusci. Niente di segreto nel diff.

## Non controllato
Prova 6 (`@SAME@`, ancora in corso), una seconda corsa di `tre` e `async_fifo` (`out2.log`, ancora vuoto), le prove lunghe (letti solo i log), i limiti 5, 6 e 7 (letti solo nei fogli).

Pre-Landing Review: 5 issues (0 critical, 5 informational). Gate edits: none: strumento non lanciato; a mano, nessuna prova allentata.

**PULITO**
