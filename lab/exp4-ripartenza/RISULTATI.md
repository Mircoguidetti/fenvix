# Prova 2: risultati (variante F = swap + congelamento; R2 sospeso)

Dati: `risultati/` (120 prove, 0 fallite).
- Calcolo: `script/analisi.py` → `risultati/analisi.out`.
- Controllo aritmetico: `script/analisi.awk` → `risultati/analisi_awk.out` (stessi numeri).
- Stesso banco della prova 1. Novità: secondo passaggio di uscita in swap per tutte le condizioni (dopo la revisione della prova 1), quindi i numeri di S non si confrontano uno a uno con la prova 1.

## Numeri (provato, attesa 12 s)

| Condizione | Prove | RAM in attesa (MiB) | Liberata rispetto a N | Tempo pronto, mediana / max (s) |
|---|---|---|---|---|
| N | 10 | 368 | 0% | 0,09 / 0,09 |
| S zram | 20 | 177 | 52% | 0,10 / 0,11 |
| F zram | 20 | 166 | 55% | 0,09 / 0,11 |
| S disco + rilettura | 20 | 78 | 79% | 0,10 / 0,13 |
| S disco pigro | 10 | 51 | 86% | 0,13 / 0,19 |
| F disco | 20 | 61 | 84% | 0,10 / 0,12 |
| R (riaccende 1,5 s prima) | 20 | 25 | 93% | 0,81 / 1,49 |

## Verdetti con le regole fissate prima

- F contro S, su disco e su zram: il congelamento libera solo il 3-5% di N in più (intervallo 95%: 1-6%). La soglia era 10%: **non migliora**, sulle attese di 12 s.
- R contro S: **non vince**, come nella prova 1. Stesso ritardo (mediana 0,81 s, massimo 1,49 s): la prova 1 è replicata.

## Cosa vuol dire

- Sulle attese brevi il dev server non ritocca molta memoria: il congelamento non serve.
- Il secondo passaggio di uscita in swap ha preso le pagine che il primo saltava. Quindi nella prova 1 una parte del "residuo di S" era uscita in swap incompleta, non ritocco.
- Il limite di F per gli agenti dentro la sandbox (li ferma) resta, ma conta poco quando l'utente è via e l'agente è fermo.
- La prova di funzionamento a 60 s mostra che F tiene la RAM bassa (22 MiB contro 58 di S senza limite) quando l'attesa è lunga. È la domanda della prova 3 (attese di 5 minuti), in corso.
