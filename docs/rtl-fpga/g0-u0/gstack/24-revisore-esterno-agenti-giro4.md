# Revisore esterno, giro 4: corse alternate modo 1 / modo 3 sulla seconda CPU (22/12/2026)

Revisore indipendente (un'altra istanza di Claude). Ha ricevuto solo i file e la domanda.

**Cosa ho guardato:**
- `git diff 699edbd7 8dfd70e7 -- lab/rtl-fpga/g0-u0/agenti`: 8 file, +237 −23.
- I file interi di `lab/rtl-fpga/g0-u0/agenti/`: `RISULTATI.md`, `analisi_alterna.py`, `analisi_alterna.awk`,
  `rifai_agenti.sh`, `misura_agenti.sh`, `guscio_multi.cpp` (parte `FNX_TRACCIA`), `risultati/misure_alterna.csv`,
  `analisi_alterna*.txt`, `lscpu-22-12.txt`, `misure_agenti.csv`.
- I rilievi dei giri prima: `17-*` fino a `22-*`.
- `/home/claude/agw/alt` (log e date delle 60 corse alternate) e `/home/claude/agw/lav` (solo letti e lanciati).

**La domanda:** quello che afferma `RISULTATI.md` (risposta in breve, "Su un'altra CPU", "Condizione", sezione "Il modo
2 più caro" con le due misure del modo 3) è vero e dimostrato? I rilievi del giro 3 sono corretti davvero?

## Esito: PULITO

**0 CRITICO, 0 ALTO, 1 MEDIO, 2 BASSO.**

I numeri nuovi sono tutti giusti e le due analisi rifanno i file. La conclusione sul modo 3 (senza il modello C++
sulla CPU il banco costa come nel modo 1, quindi il tempo in più del modo 2 viene dal modello) regge con le corse
alternate. Il problema è un'altra conclusione nuova: "sulla seconda CPU la velocità su lr10 scende a 1,75× / 1,59×,
quindi il numero è 1,6-1,9× secondo la CPU". Quel calo viene dal tenere fisso il tempo di Verilator su lr10 mentre i
dati della relazione stessa dicono che sulla seconda CPU anche Verilator da solo è più lento (MEDIO 1).

## Rilievi

### MEDIO 1. La velocità "più bassa sulla seconda CPU" viene dal tenere fisso T_VER, ma i dati dicono che sulla seconda CPU anche Verilator da solo è 1,2-1,5 volte più lento

**Dove:** `agenti/RISULTATI.md`:
- paragrafo "Su un'altra CPU il banco costa di più" (r. 48-56, "scende a 1,75×" a r. 52): "la velocità su lr10 con 8 agenti scende a 1,75× con
  RT 0 e 1,59× con RT 10 µs ... **Quindi con 8 agenti il numero è 1,6-1,9× ... secondo la CPU**, e con 1 agente
  2,2-2,5×";
- primo punto di "Cosa vuol dire" (r. 61-62): "1,75× e 1,59× sulla seconda";
- "Cosa resta NON verificato" (r. 221-222): "le due CPU ... danno B diversi del 29-66%, e la velocità cambia di
  conseguenza".

**Prova.** La formula è rel = (T_VER + B) / (T_NOI + B + RT), con T_VER = 1/9,27 kHz preso da Parendi
(`analisi_agenti.py` r. 11 e 21: RIPORTATO, cioè misurato su una macchina che non è nessuna delle due). Sulla seconda
CPU la relazione cambia solo B. Ma il chip in Verilator con il banco semplice (`rtl-base`, cioè Verilator senza banco
UVM) è anche lui più lento sulla seconda CPU. Script `/tmp/rev24/cpu.py` sui due CSV della relazione:

| | `rtl-base`, prima CPU (`misure_agenti.csv`, 10 corse) | `rtl-base`, seconda CPU (`misure_alterna.csv`, 5 corse) | rapporto |
| --- | --- | --- | --- |
| 1 copia | mediana 0,814 µs per ciclo (0,76-1,11) | 1,158 (0,93-1,64) | 1,42 |
| 8 copie | 4,464 (3,99-5,56) | 6,515 (5,44-8,37) | 1,46 |

Le ho rifatte io adesso sulla seconda CPU (carico 0,1-0,5, 5 corse per N, eseguibili `agw/lav/n*/obj-rtl-base`, log in
`/tmp/rev24/base-*.log`, tutte "G0 base: OK"): mediana 1,125 µs con 1 copia (1,38 volte la prima CPU) e 5,433 µs con 8
copie (1,22 volte). Quindi sulla seconda CPU Verilator da solo va 1,2-1,5 volte più piano, circa quanto cresce B
(1,29-1,66 volte).

Se il Verilator di lr10 rallenta come quello di PicoRV32, la velocità sulla seconda CPU con 8 agenti
(`python3 -I -c` con la formula della relazione, B = 59,46 e 59,76 µs):

| T_VER sulla seconda CPU | RT 0 | RT 10 µs |
| --- | --- | --- |
| uguale (come nella relazione) | 1,75 | 1,59 |
| 1,22 volte | 2,00 | 1,81 |
| 1,46 volte | 2,27 | 2,05 |

Basta che T_VER cresca di 1,11 volte perché la seconda CPU dia almeno l'1,87× della prima (RT 0, UVM 2020). Quindi il
calo a 1,59-1,75× non è dimostrato: viene dall'ipotesi che lr10 in Verilator vada alla stessa velocità su tutte e due le
CPU, mentre i dati della relazione dicono il contrario. Il valore per una CPU più lenta è più probabilmente uguale o
più alto, non più basso. La relazione scrive che T_VER non è misurato su nessuna delle due CPU, ma non dice che proprio
questo rende la differenza "secondo la CPU" un effetto della formula. Lo stesso vale per il conto delle quote (20% con
circa 4 agenti, 50% con 21-22): con T_VER fisso, sulla seconda CPU sarebbero circa 2 e 16-17 agenti.

**Perché MEDIO e non ALTO:** l'errore va dalla parte prudente (il numero scritto è più basso), la velocità è
etichettata STIMATA, e la tabella in cima e la decisione non cambiano.

**Come si sistema:**
- Scrivere che sulla seconda CPU B in µs è più alto, ma anche Verilator da solo è 1,2-1,5 volte più lento
  (`rtl-base`), quindi la velocità su lr10 per quella CPU non si può avere con il T_VER di un'altra macchina; dare B in
  rapporto a `rtl-base` della stessa CPU, oppure il 1,59-1,75× solo come "caso con T_VER invariato", non come "il
  numero secondo la CPU".
- Togliere "la velocità cambia di conseguenza" fra i NON verificati, o scriverlo con la stessa condizione.
- Il confronto modo 3 / modo 1 sulla seconda CPU (1,59-1,80× contro 1,75×) è un confronto relativo con lo stesso
  T_VER e resta giusto.

### BASSO 1. "Rapporto delle mediane 0,93-1,20" è in realtà la mediana dei rapporti; il rapporto delle mediane è 0,96-1,16

**Dove:** `agenti/RISULTATI.md`, "Conclusione" della sezione "Il modo 2 più caro" (r. 212-213: "rapporto delle
mediane 0,93-1,20") e "Correzioni del giro 3" (r. 297: "rapporto 0,93-1,20 (mediane)").

**Prova.** `analisi_alterna.py` calcola `statistics.median(q)` con `q = B3/B1` di ogni ripetizione: è la mediana dei
rapporti (0,927, 1,106, 1,201, 1,000; la tabella della relazione la chiama giusta, "B3 / B1 per ripetizione,
mediana"). Il rapporto delle mediane, dagli stessi file: 56,88 / 59,46 = 0,957; 69,44 / 59,76 = 1,162;
20,80 / 18,77 = 1,108; 24,00 / 23,91 = 1,004, cioè 0,96-1,16. "Entro il ±20%" resta vero con tutte e due.

**Come si sistema:** scrivere "mediana dei rapporti per ripetizione 0,93-1,20 (rapporto delle mediane 0,96-1,16)".

### BASSO 2. Anche le corse alternate del revisore del giro 3 sono sulla seconda CPU: il modo 3 della prima tabella non è mai stato rifatto alternato sulla prima CPU

**Dove:** `agenti/RISULTATI.md` r. 195-196: "Il modo 3 più basso del modo 1 in questa tabella non si ripete nelle
stesse ore (revisore esterno del giro 3: corse alternate con rapporto 0,89-1,06 ...)".

**Prova.** La macchina è ripartita alle 02:53:20 UTC del 22/12 (`/proc/stat`, `btime 1797908000`; `uptime` alle 03:40:55
dà 47 minuti). Lo script del revisore del giro 3 `/tmp/rev22/alterna.sh` è delle 02:57:25 e i suoi dati
`/tmp/rev22/alt.csv` delle 03:15:06: corse fatte dopo la ripartenza, cioè sulla seconda CPU. Le corse `rip-*` della
prima tabella sono dalle 02:41 alle 02:52 (`agw/lav/n1`, `n8`), prima della ripartenza. Quindi le due serie alternate
(revisore del giro 3 e `misure_alterna.csv`) sono tutte e due della seconda CPU. La conclusione non cambia (due serie
indipendenti danno lo stesso risultato), ma la frase fa pensare a un controllo nelle stesse condizioni della tabella.

**Come si sistema:** aggiungere "sulla seconda CPU, dopo la ripartenza delle 02:53" alla frase.

## Cosa ho controllato e trovato giusto

| Cosa | Prova | Esito |
| --- | --- | --- |
| Le due analisi nuove rifanno i file | `python3 -I analisi_alterna.py risultati/misure_alterna.csv` e `awk -F, -f analisi_alterna.awk ...`: `diff` vuoto con `analisi_alterna.txt` e `analisi_alterna_awk.txt` | vero |
| 60 corse valide, 621.533 cicli, impronta attesa, `UVM_ERROR 0` | "60 corse valide su 60"; log in `agw/alt/n8` (es. `corsa-rip-uvm20-3.log`: `UVM_ERROR : 0`, `UVM_FATAL : 0`) | vero |
| Le corse `rip` leggono davvero il file | `guscio_multi.cpp` r. 66-67 esce con "manca FNX_TRACCIA"; tutte le corse `rip` finiscono OK | vero |
| Corse alternate nell'ordine scritto | `misura_agenti.sh` gira prima sulle ripetizioni, poi sulle varianti; date dei log `agw/alt/n8` 03:18-03:31, `n1` 03:32-03:37 | vero |
| "A macchina ferma" | i lavori dei revisori del giro 3 finiscono alle 03:13 (`21-*`) e 03:15-03:17 (`22-*`, `/tmp/rev22`); il revisore di questo giro (`/tmp/rev23`) parte alle 03:40 | nessuna prova contraria |
| B della seconda CPU 18,77 / 23,91 e 59,46 / 59,76; tabella con mediane, da-a, rapporti, velocità | `analisi_alterna.txt` | vero |
| 1,6-1,9× con 8 agenti (1,59-1,91) e 2,2-2,5× con 1 agente (RT 0) come conto | prima CPU 1,67-1,91 e 2,43-2,52 (`analisi_agenti_awk.txt`), seconda 1,59-1,75 e 2,20-2,31 | vero come conto (la lettura "secondo la CPU": MEDIO 1) |
| B diversi del 29-66% fra le due CPU | 59,76/46,26 = 1,29; 59,46/42,89 = 1,39; 23,91/14,41 = 1,66; 18,77/11,29 = 1,66 | vero |
| "Entro il ±20%" e "entro circa il 10%" sulla velocità | rapporti 0,93-1,20; velocità modo 3 / modo 1: 1,59/1,75 = 0,91, 1,80/1,75 = 1,03 (RT 10: 0,91 e 1,03; 1 agente 0,97 e 1,00) | vero |
| "fino a 2,25 volte" | 104,09 / 46,26 = 2,25 | vero |
| 31% dei miss | 20,07 / 4.779,6 × 4.230,6 / 57,83 = 0,307 | vero |
| CPU nuova | `lscpu` di adesso uguale a `lscpu-22-12.txt` (2,80 GHz, L2 4 MiB in 4, L3 33 MiB) | vero |
| CPU di prima (2,1 GHz, L2 2 MiB per core, L3 260 MiB) | non c'è un `lscpu` del 21/12, ma `docs/rtl-fpga/luce-giro5-ia/RISULTATO.md` r. 84 (19/12) e `lab/rtl-fpga/luce-giro5-ia/risultati/parallelo-*.txt` danno la stessa CPU | coerente |
| `rifai_agenti.sh`: `GUS8` e modo 3 | provato con `bash -c 'set -euo pipefail ...'`: N "1 2 4 8" → modo 3 su 1 e 8, `GUS8` ripetizioni 4-8; "2 4" → niente modo 3, uscita 0; "1 2 4" → solo 1; `GUS8=0` salta | vero (BASSO 5 del giro 3 gstack risolto) |
| Tempi: 17 min per ripetizione con 8 copie, 1,4 h, 22 min modo 3, 0,5 h del giro 3 | 15 corse gus delle ripetizioni 4-8: 5.281,8 s = 1,47 h, 17,6 min l'una; 60 corse alternate 1.163 s = 19,4 min | vero (1,47 h scritto "circa 1,4": arrotondamento) |
| Ricetta per rifare le corse alternate | `agw/alt` ha `firmware.hex` e in `n1/`, `n8/` i collegamenti a `obj-*` e `multi.fnxm`, come scritto; `misura_agenti.sh` usa solo quelli | vero |

**I rilievi del giro 3 sono corretti davvero:**
- **MEDIO del giro 3 esterno** (modo 3 e modo 1 di giorni diversi, "o meno" non regge): corretto. Le corse alternate
  nuove danno rapporti 0,93-1,20, con il modo 3 sopra il modo 1 in 2 casi su 4: "o meno" non reggeva. Il "±6%" di quel
  revisore era troppo stretto rispetto ai dati nuovi; la relazione ha scritto giustamente ±20%.
- **BASSO 1** (31% e non meno del 10%): corretto, conto rifatto sopra.
- **BASSO 2** (tempi del modo 3 e schema di `rifai_agenti.sh`): corretto e sistemato (provato sopra).

## Tabella dei giri (revisore esterno)

| Giro | CRITICO | ALTO | MEDIO | BASSO | Esito |
| --- | --- | --- | --- | --- | --- |
| 1 esterno | 0 | 0 | 2 | 5 | PULITO |
| 2 esterno | 0 | 1 | 0 | 3 | NON PULITO |
| 3 esterno | 0 | 0 | 1 | 2 | PULITO |
| 4 esterno (questo) | 0 | 0 | 1 | 2 | **PULITO** |

Il MEDIO e i BASSI provati si correggono o si scrivono con il motivo. Per la regola del progetto la correzione ripassa
da un revisore nuovo.

## Cosa non ho verificato

- Quanto rallenta davvero Verilator con lr10 sulla seconda CPU: lr10 non è qui. Ho misurato solo PicoRV32
  (`rtl-base`), che rallenta 1,2-1,5 volte.
- Il modo 2 sulla seconda CPU (corse di 5-7 minuti con 8 copie): non l'ho rifatto. La relazione lo scrive come misura
  della prima CPU.

**Dove ho lavorato:** solo in `/tmp/rev24` (script `cpu.py`, uscite delle analisi, 10 log di `rtl-base`). Gli
eseguibili di `agw/lav` li ho solo lanciati. Nel repo ho scritto solo questo file, senza commit né push.
