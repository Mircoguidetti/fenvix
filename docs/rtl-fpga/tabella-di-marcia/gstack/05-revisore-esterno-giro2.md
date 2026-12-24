# Revisore esterno, giro 2: tabella di marcia (24/12/2026)

**Esito: NON PULITO.** 0 critici, 1 alto, 2 medi, 2 bassi. TM = `TABELLA-DI-MARCIA.md`, P4 = `PIANO-v4.md`.

## Controllato e giusto
- Rilanciati `calendar.py`, `calendar.awk`, `clock55.py`, `clock55.awk`, `uvm55.py`: uscite uguali ai file salvati. `uvm55.awk` dà gli stessi numeri. Date, clock e tabella UVM di TM uguali.
- Costi delle fasi uguali a `costi_v4.py`; sintesi 8,43 € e tetto 17,40 € (`costo.py`); Verilator 19,26 €; tetto 3.818 + 75 + 19 = 3.912 €; orari 11:35/13:35 e 12:20/14:20 (`tetto.sh`: 1.055 e 1.100 min).
- **Non controllato:** prezzi AWS di oggi e risposta sulla quota (niente rete). Le durate restano stime.

## Rilievi

**1. ALTO. Una delle due prove per andare live (il banco UVM vero, tappa 7) non ha il lavoro che la rende possibile.**
- TM r. 9: per il live serve "un banco UVM vero". P4 r. 637 ha il lavoro U5, "prove su 2-3 banchi UVM pubblici", 12-20 h. `grep -E "U5\b"` su TM e `works.csv`: nessuna riga (`works.csv` ha solo "UVM U3 U4 U5b").
- Oggi nessuno dei tre banchi pubblici provati passa: "Nel convertitore di N5 passa solo l'adder" (`g0-u0/u5/RICOGNIZIONE.md` r. 33), e l'adder ha il reset asincrono (`g1-g2/RISULTATI.md` r. 903-904), che ferma il generatore del guscio (`genera.py` r. 555).
- Il banco per un chip grande è ancora "da scegliere" (P4 r. 764). TM §7 non lo mette fra le cose non verificate.
- Correzione: aggiungere U5 e la scelta di chip e banco a `works.csv` e a TM §2, prima di D3, con il reset asincrono nel guscio; provarlo sul modello (0 €) prima del sì alla fase 4; scriverlo in §7.

**2. MEDIO. Se AWS dice no alla quota, o non risponde, TM non dice cosa fare.**
- TM r. 14 la chiama la cosa più urgente. `grep -E "Oregon|us-west|Support|ogni 7 giorni"` su TM: 0 righe. La riga "se va male" della tappa 6 parla solo del numero.
- P4 r. 261-271 ha la catena: Oregon, Business Support+ (32,59 €), richiesta ripetuta ogni 7 giorni, sempre con il sì di Mirco.
- Correzione: una riga in §4 con questa catena.

**3. MEDIO. In "Serve Mirco" (§4) mancano tre cose sue.**
- La seconda sintesi se la prima va male (TM r. 22): "Le sintesi le lancia sempre Mirco: anche quella di correzione della v4" (P4 r. 894), 9-20 €.
- I minuti di GitHub Actions per la CI: serve il suo sì (`CLAUDE.md` r. 36, P4 r. 801). TM r. 28 dice "Claude prepara".
- La domanda "5,5× sul motore o anche con UVM", che TM r. 80 lascia a lui: nella tabella non c'è, né c'è una data.
- Correzione: tre righe in §4.

**4. BASSO. TM non dice che oltre 250 MHz non si conta.**
- TM r. 59 chiede "199-263 MHz" se i dati partono alla fine. Un clock sopra 250 conta 250 (P4 r. 471), e lì `clock55.txt` dà 5,2×: in quel caso il 5,5× non c'è.
- Correzione: scriverlo sotto la tabella.

**5. BASSO. I 75 € delle 5 sintesi possono non bastare.**
- TM r. 102: "Già approvata, dentro le 5 da 75 €". P4 r. 486-487: se tutte arrivano al massimo sono circa 92 €, e finiti i 75 € serve un altro sì (r. 482-483).
- Correzione: aggiungerlo alla riga.
