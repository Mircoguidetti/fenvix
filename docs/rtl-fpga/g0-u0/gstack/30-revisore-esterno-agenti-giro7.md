# Revisore esterno, giro 7: correzioni del giro 6 (22/12/2026)

Revisore indipendente (un'altra istanza di Claude). Ha ricevuto solo i file e la domanda.

**Cosa ho guardato:**
- `git diff 72f31847 aac19990 -- lab/rtl-fpga/g0-u0/agenti`: 7 file, +65 −26 (`RISULTATI.md`, `analisi_alterna.py`,
  `analisi_alterna.awk` e i quattro `risultati/analisi_alterna*.txt`). La cartella di lavoro è uguale ad `aac19990`
  (`git status` vuoto per `agenti/`).
- I file interi di `lab/rtl-fpga/g0-u0/agenti/`: `RISULTATI.md`, le due analisi delle corse alternate, i dati in
  `risultati/` (`misure_alterna.csv`, `misure_alterna2.csv`, `misure_agenti.csv`, `analisi_alterna*.txt`).
- I rilievi dei giri prima, da `17-*` a `28-*` (in particolare `27-*` e `28-*`).

**La domanda:** le correzioni del giro 6 sono giuste? Il codice nuovo delle analisi (conteggio, guadagno, bootstrap) è
corretto? Quello che `RISULTATI.md` afferma ora nella risposta in breve, in "Su un'altra CPU", in "Condizione" e nella
sezione "Il modo 2 più caro" è vero e dimostrato dai dati e dal codice?

**Dove ho lavorato:** solo in `/tmp/rev30` (uscite rifatte in `out/`, conto mio in `calc/c.py`, prova
dell'ordinamento in `calc/ord.awk`). Nessuna corsa nuova: tutti i conti sono sui CSV salvati. `/home/claude/agw` non
l'ho toccato. Nel repo ho scritto solo questo file, senza commit né push.

## Esito: PULITO

**0 CRITICO, 0 ALTO, 0 MEDIO, 1 BASSO.**

Le correzioni del giro 6 sono giuste: i numeri del rumore ora escono da `analisi_alterna.py` (che rifà i file salvati
esattamente) e da `analisi_alterna.awk`; la risposta in breve e "Su un'altra CPU" danno i numeri delle due sessioni, e
tornano con un conto mio. Il codice nuovo calcola quello che dice. Resta una cosa piccola: il bootstrap in awk non è
ripetibile (il `srand(1)` non ha effetto con l'awk di questa macchina), quindi `analisi_alterna2_awk.txt` non si rifà
uguale e un numero della relazione (+9,5%) non è quello del file salvato (+9,4%). La conclusione non cambia.

## Rilievi

### BASSO 1. Il bootstrap di `analisi_alterna.awk` cambia a ogni corsa: il `srand(1)` non fissa niente

**Dove:**
- `agenti/analisi_alterna.awk` r. 5 ("srand(1)") e r. 39 (`srand(1); for (b = 1; b <= 20000; b++)`);
- `agenti/RISULTATI.md` r. 235-236 ("rifatti in `analisi_alterna2_awk.txt` (bootstrap con un altro generatore: da
  −4,1% a +9,5% e da −3,6% a +12,8%)"), r. 216 ("che danno gli stessi valori"), r. 368-369 ("i file in `risultati/`
  sono rifatti").

**Prova.**
- L'awk della macchina è mawk costruito con `arc4random`, che non si può seminare:
  ```
  $ mawk -W version   →  mawk 1.3.4 20240123 … random-funcs: arc4random_stir/arc4random
  $ ls -l /etc/alternatives/awk  →  /usr/bin/mawk   (anche nawk → mawk)
  $ mawk 'BEGIN{srand(1); print rand(), rand(); srand(1); print rand(), rand()}'
  0.719067 0.558383
  0.74922 0.0321707
  ```
  Due `srand(1)` di seguito danno numeri diversi.
- Rifatta l'analisi 5 volte su `misure_alterna2.csv` (con `misure_agenti.csv`), intervalli al 95% stampati
  (N=8 UVM 2017 | N=8 UVM 2020 | N=1 UVM 2017 | N=1 UVM 2020):
  ```
  -4.2..+9.5 | -3.6..+12.8 | -3.7..+4.6 | -3.0..+5.3
  -4.3..+9.4 | -3.7..+12.8 | -3.8..+4.7 | -3.0..+5.0
  -3.8..+9.4 | -3.7..+12.8 | -3.8..+4.6 | -3.2..+5.0
  -4.1..+9.4 | -3.7..+12.8 | -3.8..+4.6 | -3.0..+5.3
  -4.1..+9.4 | -3.7..+12.8 | -3.8..+4.6 | -2.8..+5.0
  ```
  `diff` con il file salvato `analisi_alterna2_awk.txt` non è mai vuoto (il file ha −4,1..+9,4, −3,6..+12,8,
  −3,8..+4,6, −3,0..+5,3). Per `misure_alterna.csv` (5 ripetizioni) l'uscita è sempre uguale al file salvato, perché
  con 5 ripetizioni i ricampionamenti diversi sono pochi.
- La relazione alla r. 236 scrive "da −4,1% a +9,5%", mentre il file che cita dice "da -4.1% a +9.4%"
  (`grep -o 'al 95% da [^;]*' risultati/analisi_alterna2_awk.txt`, prima riga).
- Le altre parti dell'uscita awk (mediane, rapporti, "sotto 1", guadagni, velocità) sono uguali a ogni corsa e
  uguali a Python: cambia solo l'intervallo.

**Perché BASSO:** la differenza fra una corsa e l'altra è al massimo 0,5 punti, tutti gli intervalli contengono lo 0 e
stanno dentro "da circa −4% a +13%"; la conclusione "modo 1 e modo 3 uguali entro il rumore" non cambia. Ma il secondo
modo, scritto come seminato, non si rifà uguale, e la relazione cita un valore che il file salvato non ha.

**Come si sistema:** in `analisi_alterna.awk` usare un generatore proprio con seme fisso al posto di `rand()` (per
esempio Park-Miller: `x = (x * 16807) % 2147483647; u = x / 2147483647`, con `x = 1` a ogni N; 16807 × 2^31 sta
sotto 2^53, quindi è esatto anche in mawk), rigenerare `analisi_alterna*_awk.txt` e copiare in `RISULTATI.md` r. 236
i numeri del file. In alternativa, togliere "srand(1)" dal commento e scrivere che l'intervallo awk cambia di qualche
decimo fra una corsa e l'altra, e citare i valori del file salvato.

## Cosa ho controllato e trovato giusto

| Cosa | Prova | Esito |
| --- | --- | --- |
| `analisi_alterna.py` rifà i file salvati | `python3 -I analisi_alterna.py` su `misure_alterna2.csv` e `misure_alterna.csv` (con `misure_agenti.csv`): `diff` vuoto con `analisi_alterna2.txt` e `analisi_alterna.txt` | vero (il seme 1 di Python è ripetibile) |
| Indici dei percentili | Python `gb[499]` e `gb[19499]` su 20.000 valori ordinati (base 0) = 500° e 19.500° valore; awk `G[500]` e `G[19500]` (base 1): gli stessi | corretto |
| Bootstrap a coppie | Python ricampiona gli indici e prende `b1[i]` e `b3[i]` insieme; awk prende `X1[j]` e `X3[j]`, costruiti nello stesso ciclo `for (k in r)`, quindi della stessa ripetizione | corretto |
| Ordinamento a mano in awk (`ordina`) | 200 vettori casuali da 1 a 300 valori, con ripetuti e negativi (`/tmp/rev30/calc/ord.awk`): "errori di ordinamento: 0" | corretto |
| Formula del guadagno | velocità modo 3 / modo 1 = (T_NOI + B1) / (T_NOI + B3) con RT 0, come nel codice; con la mediana dei rapporti B3 = q × B1 | corretto |
| "Sotto 1" vuol dire "il modo 3 costa meno" | il minimo di B1 è 52,99 / 51,03 µs con 8 agenti e 16,26 / 18,25 con 1 (conto mio): sempre positivo | vero |
| Bootstrap rifatto in un altro modo | conto mio (`/tmp/rev30/calc/c.py`, `random.choices`, 5 semi diversi, percentili con `statistics.quantiles`): 8 agenti da −3,8/−4,2 a +9,2/+9,4 (UVM 2017) e da −3,6/−3,8 a +12,8 (UVM 2020); 1 agente da −3,7/−3,8 a +4,5/+4,6 e da −2,9/−3,2 a +5,0/+5,3; giro 3 uguale ai file salvati | vero |
| "Condizione" r. 77-85 | 5 su 10 sotto 1 con 8 agenti (tutte e due le UVM); +0,78% e +0,62% (0,6-0,8% con RT 0); intervalli che uniti danno −4% … +13%; rapporti delle mediane 0,957 / 0,915 / 0,981 / 0,915; mediane dei rapporti 0,92-1,00; 1,77-1,79× e 1,61-1,62× contro 1,69-1,73× e 1,54-1,57× | vero |
| "Il modo 2 più caro" r. 228-239 | Python: −3,8..+9,4 e −3,8..+12,8 (8 agenti), −3,8..+4,6 e −3,0..+5,3 (1 agente), come scritto; 2-6% = +2,79% e +5,89%; dispari / pari 1,078 / 0,950 = 1,135 e 1,012 / 0,935 = 1,082 (8-13%); 104,09 / 46,26 = 2,25 | vero (tranne +9,5 dell'awk: BASSO 1) |
| Risposta in breve r. 34-36 | B modo 1 seconda CPU / prima CPU: giro 4 1,582 / 1,427 / 1,470 / 1,479 (43-58%), giro 3 1,663 / 1,659 / 1,386 / 1,292 (29-66%); B con 1 agente 17,86-23,91 µs, con 8 59,46-68,40; (B8 − B1) / 7 = 6,45 / 6,83 e 5,81 / 5,12 | vero (29-66%, 18-24, 59-68, 5,1-6,8) |
| "Su un'altra CPU" r. 58 | rtl-base con 1 copia 0,935 / 0,814 = 1,149 e 1,158 / 0,814 = 1,423; con 8 copie 6,506 / 4,464 = 1,457 | vero |
| Coerenza con "Cosa resta NON verificato" r. 246-249 | 43-58% e 29-66%, 1,15 o 1,42: gli stessi numeri della risposta in breve | vero |
| Tabella dei giri, riga 6 (r. 296) | `27-*`: 0/0/0/2 PULITO; `28-*`: 0/0/1/1 PULITO | vero |
| "Correzioni del giro 6" (r. 366-372) | ogni voce corrisponde al MEDIO 1 e al BASSO 1 di `28-*` e ai BASSI 1-2 di `27-*`, con la nota "±10%" | vero (sul "rifatti" dell'awk: BASSO 1) |
| Il MEDIO del giro 6 è risolto | `grep -n "revisori del giro 5"` in `RISULTATI.md`: resta solo nella storia delle correzioni del giro 5 (r. 359); i numeri ora citano `risultati/analisi_alterna2.txt` | vero |

## Tabella dei giri (revisore esterno)

| Giro | CRITICO | ALTO | MEDIO | BASSO | Esito |
| --- | --- | --- | --- | --- | --- |
| 1 esterno | 0 | 0 | 2 | 5 | PULITO |
| 2 esterno | 0 | 1 | 0 | 3 | NON PULITO |
| 3 esterno | 0 | 0 | 1 | 2 | PULITO |
| 4 esterno | 0 | 0 | 1 | 2 | PULITO |
| 5 esterno | 0 | 0 | 1 | 2 | PULITO |
| 6 esterno | 0 | 0 | 1 | 1 | PULITO |
| 7 esterno (questo) | 0 | 0 | 0 | 1 | **PULITO** |

Il BASSO provato si corregge o si scrive con il motivo; per la regola del progetto la correzione ripassa da un
revisore nuovo.

## Cosa non ho verificato

- Nessuna corsa nuova (un altro revisore lavora sulla macchina): tutte le prove sono sui CSV salvati.
- Non ho riletto le parti della relazione che il diff non tocca (tabelle del giro 1, cachegrind, prove rotte), se non
  per i numeri che le frasi cambiate citano.
- Non ho provato l'awk con un altro interprete (gawk non è installato): con gawk `srand(1)` sarebbe ripetibile, ma
  darebbe comunque numeri diversi da quelli salvati.
