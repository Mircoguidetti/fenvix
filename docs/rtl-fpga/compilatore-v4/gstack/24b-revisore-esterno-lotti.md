# Revisore esterno, giro 4: `PIANO-lotti-invii.md` (24/12/2026)

**Esito: NON PULITO. Critici 0 / alti 0 / medi 1 / bassi 6.**
Le regole del compilatore (§2) reggono: chi le segue ottiene un programma giusto. I numeri del piano, rifatti sui pezzi veri, tornano. Il rilievo medio è nella misura (§5): il conto della strada B usa passi di consegna
che non sono quelli dei programmi di questo compilatore.

## Cosa ha verificato / cosa NON ha verificato
**Verificato, con prove rifatte da me** (prototipo mio in `/tmp/rv-l4es`, 1 processo):
- Rocket, `/tmp/v4/p7/n4`, tutte le 8 FPGA e i 3 semi: periodo di oggi 6.262 scegliendo il seme sul periodo (la FPGA 0 con il seme scelto oggi dà 6.269, come dice il piano); con la regola 2 **5.645** (X 2.666) e **4.679** (X 1.700); se ognuna parte
  appena può 5.050 e 4.094. La soglia dell'1 % passa in tutti e quattro i casi;
- lotti: con X 2.431 e 235 cicli di righe 5.645 / 5.459 / 5.435 con K 1 / 2 / 3, poi fermo fino a K 7: uguali al piano;
- FPGA 7 con X 300: 3.535 contro 3.386, uguale. Nessun rimedio dei registri parte in nessuna delle mie prove;
- raccolta con `_raccolta` di `carica4.py`, chiamata da fuori sui lotti veri: al più 2.091 passi (limite 4.096) e 85 valori in coda (limite 512). La prova L6 si può fare;
- L7: 1.500 macchine a caso da 1 a 5 FPGA, anche con giri quasi uguali: la crescita su 840 Vcycle dopo 200 è uguale alla media più alta fra i giri, 0 diverse;
- una casella porta una parola di stato sola (`fronte.py`, `_caselle`; 0 eccezioni sui programmi veri di Rocket e lr10): il formato di ISA §8 e la regola «una volta sola in ogni lotto» (§5.1) sono rispettati;
- conti: X di Rocket e lr10, 49 + 9 + 1 lotti su 64, tempi per candidato (Rocket 3-5 s, lr10 5-8 s), `MEM_MASK` che nessun comando di sintesi imposta.

**NON verificato:**
- L2, L3, L5 e `--sposta`: il codice non c'è ancora. Su L5 ho controllato solo il ragionamento;
- i conteggi «6 circuiti su 529 e 1 su 434»: non ho rifatto quelle corse;
- lr10 con X: 10 candidati su 48, non la scelta completa;
- L4 e i giri con 6-8 FPGA in L7; le stime in giorni; il trasporto vero (serve AWS).

## Rilievi

### M1 (MEDIO): i passi di consegna 378 e 147 non sono quelli di questi programmi (§5, conto della strada B)
**Cosa dice il piano:** 4 + il più grande fra VCPL + passi di consegna + 28 e ultimo `XSEND` + L + X, «con un lotto per coppia e i passi già misurati, 378 per il Rocket e 147 per lr10».

**Perché non valgono:** quei passi vengono da altri programmi, con due cose che questo compilatore non fa:
- un core riceve al più 16 valori di uno stesso lotto, gli altri arrivano con un `SEND` (`conti-d4/dati.txt` riga 1, `xrcv.py`). Qui ogni core che legge una parola la riceve da solo (`scambi` del programma);
- le voci sono messe con «3 righe aperte» (`scambio_vero.py` riga 5, `scambio_vero.txt`: «righe aperte 3»). La regola 6 del piano vuole l'ordine di emissione puro. Il 147 di lr10 inoltre è con i core di arrivo del Rocket (`lr10_scambio.txt` riga 1).

**Prova:** `_consegna` di `carica4.py`, chiamata da fuori, un lotto per coppia, voci in ordine di emissione (`/tmp/rv-l4es/cons2.py`). Rocket: i candidati che la regola 4 sceglie con X 1.700.
lr10: un candidato per FPGA fra quelli provati, non la scelta completa, quindi i suoi periodi sono indicativi.

| FPGA | 0 | 1 | 2 | 3 | 4 | 5 | 6 | 7 |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| Rocket, passi veri (piano: 378) | 692 | 736 | 602 | **1.090** | 670 | 722 | 734 | 580 |
| lr10, passi veri (piano: 147) | 117 | 102 | **318** | 110 | 74 | **320** | 92 | 102 |

| Periodo della strada B | Con i passi del piano | Con i passi veri |
| --- | --- | --- |
| Rocket, X 1.700 | 4.683 | **4.964** (+6,0 %): decide la consegna della FPGA 3 (3.842 + 1.090 + 28 + 4), non lo scambio |
| Rocket, X 2.666 | 5.649 | 5.649 |
| lr10, X 1.378 (candidati provati) | 3.059 | 2.986 (−2,4 %) |
| lr10, X 2.288 (candidati provati) | 3.635 | 3.635 |

L'errore è più grande della soglia dell'1 % che il piano si dà, e va nei due versi. Non cambia la scelta di K né il controllo dell'1 %, che non usano questo numero: per questo è medio e non alto.

**Correzione:** nella misura contare i passi FPGA per FPGA con `_consegna` di `carica4.py` sui lotti appena fatti (secondi, si usa da fuori come `_raccolta` in L6), e togliere 378 e 147. Da sapere: con le voci a «3 righe aperte» la FPGA 3 scende
da 1.090 a 790 passi e il Rocket con X 1.700 torna a 4.683. L'ordine delle voci quindi conta anche per chi riceve: scriverlo fra le cose da rivedere con `XRCV`.

### B1 (BASSO): con X = 0 e `--row-cost` diverso da 0 le regole si contraddicono
La regola 1 dice che con X = 0 è «tutto uguale a oggi, istruzione per istruzione»; le regole 3-5 scelgono sul periodo, che contiene le righe.
**Prova:** Rocket FPGA 0, X 0, costo 235/134, K 1, 65 righe (114 cicli). Seme 1 (scelto oggi): VCPL 3.603, ultimo `XSEND` 3.589, periodo 3.589 + 114 + 14 = 3.717. Seme 3: periodo 3.684. Vince il seme 3: programma diverso da oggi.
**Correzione:** scrivere che con X = 0 si sceglie come oggi, qualunque sia il costo per riga (o che `--row-cost` senza `--exchange` si rifiuta).

### B2 (BASSO): i tagli cercano la fine più bassa anche dove non serve
**Prova:** Rocket, K 3, X 1.543: in 7 FPGA su 8 il periodo è già VCPL con un lotto (per esempio FPGA 0: 3.645 con K 1, 2 e 3), ma la regola 5 ne fa 2-3 per coppia (21 invece di 7). Con X 2.431 le stesse 7 stanno sotto 4.400 con un lotto, contro 5.435 della macchina.
Ogni lotto in più costa una riga di testata e 4 cicli a chi riceve (`CICLI_LOTTO`).
**Correzione:** fra i tagli prendere quelli con meno lotti che non allungano il **periodo della FPGA**, non quelli con la fine più bassa; oppure scrivere che i lotti in più si accettano e perché.

### B3 (BASSO): «la macchina di oggi si comporta come prima» (§2.3) vale solo con X = 0
**Prova:** con X 2.666 la regola 4 sceglie per la FPGA 0 il seme 2 con VCPL 3.882; il programma di oggi ha 3.603. Su una macchina che scambia dopo il calcolo quel programma ha il calcolo del 7,7 % più lungo.
**Correzione:** «i valori restano gli stessi; su una macchina che scambia alla fine un programma fatto con X > 0 può essere più lento».

### B4 (BASSO): «costa 3-8 secondi per FPGA» (§2.4) è per candidato
**Prova:** i tempi misurati (3-5 s Rocket, 5-8 s lr10) sono di un calendario. Con 3 semi sono 3 per FPGA, con `--anche-un-passo` 6. Il §5 dice giusto: «rifare un candidato».
**Correzione:** «per candidato».

### B5 (BASSO): L1 parla di 542 casi con l'impronta del programma, ma 64 non hanno un programma
**Prova:** righe di `golden.txt` per tipo: 200 `rich`, 200 `random`, 60 `command`, 18 `edge`, 64 `checker`. Le 64 `checker` sono risposte del controllo su programmi rovinati apposta (`golden.py`, `checker`).
**Correzione:** «478 casi con il programma, più 64 del controllo che devono restare uguali per intero».

### B6 (BASSO): il §1 promette un confronto che nessuna prova fa
La tabella dice che `fai_unisci` di `xrcv.py` si usa «per confronto, nelle prove», ma in L1-L8 non c'è. E tiene solo le parole lette da un'istruzione o da un'uscita, quindi con `--tieni-parole` darebbe lotti diversi da quelli giusti.
**Correzione:** togliere la riga, o aggiungere il confronto a L3 dicendo con quali opzioni vale.
