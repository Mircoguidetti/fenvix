# Sintesi di prova, giro 11: gstack `review` completa, tutti gli specialisti (23/12/2026)

**Esito: PULITO** (0 CRITICI, 0 ALTI), 4 MEDI, 1 BASSO. Istanza di Claude nuova, su `d588ba8a`. Questo file riassume il suo rapporto: voti e prove sono i suoi.

## Cosa ha verificato / cosa NON ha verificato
- Verificato: circuito letto intero, nessun errore; ricerca dei fili larghi sulla rete vera e su due reti con un difetto suo; una ventina di guasti nei due banchi.
- NON verificato: Vivado, 8 × 8, chip veri, liste intere.

## Rilievi e cosa si è fatto
| | Rilievo e prova | Dopo |
| --- | --- | --- |
| M1 | `larghi` non vede le letture di tutti i core in un registro: Yosys chiama quei registri `c_rd` | corretto, difetto in `--prova-larghi`. Metodo cambiato: il programma ha l'elenco dei registri che non sono di un core, e si ferma se ne compare un altro |
| M2 | il banco del ponte non vede un blocco fra due transazioni | un indirizzo offerto e non preso conta; guasto nella lista |
| M3 | il banco della porta non chiede mai durante il reset | lo fa; e fa anche una richiesta nel primo ciclo dopo |
| M4 | `guasti4.py` dice "senza guasti: prove passate" anche se quel processo muore | si ferma |
| B1 | tre reset di `fnx4_passo.sv` si possono togliere senza che si veda | spiegato nella lista: la copia si spegne un ciclo dopo, a macchina già ferma |
