# Revisore esterno del piano `PIANO-KO-FINE.md`, giro 3 (21/12/2026)

Domanda: il piano è corretto e completo per misurare in modo onesto ed equo se il knock-out più fine porta il
guadagno da 1,095 a 1,15 con 266 core?

Cosa ho fatto: ho letto il piano (versione con le correzioni dei giri 1 e 2), `RISULTATI-RISVEGLIO.md`, i rapporti
`gstack-ko-fine/01-04`, `knockout.py` e `base_stesso_compilatore.py`. Ho letto `risultati/risveglio.json`,
`risveglio-base.json` e `test3-knockout.json` con piccoli script Python. Ho fatto girare `knockout.ingressi_di` e
`knockout.knockout` su un FNX-IR piccolo, fuori dal repo (`/tmp/rev3/regola.py`). Nessuna misura sul chip: i
`.fnx` non ci sono. Nessun file del repo modificato, tranne questo rapporto.

Numeri del piano ricontrollati e giusti (`risveglio-base.json`): intero M1 k = 12 VCPL 3.954; S' M1 k = 11
41.323 istruzioni; obiettivo 39.360; tetto 3.245; guadagno S' 1,0954 con C = 266.

## Rilievi

### 1. ALTO: la regola nuova degli ingressi sposta sull'host logica che sta fuori da S', e il verdetto la conta come guadagno del knock-out fine

Il piano, r. 54-61, cambia la regola per tutte le varianti: la logica tolta è "viva nell'intero e non viva nella
variante", e all'host vanno i valori letti da quella logica. La regola vecchia (`ingressi_di`, `knockout.py`
r. 173-195) manda all'host i valori nati fuori da S e letti dentro S, e li tiene calcolati nel chip
(`radici_in_piu`, r. 208 e 258).

La differenza la misuro su un esempio piccolo (`/tmp/rev3/regola.py`). Due registri `x/a` e `x/b` stanno fuori da
S'. Un `add` `x` li somma e lo legge solo il registro `w/r` dentro S'.

- Con la regola vecchia l'ingresso è `[%3]` (la somma), 8 bit, e **1 operazione resta nel chip**.
- Con la regola nuova la logica tolta è `[%3, %4]`, gli ingressi sono `[%1, %2]`, 16 bit, e **0 operazioni
  restano nel chip**.

Quindi con la regola nuova la logica fuori da S' che serve solo a S' passa all'host. Il chip ha meno istruzioni e
il guadagno sale. La regola nuova però non toglie nessuna costante in più: quel lavoro lo fa l'host, e il costo
dell'host il piano non lo misura (r. 139).

Perché questo pesa sul verdetto: la regola di decisione (r. 89) guarda solo il numero assoluto di F-provato
(≥ 1,15). Non chiede che il guadagno venga dalle costanti nuove. Il piano ricalcola S' con la regola nuova
(r. 60-61) solo "per vedere", e il verdetto non usa quel numero. I dati dicono anche che le costanti dentro le 11
istanze di F-provato non bastano:

- Costi L2 in `test3-knockout.json` `AB_misura.top20`. Fuori dalla top20 ho preso 0 come minimo e 44 come
  massimo.
- Le 11 istanze di F-provato valgono 795-1.015 (`tlb_pmp` 495, `pma` 111, `nodeIn_r_deq_q` 52,
  `nodeOut_ar_deq_q` 47, `nodeOut_c_q` 46, `qs_queue_3` 44, più 5 istanze fuori dalla top20).
- Tutto W vale 2.796-3.060. Le 11 istanze sono quindi il **26-36%** di W.
- Per arrivare a 1,15 serve circa il 60% (1.963 su 3.245 istruzioni, r. 13).

Togliere tutta la logica propria delle 11 istanze darebbe circa 840-1.180 istruzioni su 1.963. È una STIMA: ho
convertito il costo L2 in istruzioni in proporzione. Il giro 2 (`03-...` r. 107) l'aveva già scritto, ma il piano
non lo riporta. Se esce VIVA, almeno 780 istruzioni circa devono venire da altro: la regola nuova degli ingressi,
la pulizia F2, coni fuori da W. Il piano scriverebbe "VIVA" per il knock-out fine senza dire quale parte lo ha
dato.

Correzione possibile:

- far decidere il verdetto sul guadagno di F-provato rispetto a S' **con la stessa regola degli ingressi e la
  stessa pulizia**, e ricalcolare la soglia su quella base;
- scrivere a parte quanto dà il solo cambio di regola (S' nuovo contro S' vecchio) e i bit per l'host in più;
- dire nel piano, prima della misura, che dentro W le costanti di F-provato arrivano al più a circa il 26-36% di W.

### 2. MEDIO: la regola del lascia-uno-fuori confronta i carichi, non le costanti, quindi 4 istanze di F-provato non sono mai controllate

Regola (r. 90-91): il lascia-uno-fuori di F-provato "non deve rompere costanti in carichi dove il metodo a grana di
istanza non rompe".

Ho controllato con uno script su `risveglio.json` (chi sveglia ogni istanza di W). Nel lascia-uno-fuori, il metodo
a grana di istanza rompe sempre **C1, C2, C3, C5 e C7**: ognuno sveglia da solo un'istanza (`fpmu`, `intsource`,
`ptw`, `wrapped_error_device`, `TLBroadcastTracker_1`). Su questi 5 carichi, quindi, la regola lascia passare ogni
rottura di F-provato.

Le 4 code della porta MMIO (`nodeIn_r_deq_q`, `nodeOut_ar_deq_q`, `qs_queue_3`, `Queue1_BundleMap_1`) sono in
F-provato perché le svegliano 2 o più carichi. Ma le svegliano solo C2, C3 e C5, cioè tre dei carichi lasciati
passare. Una costante di quelle code imparata senza C3 e rotta da C3 non cambia il verdetto: C3 risulta già
"rotto" a grana di istanza per via di `ptw`, che F-provato non tocca. Lo stesso vale per C2 e C5. Per
`Queue8_BundleMap_16` conta solo C8 (C3 e C7 passano). Le 4 code valgono 143-187 in costo L2.

Correzione: confrontare le rotture **istanza per istanza** (o costante per costante), oppure chiedere zero
rotture di F-provato nel lascia-uno-fuori.

### 3. BASSO: riga ripetuta

Le r. 94-95 ripetono "si scrive quante istruzioni mancano e la strada per arrivarci); **< 1,06 non serve** come
leva da sola." È un errore di testo, non cambia la misura.

## Controllati e giusti

- Correzioni del giro 2: le `memr` non diventano mai costanti (r. 45-47); una memoria letta dalla logica tolta si
  sostituisce con le sue `memr` (r. 57-58); il verdetto si decide con F-provato; il secondo conto non conta le
  `const`; i carichi sono 11.
- Con la regola nuova gli ingressi sono già vivi nella variante (stanno fuori dalla logica tolta), quindi passarli
  come radici cambia l'insieme solo per le `memr` aggiunte. Il ciclo "si ripete finché non cambia" finisce.
- Ogni variante si confronta con l'intero con la stessa pulizia, e `velocita` prende il k migliore di ognuna:
  il confronto è equo fra le varianti.
- Piano B con il commit `559e3dca`: `knockout.py` (r. 20-22) carica compilatore e interprete dalla propria
  cartella, quindi copiare `ko_fine.py` nella copia a parte è corretto.

## Esito

**NON PULITO**: 0 CRITICO, 1 ALTO (rilievo 1), 1 MEDIO (rilievo 2), 1 BASSO (rilievo 3).
