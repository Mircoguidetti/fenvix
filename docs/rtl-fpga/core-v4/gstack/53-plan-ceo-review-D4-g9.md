# Confronto D4, giro 9: gstack `plan-ceo-review` (22/12/2026)

**Esito: PULITO.** 0 CRITICI, 0 ALTI, 2 MEDI, 2 BASSI. Skill gstack 1.113.1.0, istanza di Claude separata; sezione 11 saltata (nessuna interfaccia), voce esterna della skill non disponibile (c'è il revisore esterno, `55`), su `690b2d24`. Questo file riassume il suo rapporto: voti e prove sono i suoi.

## Cosa ha verificato / cosa NON ha verificato
- Verificato: `prova_casi.sh`, 250 casi a caso, tabelle, arco lungo, rimedi senza A2, giorni, soldi, piano B.
- NON verificato: clock, area, q, d, lr10, 8 FPGA, giorni; che la sintesi in corso sia partita.

## Rilievi e cosa si è fatto
| | Rilievo e prova | Dopo |
| --- | --- | --- |
| M1 | distanza e "migliore" si leggono in due modi: distanza 40 o 60 per lo stesso caso, R 0,972 o 0,858 | definite in un modo solo, con un esempio |
| M2 | §1 e §3 dicono "un caso solo", §6 sei casi; "rumore del compilatore" è troppo forte | stessa regola ovunque; causa tolta |
| B1 | `RISULTATI-A2.md` dà ad A 1,34-1,63 su lr10, qui 0,80-0,91, non spiegato | una riga in §3 |
| B2 | manca il caso "la sintesi non dà un clock" | scritto nel passo 4 |
