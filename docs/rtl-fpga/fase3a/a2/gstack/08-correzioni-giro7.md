# A2, correzioni dopo il giro 7 (21/12/2026)

Il giro 7 è **PULITO** per tutti e tre i revisori (0 CRITICO, 0 ALTO):
- `07a-plan-eng-review.md` (gstack `plan-eng-review`): 1 MEDIO, 2 BASSI;
- `07b-revisore-esterno.md` (revisore esterno): 2 MEDI, 5 BASSI;
- `07c-review-verdetto.md` (gstack `review`, full, `--all-specialists`): 4 BASSI.

Medi e bassi si correggono qui e la correzione torna a un revisore nuovo (giro 8).

## Cosa ha verificato / cosa NON ha verificato

- **Verificato (MISURATO, eseguito):**
  - `bash lab/rtl-fpga/fase3a/a2/prova_verdetto.sh` → `PROVA VERDETTO: OK` (circa 90 s);
  - `python3 -I lab/rtl-fpga/fase3a/a2/mutanti_verdetto.py 4` → prima la prova sul programma vero (OK), poi i
    mutanti: il numero è nel file `lab/rtl-fpga/fase3a/risultati/a2-mutanti-verdetto.txt`;
  - "per caso" sui casi di prova: 5,19 % (sb = 0), 9,65 % (sb ≈ 4 sa), 16,61 % (rumore d'ordine solo in A2, sb = sa
    di A2). Conti indipendenti dei revisori: 5,22-5,24 %, 9,54-9,60 %, 16,7 % (`p_asim` di 07a).
- **NON verificato:** quanto valgono davvero i rumori sul 64 core (passo 4); il modello normale è una scelta.

## Rilievi e correzioni

| Rilievo | Voto | Correzione | Prova |
| --- | --- | --- | --- |
| 07a MEDIO 1, 07b MEDIO 1, 07c R3: "sale verso il 18 %" ma il programma stampa 10 % | MEDIO | il modello usa un rumore d'ordine per circuito: sa di oggi da oggi (a), sa di A2 da A2 (a). Così il caso "oggi fermo, A2 varia" dà 16,61 % (07a: 16,7 %). Testo del programma e del piano riscritto | caso 20; mutante M17e |
| 07b MEDIO 2: il piano vuole 375 MHz, senza spostamento e lr10, che `verdetto.py` non fa | MEDIO | piano sez. 3 e passo 5: il verdetto è solo 64 core, 250 MHz, con lo spostamento; gli altri numeri li stampa `otto.py`, solo da guardare | testo |
| 07a BASSO 1: passo 3, quattro controlli senza mutante | BASSO | passo 3: mutanti per uscita, operazione e larghezza di un nodo, larghezza/init/`interno` di un registro normale | da provare con `uguali.py` |
| 07a BASSO 2: chi passa i t_x da `otto.py` a `verdetto.py` | BASSO | passo 5: file per compilazione da `misura.py`, `otto.py --matrice`, `a2/righe.py` che scrive l'ingresso e si ferma se manca una riga | testo |
| 07b BASSO 1, 07c R2: controlli dell'ingresso senza caso (circuito, k, divisione, campi in più, commenti, leggero appena sopra il pesante) | BASSO | casi 22 e 23 | mutanti M38, M38b, M39, M40, M14e |
| 07b BASSO 2: "per caso" ripetibile e preciso | BASSO | il numero si stampa con 2 decimali; caso 18: due corse uguali e valore del seme 1 | mutanti M17g (1.000 prove), M17h (senza seme) |
| 07c R2: `abs` al posto di `max(0, …)` | BASSO | caso 19 (oggi (b) varia meno di (a) → sb = 0) | mutante M17f |
| 07b BASSO 3: t_x in µs nel campo dei ns passa | BASSO | t_x sotto 1.000 ns → uscita 2 (un viaggio PCIe è 1,37 µs, MISURATO nella fase 3a) | caso 23 (`5135 8 14`); mutanti M14b, M14d |
| 07b BASSO 4, 07c R3, 07c R2: l'avviso vale per A2 (b) e mai per gli insiemi giusti; avviso sempre o con 2 uguali | BASSO | avviso solo per oggi (a) e A2 (a), quando i 3 margini sono uguali; dice che il rumore d'ordine di quel circuito è 0 | casi 8, 20, 21; mutanti M36, M36b-d |
| 07b BASSO 5, 07c R4: file non UTF-8, VCPL 1e-310, obiettivo 1e-320 → traceback | BASSO | lettura UTF-8 con uscita 2; margini e ciclo devono essere finiti | caso 23; mutanti M41, M42 |
| 07c R1: `mutanti_verdetto.py` non prova prima il programma vero | BASSO | lo fa e si ferma se la prova non passa | prima riga dell'uscita |
| 07b aperto 1: p² con i due k legati | aperto | resta: lo decidono le 22 compilazioni | misura |
| 07b aperto 2: 5-7 h di macchina forse prudenti | aperto | resta: lo dice la misura | misura |
| 07a aperto: sa e sb da 3 valori, una volta su 5 il numero è 2 punti sotto | aperto | il numero resta STIMATO; nel risultato si scrive accanto a ogni "passa" | testo |
