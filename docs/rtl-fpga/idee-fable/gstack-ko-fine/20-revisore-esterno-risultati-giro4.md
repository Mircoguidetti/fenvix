# Revisore esterno, risultati del knock-out fine, giro 4 (21/12/2026)

Domanda: i risultati in `RISULTATI-KO-FINE.md` sono giusti, tornano con i dati salvati, seguono le regole scritte
prima della misura in `PIANO-KO-FINE.md`, e le strade per arrivare a 1,15 hanno l'etichetta giusta (MISURATO o
STIMATO) e reggono? Ho ricevuto solo i file e la domanda. Nessun file del repo modificato; script miei solo in `/tmp`.

## Cosa ho controllato (con il comando e il risultato)

- `python3 -I ko_fine_rapporti.py risultati/ko-fine/conto.json risultati/risveglio-base.json`: +2,15%, +1,28%,
  +0,67%, 40,1% dalla sola pulizia, differenza F1/F2 1,47%, recupero 56,6% (S = 1,191), distanza da 1,15 2,78%,
  19 k su 42 (F2) e 20 su 42 (F1), bit B1/S' 8,29-9,08, diluizione con K = 8.000: A 1,044, C6 1,141, C7 1,143,
  C8 1,132. Tutti uguali al testo.
- `bash ko_fine_conto.sh /home/claude/dati`: guadagni con 266 core e con i core liberi uguali a `conto.json` alla
  quarta cifra; operazioni senza `const` uguali a quelle del testo (r. 88-90) per tutte e 13 le varianti.
- `cmp` di `compila-corsa.txt`, `confronta-corsa.txt`, `conto.json` e `diff -rq compilati/` fra repo e
  `/home/claude/dati`: uguali.
- `compilati/*.json`: 671 compilazioni; M1 da k = 5 a 32, M2 da k = 11 a 40; ogni variante ha almeno un k provato
  sotto il primo che sta (regola "k - 1" del piano rispettata). Intero M1 k = 12: VCPL 3.954. Intero e intero-F2 a
  M1 k = 14: 45.566 contro 45.401 istruzioni (−0,4%), VCPL 4.095 contro 3.383 (−17,4%). S' M1 k = 11 VCPL 3.907,
  S'-F2 3.889, F-provato F2 3.819. Tutti uguali al testo.
- Soglia (`conto.json` `soglia_1_15`): rifatta a mano, 24 × 3.383 / (1,15 × 19) = 3.715,9 per F-provato F2 M1 k = 11
  e 26 × 3.383 / 21,85 = 4.025,5 per F-tutto F2 M1 k = 10. Uguale.
- `confronti/*.json`: 121 confronti, `primo_diverso` = null in tutti; intero-F2 da K = 0, gli altri da K = 89.
- `varianti-riassunto.json`: bit per ciclo della tabella (1.235, 1.717, 2.583, 10.236, 10.860) uguali; C8 non rompe
  niente in nessuna regione; lascia-uno-fuori F-provato 47 (C3: 40 `tlb_pmp`, 7 `pma`) + 1 (C4 `tlb_pmp`) = 48;
  F-tutto rotture in 7 carichi su 11; B1 in 10 su 11; B da solo rompe 1.610 in B1-provato.
- **Ricontato in modo indipendente** (script mio `/tmp/ck.py`, legge solo `tracce/*.json`, `A.ist.json`, `A.fnx` e
  `risveglio.json`, senza `ko_fine.py`): costanti nuove F-provato **360**, F-tutto **1.059**; lascia-uno-fuori
  F-provato `{C3: 47, C4: 1, altri 0}`, F-tutto `{C1: 178, C2: 5, C3: 330, C4: 1, C5: 71, C6: 1, C7: 54, altri 0}`.
  Uguali a quelli salvati. Le 5 istanze svegliate da un solo carico (senza C8) sono le stesse del testo.
- `ko-k.json`: 360 costanti a K = 89 e a K = 2.600 su 8 carichi. Con K più alto l'insieme delle costanti può solo
  crescere, e con più carichi solo calare: 360 (10 carichi, K = 89) ⊆ insieme a K = 2.600 con 10 carichi ⊆ 360 (8
  carichi, K = 2.600), quindi è lo stesso insieme. La frase "la stessa variante e lo stesso 1,119" regge.
- Regole del piano: verdetto deciso su F-provato contro l'intero con la stessa pulizia (1,119, fascia 1,06-1,15
  "piccolo"): giusto. Vale F2 perché intero-F2 è compilato: giusto. F-tutto e B1 scritti come tetto: giusto. Quante
  istruzioni mancano e strade scritte: sì. Conteggi dei giri di revisione 13-18 (r. 129-143) uguali ai rapporti.
- Etichette delle strade: strada 1 (numeri di costanti MISURATI, guadagno con K alto STIMATO), strada 2 (punto
  d'arrivo STIMATO, ed è scritto che sta sotto 1,15 e serve soprattutto a provare le costanti), strada 3 ("non
  stimata qui", con il 17% misurato come esempio di quanto cambia il VCPL): etichette giuste.

## Rilievi provati

### BASSO 1. Strada 4: "il test del risveglio ha già misurato che il ritorno all'intero a ogni rottura brucia il guadagno" vale per S, non per B1

Riga 77-79: B1 "servirebbe un ritorno indietro, e il test del risveglio ha già misurato che il ritorno all'intero a
ogni rottura brucia il guadagno (0,85-0,99, `RISULTATI-RISVEGLIO.md` r. 63-70)".

Prova: la tabella citata (`RISULTATI-RISVEGLIO.md` r. 61-67) è per **S** (guadagno 1,19 senza ritorni) con il
risveglio al salto in RAM (t / N = 0,01-0,14). Per B1 il momento della prima rottura non è salvato: le tracce
contengono solo `[cambia, valore a K]` per valore (`ko_fine.py` r. 87-119, `tracce/A.json` chiavi `carico, N, K,
nodi, registri, secondi, valori`), quindi non è misurato. Controesempio con i numeri: con B1-provato F2 a 1,94 e una
rottura a t / N = 0,5, il ritorno all'intero dà 1 / (0,5 / 1,94 + 0,5) = 1,32; con t / N = 0,1 dà 1 / (0,1 / 1,94 +
0,9) = 1,05. Il risultato dipende da un dato che non c'è. La frase va scritta "misurato per S; per B1 dipende da quando
arriva la rottura, non misurato". Voto BASSO: il testo dice che non è una proposta e il verdetto non cambia. (La cifra
"0,85-0,99" tronca 0,997: trascurabile.)

Nessun altro rilievo provato. Tutti i numeri del file che ho controllato tornano con i dati salvati, con il secondo
conto e con il mio ricalcolo indipendente.

## Esito

0 CRITICI, 0 ALTI, 0 MEDI, 1 BASSO.

**PULITO**
