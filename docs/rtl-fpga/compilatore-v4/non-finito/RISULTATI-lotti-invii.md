# Compilatore v4, lotti e ordine degli invii: risultati (24/12/2026)

**Stato: codice, prove e misura fatti; revisione da fare.**

**Esito: gli invii partono presto e lo scambio pesa molto meno.** Il ciclo della macchina contando lo scambio (il **periodo**), con le FPGA che partono insieme, un lotto per coppia:

| Chip | Scambio (X, STIMATO) | Programma di oggi | Con gli invii presto | |
| --- | --- | --- | --- | --- |
| Rocket a 64 core | 1.700 cicli | 5.303 | **4.679** | −11,8 % |
| Rocket a 64 core | 2.666 | 6.269 | **5.645** | −10,0 % |
| lr10 | 1.378 | 3.909 | **2.571** | −34,2 % |
| lr10 | 2.288 | 4.819 | **3.242** | −32,7 % |

Su lr10 con lo scambio veloce il periodo è uguale al solo calcolo: lo scambio sta tutto nascosto. I cicli sono MISURATI dai programmi; X è STIMATO, perché per il trasporto vero fra FPGA serve la quota AWS.
La regola del piano passa: sul Rocket i numeri stanno a +0,04 % da quelli già misurati in `quota-scambio` (soglia +1 %).

Piano: `PIANO-lotti-invii.md`. Codice e uso: `lab/rtl-fpga/compilatore-v4/LEGGIMI.md`. Misura: `lab/rtl-fpga/compilatore-v4/risultati/batches-measure.txt` e `.json`.

## Cosa ha verificato / cosa NON ha verificato
- **Verificato:** con `--exchange` i programmi danno a ogni ciclo i valori dell'interprete (circuiti a caso e il Rocket a 64 core, §1); senza l'opzione esce tutto come prima; il periodo non è mai più lungo di quello del programma di oggi;
  un controllo scritto a parte rilegge i lotti dalle istruzioni finite, a ogni compilazione; il trasporto dentro la macchina (raccolta) sta nei limiti del core v4.
- **NON verificato:**
  - **X**, cioè quanto dura lo scambio: STIMATO. Per questo ci sono due valori per chip.
  - **La macchina che manda mentre calcola**: il modello esegue il programma ISA v2, con lo scambio a fine Vcycle. Prova che i valori sono giusti, non il tempo. Il tempo lo provano la v4 (o la strada B) su RTL.
  - **La velocità in cicli del chip simulato al secondo**: qui ci sono cicli per Vcycle, non clock.

## 1. Le prove del piano
| # | Prova | Esito |
| --- | --- | --- |
| L1 | Senza `--exchange` contro la prima parte | **passa**: 542 casi su 542 uguali, tolto l'elenco scritto di cose nuove (`ADDED` in `golden.py`); e @SAME@ circuiti uguali con X = 0 e costo e K a caso |
@TABLE@

**Rocket a 64 core, programma vero** (compilato dalla riga di comando con `--exchange 2666`, stato tenuto): @REAL@

## 2. La misura
X è quanto passa fra l'arrivo dell'ultimo invio e quando l'altra FPGA può ricominciare. "Ognuna appena può": ogni FPGA riparte appena ha i suoi lotti, senza aspettare le altre (strada B). K = lotti al più per coppia.
Due casi per ogni scambio: dati dentro X, oppure X senza il tempo in cui chi manda scrive le righe, più un costo per riga.

| Chip, X, costo di una riga | K | Periodo, insieme | Ognuna appena può | VCPL del solo calcolo | Ultimo invio |
| --- | --- | --- | --- | --- | --- |
@MEASURE@

- **Il VCPL del solo calcolo si allunga un po'** (Rocket da 3.603 a 3.842-3.882, lr10 da 2.556 a 2.571-2.884): è il prezzo di far partire presto gli invii. Su una macchina che non manda mentre calcola si compila con X = 0.
- **K di serie: 2.** È il più piccolo entro l'1 % del meglio su tutti e due i chip; il terzo lotto toglie al più lo 0,4 %.
- **Strada B vera** (la consegna si fa a motore fermo; conto di `conti_d4.py` FPGA per FPGA, passi contati sui lotti fatti qui): Rocket 5.307 → 4.964 e 6.273 → 5.649; lr10 3.913 → 2.770 e 4.823 → 3.246.
  Con lo scambio veloce a decidere è la consegna (Rocket, FPGA 3: 1.090 passi), non lo scambio: un ordine delle voci che aiuta chi riceve toglierebbe altri cicli. È lavoro di `XRCV` o della strada B.
- **Raccolta del core v4:** al più 1.882 passi (tetto 4.096) e 60 valori in coda (tetto 512). **Registri:** nessun rimedio parte; la rete arriva a 241 registri su 256 nel peggiore dei candidati del Rocket (oggi 194 nel programma uscito): sta, ma il margine è poco.

## 3. La maschera delle memorie per la sintesi (il resto di O8)
`memory_mask.py --torus 12x8 --every 4` stampa il valore di `MEM_MASK`: i core da costruire con la memoria, presi dalla stessa funzione del compilatore. Per 12 × 8 e N 4 è `2048'h444111444111444111444111`.
La prova: `controlla_misure` del caricatore accetta un core costruito con quella maschera e ne rifiuta uno a cui manca una memoria usata (@MASKS@ FPGA). **Metterla nei comandi della sintesi tocca a chi ha la CL:** oggi `MEM_MASK` è tutta a 1, quindi la sintesi conta le memorie in tutti i core.

## 4. Revisioni
| Giro | gstack `review` completa | Revisore esterno | Dopo |
| --- | --- | --- | --- |

## 5. Cosa resta
`XRCV`, scadenze e formato v4: aspettano il risultato della sintesi di prova. Con le scadenze i tagli dei lotti e l'ordine delle voci si rivedono.
