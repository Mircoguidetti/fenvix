# Sintesi di prova, giro 9: revisore esterno (23/12/2026)

**Esito: PULITO** (0 CRITICI, 0 ALTI), 1 MEDIO, 1 BASSO. Istanza di Claude nuova, solo file e domanda, su `aace7b41`. Questo file riassume il suo rapporto: voti e prove sono i suoi.

## Cosa ha verificato / cosa NON ha verificato
- Verificato: macchina vecchia e nuova insieme (500 semi, 1.279 corse, 241.000 letture: 0 differenze non dichiarate); fili larghi rifatti sulla sua rete; che `opt_design` semplice non unisce i registri uguali (UG904); ponte; regola; comandi AWS.
- NON verificato: Vivado, prove lunghe intere, 8 × 8.

## Rilievi e cosa si è fatto
| | Rilievo e prova | Dopo |
| --- | --- | --- |
| M1 | il reset arriva ancora in un ciclo ai registri di tutti i core (4.024 celle nella CL 2 × 2) e il controllo non può vederlo | come nel file 139 |
| B1 | D4 §5: "più è alto, più la risposta va verso la B" contraddice la regola nuova | corretto |
