# Revisore esterno, giro 6: correzioni del giro 5 (22/12/2026)

Revisore indipendente (un'altra istanza di Claude). Ha ricevuto solo i file e la domanda.

**Cosa ho guardato:**
- `git diff 47e76e88 72f31847 -- lab/rtl-fpga/g0-u0/agenti`: 4 file, +34 −8 (`RISULTATI.md`, `alterna_agenti.sh`,
  `analisi_alterna.py`, `analisi_alterna.awk`). La cartella di lavoro è uguale a `72f31847` (`git diff 72f31847` vuoto
  per `agenti/`).
- I file interi di `lab/rtl-fpga/g0-u0/agenti/`: `RISULTATI.md`, le due analisi delle corse alternate e i dati in
  `risultati/` (`misure_alterna2.csv`, `misure_alterna.csv`, `misure_agenti.csv`, `analisi_alterna*.txt`).
- I rilievi dei giri prima, da `17-*` a `26-*` (in particolare `23-*` per l'effetto dell'ordine, `25-*` e `26-*`).

**La domanda:** le correzioni del giro 5 sono giuste? Quello che `RISULTATI.md` afferma ora (risposta in breve, "Su
un'altra CPU", "Condizione", sezione "Il modo 2 più caro") è vero e dimostrato dai dati e dal codice?

**Dove ho lavorato:** solo in `/tmp/rev28` (conto mio in `calc/c.py`, CSV rotti `rotta_*.csv`, uscite delle analisi).
Nessuna corsa nuova: tutti i conti sono sui CSV salvati. `/home/claude/agw` non l'ho toccato. Nel repo ho scritto solo
questo file, senza commit né push.

## Esito: PULITO

**0 CRITICO, 0 ALTO, 1 MEDIO, 1 BASSO.**

Le correzioni del giro 5 sono giuste nel contenuto: "modo 1 e modo 3 uguali entro il rumore" è quello che i dati
dicono, tutti i numeri nuovi tornano con un conto mio, e il codice nuovo delle due analisi fa quello che dice. Restano
due cose: i numeri che reggono la frase nuova (5 su 10, intervallo al 95%) non vengono da un programma del repo
(MEDIO 1), e il 43-58% e l'1,15 volte sono ancora da soli nella risposta in breve e in "Su un'altra CPU" (BASSO 1).

## Rilievi

### MEDIO 1. Il "5 ripetizioni su 10" e l'intervallo al 95% (−4% … +13%) non escono da nessun programma del repo

**Dove:** `agenti/RISULTATI.md` r. 81-84 ("Condizione": "con 8 agenti il modo 3 costa meno in 5 ripetizioni su 10 …
intervallo al 95% del guadagno di velocità da circa −4% a +13%, bootstrap sulle ripetizioni dei revisori del giro 5") e
r. 230-232 ("Conclusione"); `Correzioni del giro 5`, r. 352-354.

**Prova.**
- `analisi_alterna.py` e `analisi_alterna.awk` stampano per ogni N mediane, minimo e massimo dei rapporti e mediane
  dispari / pari, ma non quante ripetizioni sono sotto 1 né un intervallo (uscite in `risultati/analisi_alterna2*.txt`,
  lette per intero). `grep -n "bootstrap\|sotto 1\|< 1"` su `agenti/*.py *.awk *.sh`: nessuna riga.
- I programmi che li calcolano sono `/tmp/rev25/calc/c1.py` e `/tmp/rev26/calc/s.py` (`ls -la`: ci sono, del 22/12
  05:06-05:07), fuori dal repo. `git ls-files` non li ha. `/tmp` si perde a ogni riavvio, e la macchina è già ripartita
  il 22/12 alle 02:53 (`uptime -s`).
- La regola del progetto (`CLAUDE.md`, "Calcoli e mercato"): "Ogni calcolo: scritto cosa si conta, fatto da un
  programma salvato con i dati, rifatto in un secondo modo indipendente."
- I numeri in sé sono giusti: il mio conto (`/tmp/rev28/calc/c.py`, 20.000 ricampionamenti delle ripetizioni, coppie
  tenute insieme) dà, con 8 agenti, 5 su 10 sotto 1 con tutte e due le versioni di UVM e un intervallo del guadagno di
  velocità con RT 0 da −4,1% a +9,3% (UVM 2017) e da −3,8% a +12,8% (UVM 2020).

**Perché MEDIO:** sono i numeri che reggono la correzione principale del giro 5, scritti nella risposta in breve, ma il
loro calcolo non è salvato con i dati né rifatto in un secondo modo nel repo. Non è ALTO perché i numeri sono veri e la
conclusione non cambia.

**Come si sistema:** aggiungere ad `analisi_alterna.py` il conteggio delle ripetizioni con B3/B1 sotto 1 e il
bootstrap (con il seme fisso) del guadagno di velocità, rifarli in `analisi_alterna.awk` (almeno il conteggio; il
bootstrap anche con `srand` fisso), rigenerare `risultati/analisi_alterna2*.txt` e citare quei file invece dei
"revisori del giro 5".

### BASSO 1. La correzione del 43-58% e dell'1,15 volte è fatta solo in "Cosa resta NON verificato"

**Dove:** `agenti/RISULTATI.md` r. 34-35 (risposta in breve: "Sulla seconda CPU … costa il 43-58% in più") e r. 57 ("Su
un'altra CPU": "con 1 copia 1,15 volte, MISURATO"). La correzione c'è solo alle r. 242-245.

**Prova.**
- `grep -n -E "43-58|1,15 volte|29-66"` su `RISULTATI.md`: r. 34 e r. 57 hanno ancora il valore della sola sessione
  del giro 4; il 29-66% e l'1,42 compaiono solo alle r. 244 e 357.
- Il BASSO 1 del giro 5 (`26-revisore-esterno-agenti-giro5.md`) indicava proprio questi due punti ("risposta in breve …
  Lo stesso per 'con 1 copia 1,15 volte' (rtl-base) in 'Su un'altra CPU'") e chiedeva "29-66%" e "1,15-1,42 volte".
- Conto mio sui CSV: con le corse del giro 3 (`misure_alterna.csv`) B modo 1 sulla seconda CPU è 18,77 / 23,91 µs
  (1 agente) e 59,46 / 59,76 (8); contro 11,29 / 14,41 e 42,89 / 46,26 della prima fanno 1,663 / 1,659 / 1,386 /
  1,292, cioè 29-66%; rtl-base con 1 copia 1,158 / 0,814 = 1,42. Quindi i due punti danno una precisione che i dati non
  danno, e la riga "ora c'è anche il 29-66% del giro 3" delle correzioni (r. 357) vale solo per una delle tre frasi.

**Perché BASSO:** il valore giusto è scritto più sotto nella stessa relazione e nessuna velocità cambia.

**Come si sistema:** alla r. 34 "costa il 29-66% in più (43-58% nella sessione del giro 4)", alla r. 57 "con 1 copia
1,15-1,42 volte secondo la sessione".

## Cosa ho controllato e trovato giusto

| Cosa | Prova | Esito |
| --- | --- | --- |
| Le analisi rifanno i file salvati, con il codice nuovo | `python3 -I analisi_alterna.py` e `awk -F, -f analisi_alterna.awk` su `misure_alterna2.csv` e `misure_alterna.csv` (con `misure_agenti.csv`): `diff` vuoto con i 4 file di `risultati/`; `analisi_alterna2.txt` uguale a quello di `47e76e88` | vero: il codice nuovo non cambia nessun numero |
| Codice nuovo: tutte le ripetizioni di un N tolte (BASSO 3 gstack del giro 5) | CSV con tutte le corse con 1 agente segnate ERRORE (`/tmp/rev28/rotta_n1.csv`): Python stampa "N=1: ATTENZIONE, nessuna ripetizione … N saltato", awk "N=1: nessuna ripetizione con tutte le 6 corse valide, N saltato"; nessuna riga con B 0,00 o `-nan`; N=8 resta uguale | corretto |
| Codice nuovo non rompe gli altri casi | una corsa ERRORE (`rotta_una.csv`, 8 agenti, rip-uvm20, ripetizione 4) e una riga mancante (`rotta_manca.csv`): tutte e due le analisi tolgono la ripetizione giusta, lo scrivono e danno gli stessi valori (61,93 / 59,73 e 67,08 / 62,85; 64,14 / 60,98 e 69,73 / 62,85) | corretto |
| awk: un N con sole corse non valide entra nel ciclo | `n[$1] = 1` è messo per ogni riga, valida o no, quindi l'avviso esce | corretto |
| Modo 1 = modo 3 entro il rumore (r. 81, 230) | conto mio: con 8 agenti 5 su 10 sotto 1 (UVM 2017 e 2020); intervallo del guadagno da −4,1% a +9,3% e da −3,8% a +12,8%: contiene 0 | vero (vedi MEDIO 1 per dove sta il calcolo) |
| 0,6-0,8% dalla mediana dei rapporti (r. 83, 232) | (T_NOI + B1) / (T_NOI + q × B1) − 1 con q = 0,988 e 0,991: +0,78% e +0,62% | vero |
| 2-6% dal rapporto delle mediane (r. 231) | +2,79% e +5,89% | vero |
| −4% … +13% (r. 83, 232) | unione dei due intervalli sopra | vero |
| Dispari / pari 0,950 e 0,935, 1,078 e 1,012 (r. 233) | `analisi_alterna2.txt` e conto mio | vero |
| Segno opposto al revisore gstack del giro 4 (r. 234) | `23-review-agenti-giro4.md` r. 123-124: ordine inverso 0,907 / 0,892, diretto 1,151 / 1,021; oggi diretto (dispari) 0,935 / 0,950, inverso (pari) 1,012 / 1,078 | vero |
| Quota 36,9-38,8% con T_VER fisso, 28,6-30,3% con T_VER × 1,458 (r. 66-67) | 63,04 / 170,91 = 36,9%, 68,40 / 176,27 = 38,8%; con T_VER × 1,458: 28,6% e 30,3%; prima CPU 28,4-30,0% (tabella r. 44) | vero |
| 29-66% del giro 3, "fino al 14%", 1,15 o 1,42 (r. 243-245) | sopra (BASSO 1); 20,57 / 23,91 = 0,860 (−14%), 68,40 / 59,76 = 1,145 | vero |
| Minuti in `alterna_agenti.sh` (r. 6) | somma di `secondi` in `misure_alterna2.csv`: 3,02 min per ripetizione con 8 copie, 0,87 con 1 | vero |
| Tabella dei giri, riga 5 (r. 291) | `25-*`: 0/0/1/3 PULITO; `26-*`: 0/0/1/2 PULITO | vero |
| Velocità della tabella del giro 4 e 2,29× (r. 217-225) | uguali a `analisi_alterna2.txt`, rifatte dal mio conto | vero |

**Le correzioni del giro 5, una per una:**
- MEDIO (gstack ed esterno, "un po' prudente 2-6%"): corretto nel contenuto, in tutti e due i punti (r. 81-84 e
  230-235); "prudente" non c'è più. Resta il MEDIO 1 su dove sta il calcolo.
- BASSO (gstack, quota con T_VER fisso): corretto, e "già" è tolto.
- BASSO (esterno, 43-58% da una sola sessione): corretto solo in "Cosa resta NON verificato": BASSO 1.
- BASSO (minuti di `alterna_agenti.sh`): corretto.
- BASSO (gstack, N con tutte le ripetizioni tolte): corretto e provato sopra.

**Nota, non rilievo.** "La posizione nella ripetizione pesa ancora circa ±10%" (r. 233): con i numeri di oggi fra
dispari e pari ci sono l'8% e il 13% (±4-6% intorno al centro); con le corse del revisore gstack del giro 4 il 14% e
il 27%. Preso sulle due sessioni "circa ±10%" regge; se si vuole essere precisi: "8-13% fra dispari e pari oggi, 14-27%
nel giro 4".

## Tabella dei giri (revisore esterno)

| Giro | CRITICO | ALTO | MEDIO | BASSO | Esito |
| --- | --- | --- | --- | --- | --- |
| 1 esterno | 0 | 0 | 2 | 5 | PULITO |
| 2 esterno | 0 | 1 | 0 | 3 | NON PULITO |
| 3 esterno | 0 | 0 | 1 | 2 | PULITO |
| 4 esterno | 0 | 0 | 1 | 2 | PULITO |
| 5 esterno | 0 | 0 | 1 | 2 | PULITO |
| 6 esterno (questo) | 0 | 0 | 1 | 1 | **PULITO** |

Il MEDIO e il BASSO provati si correggono o si scrivono con il motivo; per la regola del progetto la correzione
ripassa da un revisore nuovo.

## Cosa non ho verificato

- Nessuna corsa nuova (un altro revisore lavora sulla macchina): tutte le prove sono sui CSV salvati.
- Non ho riletto le parti della relazione che il diff non tocca (tabelle del giro 1, cachegrind, prove rotte), se non
  per i numeri che le frasi nuove citano.
