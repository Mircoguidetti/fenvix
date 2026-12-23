# Revisore esterno, giro 2 dei risultati (23/12/2026)

**Esito: PULITO.** 0 critici / 0 alti / 0 medi / 2 bassi.

La risposta è giusta: il periodo scende poco (in media −4,3 % lento e −3,7 % veloce, seme per seme), con la regola del piano l'esito resta "non vale", e i 24 calendari nuovi stanno nei limiti del core v4.

## Rilievi
1. **BASSO: §3, riga "Basta cambiare seme" incompleta.** Il piano (§4) dice "se batte oggi ma non la cieca, **o se il guadagno viene dai semi di `ridividi.py`**": la seconda metà non è riportata né valutata. In più "batte anche la cieca" è mostrato
   solo col lento (−3,2 / −6,9 / −1,6 %). Col veloce, dai numeri di `confronto.txt` ("scelta", in a0 la cieca più corta, la 1): 3.949/4.018 = −1,7 %, 4.082/4.037 = **+1,1 %**, 3.994/4.316 = −7,5 %: in a1 non la batte.
   L'esito non cambia: il confronto è a parità di tentativi, e in ogni caso l'idea si toglie e si usano i semi.
   *Correzione:* riportare la regola intera, aggiungere i tre numeri del veloce e una riga sul perché la seconda metà non scatta.
2. **BASSO: cambio dal piano non scritto nel §4.** Il piano (§3, passo 6) dice che se l'RTL è più lungo del calendario "X era troppo corto e si alza". Per a0 lento seme 2 (calendario 4.360, RTL 4.441) X non è stato alzato: si è tenuto il numero dell'RTL.
   La scelta è buona: rifatto con X = 2.800 il calendario viene 4.501, peggio; e l'RTL fino a 24 Vcycle resta fermo a 4.441,0. *Correzione:* una riga nel §4 con questo motivo.

## Che cosa ho rifatto
- Tabelle, medie e percentuali di testa, §1 e §3, ricontate a mano da `confronto.txt`: tornano (anche "contro ieri", "chi rende", differenze fra i semi, 4 casi su 6).
- File di controllo: 88, di cui 86 OK; i 2 fuori sono oggi a2 seme 2 (331 su 256). Massimi dei 24 nuovi: 235 / 1.120 / 250 / 3.331, come scritto.
- File RTL: 24 nuovi e 13 di confronto; uno solo non torna col calendario. Tutti i migliori di oggi ci sono.
- `controlla.py` rilanciato su rc-a1 seme 1 lento: uscita identica a quella salvata.
- RTL rilanciato su rc-a0 seme 2 lento con 6, 12, 18 e 24 Vcycle: 4.441,0 a ogni passo.
- `scambio_x.py` sulle tre compilazioni nuove: X 2.717 e 1.746, 20.607 parole, al più 2.787 in arrivo.
- Limiti 4.257 / 4.280 / 4.209 e margini 4,1 / 3,5 / 5,2 %: letti dai file e ricontati, non ricalcolati. 15 corse di ricerca: tornano coi file.
- Il piano con la regola è nel commit delle 01:05 UTC; la divisione nuova finale è stata compilata dopo (01:29).

**Non rifatto:** le compilazioni, gli altri 87 controlli, gli altri 36 RTL, `limite.py`, `prove.py`.
