# Revisore esterno 21b — RISULTATI-A2, "controllo in più" (rumore d'ordine) e commento di `toccaleggero`

## Cosa ha verificato / cosa NON ha verificato
- **Verificato** (con programmi miei in una cartella `mktemp -d` sotto /tmp, commit 2e95c389):
  - i rumori d'ordine per k (max/min dei VCPL a0, a1, a2 della divisione (a)), per A2 e per oggi, rifatti
    da `risultati/a2-ingresso-verdetto.txt` e ricontrollati sui file sorgente `risultati/a2-misura/*.txt`
    (VCPL) e `risultati/a2-otto/*.txt` (TX_NS): coincidono;
  - il conto "A2 al suo ordine peggiore (margine / rumore A2) contro oggi al suo migliore (margine × rumore
    oggi)" su s2 e s3, k 80 e 96, pesante e leggero, con A2 preso dalle compilazioni "su oggi" in
    `risultati/a2-misura-extra/` (VCPL dalla riga `vcpl` dei `.txt`, t_x dalla riga `TX_NS` degli `.otto`), letti
    da me senza passare da `a2/confronto_extra.py`;
  - i margini del commento di `toccaleggero` in `a2/prova_controllo.sh`, rigenerando il caso con lo stesso codice
    Python della prova (estratto dal file) e ricalcolando i margini riga per riga;
  - `bash lab/rtl-fpga/fase3a/a2/prova_controllo.sh` → `PROVA CONTROLLO: OK`.
- **Non verificato**: le misure in sé (VCPL delle compilazioni, t_x stimati da `conto/otto.py`); la riga 112
  ("0,098 contro 0,018 di margine...") e il resto di RISULTATI-A2 fuori dalla parte indicata; i file
  `gstack/` con numero 20 o più (non letti, come chiesto).

## Dati e calcoli
Margine = 250 × (1e6/27810 − t_x/1000) / VCPL, t_x in ns.

**(1) Rumori d'ordine** (max/min dei VCPL a0, a1, a2, divisione (a)):

| | k 80 | k 96 |
| --- | --- | --- |
| A2 | 5763/4980 = 1,1572 → +15,7 % | 5040/4450 = 1,1326 → +13,3 % |
| oggi | 6294/6084 = 1,03452 → **+3,5 %** (scritto +3,4 %) | 5888/5135 = 1,1466 → +14,7 % |

Anche "13-16 %", "4.980-5.763 a k 80, 4.450-5.040 a k 96", "−8 % a k 80, −9 % a k 96" su s3
(5964/6504 = 0,917; 5272/5798 = 0,909) e "da −8 % a −22 %" (s2 k 80: 4925/6307 = 0,781) tornano.

**(2) A2 al peggiore contro oggi al migliore** (A2 = compilazioni su divisione di oggi):

| caso | margine oggi → A2 | A2 / rumore A2 | oggi × rumore oggi | esito |
| --- | --- | --- | --- | --- |
| s2 k80 pesante | 0,9988 → 1,4472 | 1,2506 | 1,0333 | regge |
| s2 k80 leggero | 1,1996 → 1,6463 | 1,4226 | 1,2410 | regge |
| s2 k96 pesante | 1,1126 → 1,5655 | 1,3822 | 1,2757 | regge |
| s2 k96 leggero | 1,3362 → 1,7808 | 1,5723 | 1,5322 | regge |
| s3 k80 pesante | 0,9557 → 1,1909 | 1,0291 | 0,9886 | regge |
| s3 k80 leggero | 1,1550 → 1,3570 | 1,1726 | 1,1949 | no |
| s3 k96 pesante | 1,0720 → 1,3472 | 1,1895 | 1,2292 | no |
| s3 k96 leggero | 1,2957 → 1,5351 | 1,3554 | 1,4857 | no |

s2: 4 su 4; s3: 1 su 4 (k 80 pesante, 1,03 contro 0,99). Come scritto. (Nota: se per errore si usassero le
righe "A2 (b) s2/s3" di `a2-ingresso-verdetto.txt`, che sono A2 sulla sua divisione (b), non su quella di
oggi, il conto darebbe 1/4 e 0/4: le righe giuste sono quelle di `a2-misura-extra/`, come fa il testo.)

**(3) `toccaleggero`** (22 righe, tutte VCPL 5000): pesante oggi 1,2979, A2 1,3479; leggero oggi a0 1,3979,
altre righe di oggi 1,5479, tutte le righe di A2 1,3979. Il commento ("A2 pesante 1,35 contro oggi 1,30;
massimo leggero di A2 1,40 uguale al minimo di oggi (a0, 1,40)") corrisponde. L'awk stampa "leggero ... uguale"
e "CONTROLLO: A2 tiene"; `verdetto.py` dà "VERDETTO: A2 tiene".

## Rilievi
- **Confermati**: (1) tranne una cifra, (2) per intero, (3) per intero; `prova_controllo.sh` dà OK.
- **Corretti** (da correggere, voto BASSO): RISULTATI-A2 riga 103, "oggi +3,4 % a k 80" → è +3,5 %.
  Prova: `python3 -c "print(6294/6084)"` → `1.0345167652859961` (3,452 % arrotonda a 3,5 %; le altre tre
  cifre sono arrotondate, questa troncata). Non cambia nessuna conclusione: il conto (2) è fatto con 1,03452
  e il caso al limite (s3 k80 pesante 1,029 contro 0,989) resta uguale.
- **Aperti**: nessuno.

## Esito
**PULITO**: zero CRITICO, zero ALTO, zero MEDIO, 1 BASSO provato.
