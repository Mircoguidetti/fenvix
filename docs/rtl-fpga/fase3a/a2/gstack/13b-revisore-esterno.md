# Revisore esterno 13b: otto.py / otto.awk / prova_otto.sh / prova_misura.py (diff 7dec7119..5ba95d26)

## Cosa ha verificato / cosa NON ha verificato

**Verificato (comandi eseguiti, risultati qui sotto):**
- Su tutti gli 8 file veri di `lab/rtl-fpga/fase3a/risultati/a2-misura/*.txt` (copiati in `/tmp/a2-est13/`), con la corsa vera `risultati/corsa-21-12.txt`, l'uscita intera di `otto.py` e `otto.awk` è uguale prima (7dec7119) e dopo (5ba95d26) la modifica. Python e awk danno le stesse righe fra loro (stesso filtro di `prova_otto.sh`), anche con `--vcpl-da` (oggi a0 con i VCPL di A2 a0).
- Un conto a mano mio, con l'aritmetica intera della shell (non Python né awk), per `oggi-k96-a-a0` e `A2-k96-b-s1`: byte uguali a quelli stampati; t_x di A2 b s1 rifatto a mano.
- 18 mutanti su una copia (`/tmp/a2-est13/`): 16 presi dalla prova; i 2 che restano sono scritti come note.
- La versione vecchia dei due file (7dec7119) non passa la prova nuova: si ferma su `spazio`, `mspazio` e `municode`.
- I file costruiti dalla prova (`vdop`, `vsdop`, `spazio`, `mvdop`, `msdop`, `mspazio`, `municode`) contengono davvero la riga doppia, lo spazio in testa e la `²` (letti con `cat -A`).
- `prova_misura.py`: `py` è definito prima dell'`if` (riga 116), quindi il messaggio nuovo non rompe niente. Con il percorso del python cambiato in uno che non c'è, la prova scrive `ERRATO: KaHyPar non c'è (/nonce/python)` ed esce con 1, come dice la docstring nuova.
- Un ingresso su cui i due modi escono tutti e due con 0 ma danno numeri diversi l'ho cercato: 13 file storti a mano più una prova sulle righe FNX.

**NON verificato:**
- Non ho lanciato la parte 5 di `prova_misura.py` (misura.py con KaHyPar sul caso a mano). Il codice di quel ramo non è cambiato, solo il messaggio dell'`else`.
- Non ho ricompilato la piattaforma finta: per la parte (2) di `prova_otto.sh` ho usato una copia del binario `/tmp/fnx-3a-otto/misura_finta` che c'era già, per non riscrivere una cartella che forse usano altri lavori. Quindi non so se quel binario è stato compilato dal `misura.c` di HEAD (`misura.c` non è nel diff).
- Solo mawk 1.3.4 (l'awk di questa macchina). gawk e busybox awk non li ho provati.
- Non ho letto niente in `docs/rtl-fpga/fase3a/a2/gstack/`.

## Domanda 1: su ingressi buoni i numeri cambiano?

No. Comando (sulla copia, con `otto_vecchio.*` presi da `git show 7dec7119:...`):

```
A2-k96-a-a0.txt: py nuovo=vecchio si; awk nuovo=vecchio si; py=awk si; righe awk 29
A2-k96-a-a1.txt: ... si; si; si; 29
A2-k96-a-a2.txt: ... si; si; si; 29
A2-k96-b-s1.txt: ... si; si; si; 29
oggi-k96-a-a0.txt / a1 / a2 / b-s2: ... si; si; si; 29
vcpl-da py=awk si
```

Il motivo: `misura.py` scrive righe `chiave valori`, senza spazi in testa e solo con cifre ASCII (`cat -A`: nessuno spazio in testa, nessun `\r`). Quindi il `sub(/^[ \t]+/, "", r)` di awk non cambia niente, e `isascii()` di Python è sempre vero.

**Caso a mano** (aritmetica intera della shell, blocco = `(parole*2 + 63) / 64 * 64`):
- `oggi-k96-a-a0`. Riga 3 (2544 2539 2539 0 2543 2539 2545 2539): ogni valore diverso da 0 fa 5078-5090 B e sale a 5120, quindi lo scrittore è 7 x 5120 = **35840 B**. Colonna 1: 896 + 640 + 5120 + 576 + 576 + 1280 + 704 = **9792 B** (il lettore più carico). Somma di tutto diviso 8 = **8960 B**. `otto.py` stampa 35840 / 8960 / 9792: uguali.
- `A2-k96-b-s1`: la shell dà W 7808, RHI 5760, RLO 5312, e `otto.py` stampa gli stessi. t_x con L_w 208, L_r 1152, B_w 14,31, B_r 12,60:
  - basso: 208 + 7808/14,31 + 2304 + 5312/12,60 = 208 + 545,6 + 2304 + 421,6 = 3479 ns;
  - alto: 1,5 x (208 + 545,6 + 2304 + 1152 + 5760/12,60) + 404 = 1,5 x 4666,7 + 404 = 7404 ns;
  - `otto.py` stampa `TX_NS 3479.22 7404.16`: uguali.

## Domanda 2: ingressi con numeri SBAGLIATI e uscita 0?

Non ne ho trovati su file che `misura.py` può scrivere. Le prove (copie storte di `oggi-k96-a-a0.txt`):

| ingresso | python | awk |
|---|---|---|
| righe con `\r\n` | 0, numeri giusti | 2 |
| spazio in coda alla riga coppie_da_3 | 0, giusti | 2 |
| `vcpl 51_35`, `vcpl ５１３５`, `vcpl +5135` | 0, legge 5135 | 2 |
| `coppie_da_3 02544` (zero in testa) | 0, giusti | 0, giusti (uguali) |
| tab o rientro misto in testa a tutte le righe | 0 | 0, uguali fra loro e al file senza rientro |
| NBSP al posto dello spazio | 0, giusti | 2 |
| `\tvcpl 100` aggiunta (riga doppia con tab) | 2 | 2 |
| `vcpl` da sola + `vcpl 5135` | 0, giusti | 2 (la conta doppia) |
| matrice senza righe vcpl + `--vcpl-da` | 2 | 0, con i VCPL dell'altro file |
| `--vcpl-da` con `²` in una coppie_da_ | 2 | 0 (awk non controlla le cifre di quel file, ma da lì prende solo i VCPL) |
| parole enormi (1e20, 2^53+1) | 0 | 0, numeri assurdi e quasi uguali fra loro |

In tutti i casi o uno dei due si ferma con 2, o tutti e due danno gli stessi numeri giusti. Un caso con uscita 0 per tutti e due e numeri diversi si può costruire solo nelle righe FNX (fuori dal diff), vedi la nota N3.

## Domanda 3: i casi nuovi provano quello che dicono?

Sì. I file costruiti (`cat -A`):
- `vdop`: `vcpl 5000` e `vcpl 100`;
- `vsdop`: `vcpl_senza_sposta 5100` e `vcpl_senza_sposta 100`;
- `spazio`: `coppie_da_2` due volte, la seconda volta ` coppie_da_2 0 0 0 0 0 0 0 0`;
- `mvdop` / `msdop`: come `vdop` / `vsdop`, ma sulla matrice;
- `mspazio`: `vcpl 4000` e ` vcpl 100`;
- `municode`: `coppie_da_1 ² 0 0 0 0 0 0 0` (byte `M-BM-2`).

Mutanti (copia `/tmp/a2-est13/m-*`, prova con il binario finto copiato):

| mutante | esito |
|---|---|
| M1 awk: senza `sub` nel giro della matrice | preso (mspazio) |
| M2 awk: senza `sub` nel giro di vcpl_da | preso (spazio) |
| M3 py: torna `w.isdigit()` | preso (municode) |
| M4 py: controllo delle doppie solo su coppie_da_ | preso (vdop, vsdop) |
| M5 / M5b py: controllo delle doppie senza vcpl_senza_sposta / senza vcpl | presi |
| M6 / M7 awk matrice: regex delle doppie senza vcpl / senza vcpl_senza_sposta | presi |
| M8 awk: senza il controllo delle cifre nella matrice | preso (municode) |
| M9 / M10 awk vcpl_da: regex delle doppie senza vcpl / senza vcpl_senza_sposta | presi |
| M11 awk: messaggio delle doppie senza il nome del file | preso |
| M12 py: messaggio delle cifre senza il nome del file | preso |
| M15 awk: `gsub` degli spazi al posto di `sub` in testa | preso |
| versione vecchia (7dec7119) dei due file | presa |
| **M13** awk: `sub(/^ /, ...)` (toglie solo uno spazio) | **non preso** (nota N1) |
| **M14** py: `w.isdecimal()` al posto di `isascii() and isdigit()` | **non preso** (nota N2) |

## Punti

**Confermati**
1. Sugli 8 file veri, prima e dopo la modifica, l'uscita intera è la stessa, e Python e awk sono uguali fra loro (anche con `--vcpl-da`).
2. Il conto a mano (shell) dà gli stessi byte e gli stessi t_x.
3. I file nuovi della prova contengono quello che dicono, e i mutanti sulle righe cambiate vengono presi.
4. `prova_misura.py`: se KaHyPar manca, la prova fallisce (uscita 1) e il messaggio dice quale percorso manca.

**Rilievi:** nessuno (0 CRITICO, 0 ALTO, 0 MEDIO, 0 BASSO).

**Note (secondo le regole non sono rilievi: il codice vero dà numeri giusti, o il caso non lo scrive misura.py)**
- N1. M13 non viene preso: nessun caso della prova ha in testa un tab o più spazi. Il codice vero li tratta bene: con `\t` e `"  \t "` in testa a tutte le righe Python e awk sono uguali e uguali al file senza rientro, e `\tvcpl 100` doppia dà 2 in tutti e due. Basterebbe una riga `\tvcpl 100` in `mspazio`.
- N2. M14 non viene preso: `²` non è `isdecimal`. Con `isdecimal` passerebbero le cifre arabo-indiane (`٤`), che `int()` legge con il valore giusto. Quindi non ci sarebbero numeri sbagliati, solo un ingresso accettato che awk ferma.
- N3 (fuori dal diff, il lettore FNX non è cambiato). Due chiamate buone, e la seconda finisce con `FNX|FINE_MISURA|errori=0 ` (spazio in coda). Python fa `strip` e usa la seconda: PCIM 39,71-65,54 µs. awk vuole `errori=0$` e usa la prima: 7,87-17,78 µs. Tutti e due escono con 0. `misura.c:435` stampa `"FNX|FINE_MISURA|errori=%d\n"`, senza spazio, quindi la corsa vera non produce questo caso.
- N4. Python accetta per il VCPL `51_35`, `+5135` e le cifre a tutta larghezza (`int()`), awk no. Il controllo ASCII nuovo vale solo per le coppie. Non si arriva a numeri sbagliati (`int()` dà 5135), solo a un'uscita diversa (0 contro 2).
- N5. Con `--vcpl-da` awk non chiede le righe vcpl nella matrice principale e non controlla le cifre delle coppie del file vcpl_da; Python sì. Era così anche prima della modifica, e non cambia i numeri.

**Aperti**
- Se la parte 5 di `prova_misura.py` passa davvero con KaHyPar a HEAD: lo deciderebbe `python3 -I lab/rtl-fpga/fase3a/a2/prova_misura.py` (caso a mano, non il 64 core). Non l'ho lanciata.
- Se la prova vale anche con gawk o busybox awk: andrebbe rifatta con quell'awk.

## Esito

**PULITO**: 0 CRITICO, 0 ALTO, 0 MEDIO, 0 BASSO, più 5 note.
