# Sintesi di prova, giro 6: gstack `review` completa, `--all-specialists` (23/12/2026)

**Esito: PULITO** (0 CRITICI, 0 ALTI, 0 MEDI), 3 BASSI. Istanza di Claude nuova, skill e specialisti letti per intero e fatti uno per uno, `e4584ddb..4f28b495`. Questo file riassume il suo rapporto: voti e prove sono i suoi.

## Cosa ha verificato / cosa NON ha verificato
- Verificato: regola, comandi AWS, macchina finta, rapporti, percorsi di Yosys con un secondo calcolo suo; 36 guasti suoi in anello, core, rapporti e comandi.
- NON verificato: Vivado e AWS veri; liste intere.

## Rilievi e cosa si è fatto
| | Rilievo e prova | Dopo |
| --- | --- | --- |
| B1 | `rnd`, `plen`, `vcpl` non stanno nel passo ma nella porta | frase corretta, con i nomi da cercare |
| B2 | quattro guasti suoi non presi: `j_su_q` solo per lo stato; etichetta del disco e stati in `lancia.sh`; `piena` non azzerata | quattro controlli nuovi: `caso_attimo_ingresso`, due in `test_aws_finto.sh`, uno in `prove_cl4.py` |
| B3 | un commento di `tempi_yosys.py` promette una partenza che non c'è (aggiunta da lui, non cambia i peggiori) | commento corretto |
