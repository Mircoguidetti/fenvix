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

- F contro S, su disco e su zram: il congelamento libera solo il 2,9-4,5% di N in più (intervallo 95%: da 1,1 a 6,4%). La soglia era 10%: **non migliora**, sulle attese di 12 s.
- F contro S disco pigro: F tiene il 2,6% di N in più (intervallo da 0,1 a 5,2%). Lo swap su disco senza rilettura, il più vicino a quello di Kubernetes, fa meglio di F sulla RAM.
  - Questa condizione è stata aggiunta dopo la revisione del piano, e le sue 10 prove sono state girate a parte (19:56-20:00), non mescolate a caso con le altre.
- R contro S: **non vince**, come nella prova 1. Stesso ritardo (mediana 0,81 s, massimo 1,49 s): la prova 1 è replicata.
- R contro F (chiesto dal piano):
  - contro F zram la RAM passa (38,3% di N, soglia 37%), ma il tempo no (+1,38 s);
  - contro F disco R tiene il 9,7% di N in meno ed evita 621 MiB di swap, ma è più lento di 1,36 s.
  - **Non vince** in nessuno dei due.
- Previsioni scritte prima:
  - F disco era previsto a 25-40 MiB, misurato 60,8: **previsione sbagliata**.
  - F zram era previsto a 140-170 MiB, misurato 165,9: giusta.
- L'intervallo bootstrap e il caso "non deciso" sono stati aggiunti dopo la revisione del piano. Qui non cambiano i verdetti.

## Cosa vuol dire

- Il dev server fermo ritocca memoria anche nelle attese brevi. In S disco la memoria anonima passa da 2 MiB subito dopo l'uscita in swap a circa 22 MiB dopo 1 s e a 38-40 MiB prima della rilettura; con F resta a circa 7 MiB.
- Sulla media dei 12 s, però, quel ritocco vale solo circa 17 MiB (4,5% di N): troppo poco per la soglia.
- Nella prima versione avevo scritto che il residuo di S nella prova 1 era soprattutto uscita in swap incompleta. Il revisore ha mostrato che non è così: le prove incomplete non avevano RAM più alta, e il ritocco di circa 40 MiB si vede anche qui. Frase corretta.
- Limiti di F:
  - congelare ferma gli agenti che girano dentro la sandbox;
  - durante l'attesa l'anteprima aperta dall'utente non risponde.
  - Contano poco quando l'utente è via e l'agente è fermo, cioè nel caso della prova 3 (attese di 5 minuti, in corso, con F, swap senza limite e R).
