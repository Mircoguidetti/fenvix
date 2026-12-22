# Revisore esterno, giro 1 sui risultati (22/12/2026)

Letti: `RISULTATI.md`, `PIANO.md`, il codice in `lab/rtl-fpga/quota-scambio/`, ISA v2 e v4, `carica4.py`, A2 (`otto.py` e uscite). Commit `e0b0809c`.
Prove mie in `/tmp/rev-est` (fuori dal repo). Non letti gli altri file di `gstack/`.

**Esito: NON PULITO. 0 critici, 0 alti, 3 medi, 4 bassi.** I periodi della tabella sono giusti: li ho rifatti con un simulatore mio. Sbagliato o incompleto è
quello che il testo ne ricava: quando finisce il lavoro per le altre FPGA, quanto resta perso, quali rimedi restano.

## Rilievi

**1. MEDIO. Alla prima domanda ("entro che punto del periodo?") manca la FPGA che decide.** §2 dà solo le altre 7: 90 % degli `XSEND` entro il 34-47 %.
Misurato sui pickle (`mio.py`), FPGA 3, trasporto lento:

| | 90 % degli `XSEND` | ultimo `XSEND` |
| --- | --- | --- |
| a0 | 4.322 su 4.689 (92 %) | 4.614 (98 %) |
| a1 | 3.156 su 4.935 (64 %) | 3.633 (74 %) |
| a2 | 4.150 su 4.676 (89 %) | 4.536 (97 %) |

Il numero c'è in `risultati/controllo-*.txt`, non nel testo. Va scritto, e va detto che regge solo grazie allo sfasamento: senza, a0 fa 5.959 cicli (`periodo-a0.txt`).

**2. MEDIO. "Resta da 0 a 4,8 %" e "88-106 % recuperato" sono contati contro il calcolo vecchio, più lungo.** Con la divisione nuova, quando lo scambio non pesa,
il periodo è 4.097 / 4.624 / 4.268 (X = 1.700, già in tabella). Con X = 1 ho avuto 4.703 per a1 e 4.156 per a2 (`p96.py`, 6 giri). Contro quei tre numeri, con il trasporto lento (`quota.py`):
- resta perso il **14,4 / 6,7 / 9,6 %**, non 0-4,8 %;
- dello scambio (X = 2.666) si nasconde il **78 / 88 / 85 %**. La quota nascosta è la domanda, il piano §3 la promette, e nei risultati non c'è;
- contro la stessa divisione nuova con consegna gratis il guadagno è 1,22 / 1,33 / 1,28×, non 1,38 / 1,40 / 1,35×. L'avviso "per non gonfiare" c'è, ma senza questo numero.

Per questo "V = 2 sotto 2.700 non vale 7 giorni" non ha il numero che serve a decidere: il tetto di quel guadagno è circa 7-14 %.

**3. MEDIO. Il rimedio 1 ("non mandare le parole che nessuno legge") è già dentro i numeri, non viene dopo.** I lotti di tutti e 6 i casi hanno 17.216 parole, non 20.165 (`tx.py`;
`scambio.py` r. 87 lo scrive, `RISULTATI.md` no). Se le 2.949 non lette partono negli stessi lotti, con gli stessi calendari (`nonletti.py`):

| | a0 | a1 | a2 |
| --- | --- | --- | --- |
| lento | 4.689 → 5.127 | 4.935 → 5.558 | 4.676 → 5.109 |
| veloce | 4.097 → 4.684 | 4.624 → 4.874 | 4.268 → 4.747 |

Quindi serve prima, e i suoi 0,5 g vanno accanto a "1 g in più". Il guadagno che resta è solo sul filo: 29-37 cicli con la formula di `otto.py` e un lotto per coppia, sotto l'1 %.

**4. BASSO. I calendari usano 100 core per FPGA, non 96.** Il toro è 10 × 10 e `entrate()` mette nei 4 posti vuoti 1.000 `XRCV` per FPGA, quasi metà (`vuoti.py`, uguale nei 6 casi). Il testo non lo dice.
Il risultato regge: a0 lento con `XRCV` solo nei 96 core dà 4.718; su un toro 12 × 8 vero dà 4.684; a1 veloce con 96 core dà 4.640 (`p96.py`).

**5. BASSO. "V = 2 è l'unico modo di passare sotto il limite" è falso.** Il limite dipende dalla divisione: con quella di A2 su a0 è 4.236, non 4.480 (`lim.py`). Quindi anche il rimedio 2 può abbassarlo.
Dipende anche da dove stanno le `XRCV`: una in ogni core che legge dà 4.452 (lì la cassetta non basta: 411 su 256). E "4-11 %" è il calo del periodo; in velocità, come nella tabella, è 4,7-12,2 %.

**6. BASSO. Il trasporto è quello di un lotto per coppia, i calendari ne usano fino a 7.** Il piano §5 dice che con più lotti si usa quello più alto. Con i lotti veri `otto.py` dà 1.928 cicli per a0 lento,
non 1.878. Il risultato regge: RTL rifatto con 1.928, 4.689,0 cicli per Vcycle e scambio più lungo 2.508, sotto 2.666.

**7. BASSO. Due frasi da correggere.** "La FPGA 3 sta sempre circa 1.200 cicli avanti" vale solo per a0 e a2 lenti: a1 lento 755-893, trasporto veloce 292-604 (`periodo-a*.txt`).
"Tempo speso contro stima: vedi revisioni": in `RISULTATI.md` la sezione revisioni non c'è.

## Confermati, con prove mie
- **Periodi:** un mio simulatore delle 8 FPGA che si aspettano solo con i lotti (apertura e scadenza di ISA-v4 §5.2) dà esattamente il P dichiarato in tutti e 6 i casi. Con pause di almeno 18 cicli e
  ogni scambio lungo proprio X: al più 12 cicli in più.
- **Dipendenze:** un mio controllo che rilegge il programma FNX-W (letture, stato vecchio, copie, rete, un'istruzione per ciclo, fine entro P) dà 0 errori su 32 calendari: a0, a1, a2 lenti e a0 veloce.
- **RTL:** a0 lento rifatto (con 1.928, rilievo 6): stessi cicli del calendario.
- **Tabella §1:** differenze, percentuali e rapporti rifatti, uguali.
- **Causa:** in a0, con la divisione di A2, i core più carichi hanno 2.850-3.004 istruzioni urgenti e quello mediano 4-18.
- **Fonti:** 890 e 1.878 cicli (3,56 e 7,51 µs a 250 MHz), 20.165 parole, 2.666 parole alla FPGA 1, 336 passi di consegna, 8,2 cicli (`CL.md` r. 100): tornano.
- **Sensibilità:** con gli stessi calendari di a0, a2 e a1 lenti, 200 cicli di scambio in più ne costano circa 210.

## Aperti (non provati, non contano)
- A1 e a2 veloci: il mio controllo delle dipendenze non è stato fatto su questi due; il simulatore e i controlli del lavoro sì.
- Registri, cassetta e parole di programma: letti nelle uscite del lavoro, non ricontati.
- `tutto.sh` da capo e il trasporto vero fra 8 FPGA.
