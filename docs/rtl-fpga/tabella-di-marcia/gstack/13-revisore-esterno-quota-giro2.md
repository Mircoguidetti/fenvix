# Revisore esterno, quota AWS, giro 2: rilettura delle correzioni (24/12/2026)

**Esito: PULITO.** 0 critici, 0 alti, 0 medi, 1 basso. TM = `TABELLA-DI-MARCIA.md`, QA = `QUOTA-AWS.md`.

## Rilievo provato
**1. BASSO.** TM §3, freno sulle 30 sintesi: "aspettare anche quello costerebbe circa 14 giorni". Rifatto con `calendar.py` su copie di `works.csv`:
- fermarsi dopo 10 sintesi e aspettare X1 (il caso di cui parla la frase): numero dal giorno 47,0 al 57,3, cioè **+10 giorni**, il 21/02;
- aspettare X1 prima di tutte e 30: giorno 62,0, cioè +15 giorni, il 25/02.

Nessuno dei due dà 14. **Correzione:** "costerebbe circa 10 giorni (numero verso il 21/02)".

## Rilievi di `gstack/11` e `gstack/12`: tutti corretti
- **Freno (A1; 12 n. 1):** ora è Q2 dopo 10 sintesi. Regge: la decima finisce al giorno 14,2, Q2 al 13,5 (con intoppi 24,2 e 22,0). La pausa non sposta il numero: 10/02 e 18/03.
- **M1, M2:** AFI, S3, caricatore ridotto, attesa di E3 e criterio di Q2 ci sono. Se si aspetta H1: Q2 al 14/01, risposta al 21/01, 2 giorni di margine, come scritto.
- **M3, M4 (12 n. 3):** 14/02 e 01/04, 05/03 e 21/04; "oltre" è detto solo del prodotto.
- **M5 (12 n. 2):** sesta sintesi o più di 75 €: altro sì, scritto in QA.
- **B1-B3 (12 n. 4-6):** `works.csv` dice che manca la barriera; totali, ordine delle alternative, 17,80 €, origine della risposta e altri fornitori a posto.

## Programmi rilanciati
- `calendar.py` con `works.csv` e `works-late-use.csv`: uguale ai due `.txt`. `calendar.awk`: stessi inizi e fini su tutte le righe, nei due casi.
- `quota32.py` e `quota32.awk`: uguali a `quota32.txt`.
- Date e costi della quota in QA, TM e `SINTESI.md`: uguali ai programmi, salvo il rilievo 1. Totali: 1.956 + 2,27 e 4.022 + 5,10. Ore nel testo per AWS: 4 e circa 50, come `costi_v4.py` (30 + 5 + 10).

## Limiti
Niente rete: email, documentazione e prezzi AWS non riaperti. `PIANO-v4.md` letto solo dove parla di quota, sintesi e costi.
