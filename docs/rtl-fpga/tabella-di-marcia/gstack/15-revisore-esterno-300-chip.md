# Revisore esterno, prova su 300 chip (24/12/2026)

**Esito: PULITO.** 0 critici, 0 alti, 4 medi, 4 bassi. P3 = `PROVA-300-CHIP.md`, TM = `TABELLA-DI-MARCIA.md`, WK = `works.csv`.

## Rilievi provati

**1. MEDIO. Un esame può passare con chip poco provati o senza giudizio.** P3, "Come si conta un errore": "Uguale" vuole "almeno metà dei bit si è mossa". Un chip senza differenze ma con meno di metà dei bit mossi non sta in nessuna riga; il piano del traduttore (§5) ha per questo la voce "poco provato", fuori dai confrontati. Anche "Non si può dire" è fuori conto e non c'è un minimo di chip giudicati. Controesempio: 60 uguali, 40 poco provati o senza giudizio, 0 sbagliati, 0 fermi: secondo le regole scritte passa, ma 0 su 60 garantisce solo meno del 4,9% (1 - 0,05^(1/60)), non meno del 3%.
**Correzione:** aggiungere "Poco provato" (si rifà con ingressi migliori), e chiedere 100 chip giudicati: chi esce si sostituisce con il successivo del sorteggio.

**2. MEDIO. Il tetto di 630 € non copre la strada "se va male" come è scritta.** P3: esame non passato = "si corregge, si rifà tutto, e si fa un secondo esame". `campaign.py`: 300 chip = 393 €, quindi circa 131 € ogni 100. Se "tutto" comprende la FPGA: 393 + 393 + 131 = **917 €**. Se si rifanno solo i 200: 393 + 262 + 131 = 786 €. Sta nel tetto solo se si rifà sul modello: 524 €. Inoltre "non vogliono sintesi nuove" vale solo se l'errore non è nel circuito del motore: in quel caso servono sintesi, che non sono nel conto né nelle date.
**Correzione:** scrivere che le ripetizioni si fanno sul modello e sulla FPGA solo il secondo esame, oppure alzare il tetto; dichiarare il caso "errore nel circuito".

**3. MEDIO. Manca la dipendenza dalle memorie da file, che aspetta un sì di Mirco.** P3 vuole "40 con memorie riempite da file" e dice che oggi ci fermano. Quel lavoro è D1 (WK: "$display $finish memories from files"), fermato il 22/12 e da riaprire con un sì (TM §4). In WK C2 aspetta "C1 R2", C3 "C2 CP A3", C4 "C3 F3": D1 non è fra i loro antenati, e "Cosa serve da Mirco" di P3 non lo nomina. Oggi le date reggono per caso: D1 finisce al giorno 20,0 e C3 comincia al 20,0. Se il sì tarda, C3 slitta e il calendario non lo mostra.
**Correzione:** aggiungere D1 a C3 in `works.csv` e `works-late-use.csv` (le date di oggi non cambiano) e il sì in P3.

**4. MEDIO. Non è scritto da dove si sorteggia l'esame.** P3: i 100 dell'esame "si estraggono a sorte" e il prodotto non li vede prima. Ma C1 usa 25 chip già scelti e CU prova 20 chip UVM prima di C5, e quei 20 sono dentro la tabella dei 300. Con un sorteggio su tutti i 400 ne cadrebbero nell'esame in media 45 × 100/400 = circa 11 già visti.
**Correzione:** scrivere che i 25 di C1 e i 20 di CU stanno nei 200 di lavoro e si tolgono prima del sorteggio; dire se l'esame ha chip UVM suoi.

**5. BASSO. Preparazione di 75 chip non contata.** CP prepara 300 chip (`campaign.py`: 9,4 giorni), ma 400 - 25 = 375. Mancano 75 × 15 min = 2,3 giorni. Non sposta il lancio: C3 finisce al giorno 27, C4 comincia al 49.
**Correzione:** CP a 11,7 giorni, o dire dove si preparano quei 75.

**6. BASSO. Tiny Tapeout: "almeno 350 progetti" sono righe, non chip diversi.** La pagina ha più di 350 righe, ma con lo stesso progetto su più giri ("VGA clock", "Simon Says") e con circuiti analogici ("Analog 8 bit 3.3v R2R DAC"), che P3 stesso esclude o non può provare. Per 80 chip piccoli probabilmente basta.
**Correzione:** "più di 350 voci, comprese copie e circuiti analogici".

**7. BASSO. Frasi rimaste indietro in TM.** §1, quota: usando le 32 tardi "con gli intoppi il prodotto va oltre i 4 mesi"; ora succede anche usandole presto (21/04). §2: "Dalla 5 in poi vanno in fila", ma C4 (13-15/02) corre insieme alla tappa 7. §4: manca una virgola in "prova UVM la corsa breve".
**Correzione:** "oltre di 20 giorni invece di 5"; "tranne la 7b"; virgola.

**8. BASSO. "0 errori su 100: meno di 3 su 100" con 2 fermi.** I fermi non danno un risultato: i giudicati sono 98, e il limite è 3,01%.
**Correzione:** "circa 3 su 100".

## Controllato e giusto
- `calendar.py` e `calendar.awk` su `works.csv` e `works-late-use.csv`: uguali ai `.txt`. `campaign.py` e `campaign.awk`: uguali a `campaign.txt`.
- Date di C0-C5, 06/03 e 21/04, 10/03 e 06/05, 5 e 20 giorni oltre il 16/04: uguali nei file e nei programmi.
- Giorni di correzione: 16 = 3+6+7 e 38 = 7+14+17, come in WK.
- Totali: 1.958 + 393 = 2.351 €; 4.027 + 630 = 4.657 €.
- Misure contro `traduttore-radice/CONSEGNA.md`: 8.878 + 1.449 + 1.385 = 11.712 uguali, 0 diversi; 90.408 a caso, 1 diverso; giro 11 con 5 critici; 22 chip non provati; almeno 15 su 22; esame da 3.000.
- Regola dei 4 mesi: come `PIANO-v4.md` §8.
- Fonti aperte: Google "around 250 open source projects"; MHRC-Bench, tabella 2: Verilog/SV 247, Chisel 48 (repository).

## Limiti
- Le durate sono stime e non si possono provare. Il caso "tutto liscio" suppone l'esame passato al primo colpo: con il 2% vero di chip che si fermano succede il 68% delle volte, con il 3% il 42% (binomiale, solo i fermi).
- Le pagine web sono state lette con uno strumento che le riassume; di Tiny Tapeout non è stata letta la fine. Prezzi AWS non riaperti.
