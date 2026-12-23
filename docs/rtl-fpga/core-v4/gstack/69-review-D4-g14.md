# Confronto D4, giro 14: gstack `review` completa, `--all-specialists` (23/12/2026)

**Esito: PULITO.** 0 CRITICI, 0 ALTI, 0 MEDI, 2 BASSI. Skill gstack 1.113.1.0, istanza di Claude separata, specialisti fatti uno per uno, su `0bfa472d`. Questo file riassume il suo rapporto: voti e prove sono i suoi.

## Cosa ha verificato / cosa NON ha verificato
- Verificato: 14.000 casi a caso python contro awk (0 diversi), 12 errori messi apposta tutti trovati, 180 conti del caricatore rifatti uguali, 3 misure RTL uguali, tabelle, ISA 4.1.
- NON verificato: compilazioni del Rocket, RTL con 2 e 3 copie, giorni, area e clock.

## Rilievi e cosa si è fatto
| | Rilievo e prova | Dopo |
| --- | --- | --- |
| B1 | python accetta `250.`, `2.5e2` e `+250`, awk no | stesso controllo in tutti e due, tre casi di prova in più |
| B2 | × 1,2 viene dal caricatore; con l'ultimo tratto sull'RTL viene 1,224 (14 cicli) | × 1,25, etichetta STIMATO |
