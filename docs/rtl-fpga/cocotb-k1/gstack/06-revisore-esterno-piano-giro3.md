# K1, piano: revisore esterno, giro 3 (23/12/2026)

Rivisto: `docs/rtl-fpga/cocotb-k1/PIANO.md` (righe citate come r. N), comprese le controprove. Senza skill. Prove mie in
`/tmp/rev-k1-piano3-esterno/`: `giudizi.py` (i giudizi come nel piano, con gli esiti veri del giro 1) e 6 corse da 3.000 cicli.

## Esito: PULITO. 0 CRITICI, 0 ALTI, 3 MEDI, 1 BASSO

**Oggi, a 6db27969:** le prove Q1-Q14 danno una risposta vera. Non ho trovato una prova che passa con un guscio rotto né una che
fallisce con un guscio sano. I rilievi sono tutti nelle controprove e nella regola dei Vcycle per gli altri commit.

## Rilievi
### MEDIO 1. Le controprove non vedono un giudizio che dimentica un valore
R. 101-102: danno al giudizio "degli esiti sbagliati". Ma C1 e C4 cambiano la riga dei Vcycle, C5 cambia i nomi dei test, e C2
guarda se l'impronta cambia, non se il giudizio la controlla (r. 107).
- **Controesempio** (`giudizi.py`, punto 1): un giudizio di Q2 che non guarda `altre`. La prova vera passa; C1, C4 e C5 dicono
  "non torna", quindi controprove a posto. Poi gli do `altre` = 0000000000000000: risponde **"torna"**.
- C3 ha lo stesso buco: mette a 0 tutte e 5 le `mem_la_*` insieme, quindi un giudizio che ne guarda una sola passa.
- **Rimedio, senza corse in più:** per ogni prova e per ogni valore atteso, gli esiti giusti con **quel solo valore**
  cambiato (cicli, accessi, scritture, testo, fine, impronta, `tutto`, `altre`, Vcycle, ognuna delle 5 `mem_la_*`, vecchie e nuove
  di Q14, i due test di Q13 uno alla volta). Ogni volta il giudizio deve dire "non torna".

### MEDIO 2. Se G3 cambia il numero di Vcycle, un guscio sano fallisce in Q5, Q13 e C4
R. 41-43: G3 "può cambiare" il numero; agli altri commit Q2 "almeno 621.533", Q5 "uno in più di Q2", Q13 "il doppio".
- **Prova con corse:** guscio generato, con in più il conto delle anteprime di G3 ("fotografia, `vcycle`, ripristino",
  `PIANO-v4.md` r. 627), una a ogni cambio di ingressi o di stato. Lo stato non cambia: `tutto` e accessi uguali al guscio sano.

| 3.000 cicli per test | `porte` | `avvio_alto` | due test in fila |
| --- | --- | --- | --- |
| guscio di oggi | 3.000 | 3.001 (+1) | 6.000 (il doppio) |
| guscio con le anteprime contate | 6.969 | **6.971 (+2)** | **13.939 (il doppio + 1)** |

- **C4:** con Q2 sopra 621.533, "un Vcycle in meno" resta "almeno 621.533": Q2 passa, la controprova risulta passata e lo script
  esce con 1. Per Q3, Q4, Q6, Q10, Q11 e Q14 a un altro commit il piano non dà nessuna regola.
- **Non provato:** che G3 metterà le anteprime in quel conto (G3 non esiste). Se non lo fa, i numeri di oggi restano giusti.
- **Rimedio:** chiedere al thread UVM che il numero nel log resti "fronti visti", con le anteprime in un conto a parte. Allora
  621.533, 621.534 e 1.243.066 valgono a ogni commit e "almeno" si toglie. Se il numero cambia, lo script dice "il conto dei
  Vcycle è cambiato, regola da rivedere", non "il guscio è sbagliato".

### MEDIO 3. Dopo G3, C3 dà un falso errore con un guscio sano
R. 108: "gli esiti di oggi, con le `mem_la_*` a 0, giudicati come se il guscio dicesse di darle: Q11 deve fallire".
- Dopo G3 `SENZA` è vuota (r. 44) e la corsa dà le `mem_la_*` giuste. Se C3 usa gli esiti della corsa, Q11 passa (`giudizi.py`,
  punto 4) e per r. 101-102 lo script esce con 1. Succede proprio nel rilancio per cui K1 è fatto.
- **Rimedio:** C3 mette lei le impronte di "sempre 0" al posto di quelle lette, a ogni commit, un'uscita alla volta (vedi MEDIO 1).

### BASSO 1. Q5b e Q7 non dicono quale numero di Vcycle vogliono, quindi C1 e C4 possono dare un falso errore già oggi
R. 69: Q5b "deve fallire, e solo per il numero di Vcycle". R. 106 e 109: C1 e C4 valgono per "ogni prova sul guscio".
- **Prova** (`giudizi.py`, punto 2): con gli esiti del chip al posto dei suoi (valori giusti, nessuna riga dei Vcycle) Q5b
  risponde "torna"; con un Vcycle in meno, 621.532, anche. Le due controprove passano e lo script esce con 1 con tutto sano.
- Anche Q7 scrive la riga (1.000.001 Vcycle, corsa `ritardo-porte-1` del giro 1), ma in tabella il numero non c'è: C4 su Q7 non
  può fallire. È BASSO perché si vede alla prima corsa e non può dare un falso sì.
- **Rimedio:** Q5b vuole la riga con 621.533 esatto, Q7 con 1.000.001.

## Controllato e giusto
- Q1-Q5, Q5b, Q7, Q8, Q11: corse del giro 1 rilette, valori uguali al piano. Q9: letti `sopra.sv` e il controllo nel guscio.
- Q11 segue `SENZA` uscita per uscita: il MEDIO del giro 2 è corretto. Q14 ha il numero di Vcycle: corretto.
- C5: `giudica` di K0 (`k0.py` r. 100-101) dà errore se i nomi dei test non sono quelli chiesti.

**Non verificato:** il codice di K1 (non esiste); un guscio vero dopo G3 o G4 (non esiste); Q6, Q10, Q12 e Q14 non rifatte da me.
