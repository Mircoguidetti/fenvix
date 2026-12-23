# Revisore esterno, giro 3 sul piano (23/12/2026)

**Esito: NON PULITO. 0 critici / 0 alti / 1 medio / 3 bassi.** Il metodo regge e il confronto è onesto. Un passo (lo scambio X) oggi si ferma con un errore.

| Voto | Rilievo | Prova | Correzione |
| --- | --- | --- | --- |
| MEDIO | `prepara_corta.py` stampa `vcpl 0` e `vcpl_senza_sposta 0`, ma `otto.py --matrice` (§3.6) vuole numeri positivi: X non esce per nessuna divisione nuova o cieca | `otto.py`: `if min(vcpl.values()) <= 0: raise ValueError`. Con la matrice di a1 e `vcpl 0`: "MANCA: vcpl e vcpl_senza_sposta (interi positivi)", uscita 2. Con `vcpl 1`: `TX_NS 3559.7 7509.7`, cioè 890 e 1.877 cicli, i numeri di oggi | stampare `vcpl 1` e `vcpl_senza_sposta 1`, e provarlo |
| BASSO | Regola §4: "Vale solo in parte" viene prima di "Basta cambiare seme" e non chiede né la mediana né i limiti del core v4 | Controesempio: col seme migliore −4 % in tutte e tre contro oggi e cieca, mediana dei semi +1 %. "Vale" no (mediana), "in parte" sì: la riga sui semi non si legge mai | aggiungere a "in parte": nei limiti del core v4 e con la mediana che scende |
| BASSO | Il piano B scatta con "troppe parole", senza un numero, e `dividi_urgenti.py` tiene il giro migliore anche se è peggio di oggi | Chip di prova da 2.528 operazioni (`grafo.py` e `dividi_urgenti.py`, seme 1): urgenti nella FPGA più carica da 114 a 240 (così la riga finale), parole da 155 a 335 (giro 2), e stampa "tenuta". Non dice niente su Rocket | scrivere prima il numero che fa passare al piano B; se nessun giro batte oggi sull'urgente, dirlo e non compilare |
| BASSO | Su a0 si compilano anche le altre due cieche, ma la regola non dice come contano | §3.5 le aggiunge, §4 parla di una cieca sola | scrivere che su a0 la nuova si confronta con la migliore delle tre |

## Controllato, torna
- `prepara_corta.py` con la divisione di oggi su a1: 20.165 parole e le 8 FPGA uguali a quelle di `prepara.py` (registro della corsa, letto).
- `grafo.py`, `dividi_urgenti.py` (nuova e cieca) e `prepara_corta.py` girano dall'inizio alla fine sul chip di prova.
- Su Rocket il grafo dà 34.865 parole per la divisione di oggi, lo stesso numero della fase 2; urgenti nella FPGA 3: 65.323.
- I limiti del core v4 sono controllati: registri, cassetta e programma da `verifica.py`; lotti e tabelle da `carica4.py`.

## Non controllato
`metti_div.py` solo letto, non eseguito. Nessun periodo rifatto. Il risultato di KaHyPar su Rocket non era ancora uscito.
