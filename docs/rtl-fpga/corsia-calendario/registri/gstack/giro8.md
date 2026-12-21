# Giro 8 di revisione (corsia a gruppo, registri): correzioni del giro 7

Oggetto: `git diff 20dd48b4 08cb4152`.

## gstack `review` (full review, tutti gli specialisti, istanza nuova)
Esito: **PULITO**. Critici 0, alti 0, medi 1, bassi 3. Tutti i numeri nuovi rifatti e giusti (frequenza.py uguale a frequenza.txt; 693/779/1.924; +2,8/−1,3/+3,9%; 09:02:34).
- MEDIO: corsa lunga del Rocket a 6 core usata contro Lf 2 ma non contro i due gruppi (1.840/250 = 7,360 µs contro 7,404: Lf 4 −0,6%); "vince su 2 chip su 3" debole. Corretto: alla pari, scelta motivata solo dal margine.
- BASSO: "al più 68 minuti" (sono 68,32). Corretto in "circa 68".
- BASSO: limite basso 33 min / 0,52 € (sono 31,55 min / 0,50 €). Corretto.
- BASSO: riga della console citata e non salvata. Corretto: riga originale in raccogli-aws-20261221.txt.

## Revisore esterno (istanza nuova di Claude, solo file e domanda)
Esito: **PULITO**. Critici 0, alti 0, medi 1, bassi 2.
- MEDIO: lo stesso della corsa lunga (1.840). Corretto.
- BASSO: "due gruppi da 4 reggono i 250 MHz" senza etichetta (misurato un gruppo solo). Corretto: STIMATO.
- BASSO: 68 contro 68,32 minuti (1,08-1,09 €). Corretto: `costo_aws.py` usa 68,32 min, 0,9613 $ = 1,08 €.

Le correzioni vanno a un revisore nuovo (giro 9).
