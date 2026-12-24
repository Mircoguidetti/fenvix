# Revisore esterno, giro 6: regola di scelta, prova e testi (24/12/2026)

**0 CRITICO, 0 ALTO, 1 MEDIO, 1 BASSO.** Ho fatto la mia lista prima di aprire gli altri rapporti in `gstack/`.

**Risposta breve.** `choose.py` e `choose.awk` fanno quello che dice il §3 e sono uguali fra loro in tutti i casi provati, tranne un dettaglio del punto 9 (rilievo 2). `test_choose.py` prende gli errori sui punti 6, 9 e 10, ma non tutti quelli sugli altri punti (rilievo 1). Nei due documenti non ho trovato numeri falsi.

## Rilievi provati
| N. | Voto | Dove | Che cosa succede |
| --- | --- | --- | --- |
| 1 | MEDIO | `test_choose.py`, `test_bench.sh` | Tre regole sbagliate, messe uguali nei due programmi, passano tutte e due le prove |
| 2 | BASSO | `choose.py` r. 64-68, `choose.awk` (ciclo di `hi` e `lo`), PIANO §3 punto 9 | L'avviso di disturbo non guarda le corse giuste di un programma eliminato. Il punto 9 non lo dice |

**Prova 1.** Ho messo 30 errori in copie dei due programmi. Un errore in un programma solo viene sempre preso. Con lo stesso errore in tutti e due, `test_choose.py 300` ne prende 25 su 30. Gli altri 5:

| Errore messo in tutti e due | `test_choose.py` | `test_bench.sh` (tutti i casi) |
| --- | --- | --- |
| finalisti accettati con 2 corse invece di 3 (punto 2) | passa | **passa** |
| `winner-clang` ignora profilo-thread (§2, profilo-tutto) | passa | **passa** |
| `winner-clang` accetta anche "articolo" e "guida-gcc" | passa | **passa** |
| "senza profili" accetta profilo-tutto (punto 8) | passa | preso |
| la corsa di controllo risulta sempre mancante (punto 5) | passa | preso |

- Il primo errore cambia la scelta. Guida 28 con tre corse a 10 e guida 32 con due a 11: i programmi veri danno `guide 28`, la copia sbagliata `guide 32`.
- La risposta di `winner-clang` si confronta solo fra i due programmi, mai con un valore noto.
- Non è ALTO: i programmi di oggi su questi punti sono giusti (vedi sotto). Il piano promette il terzo modo solo per i punti 6, 9 e 10, ed è vero.
- Correzione: tre casi noti in più, uno per ogni errore che passa.

**Prova 2.** Guida 28 fissato: giro largo 12, scelta 9,6 giusta e poi una sbagliata. Tutto il resto con 32 thread, fermo a 9,5. I due programmi danno:
- `NUMBER|9.5000 kHz|guide|32|pinned`
- `UNSTEADY|nothing`, con 12 e 9,6 kHz giuste nella stessa configurazione (20% di distanza)
- `MISSING|the number is "at least"|guide-28-pinned guide-28-auto`

È BASSO: servono insieme una corsa sbagliata e un disturbo, il numero esce come "almeno", la corsa sbagliata e tutte le velocità sono stampate. Correzione: una frase nel punto 9 ("non contano i programmi eliminati"), oppure contare anche quelle corse.

## Controllato e giusto
- **Regola intera:** ho riscritto il §3 per conto mio (tutte le domande e tutte le righe del rapporto) e simulato 1.500 giri nell'ordine di `bench.sh`, con corse sbagliate, fuori tempo, tappe tagliate e pareggi. Zero differenze con i due programmi e fra di loro. L'awk provato è `mawk`. La mia riscrittura segue la stessa lettura del rilievo 2.
- **Punti 6, 9 e 10:** tutti gli errori messi apposta su questi punti sono presi da `test_choose.py` (fuori tempo, programma eliminato, soglia del 10%, corsa di controllo, mediane del confronto, 9,27).
- **Prove originali:** `test_choose.py 300` passa; `test_bench.sh good slow last twice stop` passa.
- **Numeri uguali ai file:** 423, 387, 966 e 1.519 s; 7,5 GB; 0,78 e 1,01 kHz; 21,5 e 30,7 kHz; 25 corse; 16 guasti più il giro senza guasti; 8 e 35 casi (contati nel codice); 48 e 50 corse con le due di prova; 4.520 e 2.190; ciclo e impronte di lr10; 26 giri di `core-v4-shell`; circa 19 € e 9,27 kHz della tabella di marcia. I costi tornano nei due modi.
- **Tabella dei giri in `PIANO.md`:** gli esiti dei giri 1-5 che ho confrontato con le intestazioni dei rapporti tornano.

## Non controllato
- I casi con AWS finto e quelli dello script del server: contati, non rilanciati (non erano fra le prove permesse).
- L'articolo di Parendi, la guida di Verilator e il listino AWS: non riaperti alla fonte.
- I 519 s della prima prova: non sono in un file di `results/`.

PULITO
