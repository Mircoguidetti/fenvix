# Rilettura di COSTO-CLIENTE.md dopo il primo giro (24/12/2026)

**Esito: NON PULITO. 0 CRITICO, 1 ALTO, 0 MEDIO, 2 BASSO.**
Le correzioni del primo giro sono fatte e i conti tornano. L'ALTO riguarda la riga del chip piccolo: c'era già nel testo di prima e i primi due revisori non l'avevano visto. Il 4× sul chip grande non cambia.

## Cosa ha verificato / cosa NON ha verificato
- **Programmi:** rifatti in `/tmp/rev11`. Uscite uguali fra loro e ai due file salvati (`diff` vuoto).
- **Terzo calcolo mio** (ore di attesa contate minuto per minuto con le date): grande 3,98 / 4,82 / 4,25; medio 2,06 / 2,40 / 2,33; uguali a meno di 0,01. Rifatti anche le spese a 4× e 2,45×, le attese, i prezzi 11 e 35 $/h, l'ingegnere a 42,34 $/h, le tre corse, le notti, le 100 licenze, "11-17 volte" (11,0-16,7).
- **Finestre** (ogni 3 minuti, da 1 a 24 ore): a 4× contro Verilator la regola vale da 5,15 a 8,0 ore e la media non perde da 1,35 a 8,0. Il testo ("circa 5-8", "da 2 a 5 non perde", "sopra le 8 perde") è giusto. A 5× contro il simulatore a pagamento la regola vale da 3,95 a 8,3 ore: copre la finestra dichiarata.
- **Testo:** i numeri di §1, §2, §4, §5 e §6 confrontati con le uscite: coincidono.
- **Web, con lo strumento che riassume:** Samsung (25 $, 100 licenze, 4 e 24 ore, 12 ore, 1,5 M$), Metrics (0,04 $, 30-40%), NIST, esercito USA, C-DAC (pacco da 250, prezzi in bianco): dicono quello che il documento riporta.
- **NON verificato:** i PDF originali; in questo giro non ho riaperto AWS, Snyder, ITQlick, Crutchfield, Mentor, l'altro articolo Samsung e USAspending.

## Rilievi

### 1. ALTO. Chip piccolo: "la nostra compilazione dura più del test" è smentito dalle misure del repository
- **Testo:** §1, riga "Piccolo, un blocco, test da 10 minuti": spesa "circa 6 $, poi di più"; attesa "poi di più: la nostra compilazione dura più del test". Seconda tabella: "non si vende".
- **Da dove viene:** dai 2.495 s di lr10, un chip molto più grande. Il §2 dichiara questa scelta solo per il chip medio.
- **Prova, MISURATO nel repo:**

| Chip | Conversione | Compilazione | Totale |
| --- | --- | --- | --- |
| Rocket piccolo | 9,6 s (`idee-fable/RISULTATI-LAVORO-COMUNE.md:41`) | 98,2 s (`lab/rtl-fpga/fase2/risultati/m-gen.txt`) | circa 108 s |
| Rocket grande, 1 core | 14,7 s (`lab/rtl-fpga/fase1/risultati/rocket-grande-programma.txt`) | 129,3 s (stesso `m-gen.txt`) | circa 144 s |

- Sono circa 2 minuti, non più di 10. Rifatto il conto con le funzioni di `customer_cost.py`, alla stessa velocità di 4×:

| Compilazione | FPGA | Oggi, poi con noi (a pagamento) | Attesa | Velocità per un terzo in meno |
| --- | --- | --- | --- | --- |
| 108 s | 1 | 6,06-6,42 $, poi 2,24-2,33 $ | 13, poi 4,3 minuti | 1,7× |
| 144 s | 1 | 6,06-6,42 $, poi 2,54-2,63 $ | 13, poi 4,9 minuti | 1,9× |
| 144 s | 8 | 6,06-6,42 $, poi 3,95-4,04 $ | 13, poi 4,9 minuti | 3,7-3,9× |
| 2.495 s (lr10) | 1 | 6,06-6,42 $, poi 22 $ | 13, poi 44 minuti | mai |

- Contro Verilator, con una sua compilazione di 60 s (ipotesi mia), con 1 FPGA servono 1,9-2,2×. Il pareggio a 4× arriva con 398-601 s di compilazione, secondo licenza e FPGA.
- **Quanto conta:** la riga cambia segno, e "non si vende" resta senza prova in un documento che si dichiara definitivo. **Non prova che il piccolo si venda:** la nostra velocità lì non è misurata su FPGA, le compilazioni sono del compilatore di fase 2 (un motore di prova, non la v4), e il banco pesa di più. Il risparmio è di circa 4 $ a test.
- **Correzione:** nella prima tabella "circa 6 $, poi 2-4 $ se a 4×; 13 minuti, poi circa 5, con la compilazione di un Rocket a 1 core (MISURATO, fase 2)". Nella seconda, al posto di "non si vende", "1,7-2,2× con 1 FPGA, STIMATO; velocità nostra non misurata". Aggiungere il caso ai due programmi. Se si vuole tenere "non si vende", serve un altro motivo con la sua prova. `PIANO-v4.md` §2 riga 69 ha la stessa frase: segnalarlo a Mirco.

### 2. BASSO. §7: "solo questi fatti" lascia fuori i listini AWS e la regione
- **Prova:** con la F2 a 19,80 $/h (Francoforte, `lab/rtl-fpga/dati/prezzi.csv:9`) e la CPU ferma la soglia passa da 3,98× a 4,25×; con la CPU a 3,60 $/h (ipotesi mia) a 4,06×. Con la CPU a 2 $/h (ipotesi mia) 4,21×.
- **Correzione:** nel §7 aggiungere "i listini AWS, o una regione diversa dalla Virginia"; nel §6 la riga "F2 a Francoforte, 19,80 $/h: 4,25×".

### 3. BASSO. "11-17 volte" non esce da nessun programma salvato
- **Prova:** il §5 cita `uvm55.py`, ma `uvm55.txt` non ha quel caso (ha solo i pacchetti a 4 volte e gli obiettivi 2,45× e 5,5×). Il numero è giusto: rifatto, 11,0 senza viaggi e 16,7 con 2,5 µs.
- **Correzione:** stamparlo in `customer_cost.py` e `.awk`, e citare quelli.

## Rilievi del primo giro
| Rilievo | Esito |
| --- | --- |
| 09 A1, M1; 10 n. 2 (media, due condizioni) | corretti: colonna della media, 5× separato, "solo quando conviene" |
| 09 A2, M3; 10 n. 4, 6 (durate, 24 e 12 ore, regressioni) | corretti |
| 09 M2; 10 n. 3, 5 (ingegnere, corse, regola, licenza) | corretti; resta il BASSO 2 |
| 09 M4; 10 n. 1 (25 $) | corretti: riga nel §3, casi nel §6 |
| 09 M5 (banco pesante) | corretto nel §1 e nel §5 |
| 09 B1 (arrotondamenti) | due decimali qui; `TABELLA-DI-MARCIA.md` lasciata com'è, motivo nel §9: accettabile |
| 09 B2 (23 $/h fisso) | corretto nel §2 |
| 10 n. 7 (tentativi di compilazione) | dichiarato nel §2 e nel §7 |
| 10 n. 8, 9, 10 | corretti: 6 $ e 13 minuti, partenza 4,26-4,82×, link dei bandi. USAspending resta senza link, ma il testo dice che non si legge |

I conteggi del §9 (0/2/5/2 e 0/3/4/3) sono giusti.

**Nota per il commit:** in stage c'è ancora la versione di prima delle correzioni (`git status`: `AM`), e i rapporti 09 e 10 non sono aggiunti. Rifare `git add` prima del commit.
