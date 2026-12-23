# Sintesi di prova, giro 5: gstack `plan-eng-review` (23/12/2026)

**Esito: PULITO** (0 CRITICI, 0 ALTI, 0 MEDI), 2 BASSI. Istanza di Claude nuova, su `071af0f1`. Questo file riassume il suo rapporto: voti e prove sono i suoi.

## Cosa ha verificato / cosa NON ha verificato
- Verificato: regola contro D4 §5; classi dei percorsi con nomi suoi; CL 2 × 2 rifatta con Yosys; consegna letta ciclo per ciclo; 54 casi del core, 13 della CL; comandi AWS e macchina finta; costi.
- NON verificato: Vivado e AWS veri; liste intere; area (solo riletta). Della skill non ha letto per intero le parti su revisore esterno, registro e chiusura.

## Rilievi e cosa si è fatto
| | Rilievo e prova | Dopo |
| --- | --- | --- |
| B1 | la console chiama `conto_D4` il conto dei pezzi | ora `conto_pezzi` |
| B2 | tempi della tabella §3 di prove più vecchie | scritti i vecchi e i nuovi |

Sospetti: `rnd`, `plen`, `vcpl` fermi durante la corsa ma contati "solo v4" (scritto nel piano, §4); una scrittura dell'host che conta "scambio"; 60 minuti di rapporti non misurabili gratis.
