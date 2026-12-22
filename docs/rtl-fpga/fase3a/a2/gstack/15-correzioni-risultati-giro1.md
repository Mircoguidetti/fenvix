# A2, risultati: correzioni dopo il giro 1 (22/12/2026)

Giro 1 sui risultati: **PULITO** per tutti e due. `14c-review-risultati.md` (gstack `review`, full,
`--all-specialists`, specialisti in linea) 2 MEDI e 6 BASSI; `14b-revisore-esterno-risultati.md` (revisore esterno)
2 MEDI e 4 BASSI. Tutti e due hanno rifatto il verdetto con un proprio programma: "A2 tiene", campi uguali.

## Cosa ha verificato / cosa NON ha verificato

- **Verificato (eseguito):** la scomposizione del guadagno (t_x di un circuito con il VCPL dell'altro, per ogni
  ordine) con un conto da righe di `a2-ingresso-verdetto.txt`; `impacchetta()` rifatto in memoria sul 64 core dà
  lo stesso sha256 di `a2.fnx` provato da `uguali.py` (`a451a2f9bd10dbab...`); `a2/controllo_verdetto.awk` con i
  controlli d'ingresso ridà la stessa uscita salvata e si ferma con 2 su 5 ingressi sbagliati
  (`a2/prova_controllo.sh`: OK); 250 × (35,958 − 15,019) / 5.763 = 0,908 (t_x raddoppiati).
- **NON verificato:** perché scende il VCPL (proposto a parte); il numero "per caso" con i due k insieme.

## Rilievi e correzioni

| Rilievo | Voto | Correzione |
| --- | --- | --- |
| 14b M1, 14c M2: verdetto e margini detti MISURATO, ma t_x è STIMATO | MEDIO | "VCPL MISURATI, t_x e margini STIMATI" in cima e nel titolo della sez. 1; "0,998-1,03 (con i t_x STIMATI)" |
| 14b M2: a k 96 il "passa" regge sul calo del VCPL, non detto | MEDIO | tabella nuova "Da dove viene il guadagno": solo t_x di A2 → uguale a k 96; solo VCPL → meglio. Scritto anche che il verdetto non dipende dal valore di t_x (prova del 14c), il margine assoluto sì |
| 14c M1, 14b B1: "0,20-0,40" mescola due definizioni | MEDIO | 0,20-0,43 e 0,19-0,53, definizione scritta, caso pesante |
| 14c B1: "il piano non si aspettava" | BASSO | i prototipi l'avevano visto (piano r. 15-16); con (b) il VCPL non scende |
| 14c B2, 14b B3: i casi "k 80 più basso di k 96" sono 3 | BASSO | 3 su 6, con A2 (b) seme 2 |
| 14c B3: "rifatta da capo" non vale per A2 k 96 (b) s2 | BASSO | scritto che ha riusato la divisione salvata da una corsa interrotta, con i controlli |
| 14c B4: 0,9984 scritto 1,00 sulla soglia | BASSO | 0,998 |
| 14c B5: `controllo_verdetto.awk` non controlla l'ingresso; nessuna prova | BASSO | controlli (7 campi, 22 righe attese una volta, VCPL intero positivo, t_x in ns e leggero ≤ pesante) e `a2/prova_controllo.sh`; l'obiettivo 27.810 resta scritto a mano con la sua fonte nel commento |
| 14c B6: percorso di `RISULTATI.md` | BASSO | `lab/rtl-fpga/fase3a/RISULTATI.md` |
| 14b B2: il capo basso di lr10 è più forte dei dati | BASSO | due letture: 0,56 / 0,67 (niente calo del VCPL) o 0,65 / 0,74 |
| 14b B4: data della serie | BASSO | 21/12 22:27 - 22/12 06:15 UTC |
| 14c aperto: il FNX-IR compilato è quello provato? | aperto → chiuso | stesso sha256 (sopra) |
| 14c aperto, 14b aperto: "per caso" con i due k | aperto → scritto | "al più 5,48 %; 0,69 % solo se i k fossero indipendenti, e non lo sono"; numero molto incerto |
| 14b aperto, 14c aperto: perché scende il VCPL | aperto | proposta: una compilazione con solo `sbus` o solo `mbus` impacchettato (gratis, fuori dal piano) |
