# 14c: gstack `review` (full review, `--all-specialists`) su RISULTATI-A2.md e i dati della misura A2 (22/12/2026)

Revisore indipendente (un'altra istanza di Claude). Ho ricevuto i file e la domanda, non le conclusioni di chi ha
scritto. Non ho letto `14b-revisore-esterno-risultati.md`, l'altra revisione.

## Cosa ha verificato / cosa NON ha verificato

- **Verificato (comandi rifatti su questa macchina, temporanei in `/tmp/a2-ris1c/`):**
  - `righe.py` rifatto sulle 22 uscite: dà byte per byte `risultati/a2-ingresso-verdetto.txt`;
  - `verdetto.py` rifatto: dà byte per byte `risultati/a2-verdetto.txt` (compreso 12,57 % e 5,48 %);
  - `controllo_verdetto.awk` rifatto: dà byte per byte `risultati/a2-verdetto-controllo.txt`;
  - `otto.py --matrice` rifatto sulle 22 uscite e sui 2 capi di lr10: dà byte per byte i 24 file di `risultati/a2-otto/`;
    `otto.awk` (con `-v dati=`) dà le stesse righe, con la stessa normalizzazione di `conto/prova_otto.sh` (24 su 24);
  - byte rifatti da me dalle matrici (`/tmp/a2-ris1c/byte.py`, scritto da capo): scrittore, lettore più carico e
    lettore medio per tutte e 22;
  - tutti i numeri di RISULTATI-A2.md, uno per uno, contro i file di dati (elenco sotto, "Confermati");
  - `controllo_verdetto.awk` contro `verdetto.py` su 650 ingressi a caso, con pareggi voluti (0 differenze);
  - quanto il verdetto dipende dal t_x, che è STIMATO (4 ingressi cambiati, sotto).
- **NON verificato:**
  - che il FNX-IR di A2 compilato da `misura.py` (impacchettato dentro il processo da `rocket.fnx`) sia byte per byte
    quello provato da `uguali.py` (`a2.fnx`): le uscite non scrivono l'impronta. Coincidono 140 registri nuovi e
    20.165 parole (vedi "Aperti");
  - non ho rifatto nessuna compilazione (`misura.py`, `corse.sh`), come chiesto;
  - la formula del t_x della fase 3a in sé: l'ho solo ricontrollata sui numeri (scrittura 834 ns = 8.960 B / 14,31 GB/s
    + 208 ns; `lo` 3.559,7 ns; `hi` = 1,5 × (834 + 2.304 + 1.599) + 404 = 7.509,5 ns);
  - gawk: non c'è sulla macchina, ho usato mawk 1.3.4 come l'autore.

## Come è andata la skill

- Skill: gstack → `review`, versione completa (sezioni `full-workflow.md`, `review-army.md`, `edge-case-audit.md`,
  checklist degli specialisti). Base del diff: `2996a840^`, il commit della misura (42 file, 1.419 righe).
- **Gate scan:** `gstack-gate-diff` su `2996a840^` elenca 4 pezzi, tutti fuori da questo commit (`fase3/banco/test_n1.py`,
  arrivato col merge `7f7b7a07`). Il commit A2 non tocca nessuna prova (`prova_*.sh`, `prove.txt`): l'ho controllato a
  mano, come dice la lezione salvata `gate-diff-misses-italian-test-names`. **Gate edits: none** (nessuna prova cambiata
  nel commit A2).
- **Banned terms:** nessuna lista nel repo.
- **Specialisti (`--all-specialists`):** in questa sessione non c'è lo strumento Agent, quindi non ho potuto lanciare
  un sotto-agente per ogni specialista. Ho applicato io, uno per uno, le liste di testing, maintainability,
  reliability, cross-cutting e simplification (le altre, security, performance, data-migration, api-contract,
  state-machines e design, non hanno niente su cui lavorare: niente rete, segreti, database, API o stati). I rilievi
  BASSO 5 e 6 vengono da qui.
- **Edge-case audit:** fatto qui (prove sugli ingressi strani del controllo awk, sotto).
- **Revisore esterno della skill:** `gstack-codex-probe preflight` → `CODEX_MODE: not_installed`. Io non ho lanciato
  un'altra istanza di Claude: sono già io l'istanza indipendente lanciata per questa revisione. Per la regola di
  CLAUDE.md il revisore esterno nuovo lo deve lanciare chi mi ha lanciato.
- **Punti di approvazione della skill:** Fix-First (passo 5) → non correggo, scrivo solo questo rapporto (come chiesto;
  deciso da Claude, da rivedere). Domanda sulle lezioni fra progetti → non ho cambiato la configurazione (deciso da
  Claude, da rivedere). Aggiornamento di gstack → non fatto (deciso da Claude, da rivedere).

## Confermati (rifatti dai dati, con il comando)

- **22 compilazioni:** in `corse.log` non c'è nessuna riga `FALLITA`; `corse.sh` sposta `.tmp` → `.txt` solo con
  uscita 0 (`&& mv`), e ogni `.txt` è uguale al suo `.log` (`cmp`: 0 differenze). Riavvii alle 01:56, 02:58 e 03:48
  (3) e limite di 2 h alle 05:48 (1): come scritto.
- **VCPL della fase 2:** oggi (a) a0 6.084 (k 80) e 5.135 (k 96) = `fase2/numeri/dati.txt` righe 10-11.
- **km1:** (a) sempre 113.539 (oggi) e 114.519 (A2) nei 3 ordini; (b) oggi 113.539 (a0) / 113.786 / 113.299, A2
  114.816 / 116.080 / 116.643, uguali a k 80 e a k 96 (parole 20.252 / 20.531 / 20.681 a tutti e due i k).
- **Matrici:** nei 6 file (a) di ogni circuito le 8 righe `coppie_da_` sono identiche (md5); fra oggi e A2 cambiano solo
  le righe 3 e 6; i valori delle tabelle (matrice di oggi, righe 3 e 6 di A2) sono quelli dei file.
- **Parole:** 34.865 → 20.165 (−42,2 %), contatori 15.694 → 994, stretti 10.315, registri nuovi 0 → 140;
  `parole_conto_mio` = `parole_scambiate` in tutte e 22, nessuna `ATTENZIONE`.
- **Byte (rifatti a blocchi da 64 B):** oggi (a) scrittore 35.840 B (FPGA 3), lettore più carico 9.792, medio 8.960;
  A2 (a) 8.960 (FPGA 3), 5.632, 5.312.
- **t_x:** fase 3a 5,71-13,92 µs (`lab/rtl-fpga/fase3a/RISULTATI.md` r. 73); oggi 5,73-10,82; A2 (a) 3,56-7,51;
  13,92 − 10,82 = 3,10 e 10,82 − 7,51 = 3,31; scrittura 2.713 → 834 ns.
- **VCPL, tabella della sez. 2:** tutti i campi giusti (es. k 96 A2 (a) 4.605 / 5.040 / 4.450 → 4.450-5.040). A k 96 a0
  la FPGA 3 passa da 5.135 a 4.124 e la più lenta diventa la 2 (4.605). Istruzioni a k 96: 2.178.792 → 2.210.472
  (+1,45 %).
- **Margini della sez. 1:** tutti i 24 numeri arrotondati giusti; "il caso peggiore di A2 (a) supera il migliore di
  oggi" di 0,201 (k 80) e 0,187 (k 96); rumori d'ordine 0,0183 / 0,0977 (k 80) e 0,0882 / 0,0963 (k 96); prodotto
  12,57 % × 5,48 % = 0,69 %.
- **375 MHz e senza spostamento (sez. 3):** giusti (il t_x non dipende dal clock: 375 = 1,5 × i margini a 250 MHz;
  VCPL senza spostamento A2 (a) 5.719-5.888 e 4.584-5.164, oggi (a) 6.084-6.294 e 5.376-5.948).
- **lr10:** fase 3a 0,14-0,94 e 0,17-1,11 (`lab/rtl-fpga/fase3a/RISULTATI.md` r. 130-131); oggi matrice vera 0,56-0,94 e
  0,67-1,11; capo "non toglie" 0,65-1,08 e 0,74-1,24; capo "toglie" 1,17-1,42 e 1,34-1,63: tutti nei file `a2-otto/`.
- **Contatori per FPGA:** FPGA 3 padrone di 2.048 contatori, FPGA 6 di 194 (`fase2/risultati/a2-contatori-k96.txt` r. 5),
  come dice il testo (mbus e sbus).
- **Uguaglianza dei FNX-IR:** `risultati/a2-uguali-64core.txt` dice `STRUTTURA UGUALE` e `UGUALI: OK`, 20 semi × 20 cicli,
  del commit `84389dd8` (prima della serie).
- **`controllo_verdetto.awk` rifà la regola giusta e da solo:** stesso ciclo (1e6 / 27.810 µs = 35,958), stesso margine,
  oggi (b) = a0 + s2 + s3, scelta della divisione di oggi con i due pareggi, confronto dei campi, "basta una divisione",
  "tutti e due i k". Su 650 ingressi a caso (`/tmp/a2-ris1c/fuzz2.py` e `fuzz3.py`; un terzo con valori ripetuti per
  avere pareggi; 5 con "tiene") dà la stessa divisione di oggi, gli stessi giudizi, lo stesso passa/non passa e lo
  stesso verdetto di `verdetto.py`: 0 differenze. Se manca una riga esce con 2 (`MANCA: righe di A2 b a k 96`).
- **Il verdetto non dipende dalla parte STIMATA:** con il controllo awk su ingressi cambiati, "A2 tiene" resta con t_x
  = 1.000 ns per tutti, con A2 senza nessun guadagno di t_x (t_x di oggi), con tutti i t_x × 1,5 e × 2.

## Rilievi

### MEDIO 1: sez. 4, r. 146, "0,20-0,40 a k 80" è sbagliato

Il testo dice "di 0,20-0,40 a k 80 e di 0,19-0,53 a k 96 (campo di A2 (a) meno campo di oggi)". Con i margini pesanti
di `a2-verdetto.txt`:

| k | min A2 − max oggi | max A2 − min oggi | min − min | max − max |
| --- | --- | --- | --- | --- |
| 80 | 0,201 | **0,430** | 0,236 | 0,395 |
| 96 | 0,187 | 0,526 | 0,339 | 0,374 |

A k 96 il testo usa la differenza fra campi (0,19-0,53). Con la stessa regola a k 80 viene **0,20-0,43**. 0,40 è il
"max − max", che però ha 0,24 come basso: nessuna regola dà 0,20-0,40. Il testo non dice neanche che sono i margini
pesanti: nel leggero il basso è 0,16 (k 80) e 0,14 (k 96). Il verdetto non cambia. Correzione: "0,20-0,43 a k 80",
e aggiungere "nel caso pesante".

### MEDIO 2: il verdetto e i margini hanno l'etichetta MISURATO, ma i margini sono STIMATI

- r. 3: "**Verdetto: A2 tiene** (MISURATO con il programma della regola …)";
- r. 39: "## 1. Il verdetto (MISURATO; margini = 250 MHz × (35,96 µs − t_x) / VCPL …)";
- r. 28, nello stesso file: "**STIMATO:** t_x … e quindi i margini".

I margini usano il t_x, che il documento stesso chiama STIMATO. Quanto pesa: il verdetto relativo regge anche
cambiando il t_x (prova sopra: t_x uguali, A2 senza guadagno di t_x, × 1,5, × 2: sempre "A2 tiene"), quindi la
conclusione non cambia. Ma le frasi assolute della sez. 4 ("anche il caso più sfavorevole di A2 (1,23 a k 80) sta
sopra 1") dipendono dal t_x: con tutti i t_x × 2 il pesante di A2 (a) a k 80 scende a 0,91-1,05 (comando:
`awk '!/^#/{$6=$6*2;$7=$7*2}{print}' a2-ingresso-verdetto.txt | awk -f a2/controllo_verdetto.awk`). Correzione:
"margini STIMATI (VCPL MISURATO, t_x STIMATO)", e scrivere che il confronto oggi/A2 regge anche senza il t_x.

### BASSO 1: r. 107, "cosa che il piano non si aspettava", e "A2 lo abbassa" vale solo in (a)

- Il piano, sez. 1 (`PIANO-A2.md` r. 15-16), riporta già i prototipi dei revisori: "Il VCPL a k 96 con la stessa
  divisione è venuto 5.058 … e 5.314 …, contro 5.376 di oggi (senza spostamento)", cioè più basso. La misura
  `A2-k96-a-a0.txt` dà `vcpl_senza_sposta 5058`, lo stesso numero. Il piano un abbassamento lo aveva visto (B2 era
  solo una paura).
- In (b) a k 96 il VCPL di A2 è più alto: A2 (b) 5.781-5.900, oggi (b) 5.135-5.798 (tabella r. 110-113). La frase va
  limitata a (a).

### BASSO 2: r. 119-120, i casi "strani" con k 80 sotto k 96 sono 3, non 2

Il testo ne nomina 2 (A2 (b) s1 5.009 < 5.838; A2 (a) a1 4.980 < 5.040). C'è anche A2 (b) s2: 5.741 (k 80) < 5.781 (k 96)
(`A2-k80-b-s2.txt` e `A2-k96-b-s2.txt`, riga `vcpl`).

### BASSO 3: r. 36-37, "rifatta da capo" non vale per la divisione di A2 k 96 (b) s2

`A2-k96-b-s2.txt` ha `metodo fissa (divisione riusata da div-A2-s2.pkl)`, mentre s1 e s3 a k 96 hanno `metodo kahypar`:
la divisione KaHyPar salvata dalla corsa interrotta delle 00:29 è stata riusata, non rifatta. Il dato tiene (stesso km1
116.080 e stesse 20.531 parole a k 80; `salva` scrive in `.nuovo` e poi `os.replace`, e `carica` controlla
l'impronta), ma la frase va precisata.

### BASSO 4: r. 46 e r. 147, "1,00-1,03" nasconde che oggi a k 80 sta sotto 1

Il minimo pesante di oggi a k 80 è 0,9984 (`a2-verdetto.txt`). Arrotondato a "1,00" proprio sulla soglia, "dove oggi il
caso pesante a k 80 sta a 1,00-1,03" (r. 147) fa leggere che oggi arriva all'obiettivo, e non è vero. Non tocca A2
(semmai fa sembrare oggi un po' meglio). Correzione: "0,998-1,03" oppure "1,00-1,03 (il minimo è 0,998, sotto 1)".

### BASSO 5: `controllo_verdetto.awk` non controlla l'ingresso e non ha una prova salvata

- Con `oggi 80 b s1` al posto di `s2`, l'awk dà `CONTROLLO: A2 tiene`, mentre `verdetto.py` si ferma (`attese le
  compilazioni ['s2', 's3'], trovate ['s1', 's3']`). Con i t_x scritti in µs invece che in ns, l'awk dà di nuovo
  `CONTROLLO: A2 tiene`, mentre `verdetto.py` si ferma (`t_x sotto 1000 ns`).
- Il ciclo è scritto a mano (`per = 1e6 / 27810`), non letto da `fase2/numeri/dati.txt` come fa `verdetto.py`. Se
  l'obiettivo cambia, i due conti non sono più d'accordo (e lo si vedrebbe).
- Nessuna `prova_*.sh` lancia il controllo (`grep -rn controllo_verdetto` lo trova solo in RISULTATI-A2.md).
- La logica è giusta (650 ingressi, 0 differenze) e sull'ingresso vero il risultato è giusto. Il controllo serve a
  rifare la regola, non a controllare l'ingresso, che `verdetto.py` già controlla: per questo è BASSO.

### BASSO 6: r. 28, il percorso `fase3a/RISULTATI.md` porta al posto sbagliato

Il documento sta in `docs/rtl-fpga/fase3a/a2/`, ma il file citato è `lab/rtl-fpga/fase3a/RISULTATI.md`
(`docs/rtl-fpga/fase3a/RISULTATI.md` non esiste: `ls docs/rtl-fpga/fase3a/` → `PIANO-3a.md a2 gstack`). Correzione:
scrivere il percorso intero.

## Aperti (cosa li deciderebbe)

1. **Il FNX-IR misurato è quello provato?** `misura.py` impacchetta `rocket.fnx` nel suo processo; `uguali.py` ha provato
   `a2.fnx`. Lo decide un confronto di impronte: `impacchetta.py` su `rocket.fnx` (sha256 `cc58e734…`) e sha256 del
   testo che ne esce, contro sha256 di `a2.fnx`. Coincidono già 140 registri nuovi e 20.165 parole, quindi è
   probabile, ma non l'ho rifatto.
2. **Il basso del "per caso" (prodotto, 0,69 %)** vale solo se i due eventi (k 80 e k 96) non vanno uno contro l'altro.
   Con le stesse divisioni è ragionevole, ma non è provato. Lo decide una simulazione con i due k insieme, con gli
   stessi q ed e per k 80 e k 96 (il numero è STIMATO e non entra nel verdetto).
3. **Perché il VCPL scende con A2:** il documento lo dice già come non verificato. Lo decide il tempo per core della
   FPGA 3 (oggi contro A2 a0), che il compilatore ha già in `info`.

## Pre-Landing Review: 8 issues (0 critical, 8 informational)

Nel formato della skill i MEDIO e i BASSO sono INFORMATIONAL: nessuno è un errore di comportamento del codice.
- [INFORMATIONAL] (9/10) docs/rtl-fpga/fase3a/a2/RISULTATI-A2.md:146: "0,20-0,40 a k 80" dovrebbe essere 0,20-0,43 (MEDIO 1)
- [INFORMATIONAL] (9/10) docs/rtl-fpga/fase3a/a2/RISULTATI-A2.md:3,39: verdetto e margini marcati MISURATO, ma i margini sono STIMATI (MEDIO 2)
- [INFORMATIONAL] (8/10) docs/rtl-fpga/fase3a/a2/RISULTATI-A2.md:107: "il piano non si aspettava" contro PIANO-A2 r. 15-16; vale solo in (a) (BASSO 1)
- [INFORMATIONAL] (9/10) docs/rtl-fpga/fase3a/a2/RISULTATI-A2.md:119: manca il terzo caso, A2 (b) s2 5.741 < 5.781 (BASSO 2)
- [INFORMATIONAL] (9/10) docs/rtl-fpga/fase3a/a2/RISULTATI-A2.md:37: A2 k 96 (b) s2 ha riusato la divisione salvata (BASSO 3)
- [INFORMATIONAL] (8/10) docs/rtl-fpga/fase3a/a2/RISULTATI-A2.md:147: 0,998 arrotondato a 1,00 sulla soglia (BASSO 4)
- [INFORMATIONAL] (9/10) lab/rtl-fpga/fase3a/a2/controllo_verdetto.awk:5: niente controlli dell'ingresso, ciclo scritto a mano, nessuna prova salvata (BASSO 5)
- [INFORMATIONAL] (9/10) docs/rtl-fpga/fase3a/a2/RISULTATI-A2.md:28: percorso `fase3a/RISULTATI.md` sbagliato (BASSO 6)

Gate edits: none (il commit 2996a840 non tocca prove né file golden; i 4 pezzi della scansione sono del merge 7f7b7a07).

## Esito

**PULITO** (0 CRITICO, 0 ALTO). Rilievi: CRITICO 0, ALTO 0, MEDIO 2, BASSO 6. Tutti i numeri della misura e del verdetto
tornano dai file. Il verdetto "A2 tiene" segue dai dati e dalla regola del piano, e regge anche cambiando la parte
STIMATA (t_x). `controllo_verdetto.awk` rifà la regola da solo e nel modo giusto. Da correggere: un numero della
sez. 4 (0,40 → 0,43), l'etichetta MISURATO del verdetto e dei margini, e i sei punti bassi. Le correzioni devono
ripassare da un revisore nuovo.
