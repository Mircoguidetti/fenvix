# Confronto D4, giro 12: gstack `review` completa, `--all-specialists` (23/12/2026)

**Esito: PULITO.** 0 CRITICI, 0 ALTI, 0 MEDI, 3 BASSI. Skill gstack 1.113.1.0, istanza di Claude separata, specialisti fatti uno per uno, su `b296a5fd`. Questo file riassume il suo rapporto: voti e prove sono i suoi.

## Cosa ha verificato / cosa NON ha verificato
- Verificato: terzo conto indipendente, `dati.txt` ricavato di nuovo, 3 misure RTL rifatte uguali (anche con 5 periodi e con trasporto di 900 cicli), `xrcv.py prova`, mutanti, ISA 4.1 senza regole cambiate.
- NON verificato: compilazioni sul Rocket, RTL con 3 o 4 copie, trasporto, lr10, giorni, area e clock.

## Rilievi e cosa si è fatto
| | Rilievo e prova | Dopo |
| --- | --- | --- |
| B1 | `xrcv.py` può leggere i conti di un calendario scartato con lo stesso VCPL (`v4-16-k80-a2`, FPGA 3: 2.617 valori invece di 2.482) | il calendario si riconosce anche dai valori ricevuti del programma finito, se no si ferma; programmi toccati ricompilati |
| B2 | come B3 di `62` | corretto |
| B3 | 1.651 cicli non è il caso peggiore: a q 20 % sono 1.699 | 60 casi, 1.699 |
