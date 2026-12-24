# 23. plan-eng-review: riporto di E2 e sintesi di prova già fatta (24/12/2026)

**Esito: PULITO.** 0 critici, 0 alti, 1 medio, 5 bassi. Le dipendenze rispettano le fonti, ogni sintesi a pagamento sta dopo il riporto, nessuna data finale si sposta.

## Cosa ha verificato / cosa NON ha verificato
- **Verificato con una prova:** `calendar.py` sui due elenchi (uguale ai file salvati) e `calendar.awk` (stessi inizi e fini); gli antenati di ogni lavoro in `works.csv`; EB allungato a 2, 3, 4, 5, 6, 7 e 14 giorni; BM a 11, 33 e 34; Q2 dopo H1; le ultime 20 sintesi dopo X1, prima e dopo la modifica.
- **Verificato leggendo:** `git diff --cached`, le tre fonti, i quattro documenti della cartella, le voci di `PIANO-v4.md` sulla sintesi.
- **NON verificato:** le durate vere. EB (1 giorno, 2 con intoppi) ed EG (1 giorno) non stanno nelle fonti: `CONTROLLO-24-12-e2.md` scrive che il riporto "non è in W". Non ho riletto il file intero della sintesi, che non è ancora arrivato. Costi delle sintesi non rifatti.
- **Skill:** `plan-eng-review`. Saltati, come chiesto: avvio, telemetria, domande e voce esterna. I comandi di gstack non sono installati: niente registro né memoria. Il revisore esterno va lanciato a parte.

## Risposte
1. **Dipendenze: sì, rispettano le fonti.**

| Lavoro | Aspetta | Fonte (`CONTROLLO-24-12-e2.md`) |
| --- | --- | --- |
| EB | E2 | §1, può partire |
| K1 | EB | §1, "quando è pulito e sul ramo, K1" |
| E3 | E2 | §2, cartella nuova |
| EG | E3 EB K1 | §2, innesto solo quando il lavoro 1 ha chiuso il punto 2 |
| H1 | E2 | §3, cartella nuova |
| L2 | L1 EB K1 EG V1 | tabella "Che cosa aspetta ancora"; la scelta sulla corsia è di Mirco ed è nei documenti |
| QK | EG | stessa tabella: E3, che "non è finito prima dell'innesto" |
| Q2 | QK V1 | la sintesi viene dopo QK, e mai con Verilator acceso |

2. **Sintesi dopo il riporto: sì.** L2, Q2, T1 e F1 hanno tutte EB fra gli antenati. Q1 non ha EB, ma usa l'immagine pubblica di AWS: nessuna sintesi.
3. **Date: le finali non si spostano.** Numero 10/02 (18/03), prodotto 06/03 (21/04), uguali a prima. L2 resta 04/01 (14/01). Si anticipano H1 (07/01 → 04/01), Q2 (08/01 → 06/01), risposta AWS (15/01 → 13/01), X1 (19/01 → 17/01), D2 (21/01 → 18/01).
4. **Frasi che chiedono ancora la sintesi di prova:** nessuna nei documenti della cartella. **Date o conti superati:** due (rilievi 1 e 2).

## Rilievi
### 1. MEDIO (9/10): `TABELLA-DI-MARCIA.md` r. 82, "circa 10 giorni (numero verso il 21/02)" è il conto vecchio
**Prova.** Prime 10 sintesi, poi le altre 20 dopo X1, con `calendar.py`: con il vecchio `works.csv` X1 finisce a 24,5 e F2 a 57,3, cioè 21/02 (10,3 giorni in più). Con il nuovo X1 finisce a 23,0 e F2 a 55,8, cioè **19/02** (8,8 in più). La riga è stata cambiata, questo numero no.
**Testo nuovo:** `aspettare anche quello costerebbe circa 9 giorni (numero verso il 19/02).`

### 2. BASSO (9/10): `QUOTA-AWS.md` r. 33, "ne sono pagate circa un terzo"
**Prova.** T1 va da 9,5 a 23,5. Prima Q2 finiva a 13,5: 4/14, circa 9 sintesi su 30. Adesso finisce a 12,0: 2,5/14, circa 5.
**Testo nuovo:** `Q2 dice se lo scambio va su una F2 vera quando delle 30 sintesi ne sono pagate circa 5, non tutte.`

### 3. BASSO (9/10): la tappa 1 conta ancora come aperta la traduzione dello scambio
**Prova.** `works.csv`: `E1 ... DONE 24/12`. `TABELLA-DI-MARCIA.md` r. 23: "Chiudere i 4 lavori aperti: ... traduzione dello scambio". `SINTESI.md` r. 17: "... UVM G1-G4 e scambio".
**Testo nuovo, TABELLA:** `**Chiudere i 3 lavori aperti:** compilatore, traduttore, UVM fino a G4. La traduzione dello scambio è chiusa dal 24/12`
**Testo nuovo, SINTESI:** `1. Chiudere compilatore, traduttore e UVM G1-G4 (scambio chiuso il 24/12)`

### 4. BASSO (9/10): `PIANO-v4.md`, voce 12, parla ancora di una sintesi di correzione della v4
**Prova.** Voce 12: "anche quella di correzione della v4, se serve". `QUOTA-AWS.md` r. 25: "la seconda prova del core non serve".
**Testo nuovo:** `Le sintesi le lancia sempre Mirco, e nessuna prima del riporto di E2 nei file veri: la prossima è quella alla taglia di lr10 o quella del circuito piccolo (Q2).`

### 5. BASSO (9/10): la regola "prima il riporto" manca dove si chiedono le altre due sintesi
**Prova.** Sta solo in `TABELLA-DI-MARCIA.md` (r. 36 e 124). `SINTESI.md` r. 20 dice "lanciare la sintesi di lr10" senza condizione; `QUOTA-AWS.md` r. 20 dice "dopo lo scambio collegato e il clock".
**Testo nuovo, SINTESI r. 20:** `sì a misurare Verilator (circa 19 €); lanciare la sintesi di lr10, non prima del riporto`
**Testo nuovo, QUOTA r. 20:** `01/01, dopo il riporto dello scambio nei file veri e il clock`

### 6. BASSO (9/10): `TABELLA-DI-MARCIA.md` r. 36 non dice che le date sono stime, né se si sposta qualcosa
**Prova.** Nel paragrafo non c'è "STIMATO", e le durate di EB ed EG sono nostre. In nessuno dei documenti c'è scritto che il riporto non sposta le date finali, ed era chiesto. Con EB a 6 giorni la sintesi di lr10 resta al 04/01, con 7 va al 05/01; Q2 resta al 06/01 fino a 3 giorni.
**Testo nuovo, in fondo al paragrafo:** `Date STIMATE. Il riporto non sposta il numero (10/02, o 18/03) né il lancio (06/03, o 21/04): può durare fino a 6 giorni senza spostare la sintesi di lr10.`

## Controllato, nessun rilievo
- 5 sintesi approvate: core vecchio, prova del 24/12, lr10, Q2, una di riserva. Torna.
- "190-198 MHz" a 324 core e "6,7 e 5,5 volte" a 229,9 MHz: uguali a `synthesis_speed.txt`.
- "Q2 all'08/01 e 8 giorni di margine invece di 10" se aspetta il programma host: rifatto, torna (8,5 e 10).
- L2 e Q2 possono cominciare lo stesso giorno: due macchine da 16 vCPU, la quota è 64.
