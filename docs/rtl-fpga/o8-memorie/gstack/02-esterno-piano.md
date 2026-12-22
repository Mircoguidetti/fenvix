# Revisione esterna di PIANO-O8 e del codice (22/12/2026)

**Verdetto: NON PULITO.** Critici 0, alti 2, medi 1, bassi 3.
Prove in `/tmp/rev2/` (`div.py`, `zone.py`, `comp.py`), Gemmini `028ab908…`, seme 1. Il 64 core non è stato compilato
dal revisore: il suo FNX-IR è troppo grande per prove da meno di un minuto.

## Errori

**E1, ALTO: il modo `vicini` butta via i gruppi scelti e usa un altro metodo, senza dirlo.** `o8.py` r. 149-176:
`_sistema` fa uscire dal pezzo pieno sempre il gruppo più piccolo. Se in una zona restano due memorie da 32.768 parole
e ogni altro pezzo ha già qualcosa, non c'è più una mossa, e r. 176 chiama `_impacca`, che rifà **tutto** da zero
guardando solo parole e istruzioni, non i legami. Il JSON non lo segnala. Provato con `zone.py`:

| Gemmini | ripiego | memorie rimaste nella loro zona |
| --- | --- | --- |
| k 80, N 4 | sì | 9 su 161 |
| k 80, N 8 | sì | 34 su 161 |
| k 126, N 4 | no | 110 su 161 |
| k 126, N 8 | sì | 13 su 161 |

Quindi il confronto k 80 → 126 con N 4 mette a fianco due metodi diversi. Effetto sul VCPL (`comp.py`; con il ripiego,
N 4, esce 4.037 come in `/tmp/o8/gem`), contro una variante che mette prima le memorie grandi, ognuna nella sua zona se
ci sta, se no nel pezzo più legato:

| k 80 | col ripiego (codice di oggi) | variante | base |
| --- | --- | --- | --- |
| N 4 | 4.037 (+1,7%) | 3.810 (-4,0%) | 3.969 |
| N 8 | 4.145 (+4,4%) | 4.251 (+7,1%) | 3.969 |

Il segno non è sempre lo stesso ed è un seme solo: non è provato che la variante sia migliore. È provato che il numero
chiamato `vicini` non misura il metodo scritto nel piano. Rimedio: mettere prima le memorie grandi e scrivere nel JSON
se il ripiego è scattato.

**E2, ALTO: per Gemmini "la stessa FPGA con più core, k 80 → 126" non è un guadagno di O8.** Piano, "Come" punto 5. La
FPGA di oggi ha già 266 core (N4 §3): 126 ci stanno senza O8, e `gemmini/RISULTATI-GEMMINI.md` L6 ha già k 160 con VCPL
3.368 senza O8. Il rapporto fra base k 80 e O8 k 126 darebbe a O8 un guadagno che c'è già oggi. Per una copia di
Gemmini il confronto alla pari è a k uguale (base 126 contro O8 126), oppure il k migliore entro 266 contro il migliore
entro 420. Per il 64 core lo stesso passaggio vale solo come carico di lr10 (il piano lo dice): il chip vero a 64 core
usa già k 256 oggi, quindi il risultato non va scritto come guadagno "del 64 core".

**E3, MEDIO: le corse `libero` si perdono quando la divisione cambia dopo KaHyPar.** `sposta.py` r. 142 e 159 e
`registri.py` r. 218 creano una `Divisione` nuova senza `core_memoria`; `misura.py` r. 100 fa `set(None)`. Provato:
`vicini:4:libero:80:1`, 1 passo tenuto, VCPL 4.063, poi `TypeError 'NoneType' object is not iterable`. Nel JSON resta
solo `errore`. Non dà un numero sbagliato, ma toglie la misura del costo del posto fisso.

**E4, BASSO: `km1` nel JSON è di prima dello spostamento delle memorie.** `dopo` N 4 scrive 2.749, uguale a `base`;
ricalcolato sulla divisione finale è 3.111 (`div.py`). Per il traffico usare `send` (3.033 → 3.111), che è giusto.

**E5, BASSO: t_x applicato anche a Gemmini.** Il piano, punto 6, usa t_x 0, 2 e 10 µs per tutti; Gemmini sta in 1 FPGA
e non ha scambi (`NUMERI.md` §2 usa t_x solo con 8 FPGA: PicoRV32 250 MHz / 635 = 394 kHz). Per Gemmini vale t_x 0.

**E6, BASSO: `oggi` ignora il seme.** `o8.usa(None, …)` rimette `dividi` com'è, sempre con seme 1, ma il nome del file
porta il seme chiesto. Per il rumore usare solo `base`.

## Confermati
- `oggi` e `base` su Gemmini k 80: VCPL 3.969, programma binario uguale byte per byte; 161 memorie su 161 nello stesso
  core di N4.
- `prove.py` rifatto: 60 casi uguali a `dividi._posti`, 180 con il vincolo e minimo locale.
- Il calendario conta collegamenti occupati e un solo arrivo per ciclo per core (`calendario.py` r. 232-240): la
  concentrazione dei messaggi è dentro il VCPL.
- Lo spostamento di alberi e il riparto dei registri non muovono mai le memorie; `numeri` controlla sul programma finito
  che `LLD` e `LST` stiano solo nei core ammessi.
- Con i vertici fissati KaHyPar resta bilanciato (k 80, N 2 e N 4: massimo 1,03 volte la media).
- Formula della velocità uguale a `NUMERI.md` (2.927 e 2 µs: 73,0 kHz); 80 × 420/266 = 126,3; 96 × 504/320 = 151,2.
- `dopo` N 4 su Gemmini: VCPL 3.963 contro 3.969, 20 core con memoria invece di 62.

## Aperti
- **Il ripiego di E1 scatta anche sul 64 core?** Non verificato. Meno probabile: una sola memoria da 32.768 parole, nella
  FPGA 3. Lo chiude un contatore nel JSON delle corse.
- **Differenze più piccole del rumore:** fra le due disposizioni di E1 il VCPL cambia del 3-6%. Lo chiudono almeno 3
  semi per `base` e per ogni forma, a k uguale.
- **N 2 al suo numero di core:** "1 su 2" dà 400 / 480 core, non 420 / 504. Per confrontarlo con N 4 al carico di lr10
  servono k 120 e k 144, che il piano non elenca.

**NON PULITO**
