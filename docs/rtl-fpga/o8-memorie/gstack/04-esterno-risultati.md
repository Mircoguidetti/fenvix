# Revisore esterno sui risultati di O8 (22/12/2026, commit 4bfede04)

**Verdetto: NON PULITO.** CRITICO 0, ALTO 2, MEDIO 3, BASSO 5. Il codice misura quello che dice e i VCPL sono giusti; gli
errori sono nelle conclusioni sulla velocità e in alcune frasi più larghe dei dati. Rapporti altrui in `gstack/` non letti.

## Confermati (rifatti da me)
- **Conteggi e mediane:** 69 + 46 + 34 = 149 JSON, nessun errore dentro. Mediane, costi seme per seme e rapporti rifatti con un
  programma mio dai JSON: uguali. `conti.py` ridà `conti.txt` byte per byte; `confronta.sh`: 104 righe e 20 tetti uguali.
- **Corse rifatte:** Gemmini `80:4:1` = 3.963 e `80:4:8` = 4.288 (31 s l'una), uguali ai JSON. Il +8,5% del seme 8 è vero.
- **Stesso punto di partenza di N4:** 945 + 161 memorie, stessa FPGA, stesso core, stesse parole di `n4-memoria/risultati/`.
- **Il costo di O8 non cresce con più core:** corsa mia in più, Gemmini `340:0:3` = 3.423 senza O8, contro 3.420 con N 4.
- **Programmi:** Gemmini k 80 N 8, 400 cicli uguali all'interprete; guasto (134 `LST` tolte) preso al ciclo 90.
- **Codice:** `assegna` sposta solo i vertici di memoria; `numeri` controlla i posti sul programma finito; `lr10.py` usa lo stesso
  FNX-IR (sha256 `7a69877a…`) e la FPGA 1 ridà 2.255. LUT 5.513 / 3.273 / 2.586 e tetti 164/197, 331/398, 420/504: giusti.

## Da correggere
**ALTO 1. §2: "oggi è la FPGA 0, 31.918 ... i core in più non danno velocità su lr10 intero" è superato, e la causa è sbagliata.**
Prova: `git show origin/claude/agenti:docs/rtl-fpga/lr10-fnxir/RISULTATI-LR10.md` §3-§4 (commit feb4fcfe 22:01 e 7ff11b3b 22:12, prima
del commit di O8 delle 22:39) e `risultati/compila-10x10-senza-morti-k266.txt` / `-k320.txt`: tolto lo stato morto, tutte e 8 le
FPGA sono compilate, VCPL della macchina **3.074 a 266 core e 2.607 a 320**. Passare da 266 a 320 core rende quindi già 1,18
(t_x 0) o 1,15 (2 µs) su lr10 intero: è il controesempio. Causa dei 31.918: "è la fila di 833 somme dei contatori di debug",
non "perché riceve quasi tutto lo scambio" (lo scambio c'è, ma non fa il VCPL).
Le FPGA 4 e 7 di O8 sono della versione **con** lo stato morto: FPGA 7 a 320 core 2.958 qui, 2.559 senza.
Correzione: riscrivere il primo punto sotto la tabella di lr10: "lr10 com'è è fermo a 31.918 per 833 somme in fila di un contatore
di debug; senza lo stato morto la macchina fa 3.074 a 266 core e 2.607 a 320 (RIPORTATO). Le misure di O8 sono sulla versione con lo
stato morto, FPGA 4 e 7: a 420 e 504 core con O8 la versione senza non è misurata." Aggiungerlo in "NON verificato" e in §6 al
posto di "quando la FPGA 0 sarà corretta".

**ALTO 2. "In breve" 2 e 3: la velocità è quella con t_x 0 e non è scritto.** "1,21-1,24", "1,10-1,28" e "1,12" sono la sola colonna
t_x 0 (`conti.txt`), cioè 8 FPGA che si scambiano i dati in tempo zero. Il caso del piano è 2 µs (`NUMERI.md` §1); per lr10 la stima
è 2,74-6,38 µs (`RISULTATI-LR10.md` §4). Rifatto con la stessa formula, FPGA 4 / FPGA 7:

| Core | t_x 0 (scritto) | 2 µs | 2,74 µs | 6,38 µs |
| --- | --- | --- | --- | --- |
| 266 → 420 | 1,21 / 1,24 | 1,17 / 1,19 | 1,16 / 1,18 | 1,13 / 1,14 |
| 320 → 504 | 1,10 / 1,28 | 1,08 / 1,23 | 1,07 / 1,21 | 1,06 / 1,16 |
| 266 → 331 | 1,12 | 1,10 | 1,09 | 1,07 |

A 6,38 µs il guadagno 266 → 420 è 13-14%, non 21-24%. In più "con 331 core **lr10** va 1,12" è una FPGA sola (la 4), un seme; e l'1,28 è un
seme solo con una base strana (FPGA 7: 2.958 a 320 core, più lenta della mediana a 266, 2.923).
Correzione: in "In breve" mettere 1,17-1,19 (266 → 420) e 1,08-1,23 (320 → 504, 1,23 con un seme) "con t_x 2 µs", e accanto 1,13-1,18
con t_x 2,74-6,38 µs; punto 3: "una FPGA di lr10 (la 4, un seme) va 1,10 volte". t_x 0 solo in tabella, come limite alto.

**MEDIO 1. "Con N 2, 4 e 8, su tutti e tre i chip" e "N 2 già provato": N 2 su lr10 non è mai stato corso.**
Prova: `ls risultati/lr10/` non ha nessun file `N2`; sul 64 core il confronto a pari core di N 2 è un seme solo (k 256, +1,8%, il
costo più alto della tabella). Correzione: punto 1 "N 4 e 8 su tre chip; N 2 su Gemmini (8 semi) e 64 core (1 seme a pari core)";
punto 4 "N 2: provato su Gemmini e 64 core, non su lr10".
**MEDIO 2. "La regola scritta prima dà la stessa risposta" e "al più il 2%" non tornano.** La regola è: differenza fra mediane contro
variazione dei semi senza O8. Su lr10 FPGA 4, k 320: N 4 +17 cicli e N 8 +13, variazione 8 (2.585-2.593): per la regola la
differenza **si distingue** (+0,7% e +0,5%). E con la regola il costo a k 126, cioè proprio il caso 420 core, è +2,2% (64 core, N 4),
Gemmini k 80 N 4 +2,5% (`conti.txt`, sezione "costo di O8 a pari core"); corse singole +4,5% e +8,5%.
Correzione: "stessa risposta su Gemmini e 64 core; su lr10 la differenza si distingue ma è sotto l'1%"; al posto di "al più il 2%":
"di solito 0-2%, fino a 2,5% fra mediane, con un seme +8,5%". Dire anche che su lr10 il costo a pari core è misurato a 320, non a 420.

**MEDIO 3. §3: con il core v4 il tetto 420 / 504 non c'è, e il conto fatto da O8 lo dice ma il documento no.** Il documento manda al v4
per il buffer da 512; il v4 ha anche la cassetta. `conti.txt`, riga "più cassetta v4 da mezza BRAM": tetto BRAM **373 / 448**. Con la coda in
BRAM come la conta `PROGETTO-core-v4.md` punto 5 (mezza + mezza, 5 in tutto): 336 / 403. Quindi snellire la logica porta il v4 a
336-373 / 403-448, non a 420 / 504, e lì **N 2 dà gli stessi core di N 4** (URAM 400 / 480, sopra il tetto BRAM).
331 / 398 regge con 4,5-5 BRAM per core (318 / 385 contando gli 88 BRAM comuni della macchina v4, stesso punto 5). Correzione: aggiungere in tabella la riga "v4 con logica snella: 373 / 448 (336 / 403 con la coda in BRAM) per
N 2, 4 e 8" e correggere "In breve" 3 e 4: 420 / 504 vale solo con 4 BRAM per core, cioè senza la cassetta del v4.

- **BASSO 1. "`esegui.sh` rifà tutto": mancano 4 corse di lr10.** Ha `7:266:0:1` e `7:420:4:1`; i JSON hanno anche i semi 2 e 3 di tutte e due
(30 corse contro 34). La mediana 2.923 e l'1,24 non si rifanno. Correzione: aggiungere `7:266:0:2 7:266:0:3 7:420:4:2 7:420:4:3`.
- **BASSO 2. "Nei programmi provati un core fa al più 254 `XSEND`": contati solo sul 64 core.** `usati.tsv` ha righe `c64` e `gem` (1 FPGA, 0
`XSEND`), nessuna di lr10. Correzione: "nei programmi del 64 core; su lr10 non contati", e metterlo in "NON verificato".
- **BASSO 3. "Ne stanno 5 invece di 3" (copie di Gemmini) ignora il §3.** Con 331 / 398 core le copie da 80 sono 4 contro 3 nel prudente e
4 contro 4 nel tetto; con il core di oggi (164 / 197) 2 e 2. Correzione: scrivere accanto "solo a 420 / 504 core; a 331 / 398: 4 e 4".
- **BASSO 4. "Conti in due modi: danno gli stessi numeri" vale solo per una parte.** `conti.sh` non rifà la tabella "come la seconda più
lenta" (1,25-1,26 e 1,12-1,14), "FPGA piena" e i registri del §4. Quelli che ho rifatto io (1,261 e i massimi di Gemmini) tornano.
Correzione: dirlo, o aggiungerli a `conti.sh`.
- **BASSO 5. L'uscita del controllo di Gemmini non è salvata.** `grep -rn "guasto preso al\|400 cicli" lab/rtl-fpga/o8-memorie` trova solo il
sorgente: i "400 cicli uguali" e il "ciclo 90" non hanno un file. Correzione: `risultati/modello-gem.txt` e la riga in `esegui.sh`.

## Aperti (nessun voto)
- lr10 a 420 / 504 core **senza** O8 non è stato corso: il "non scende più" da circa 400 core è misurato solo con O8. Sul 64 core (k 126,
  151) e su Gemmini (k 340) O8 non c'entra; su lr10 lo dice `4:420:0:1` (circa 7 GB, fuori dai miei limiti).
- O8 su lr10 senza lo stato morto, sulle FPGA che comandano lì (la 6 a 266 core, la 5 a 320): è la misura che dà il guadagno vero della macchina.

**NON PULITO: CRITICO 0, ALTO 2, MEDIO 3, BASSO 5.** Tutte correzioni di testo e di script: nessun VCPL va rifatto.
