# Giro 9 di revisione (corsia a gruppo, registri): correzioni del giro 8

Oggetto: `git diff 08cb4152 1f0b5cce`.

## gstack `review` (full review, tutti gli specialisti, istanza nuova)
Esito: **PULITO**. Critici 0, alti 0, medi 0, bassi 3. Rilievi del giro 8 tutti giusti e chiusi; numeri nuovi rifatti (1.840, 7,360 µs, −0,6%, 68,32 min, 0,9613 $, 31,55 min, 0,50 €).
- BASSO: incertezza in due modi (circa 4% e 3,7%), e +3,9% supera 3,7%. Corretto: circa 4% (+3,9% Lf 2, +4,6% due gruppi) in tutti e due i punti.
- BASSO: "reggono a 4,0 ns" dei due gruppi senza etichetta (§5). Corretto.
- BASSO: intestazione senza "due gruppi da 4 insieme a 250 MHz" fra gli STIMATI. Corretto.

## Revisore esterno (istanza nuova di Claude, solo file e domanda)
Esito: **PULITO**. Critici 0, alti 0, medi 1, bassi 2.
- MEDIO: "forma scelta" (§1, §4, §5) e "piano B" (§3) usati ancora per Lf 2 e per i due gruppi dopo la scelta di Lf 4; §3 diceva i due gruppi "peggio della forma scelta". Corretto: Lf 2 "scelta prima della frequenza", Lf 4 "scelta dopo Vivado", due gruppi = piano C, alla pari con Lf 4; core se legati dai LUT: 51 con Lf 2, 49 con Lf 4.
- BASSO: lo stesso "reggono" senza etichetta. Corretto.
- BASSO: la stessa incertezza. Corretto.

Le correzioni vanno a un revisore nuovo (giro 10).
