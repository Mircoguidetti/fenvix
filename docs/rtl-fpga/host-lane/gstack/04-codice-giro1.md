# Codice, giro 1 (commit b4bb1982, confronto con 0961c531)
Due revisori, altre istanze di Claude, con i soli file e la domanda. Riassunto fedele. Voti: critici/alti/medi/bassi.

## Skill gstack `review`, completa: 0/0/0/2, **PULITO**
Il revisore ha fatto da solo tutti i passaggi degli specialisti, senza altre istanze (glielo avevamo chiesto): è più debole di come la skill lo prevede. La skill non lancia un revisore esterno: lo abbiamo lanciato noi, qui sotto.
1. **BASSO.** Il guasto `isa 105` non è visto dalla prova a cui è legato (`faults.py` finisce sbagliato). Lo vede la prova del nucleo. Corretto: tolto dall'elenco, con il motivo.
2. **BASSO.** Il piano dice ancora "niente è stato provato" e manca il file dei risultati. Corretto.

Eseguito da lui: 6.323 casi `isa` 4 con la libreria di prima e quella nuova, stesse parole nello stesso ordine; 2.200 programmi rotti con semi nuovi; decoder della corsia contro `corsia_isa.py` su 250.000 parole, 0 differenze; 210 documenti al limite scritti a mano, 0 differenze; una parte rifatta con ASan e UBSan.

## Revisore esterno: 0/0/0/2, **PULITO**
1. **BASSO.** Lo stesso guasto `isa 105`. Corretto.
2. **BASSO.** Con VCPL sopra 2^40 il C dice "sbagliato" e Python "non adatto". Tutti e due rifiutano, nessuna parola scritta, e il limite c'era già prima. Non cambiato: è scritto nei limiti di `RISULTATI.md`.

Eseguito da lui: 7.196 documenti strani con un suo generatore, più di 3.000 con ASan e UBSan, 0 errori di memoria e mai un programma accettato dal C e rifiutato da Python fra le differenze stampate (11 delle 20 stampate: le altre 9 non viste); 540 casi `isa` 4 uguali a prima; 8 guasti suoi nel codice C: 7 visti dalle prove corte, l'ottavo visto con 1.000 programmi rotti (la prova intera ne usa 4.000).

Nessuno dei due ha rifatto lr10, le prove intere sulla CL, l'elenco intero dei guasti e le prove degli altri.
