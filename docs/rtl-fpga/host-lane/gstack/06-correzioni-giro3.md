# Correzioni, giro 3 (commit 3f248d0a)
Due revisori nuovi, altre istanze di Claude, con i soli file, i registri delle prove e la domanda. Riassunto fedele. Voti: critici/alti/medi/bassi.

## Skill gstack `review`, completa: 0/0/0/1, **PULITO**
1. **BASSO.** `host-v4/RISULTATI.md` dava a questo lavoro i 133 guasti: erano già 133 alla partenza (commit c219dd64 e 747fe149). Corretto.

Specialisti fatti da lui, senza altre istanze. Non eseguiti: i passi della skill che scrivono fuori o contattano servizi. Provato: la prova `pause` vede il guasto alla sequenza 2740; tolta la sola lettura del registro 21, torna visto alla 562, quindi la spiegazione è giusta.

## Revisore esterno nuovo: 0/0/0/0, **PULITO**
Rifatti da lui: la prova `pause` con e senza la lettura in più; i sette tipi di guasto, tutti visti da `run_tests.py lane`; una parte di `same.py`, `words.py` e `runs5.py` con semi nuovi; `opening.py --scan`; i numeri del documento contro i registri.

Nota di tutti e due, non un rilievo: la prova `pause` è fragile (1 sequenza su 3.000). È scritto nei limiti. L'ultima riga cambiata dopo questo giro è l'esito di `host_faults.py`, letto da tutti e due nel suo registro, e la correzione qui sopra.
