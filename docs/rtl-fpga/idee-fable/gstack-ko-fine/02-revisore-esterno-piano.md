# Revisore esterno del piano `PIANO-KO-FINE.md` (21/12/2026)

Domanda: il piano è corretto e completo per misurare, in modo onesto ed equo, se il knock-out più fine porta il
guadagno da 1,095 a 1,15 con 266 core?

Cosa ho fatto: ho letto il piano, `RISULTATI-RISVEGLIO.md`, `PIANO-RISVEGLIO.md`, `knockout.py`, `risveglio.py`,
`due_rocket.py` e `base_stesso_compilatore.py`. Ho letto con piccoli script Python `risultati/risveglio.json`,
`risveglio-base.json` e `test3-knockout.json`, e ho guardato `git log` e `git diff 559e3dca HEAD` del compilatore.
Non ho fatto misure sul chip, perché i `.fnx` non ci sono. Non ho modificato nessun file del repo, tranne questo
rapporto.

Controllati e giusti: 41.323 − 39.360 = 1.963 istruzioni (circa 1.960), 1.963 / 3.245 = 60% (`soglia_1_15` di
`risveglio-base.json`); 101 − 16 = 85 istanze. In `knockout.knockout` un registro messo a costante non fa più da
radice (`if v in costanti: continue` prima di seguire `next`), come dice il passo 3. I file e le config citati
esistono (`installa-rocket.sh` r. 74 `gen-default-prova2`, `genera_fpu.sh` r. 13 `gen-default-fpu`,
`fase1/risultati/installa-rocket.txt`). Le circa 300 compilazioni (6 varianti × 49 k) sono coerenti con i tempi
salvati: 4-6 s per M1 e 8-11,5 s per M2 (`risveglio-base.json`, campo `secondi`).

## Rilievi

### 1. ALTO: il carico tenuto fuori C8 non prova le istanze dove deve nascere la maggior parte del guadagno

Il piano usa C8 come prova che le costanti nuove reggono (passo 4, "Se C8 diverge... vale solo come tetto"). Le
costanti si imparano su A, B e C0-C7 (passo 2). Però C8 non sveglia 9 delle 16 istanze di W: in C8 nessuna porta
di queste istanze è diversa dalla costante di A (`risveglio.json`, `carichi.C8.sveglie`). Per queste 9 istanze,
quindi, C8 si trova nella stessa situazione di A (istanza spenta) e non prova nessuna delle costanti imparate
mentre l'istanza lavora. Cinque di queste istanze sono svegliate da **un solo** carico:

| istanza di W | svegliata da (C0-C7) | cicli diversi | C8 | costo L2 su A (`test3-knockout.json`, top20) |
|---|---|---|---|---|
| `ptw` | solo C3 | 12.629 | no | 1.156 |
| `fpuOpt/fpmu` | solo C1 | 12.435 | no | 534 |
| `cbus/wrapped_error_device` | solo C5 | **1** | no | 226 |
| `TLBroadcastTracker_1` | solo C7 | 203.038 | no | 85 |
| `clint_domain/intsource` | solo C2 | 12.659 | no | < 44 |
| 4 code MMIO | C2, C3, C5 (spesso 1 ciclo) | 1-12.796 | no | 52 + 47 + 44 + < 44 |
| 7 istanze (`pma`, `tlb_pmp`, `nodeIn_b_q`, `nodeOut_c_q`, 3 `Queue8`) | C0-C7 | | **sì** | 652-828 |

Conto (script Python su `test3-knockout.json` e `risveglio.json`; per le istanze fuori dalla top20 ho preso 0 come
minimo e 44 come massimo): le 9 istanze non svegliate da C8 valgono 2.144-2.232 unità L2, le 7 svegliate da C8
652-828. Quindi le 9 istanze non svegliate da C8 sono il **72-77%** del costo di W. Il costo L2 è attribuito su A
ed è solo una misura di quanto pesa ogni istanza, non le istruzioni compilate (relazione STIMATA). Anche se il
knock-out fine togliesse il 100% delle 7 istanze provate da C8 (al più il 28% circa), non arriverebbe al 60% che
serve. **Un VIVA (≥ 1,15) poggerebbe per forza, per almeno metà, su costanti mai provate su un carico tenuto
fuori**, imparate in gran parte da un solo programma (una sola tabella delle pagine in C3, una sola lettura di 1
ciclo dal dispositivo d'errore in C5). È proprio il caso in cui, a grana di segnale, una costante "vale" solo
perché quel programma non ha mosso quel bit. Il piano lo presenta come provato sul tenuto fuori: non lo è.

Correzione proposta (da decidere): (a) riportare il guadagno separato fra le costanti nelle 7 istanze provate da C8
e quelle nelle altre 9; (b) per le istanze svegliate da un solo carico, un secondo carico tenuto fuori per ogni
funzione, con parametri diversi (C3 con più pagine o un altro livello, C1 con altre conversioni, C5 con un'altra
dimensione o un altro indirizzo, C2 con un altro timer, C7 con un'altra dimensione); oppure (c) una regola scritta
prima: VIVA solo con le costanti provate fuori campione, il resto vale solo come tetto.

### 2. MEDIO: con il piano B (compilatore del 17/12 in un `git worktree`), `ko_fine.py` nel repo principale usa comunque il compilatore di oggi

`knockout.py` r. 21-22 e `due_rocket.py` r. 20 mettono in `sys.path` `fase1/fnxir` e `fase2/compilatore`, presi
dalla **propria** cartella (`QUI`). Il piano mette `ko_fine.py` in `lab/rtl-fpga/idee-fable/` del repo
principale e usa `knockout.py` e gli altri "da fuori, così come sono". Così un worktree di `559e3dca` non viene mai
usato, a meno che `ko_fine.py` non sia copiato e lanciato **dentro** il worktree. Il piano non lo dice e non chiede
di rifare la prova (b) nel worktree. Il piano B è quasi certamente la strada che si prenderà: da `559e3dca` a HEAD
il compilatore è cambiato (`git diff --stat`: 15 file, +2.638 righe; `compila_fpga` ora ha `sposta=True` di serie
e con F = 1 lo passa a `compila.compila`), e `converti.py` è cambiato molto con N5 (fino al 21/12). Che il VCPL
3.954 non torni con il compilatore di oggi non l'ho verificato con una compilazione.
Correzione: scrivere che nel piano B si lanciano `ko_fine.py` e i moduli riusati dal worktree, e che lì si rifà
la prova (b).

### 3. BASSO: con la pulizia F2 la base cambia, ma il piano non lo dice nella regola né nella soglia

Il passo 5 confronta le istruzioni con "la soglia di circa 39.400". Quella soglia è calcolata contro l'intero con
la pulizia di oggi (intero M2 k = 24, VCPL 3.923, `soglia_1_15`) e non vale per F2, dove anche l'intero cambia. Il
piano compila S' con la pulizia F2, ma la regola non chiede di scrivere S'-F2 contro intero-F2 come nuova base
(il posto di 1,095). Senza questo, una parte del guadagno dovuta solo alla pulizia si conta come guadagno del
knock-out fine. Correzione: soglia rifatta per F2, e la base S'-F2 contro intero-F2 scritta accanto al risultato.

### 4. BASSO: il "secondo modo" rifà solo l'aritmetica

`ko_fine_conto.sh` (awk) ricalcola il guadagno dalle stesse tabelle JSON. È indipendente per il massimo e la
divisione, ma non per la cosa nuova: quante istruzioni toglie il knock-out fine. Correzione possibile: un secondo
conto del taglio, per esempio il costo L2 della logica tolta con `costo.costi` (come `costo_attribuito`),
confrontato con la differenza di istruzioni compilate.

### 5. BASSO: il passo 4 non prova contro l'originale l'intero con la pulizia F2 e S' con la pulizia F2

La pulizia F2 è codice nuovo (`ko_fine.py`). Il passo 4 controlla solo "il knock-out", non l'intero con la pulizia
F2 né S' con la pulizia F2, che entrano nella base del confronto. Il costo è basso: due `confronta` in più per
carico.

## Esito

**NON PULITO**: 0 CRITICO, 1 ALTO (rilievo 1), 1 MEDIO, 3 BASSI. Il resto del piano (conti della soglia, uso del
codice esistente, stesso compilatore per tutte le varianti, regole scritte prima, F2 applicata anche all'intero)
l'ho controllato e regge.
