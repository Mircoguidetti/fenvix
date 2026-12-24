# Revisore esterno, giro 5: regola di scelta e testi (24/12/2026)

**0 CRITICO, 0 ALTO, 2 MEDIO, 0 BASSO.** Ho fatto la mia lista prima di aprire gli altri rapporti. Il rilievo 1 c'è anche in `11-review-kit-giro5.md`: l'ho trovato per conto mio.

## Rilievi provati
| N. | Voto | Dove | Che cosa succede |
| --- | --- | --- | --- |
| 1 | MEDIO | `choose.py` r. 65, `choose.awk` r. 141, PIANO §3 punto 9 | Se una corsa va fuori tempo, UNSTEADY ignora anche le corse giuste della stessa cosa. Il punto 9 dice "in qualunque tappa" |
| 2 | MEDIO | `choose.py` r. 53-60, `choose.awk` r. 130-138, PIANO §3 punto 10, `RISULTATI-KIT.md` §1 | Se le 5 finali non sono complete, il kit non stampa REFERENCE, anche se ha già una mediana valida più alta di 9,27. Il punto 10 dice "la mediana più alta di tutta la misura" e non scrive questa eccezione |

**Prova 1.** Guida 28 fissato: scelta 12 / 12,1 / 11,9, prima finale 7, seconda fuori tempo. Subentra guida 32 con cinque finali a 10. I due programmi danno:
- `NUMBER|10.0000 kHz|guide|32`, `REFERENCE|12.0000 kHz`
- `UNSTEADY|nothing`, con 12,1 e 7 kHz nella stessa configurazione
- `MISSING|the number is "at least"|control guide-28-pinned`

Se le finali sono cinque da 7, senza quella fuori tempo, l'avviso esce: `guide-28-pinned 7.0000-12.1000`. Non è ALTO: qui il confronto resta giusto (12) e il numero esce come "almeno".
Correzione: contare tutte le corse `ok` dei programmi non eliminati. Provata in una copia: esce `guide-28-pinned 7.0000-12.1000`.

**Prova 2.** Guida 28 fissato: scelta 15 / 15,1 / 14,9, poi tre finali a 15 e il tempo finisce. Esce `NUMBER|none`, nessuna riga REFERENCE, `MISSING|nothing`.
Con due macchine conta: se l'altra dà 10, il confronto stampato più alto è 10 (5,5× = 55), mentre per il punto 10 è 15 (5,5× = 82,5). Non è ALTO: il kit dice chiaro che quella corsa non dà un numero, e le corse restano stampate.
Correzione: stampare REFERENCE anche senza le 5 finali, oppure scrivere l'eccezione nel punto 10.

## Controllato e giusto
- **I due programmi sono sempre uguali:** `test_choose.py 1500` passa. In più, 250 giri simulati da me nell'ordine di `bench.sh` (corse sbagliate, fuori tempo, tappe tagliate, pareggi): zero differenze in tutte le domande. L'awk provato è `mawk`.
- **Punto 10:** nei 250 giri, quando REFERENCE esce è sempre uguale al conto rifatto da me. In 20 giri manca pur avendo una mediana sopra 9,27 (rilievo 2).
- **Punto 9:** in 21 giri su 250 UNSTEADY non nomina tutte le corse lontane (rilievo 1). Con la copia corretta diventano 0 su 250, e i due programmi restano uguali.
- **Punto 6:** `test_bench.sh good last twice slow slow_auto print` passa.
- **Numeri uguali ai file:** 423, 387, 966 e 1.519 s; 7,5 GB; 0,78 e 1,01 kHz; 21,5 e 30,7 kHz; 25 corse; 16 guasti; 48 e 50 corse (contando le due di prova); 4.520 e 2.190; ciclo e impronte di lr10. I costi tornano nei due modi.
- **Fonti:** opzioni e programma di serie nel Makefile di Parendi; clang, `-march=native` e statico nella guida di Verilator.

## Non controllato
- I 35 casi con AWS finto e gli 8 dello script del server: non rilanciati, non erano fra le prove permesse.
- I numeri dell'articolo di Parendi e il listino AWS: non riaperti alla fonte.
- I 519 s della prima prova: non sono in un file salvato in `results/`. Il piano lo lascia capire, quindi non è un rilievo.

PULITO
