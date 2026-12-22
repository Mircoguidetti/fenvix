# Revisore esterno, giro 8: correzione del giro 7 (22/12/2026)

Revisore indipendente (un'altra istanza di Claude). Ha ricevuto solo i file e la domanda.

**Cosa ho guardato:**
- `git diff aac19990 aed4d5ff -- lab/rtl-fpga/g0-u0/agenti`: 3 file, +15 −6 (`RISULTATI.md`, `analisi_alterna.awk`,
  `risultati/analisi_alterna2_awk.txt`). HEAD è `aed4d5ff` e `git status` è vuoto per `agenti/`.
- I file interi `analisi_alterna.awk`, `analisi_alterna.py`, i dati in `risultati/` (`misure_alterna.csv`,
  `misure_alterna2.csv`, `misure_agenti.csv`, `analisi_alterna*.txt`) e `RISULTATI.md` (r. 76-90, 208-240, 285-380).
- I rilievi del giro 7: `29-review-agenti-giro7.md` (MEDIO 1) e `30-revisore-esterno-agenti-giro7.md` (BASSO 1), che
  sono lo stesso difetto: `srand(1)` di mawk non fissa i numeri.

**La domanda:** la correzione è giusta? `analisi_alterna.awk` dà sempre lo stesso risultato e rifà i file salvati? Il
generatore casuale è corretto? I numeri che `RISULTATI.md` cita da quei file tornano?

**Dove ho lavorato:** solo in `/tmp/rev32` (uscite in `out/`, copia con una riga di stampa in più `strum.awk`, conto mio
`pm.py`). Nessuna corsa di misura nuova. `/home/claude/agw` non l'ho toccato. Nel repo ho scritto solo questo file,
senza commit né push.

## Esito: PULITO

**0 CRITICO, 0 ALTO, 0 MEDIO, 0 BASSO.**

La correzione è giusta: awk ora dà sempre lo stesso file, rifà esattamente tutti e due i file salvati, il generatore è
il Park-Miller standard e passa il controllo pubblicato, e i numeri citati nella relazione sono quelli dei file.

## Rilievi

Nessuno.

## Cosa ho controllato e trovato giusto

| Cosa | Prova | Esito |
| --- | --- | --- |
| awk dà sempre lo stesso risultato | `awk` → `/usr/bin/mawk` ("mawk 1.3.4 20240123"). 5 corse di `awk -F, -f analisi_alterna.awk misure_alterna2.csv misure_agenti.csv`: 5 volte md5 `6f8c3db15b67c42e953d7d96c4325f91`; 5 corse con `misure_alterna.csv`: 5 volte `30d40b11564cadfd8d4e4c0487d95722` | vero |
| awk rifà i file salvati | `risultati/analisi_alterna2_awk.txt` ha md5 `6f8c3db1…` e `risultati/analisi_alterna_awk.txt` ha `30d40b11…`: uguali alle corse sopra | vero |
| Il generatore è Park-Miller giusto | in mawk, `SEME = (16807 * SEME) % 2147483647` dal seme 1: primi valori 16807, 282475249, 1622650073; il 10.000° è 1043618065, che è il valore di controllo di Park e Miller (1988, "Random number generators: good ones are hard to find", CACM 31(10)); lo stesso in Python con interi esatti. In 10.000 passi nessun valore non intero (i prodotti, sotto 16807 × 2^31 ≈ 3,6·10^13, stanno sotto 2^53) | vero |
| `caso()` sta in [0, 1) | `(SEME − 1) / 2147483646` con SEME da 1 a 2^31 − 2: in 2 milioni di estrazioni minimo 0,000000467, massimo 0,999999946, nessun indice `int(u × 10) + 1` sopra 10. Il controllo `if (j > nq) j = nq` non scatta mai; non fa danni | vero |
| Bootstrap, mediane, ordinamento e quantili di awk | ho preso da una copia di awk (`strum.awk`, una sola riga in più che stampa `s1` e `s3`) i valori di B modo 1 e B modo 3 nell'ordine in cui awk li usa, e ho rifatto il bootstrap in Python con lo stesso Park-Miller, `statistics.median`, `sort()` e il 500° e 19.500° valore (`pm.py`). Giro 4: −4,208/+9,452, −3,554/+12,834, −3,776/+4,557, −3,049/+5,017; giro 3: +1,980/+7,315, −12,404/+4,467, −8,120/+7,640, −8,560/+0,769. Arrotondati sono uguali, uno per uno, agli 8 intervalli dei due file awk salvati | vero |
| Python non è cambiato e rifà i suoi file | `python3 -I analisi_alterna.py` sui due CSV (con `misure_agenti.csv`): `diff` vuoto con `analisi_alterna2.txt` e `analisi_alterna.txt` | vero |
| Il resto della riga awk non cambia | il diff del file salvato tocca solo gli intervalli di N=8 UVM 2017 (−4,1/+9,4 → −4,2/+9,5) e N=1 UVM 2020 (+5,3 → +5,0); mediane, rapporti, "sotto 1", guadagni e velocità sono uguali a prima e alla tabella delle r. 218-223 | vero |
| r. 236: "Park-Miller con seme fisso: da −4,2% a +9,5% e da −3,6% a +12,8%" | il file salvato dice "al 95% da -4.2% a +9.5%" (N=8 UVM 2017) e "da -3.6% a +12.8%" (N=8 UVM 2020) | vero |
| r. 234-235 (numeri di Python) | `analisi_alterna2.txt`: −3,8/+9,4 e −3,8/+12,8 con 8 agenti, −3,8/+4,6 e −3,0/+5,3 con 1 | vero; l'intervallo awk di N=1 UVM 2020 (+5,0) la relazione non lo cita |
| r. 84: "da circa −4% a +13%" | Python −3,8 … +12,8; awk −4,2 … +12,8 | vero |
| r. 5-6 del commento di awk | dice Park-Miller con seme 1 e perché; il codice fa questo (`SEME = 1` prima di ogni bootstrap) | vero |
| Correzioni del giro 7 (r. 375-379) | "tre corse danno lo stesso file" (io ne ho fatte 5); "rifatti `analisi_alterna_awk.txt` e `analisi_alterna2_awk.txt`" (il primo è uguale a prima, il secondo cambia, tutti e due si rifanno); "−4,2% al posto di −4,1%" (vero; il +9,5% c'era già nella relazione e ora è anche nel file) | vero |
| Riga 7 della tabella dei giri (r. 297) | `29-*`: 0/0/1/0, PULITO; `30-*`: 0/0/0/1, PULITO | vero |
| Segreti nel diff | `git diff aac19990 aed4d5ff`, `grep -iE "api[_-]?key\|token\|secret\|password\|BEGIN .*KEY"`: l'unica riga trovata è nel testo del rapporto 29, che descrive la stessa ricerca; nessun segreto | vero |

## Note (non contate come rilievi)

- **Ordine delle ripetizioni.** Il bootstrap di awk prende le ripetizioni nell'ordine di `for (k in r)`, che in awk
  dipende dal programma (mawk, gawk...). Con mawk su questa macchina l'ordine è sempre lo stesso (10 corse, stesso md5).
  Con un altro awk i numeri potrebbero cambiare nell'ultima cifra; qui c'è solo mawk (`nawk` porta allo stesso mawk),
  quindi non l'ho potuto provare e non è un rilievo.
- **r. 216, "che danno gli stessi valori".** Vale per la tabella (mediane, rapporti, velocità); gli intervalli di
  Python e awk sono diversi di qualche decimo, e la r. 236 lo spiega ("un altro generatore").

## Giri del revisore esterno

| Giro | Bersaglio | CRITICO | ALTO | MEDIO | BASSO | Esito |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | commit `dd3df4ed` | 0 | 0 | 2 | 5 | PULITO |
| 2 | commit `55169eab` | 0 | 1 | 0 | 3 | NON PULITO |
| 3 | commit `699edbd7` | 0 | 0 | 1 | 2 | PULITO |
| 4 | commit `8dfd70e7` | 0 | 0 | 1 | 2 | PULITO |
| 5 | commit `47e76e88` | 0 | 0 | 1 | 2 | PULITO |
| 6 | commit `72f31847` | 0 | 0 | 1 | 1 | PULITO |
| 7 | commit `aac19990` | 0 | 0 | 0 | 1 | PULITO |
| 8 (questo) | `git diff aac19990 aed4d5ff` | 0 | 0 | 0 | 0 | **PULITO** |
