# Revisore esterno, quota AWS (24/12/2026)

**Esito: NON PULITO.** 0 critici, 1 alto, 1 medio, 4 bassi. Q = `QUOTA-AWS.md`, TM = `TABELLA-DI-MARCIA.md`, S = `SINTESI.md`, P4 = `PIANO-v4.md`.

## Rilievi provati

**1. ALTO. La protezione sui 299 € delle 30 sintesi non c'è nel calendario.**
TM §3: "i primi blocchi da 5 partono con lo scambio stimato. Quando lo scambio è misurato (verso il 17/01) si decide se pagare gli altri".
- `calendar.txt`, caso liscio: T1 (30 sintesi) va dal giorno 9,5 al 23,5; X1 (scambio su 8 FPGA) finisce al 23,0. A ritmo costante (23,0 − 9,5) / 14 = 96%: circa 29 sintesi su 30, circa 288 € su 299, sono già pagate.
- Con intoppi: T1 finisce il 28/01, X1 il 10/02. Sono pagate tutte.
- Quindi non resta quasi niente da decidere, e Mirco darebbe il sì ai 442 € contando su un freno che non esiste.

Correzione, una delle due:
- scrivere che le 30 sintesi si pagano quasi tutte prima della misura su 8 FPGA, e che il solo controllo prima è Q2 (una FPGA, verso il 06/01);
- oppure fermarsi davvero. Rifatto con `works.csv`: T1 dopo X1 porta il numero dal giorno 47 al 60,5 (+13,5 g); T1 dopo Q2 lo porta al 49,5 (+2,5 g).

**2. MEDIO. Il calendario "con intoppi" vuole 6 sintesi, quelle approvate sono 5.**
Q conta giusto cinque: core vecchio, 25/12, eventuale seconda prova, lr10, Q2. Ma in `works.csv` l'intoppo di L2 è "one fix and a second synthesis": è la sesta. Anche P4 (fase 3, passo 2) prevede un'altra sintesi per l'eccezione della porta dell'host, "dentro le 5": con Q2 non ci sta più.
Soldi: P4 stima al massimo circa 92 € senza Q2; con Q2 (fino a 20 €) circa 112 €, contro i 75 € approvati.
Correzione: scrivere in Q e in TM §4 che, se lr10 va rifatta o serve l'eccezione, occorre un altro sì (9-20 €), e che lo stesso vale se si superano i 75 €.

**3. BASSO. "Con gli intoppi oltre i 4 mesi" è detto del numero, ma vale solo per il prodotto.**
TM §1: "usandole solo nella tappa 5 si va al 19 febbraio, e con gli intoppi oltre i 4 mesi". Il 19 febbraio è il numero del 5,5×; con intoppi è il 06/04 (`calendar-late-use.txt`, F2), prima del 16/04. Oltre va il prodotto, 25/04 (P2). Anche Q ("con gli intoppi si va oltre") non lo distingue.
Correzione: "il numero al 6 aprile, il prodotto al 25 aprile, oltre i 4 mesi".

**4. BASSO. Origine e data della risposta non uguali nei file.**
Q dice che "prima usatele" non è nell'email e viene da Mirco (DICHIARATO). HANDOFF e TM §1 lo scrivono come detto da AWS, senza etichetta. P4 data la risposta "24/12/2026", Q e FASE0 "19/12".
Correzione: aggiungere "(DICHIARATO da Mirco)" in HANDOFF e TM; in P4 "risposta del 19/12, registrata il 24/12".

**5. BASSO. "Nessuno affitta 8 FPGA adatte a ore a un'azienda" è più forte della fonte.**
`CONFRONTO-PROVIDER-FPGA.md` dice "nessun provider commerciale **trovato**", con prezzo pubblico; elenca prezzi non verificabili (VMAccel, S2C, InoNet) e cloud non cercati (Baidu, OVH).
Correzione: "non ne abbiamo trovato nessuno (ricerca del 15/12)".

**6. BASSO. Il totale non comprende Q1.**
Q dice che Q1 è in più (2,27 €, tetto 5,10 €). TM e S restano a 1.956 € e 4.022 €.
Correzione: aggiungerlo (circa 1.958 € e 4.027 €) o dire che è fuori.

## Controllato e giusto
- `calendar.py` (due file) e `quota32.py` rilanciati: uguali ai `.txt` salvati. `quota32.awk` dà gli stessi costi; `calendar.awk` gli stessi giorni sulle righe confrontate (fra cui Q2, QR, X1, T1, F1, F2, P2).
- Costi: 2,27 + 45,36 = circa 48 €; tetto 5,10 + 68,04 = circa 73 €; con la sintesi 57-68 €, tetto 93 €.
- Frase di AWS sull'aumento automatico: parola per parola nella pagina citata (copia del 23/12). Quota F di partenza: 0.
- Corsa del 21/12: 18-25 min, barriera ad attesa attiva e ripetibilità non misurate (`fase3a/RISULTATI.md`). Q1 serve.
- 78 €, tetto 129 €: approvati (P4, D3), con il sì del giorno. 48 vCPU: 4 h, 17,80 €. Supporto: 32,59 €.
- Le ore di Q1 e Q2 sono chieste a Mirco, non date per approvate.

## Limiti
Le email di AWS non sono nel repo e non le ho aperte: 32 vCPU, date e rinvio a Sales restano come li riporta Q. Fatture non viste. P4 letto solo nelle parti su quota, fasi 3a, 3 e 4, e decisioni.
