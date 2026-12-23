# Codice e risultati, giro 2: gstack `review` completa, tutti gli specialisti (23/12/2026)

**Esito: PULITO. 0 critici, 0 alti, 3 medi, 4 bassi.** Sul commit 5eaf8ced. Istanza di Claude separata e nuova. Riassunto del suo rapporto: voti e prove sono i suoi; la colonna "Dopo" è di chi ha corretto.

| | Rilievo e prova | Dopo |
| --- | --- | --- |
| M1 | "2-3 `fnx4_macchina`" è falso: 78 programmi con 1 FPGA, 135 con 2, 35 con 3, 23 con 4 | corretto nei risultati e nel progetto |
| M2 | spegnendo una FPGA con W fermo e due messaggi in fila, il secondo parte con la testata del primo e un'altra FPGA ancora accesa lo prende per buono: "credito sconosciuto a 2". Senza effetto per chi segue la regola 7 (serve `rst`), c'era da prima | corretto come proposto (il numero della testata viaggia con la raffica); diretta 34, guasto apposta |
| M3 | nessuna prova difende "i crediti per gli altri partono con un anello pieno": un guasto su `giro_cr` scappa | diretta 36, guasto apposta |
| B1 | `niente` a metà di un lotto non è provato | diretta 37, guasto apposta |
| B2 | tre pezzi dell'host senza prova: coda dei crediti che fa il giro, identità e versione, FPGA fuori da `n` che non si ferma | dirette 38, 19 e 27; quattro guasti apposta |
| B3 | "11 rilievi" (13 diversi) e "scritti a parte" (174 corse, non 600) | corretti |
| B4 | registro inutile `e_nuovo` | tolto |

**Correzioni del giro 1:** tutte giuste. **Verificato da lui:** 225 corse sul banco reso più duro (blocchi fino a 4.000 cicli su ogni canale) e 26 con spegnimenti lenti, 0 sbagliate; 30 programmi v4 nuovi; durate rifatte, identiche riga per riga.
**NON verificato da lui:** shell vera, clock, Yosys, liste intere.
