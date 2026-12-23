# Confronto D4, giro 15: gstack `review` completa, `--all-specialists` (23/12/2026)

**Esito: PULITO.** 0 CRITICI, 0 ALTI, 0 MEDI, 2 BASSI. Skill gstack 1.113.1.0, istanza di Claude separata, specialisti fatti uno per uno, su `0ea9836b`. Questo file riassume il suo rapporto: voti e prove sono i suoi.

## Cosa ha verificato / cosa NON ha verificato
- Verificato: 2.709 righe di argomenti e 60 `dati.txt` cambiati a caso (0 diversi), terza versione delle formule, 5 guasti trovati, 2 misure RTL uguali, `xrcv.py prova`, ISA 4.1.
- NON verificato: compilazioni del Rocket, RTL con 2 e 3 copie, giorni, area e clock.

## Rilievi e cosa si è fatto
| | Rilievo e prova | Dopo |
| --- | --- | --- |
| B1 | con `misure=0` awk stampa i conti interi, python si ferma | corretto, caso di prova aggiunto |
| B2 | §1 dice "decide Mirco prima di andare avanti", §6 per i due cicli in volo dice dopo il passo 5 | §1 rimanda a §6 |
