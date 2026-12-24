# Revisore esterno, prova su 300 chip, giro 2 (24/12/2026)

**Esito: PULITO.** 0 critici, 0 alti, 2 medi, 2 bassi. P3 = `PROVA-300-CHIP.md`, TM = `TABELLA-DI-MARCIA.md`.

I rilievi di `14` e `15` sono corretti, tranne due code: A2 per il secondo esame (rilievo 1) e le memorie da file in TM e SINTESI (rilievo 3).

## Rilievi provati

**1. MEDIO. Il secondo esame non ha i suoi 10 chip UVM.** P3: l'esame vale solo con 100 esiti veri, "di cui 10 con UVM". I banchi sono 30: 20 di lavoro e 10 per l'esame. Il passo CV in `works.csv` ne prepara 10 e basta. Se il primo esame non passa, quei 10 sono già visti: 30 - 20 - 10 = 0 per i 100 di riserva. Con le regole scritte il secondo esame non può valere, ma il 21 aprile lo suppone passato.
**Correzione:** 40 banchi (20 + 10 + 10 di riserva), con CV che ne prepara 20. Oppure dichiarare che il secondo esame non ha UVM nuovi.

**2. MEDIO. Il caso liscio non passa il cancello che P3 richiede.** Il cancello CG vuole "al massimo 1 fermo" alla prima corsa dei chip 201-300. I "29 chip fermi" del caso liscio vengono da `campaign.py`: 8 + 11,25 + 8 + **2**, cioè 2 fermi proprio in quei 100. Con il 2% vero, il cancello passa solo il 40% delle volte (binomiale, 0 o 1 su 100). Il 6 marzo regge lo stesso: CG finisce al giorno 34 e C4 comincia al 49, quindi ci stanno altre due ondate da 7 giorni. Il 28/01 di CG invece no.
**Correzione:** scrivere che nel caso liscio è probabile almeno un'altra ondata, già dentro il margine. Oppure supporre 1 fermo su 100. Dire anche che i 60 fermi "con intoppi" non contano quelli delle due ondate in più.

**3. BASSO. In TM §4 e SINTESI manca il sì alle memorie da file.** P3 lo chiede entro il 7 gennaio (D1 comincia al giorno 13,0: giusto). TM dice solo "riaprire stampa, fine del test e prove RISC-V"; SINTESI "stampa e prove RISC-V".
**Correzione:** aggiungere "e memorie riempite da file, entro il 7/01".

**4. BASSO. SINTESI non dice che il 21 aprile vale solo se passa il secondo esame.** Dice "il 21 aprile con intoppi"; P3 e TM mettono la condizione.
**Correzione:** "il 21 aprile con intoppi, se passa al secondo".

## Controllato e giusto
- `calendar.py` rifatto sui due CSV: uguale ai `.txt`. `calendar.awk`: stessi inizi e fini. `campaign.py` e `campaign.awk`: uguali a `campaign.txt`.
- Tutte le date dei passi, 06/03 e 21/04, 10/03 e 06/05; 5 e 20 giorni oltre il 16/04, 15 di differenza.
- 110 + 200 + 60 + 30 = 400; 300 + 100 + 100 = 500; 25 + 275 + 200 = 500.
- 295 €; 393 € con il secondo esame; tetto 630 €. Totali: 1.958 + 295 = 2.253 e 4.027 + 630 = 4.657.
- 2,95%, 3,61% al secondo esame, 6,16%, 0,99%; esame passato 68% e 12%.

## Limiti
Nessuna rete: fonti web e prezzi AWS non riaperti. Durate e quote di chip fermi sono stime, non si possono provare oggi.
