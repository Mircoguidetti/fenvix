# Revisore esterno: COSTO-CLIENTE.md (24/12/2026)

**Esito: NON PULITO. 0 CRITICO, 3 ALTO, 4 MEDIO, 3 BASSO.**
L'aritmetica è giusta. I problemi sono una fonte letta a metà, la tabella principale e due ipotesi che spostano il 4× senza essere dichiarate.

## Cosa ha verificato / cosa NON ha verificato
- **Rifatti i due programmi** in una copia in `/tmp`: uscite uguali fra loro e a quelle salvate (`diff` vuoto).
- **Terzo calcolo mio** (`/tmp/rev10/ind.py`, ore di attesa contate con le date del calendario, scansione a passi di 0,02): 4,00 / 4,84 / 4,26 sul grande e 2,06 / 2,42 / 2,34 sul medio. Il documento dà 3,98 / 4,82 / 4,26 e 2,06 / 2,41 / 2,32: coincidono entro il passo.
- **Numeri del testo** (§1, §4, §5, §6): confrontati con le uscite, coincidono, tranne quelli nei rilievi. "11-17 volte" rifatto: 11,0-16,7.
- **Fonti del repo:** 15,84, 1,98, 2,856, 108,22, 645 + 1.850 s, 423 e 966 s, GEM 3,20, Vendr 28.000 $: trovate e uguali.
- **Fonti web:** aperte le 9 con un link nel §3, con uno strumento che riassume. AWS, Snyder 2010 e 2013, Crutchfield, Samsung (2-10 ore) e ITQlick dicono quello che il documento riporta. Metrics è arrivata solo come parafrasi, con gli stessi numeri.
- **NON verificato:** il PDF originale di Samsung (DVCon è bloccato per `curl`: 403), quindi l'unità dei 25 $ del rilievo 1; i bandi NIST, esercito USA, C-DAC e USAspending, che nel documento non hanno link; la ricerca su tutti i rami e nel commit `1060073e`.

## Rilievi

### 1. ALTO. "Nessuna fonte pubblica dà il prezzo di una licenza": una fonte già citata dà una cifra
- **Testo:** "nessuna fonte pubblica lo dà" (in cima); Metrics "è l'unico prezzo vero pubblico"; "non si trova" (§3).
- **Prova:** l'articolo Samsung India, citato due volte nel §3, nella sezione V parla di "10-12 different licenses" a "an average cost $25 each". Letto due volte con WebFetch. L'unità non è detta nel testo letto e la tabella 6 dell'articolo non si vede.
- **Quanto conta** (chip grande, 8 ore, simulatore a pagamento):

| Se 25 $ è | Licenza | Soglia |
| --- | --- | --- |
| all'ora | 25 $/h | **2,84×** |
| per corsa da 4 ore | 6,25 $/h | 3,68× |
| per corsa da 24 ore | 1,04 $/h | 4,60×, dentro l'intervallo |

- In due letture su tre la soglia esce da 4,3-4,8×. La soglia contro Verilator non cambia.
- **Correzione:** aggiungere la riga con "unità non detta", togliere "nessuna fonte" e "unico", mettere i tre casi nel §6, leggere la tabella 6 sul PDF originale.

### 2. ALTO. La tabella principale mostra solo il caso favorevole, e a 4× chi paga la licenza ci perde in media
- **Testo:** §1, "Con noi" a 4×: grande da 219-236 a 153-157 $.
- **Prova** (`customer_cost.txt`): `paid, low license, speed 4: ... average 125 -> 145 $ (-16 %)`; `paid, high license, speed 4: ... average 142 -> 149 $ (-5 %)`. Contro Verilator: `average 145 -> 144 $ (0 %)`.
- Alle 9 la licenza bassa risparmia il 30%, sotto il terzo chiesto. Quindi a 4× **nessuna delle due condizioni** del §2 vale con la licenza bassa, e con quella alta manca la seconda.
- Il §1 non lo dice. È lo stesso difetto che il §4 rimprovera al 2,45×: far vedere il lancio alle 9 e non la media.
- **Correzione:** aggiungere al §1 la colonna "in media sulle ore di lancio" e la frase: "a 4× chi usa Verilator in media va in pari; chi paga un simulatore spende dal 5 al 16% in più, gli servono 4,3-4,8×".

### 3. ALTO. Il costo dell'ingegnere sposta il 4× a 6,3× e non è nel §6 né nel §7
- **Testo:** 108,22 $/h, nessuna sensibilità; §7: "Solo questi fatti possono cambiare il 4×".
- **Prova:** `PREZZI.md` §3.1 dice che 108,22 viene dall'annuncio di una startup per ingegneri senior e che con lo stipendio medio Payscale il costo è 42,34 $/h. Con 42,34 il mio calcolo dà:
  - soglia sul grande **6,32×** invece di 3,98×;
  - a 4×, lancio alle 9: 108 -> 108 $, risparmio zero;
  - a 4×, in media: 71 -> 105 $, il cliente spende il 48% in più.
- Il chip medio regge: da 2,06× a 2,22×.
- **Correzione:** riga nel §6, voce nel §7, e nel §1 "vale per ingegneri senior".

### 4. MEDIO. Il 4× vale per un test di 5-8 ore, vicino al punto più favorevole
- **Prova** (soglia contro Verilator, 8 FPGA, mio calcolo): 2 h 5,96; 3 h 4,70; 4 h 4,26; 5 h 4,02; 6 h 3,88; **7 h 3,80**; 8 h 4,00; 9 h 4,38; 10 h 4,76; 12 h 5,46; 24 h 9,20.
- La "Proposta per la condizione di lancio" dice "sul chip grande" senza la durata. Il §6 dà 4, 10 e 24 ore, ma non dice che 8 ore è quasi il minimo.
- **Correzione:** scrivere "test da 8 ore, una corsa per compilazione" nella proposta e la curva nel §6.

### 5. MEDIO. Il §7 è sbagliato in due sensi
- **Mancano** fatti che spostano la soglia: durata del test (rilievo 4), costo dell'ingegnere (rilievo 3), corse per compilazione (con 3 corse, come nel test di riferimento del piano, 3,68×).
- **C'è di troppo** il preventivo di una licenza: contro Verilator la licenza è 0 (`TODAY['Verilator'] = (CPU, 0, VER)`), quindi sposta 4,3-4,8× e non il 4×.
- **Correzione:** aggiungere i tre fatti e dire quale soglia sposta la licenza.

### 6. MEDIO. Samsung dà anche 24 ore, e le 4 ore sono di un SoC grande
- **Prova:** la sezione V dello stesso articolo dice "average 6000 test cases each running with an average of 24hrs", ridotte a 12. Il documento cita solo "about 4hours" (sezione VIII).
- Le 4 ore vengono da un SoC con più di 6.000 test e sono usate per il chip "medio, 1 FPGA", dove la soglia è 2,1×. Sul grande, 4 ore danno 4,25× e 24 ore 9,18×.
- **Correzione:** riportare tutti e due i dati e dire che le 4 ore non sono di un chip da una FPGA.

### 7. MEDIO. Compilazione corta e velocità del motore vengono da due compilazioni diverse
- **Prova:** `lr10-program/RISULTATI.md` §4: i 1.850 s sono di una corsa "con un solo seme" che dà 2.862 cicli, "non è un numero di velocità e non sostituisce i 2.556", ottenuti "con 6 tentativi per FPGA" e senza la memoria.
- Se i tentativi in più si fanno in fila la soglia sale: 2 tentativi 4,44×, 6 tentativi 8,48× (limite alto: in parallelo costa meno, quanto non è misurato).
- **Correzione:** dichiararlo nel §2 accanto a "MISURATO" e legarlo alla voce 3 del §7.

### 8. BASSO. Chip piccolo: mancano i 3 minuti di compilazione di oggi
- **Prova:** "circa 5 $" e "circa 10 minuti" vengono da 4,57-4,92 $, senza compilazione. Con i 180 s del §2: 6,06-6,42 $ e 13 minuti. Le altre righe la contano. La conclusione resta.
- **Correzione:** "circa 6 $, circa 13 minuti".

### 9. BASSO. §6: la riga della licenza da 14 $/h ha un'altra partenza
- **Prova:** il titolo dice "partenza 3,98× (contro Verilator)", ma 3,22× è contro il simulatore a pagamento, che parte da 4,26×.
- **Correzione:** scriverlo nella riga.

### 10. BASSO. Bandi pubblici senza link
- **Prova:** la riga NIST, esercito USA, C-DAC e USAspending è segnata "nuovo" e non ha indirizzi: chi rilegge non può controllarla.
- **Correzione:** aggiungere i link.

## Risponde onestamente alla domanda?
**In parte.** Contro Verilator, a 23 $/h, test da 8 ore e ingegnere senior, il 4× è calcolato bene. Ma a 4× il cliente in media va in pari, non risparmia. Per chi paga la licenza il §1 lascia credere a un risparmio che in media non c'è. "Questo è il documento che vale" regge solo dopo i rilievi 1, 2 e 3.
