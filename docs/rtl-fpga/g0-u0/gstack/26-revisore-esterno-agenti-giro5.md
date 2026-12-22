# Revisore esterno, giro 5: corse alternate con l'ordine bilanciato (22/12/2026)

Revisore indipendente (un'altra istanza di Claude). Ha ricevuto solo i file e la domanda.

**Cosa ho guardato:**
- `git diff 8dfd70e7 47e76e88 -- lab/rtl-fpga/g0-u0/agenti`: 9 file, +300 −79. I file di `agenti/` nella cartella di
  lavoro sono uguali a `47e76e88` (`git diff 47e76e88 HEAD` vuoto per quella cartella).
- I file interi di `lab/rtl-fpga/g0-u0/agenti/`: `RISULTATI.md`, `alterna_agenti.sh`, `analisi_alterna.py`,
  `analisi_alterna.awk`, `misura_agenti.sh`, e in `risultati/` `misure_alterna2.csv`, `misure_alterna.csv`,
  `misure_agenti.csv`, `analisi_alterna*.txt`.
- I rilievi dei giri prima: da `17-*` a `24-*`.
- `/home/claude/agw/alt2` (log, date e CSV delle 120 corse), solo letto.

**La domanda:** quello che afferma `RISULTATI.md` (risposta in breve, "Su un'altra CPU", "Condizione", sezione "Il modo
2 più caro" con le misure del modo 3) è vero e dimostrato? I rilievi del giro 4 sono corretti davvero?

**Dove ho lavorato:** solo in `/tmp/rev26` (`calc/s.py`, `rotto/r.csv`, `stub/`, uscite delle analisi). Non ho lanciato
programmi pesanti: tutti i conti sono sui CSV salvati. Nel repo ho scritto solo questo file, senza commit né push.

## Esito: PULITO

**0 CRITICO, 0 ALTO, 1 MEDIO, 2 BASSO.**

La conclusione principale regge: senza il modello C++ sulla CPU (modo 3) il banco costa come con il chip in Verilator
(modo 1), quindi il tempo in più del modo 2 viene dal modello. Tutti i numeri nuovi tornano con i CSV e le due analisi
rifanno i file salvati. Non è dimostrata invece la direzione nuova "usare il modo 1 è un po' prudente (2-6% sulla
velocità)": i dati dicono "uguale entro il rumore", non "il modo 3 costa meno" (MEDIO 1).

## Rilievi

### MEDIO 1. "Usare il modo 1 è un po' prudente (2-6% sulla velocità)" non è dimostrato: i dati danno modo 3 = modo 1 entro il rumore, in tutte e due le direzioni

**Dove:** `agenti/RISULTATI.md`:
- punto "Condizione" della risposta in breve: "8 agenti sulla seconda CPU danno 1,77-1,79× ... contro 1,69-1,73× ...
  con il modo 1: usare il modo 1 è un po' prudente (2-6% sulla velocità)";
- "Conclusione" della sezione "Il modo 2 più caro": "il numero giusto è quello del modo 1, che è un po' prudente (la
  velocità con il modo 3 è più alta del 2-6% con 8 agenti)".

**Prova 1: il 2-6% dipende dalla statistica scelta.** Il 2-6% viene dal rapporto delle mediane (0,957 e 0,915). Con
l'altra statistica che la relazione stessa riporta, la mediana dei rapporti per ripetizione (0,988 e 0,991), il guadagno
è meno dell'1% (`python3 -I`, formula della relazione, T_VER = 10⁶/9.270, T_NOI = 10⁶/27.800, RT 0):

| 8 agenti | B modo 1 | rapporto usato | velocità modo 1 | velocità modo 3 | differenza |
| --- | --- | --- | --- | --- | --- |
| UVM 2017 | 63,04 | 0,957 (rapporto delle mediane) | 1,726 | 1,775 | +2,8% |
| UVM 2017 | 63,04 | 0,988 (mediana dei rapporti) | 1,726 | 1,740 | +0,8% |
| UVM 2020 | 68,40 | 0,915 (rapporto delle mediane) | 1,689 | 1,789 | +5,9% |
| UVM 2020 | 68,40 | 0,991 (mediana dei rapporti) | 1,689 | 1,699 | +0,6% |

**Prova 2: per ripetizione il modo 3 è sotto il modo 1 solo metà delle volte.** `/tmp/rev26/calc/s.py` su
`risultati/misure_alterna2.csv`, rapporto B modo 3 / B modo 1 di ogni ripetizione:

| Agenti, UVM | rapporti per ripetizione 1-10 | sotto 1 | intervallo al 95% (bootstrap a ripetizioni, 20.000 volte) del rapporto delle mediane | stesso, del guadagno di velocità RT 0 |
| --- | --- | --- | --- | --- |
| 1, 2017 | 0,853 0,866 1,025 0,863 0,847 1,066 1,216 1,084 1,042 0,968 | 5 su 10 | 0,870-1,120 | −3,8% … +4,6% |
| 1, 2020 | 0,910 0,927 0,881 0,865 1,030 0,878 1,622 1,000 0,791 0,987 | 8 su 10 | 0,871-1,086 | −3,0% … +5,0% |
| 8, 2017 | 0,765 1,059 0,950 1,009 0,898 1,165 0,957 1,109 0,967 1,078 | 5 su 10 | 0,870-1,067 | −4,1% … +9,3% |
| 8, 2020 | 0,823 1,041 0,935 0,727 1,022 1,012 0,793 1,084 1,232 0,970 | 5 su 10 | 0,831-1,062 | −3,8% … +12,8% |

Con 8 agenti il modo 3 è sotto il modo 1 in 5 ripetizioni su 10, con tutte e due le versioni di UVM. L'intervallo del
rapporto comprende valori sopra 1 (fino a 1,06-1,12) in tutti e quattro i casi, e quello del guadagno di velocità
comprende valori negativi (fino a −4%). Quindi i dati non escludono che il modo 3 costi un po' più del modo 1.

**Prova 3: la posizione nella ripetizione pesa ancora, e con il segno opposto a quello del giro 4.** Con 8 agenti e
UVM 2017, le 5 ripetizioni dispari (ordine diretto, prima il modo 1) danno 0,765 0,950 0,898 0,957 0,967 e le 5 pari
(ordine inverso, prima il modo 3) 1,059 1,009 1,165 1,109 1,078: i due gruppi non si toccano (probabilità 2/252 = 0,8%
se l'ordine non contasse). Nel giro 4 il revisore gstack aveva trovato il contrario: ordine inverso più basso (0,892
contro 1,021 con UVM 2017, 0,907 contro 1,151 con UVM 2020). Con lo stesso ordine diretto, UVM 2020 e 8 agenti, il
rapporto è stato 1,106 (giro 3), 1,151 (revisore gstack del giro 4) e 0,935 (dispari di oggi). Quindi c'è un effetto
della posizione grande (±5-10%) che cambia segno da una sessione all'altra. L'ordine bilanciato lo media, ma con 10
ripetizioni resta un'incertezza più grande della differenza del 2-6% che la relazione scrive.

**Perché MEDIO e non ALTO:** "il banco costa come nel modo 1" resta vero (tutti gli intervalli comprendono 1) e la scelta
della tabella del modo 1 per il prodotto non cambia. È però una direzione non dimostrata scritta nella risposta in
breve: la stessa frase ("più prudente") che il giro 3 aveva tolto per lo stesso motivo.

**Come si sistema:** scrivere "il modo 3 costa come il modo 1 entro il rumore (rapporto 0,92-0,98 delle mediane, 0,92-1,00
mediana dei rapporti; intervallo al 95% circa 0,83-1,12): la tabella con il modo 1 vale anche per il modo 3, entro
circa ±5% sulla velocità", togliere "un po' prudente (2-6%)", e dare le velocità 1,77-1,79× del modo 3 come valori
uguali a quelli del modo 1 entro il rumore. Aggiungere che la posizione nella ripetizione pesa con segno che cambia fra
sessioni (prova 3), e che per questo serve l'ordine bilanciato.

### BASSO 1. "B diversi del 43-58%" fra le due CPU usa una sola sessione della seconda CPU; con l'altra sessione salvata fa 29-66%

**Dove:** `agenti/RISULTATI.md`, risposta in breve ("Sulla seconda CPU ... costa il 43-58% in più: 18-21 µs con un
agente, 63-68 con 8") e "Cosa resta NON verificato" ("le due CPU di questa macchina danno B diversi del 43-58%").
Lo stesso per "con 1 copia 1,15 volte" (rtl-base) in "Su un'altra CPU".

**Prova.** Sulla stessa seconda CPU, a macchina ferma, le due sessioni salvate danno (mediane di B modo 1, µs per ciclo,
UVM 2017 / 2020, rifatte da me sui CSV):

| | 1 agente | 8 agenti | rtl-base 1 copia | rtl-base 8 copie |
| --- | --- | --- | --- | --- |
| giro 3, `misure_alterna.csv` | 18,77 / 23,91 | 59,46 / 59,76 | 1,158 | 6,515 |
| giro 4, `misure_alterna2.csv` | 17,86 / 20,57 | 63,04 / 68,40 | 0,935 | 6,506 |

Fra le due sessioni B cambia fino al 14% (23,91 → 20,57; 59,76 → 68,40) e rtl-base con 1 copia del 24%. Contro la prima
CPU (11,29 / 14,41 e 42,89 / 46,26), il giro 3 dava il 29-66% e il giro 4 il 43-58%; il rallentamento di rtl-base con 1
copia è 1,42 volte con il giro 3 e 1,15 con il giro 4. La relazione ha sostituito il 29-66% con il 43-58% senza dire che
la sessione prima dava un intervallo più largo: la precisione scritta è più alta di quella che i dati danno.

**Come si sistema:** scrivere "29-66% (due sessioni sulla seconda CPU: 29-66% e 43-58%)" e per rtl-base con 1 copia
"1,15-1,42 volte".

### BASSO 2. Il commento di `alterna_agenti.sh` dà 2,3 e 0,7 minuti per ripetizione; misurati sono 3,0 e 0,87

**Dove:** `agenti/alterna_agenti.sh` r. 6: "(circa 2,3 min per ripetizione con 8 copie, 0,7 con 1)".

**Prova.** Somma della colonna `secondi` di `risultati/misure_alterna2.csv`: 1.811,5 s per le 10 ripetizioni con 8
copie (3,02 minuti l'una) e 519,2 s con 1 copia (0,87 minuti). Con l'orologio dei log di `agw/alt2`: con 8 copie dalle
04:22:57 (`n8/corsa-rtl-base-1.log`, finito alle 04:23:02 dopo 4,6 s) alle 04:53:10 (`n8/corsa-rtl-base-10.log`),
30,2 minuti; con 1 copia dalle 04:53:10 alle 05:01:51, 8,7 minuti. Il totale della relazione (0,65 h) invece è giusto
(2.330,7 s = 0,647 h).

**Come si sistema:** scrivere "circa 3 min per ripetizione con 8 copie, 0,9 con 1".

## Cosa ho controllato e trovato giusto

| Cosa | Prova | Esito |
| --- | --- | --- |
| Il CSV è quello delle corse | `cmp risultati/misure_alterna2.csv /home/claude/agw/alt2/misure_agenti.csv`: uguali | vero |
| 120 corse valide | nei 120 log di `agw/alt2`: 60 volte "agenti 1, cicli 621533, impronta 25f95a66e5a3a271", 60 volte "agenti 8, ... 00ef9d4098959b85"; 80 log UVM con `UVM_ERROR :    0`, 40 base con "G0 base: OK"; gli eseguibili sono collegamenti a `agw/lav/n*/obj-*` e `multi.fnxm` | vero |
| Le due analisi rifanno i file | `python3 -I analisi_alterna.py` e `awk -F, -f analisi_alterna.awk` con i due CSV: `diff` vuoto con `analisi_alterna2.txt`, `analisi_alterna2_awk.txt`, `analisi_alterna.txt` e `analisi_alterna_awk.txt` | vero |
| Ordine bilanciato davvero | date dei log: con 8 copie la ripetizione 1 va rtl-base 04:23:02 … rip-uvm20 04:26:05, la 2 rip-uvm20 04:26:44 … rtl-base 04:28:52; lo stesso con 1 copia. Con un `misura_agenti.sh` finto in `/tmp/rev26/stub`, `alterna_agenti.sh` passa ordine diretto nelle dispari e inverso nelle pari, `PRIMA=r` e `FNX_TRACCIA=LAV/n<N>/uscite.bin` | vero |
| "A macchina ferma" (04:22-05:01) | le ultime scritture dei revisori del giro 4 sono delle 04:20 (`/tmp/rev23/repo/.git/index`; corse finite alle 04:18:54) e delle 03:43-03:45 (`/tmp/rev24`, `24-*.md`); il revisore di questo giro (`/tmp/rev25`, `/tmp/rev26`) parte alle 05:04; `find -newermt` nella finestra trova solo i file del lavoro e `/tmp/rotto.csv` (04:23, il CSV di prova delle analisi) | non smentito |
| Numeri di "Su un'altra CPU" | 17,86 / 20,57 e 63,04 / 68,40; 1,69-1,73 e 1,54-1,57 (modo 1, T_VER fisso); 1 agente 2,27-2,34; rtl-base 6,506 / 4,464 = 1,458, 0,935 / 0,814 = 1,148; con T_VER × 1,458 il modo 1 dà 2,16-2,22 | vero (da `analisi_alterna2.txt`) |
| "1,7-1,9× con RT 0 (da 1,69 a 1,91) e 1,5-1,7× con RT 10 µs" | prima CPU 1,87-1,91 / 1,67-1,70, seconda 1,69-1,73 / 1,54-1,57 | vero |
| 43-58%, 18-21 e 63-68 µs, 6,5-6,8 µs per agente | 17,86/11,29 = 1,582; 20,57/14,41 = 1,427; 63,04/42,89 = 1,470; 68,40/46,26 = 1,479; (63,04 − 17,86)/7 = 6,45; (68,40 − 20,57)/7 = 6,83 | vero come conto (vedi BASSO 1) |
| Quota 36,9-38,8% sulla seconda CPU con 8 agenti | 63,04 / (107,87 + 63,04) = 0,369; 68,40 / 176,27 = 0,388 | vero |
| Rapporti di "Condizione" e "Conclusione" | rapporto delle mediane 0,957 / 0,915 / 0,981 / 0,915; mediana dei rapporti 0,988 / 0,991 / 0,997 / 0,919; dispari / pari come in tabella | vero (la lettura "prudente": MEDIO 1) |
| Velocità della tabella del giro 4 | modo 3 1,77 / 1,74 / 1,61 e 1,79 / 1,75 / 1,62; modo 1 1,73 / 1,69 / 1,57 e 1,69 / 1,66 / 1,54; con 1 agente 2,35 / 2,34 contro 2,34 / 2,27 | vero |
| "fino a 2,25 volte" (modo 2) | 104,09 / 46,26 = 2,250 | vero |
| Corsa non valida (BASSO 4 del giro 4) | CSV con `8,rip-uvm20,4` segnato `ERRORE` (`/tmp/rev26/rotto/r.csv`): Python stampa "ATTENZIONE ... tolte: ['4']" e awk "ripetizione 4 tolta (manca rip-uvm20)"; tutte e due danno gli stessi valori con 9 ripetizioni (61,93 / 59,73, 67,08 / 62,85) | corretto |
| Tempi | giro 4 0,65 h (2.330,7 s = 0,647 h), 04:22-05:01; giro 3 0,32 h (1.163 s) | vero |
| 231 corse e i loro controlli | 156 + 15 + 60 = 231; più 60 + 120 alternate, tutte valide | vero |

**I rilievi del giro 4 sono corretti davvero?**
- **MEDIO del gstack (ordine fisso):** corretto per la parte che conta. La misura del giro 3 con l'ordine fisso non
  bastava, e "in più o in meno secondo la versione di UVM" e l'1,59× sono tolti: con l'ordine bilanciato le due versioni
  di UVM danno lo stesso risultato. Ma la direzione dell'effetto dell'ordine trovata dal gstack non si ripete (prova 3
  del MEDIO 1): oggi l'ordine inverso dà il rapporto più alto, non più basso. La relazione riporta il risultato del
  gstack ("ha mostrato che il rapporto cambia con l'ordine") senza dire che le corse nuove hanno il segno opposto: lo
  metto dentro il MEDIO 1.
- **MEDIO dell'esterno (T_VER fisso):** corretto. Ora la velocità della seconda CPU è scritta "tenendo fisso il tempo di
  Verilator", come caso prudente, con accanto il caso con T_VER cresciuto come rtl-base (2,16-2,22× con il modo 1). Nelle
  "Correzioni del giro 4" il 2,16-2,29× mette insieme modo 1 e modo 3 (2,29 è del modo 3): non è un errore, è solo meno
  preciso del testo.
- **BASSO "rapporto delle mediane" / "mediana dei rapporti":** corretto, ora ci sono tutti e due con il nome giusto
  (in tabella, in "Condizione" e in "Conclusione"; i file di analisi li stampano tutti e due).
- **BASSO prima CPU:** corretto ("MISURATO sulla prima CPU", "prima CPU" nell'intestazione della tabella, "un core della
  prima CPU" per cachegrind, valori della seconda accanto).
- **BASSO tempo del giro 3:** corretto (0,32 h).
- **BASSO corsa non valida:** corretto e provato sopra.
- **BASSO revisore del giro 3 sulla seconda CPU:** corretto ("anche quelle sono sulla seconda CPU, dalle 02:57 alle
  03:15"; "Il modo 3 non è mai stato rifatto alternato sulla prima CPU").

## Tabella dei giri (revisore esterno)

| Giro | CRITICO | ALTO | MEDIO | BASSO | Esito |
| --- | --- | --- | --- | --- | --- |
| 1 esterno | 0 | 0 | 2 | 5 | PULITO |
| 2 esterno | 0 | 1 | 0 | 3 | NON PULITO |
| 3 esterno | 0 | 0 | 1 | 2 | PULITO |
| 4 esterno | 0 | 0 | 1 | 2 | PULITO |
| 5 esterno (questo) | 0 | 0 | 1 | 2 | **PULITO** |

Il MEDIO e i BASSI provati si correggono o si scrivono con il motivo; per la regola del progetto la correzione ripassa
da un revisore nuovo.

## Cosa non ho verificato

- Non ho fatto corse nuove: un altro revisore lavora sulla macchina nello stesso momento, e i tempi sarebbero stati
  sporcati. Tutte le prove sono sui CSV e sui log salvati.
- Il perché dell'effetto della posizione nella ripetizione (cache del disco, frequenza della CPU o altro): non cercato.
