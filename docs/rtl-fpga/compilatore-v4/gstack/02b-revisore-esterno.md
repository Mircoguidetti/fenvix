# Revisore esterno, giro 2: piano del compilatore v4 (23/12/2026)

**Esito: PULITO.** 0 critici, 0 alti, 1 medio, 3 bassi.
Il piano è fattibile e l'ordine dei passi è giusto. Il punto debole è uno: il controllo P5 da solo non basta a dire che un programma è
giusto, e per lr10 (P8) c'è solo P5.

File rivisto: `PIANO-compilatore-v4.md`, md5 `32f1009f…`. Non ho letto gli altri rapporti di questa cartella `gstack/`.

## Cosa ho verificato / cosa NON ho verificato
**Verificato:**
- letti il piano, i contratti ISA v2 e v4 e il codice citato (fase 2, `compila_v2.py`, modello v2, `lista.cpp`, `ridividi.py`, `rete.py`,
  `scambio.py`, `o8.py`, `togli_morti.py`, `pezzi_lr10.py`);
- **numeri ricontrollati sui file, tutti veri:** 31.918 e 2.607; 3.826 e 4.017 (+5 %); 645 e 234 registri (`o8-memorie/risultati/lr10sm`, 12 file a
  k 331, N 4); 275 cicli su 2.570 (FPGA 5: 2.568-2.843); 3.713-4.031 contro 2.666 (`quota-scambio/risultati/rtl-a?-X2666.txt`); 6.196;
  5.001-5.072 contro 4.679-4.696; 324 core; uscita `vivo` alla riga 71 di `FnxRocket.scala`;
- **stima:** le somme tornano (9 + 7,5 = 16,5 g) e anche i 13-14 g; sono giorni STIMATI, i singoli valori non si possono provare;
- **provato: i registri in due parti con F > 1 si possono fare.** Un prototipo con l'allocatore di `compila_v2.py` dà 400 programmi a caso su 400 uguali
  all'interprete sul modello v2 (F 2-4, k 1-4, L 3 e 14, senza rimedi, R e Rn interi);
- le memorie del 64 core stanno in 24 core con N 4: al più 161.964 parole per FPGA contro 786.432 (`risultati/c64/k100-N4-s1.memorie.tsv`).

**Non verificato:** nessuna compilazione di Rocket o lr10 (troppo grandi per i limiti di questa prova), quindi né i VCPL di P7 e P8 né i rimedi dei registri;
la frase "341-350 su 256", perché cita un rapporto che non potevo leggere.

## Rilievi

### 1. MEDIO: P5 può dire "0 errori" su un programma sbagliato, e in P8 è l'unica prova
**Dove:** §4 P5 e P8; §3 punto 9 ("il controllo a parte (P5), che gira a ogni compilazione").
P5 guarda parti, tempi, rete e caselle. Non guarda se il registro letto contiene ancora il valore giusto: se l'allocatore, che è codice nuovo, riusa
un registro troppo presto ma fuori dalla finestra "in volo", nessuna regola della lista è violata.

**Prova** (`/tmp/rv-es2/p5.py`, `p5b.py`): stesso prototipo, con un guasto. L'allocatore dimentica la lettura fatta da `scrivi`, l'`OR` che scrive il padrone.
Su 400 circuiti a caso, **8 programmi danno valori sbagliati senza violare nessuna regola del modello v2**, che controlla parti, letture e scritture in volo, rete, caselle e
copie. Le altre voci di P5 (posto di `LLD`/`LST`, lunghezza, mappa delle parole) questo guasto non le tocca. Esempi (seme, F, k, L): (6, 4, 1, 14), (36, 3, 1, 3), (300, 4, 2, 14).

P2, P3 e P7 eseguono il programma, quindi un guasto così lì si può vedere. P8 no: passa con "sta nei limiti, P5 pulito", e il piano non dice che i programmi di lr10 non vengono eseguiti.
Lo stesso vale per ogni compilazione dopo le prove.

**Correzione:**
- in P8 eseguire ogni FPGA da sola nel modello v2 contro l'interprete del suo pezzo, con le parole `x:` come ingressi a caso, le caselle senza
  destinazioni (e meglio con registri che partono da valori a caso: questo non l'ho provato). Provato sugli 8 programmi sbagliati: **8 presi su 8**, e 0 falsi allarmi sugli stessi 8 senza guasto. Tempo e memoria su lr10 non li ho misurati;
- oppure aggiungere a P5 il controllo che manca: per ogni lettura, il registro contiene il valore che quella lettura vuole;
- se non si fa nessuna delle due, scrivere in "NON verificato" che i programmi di lr10 non sono stati eseguiti.

### 2. BASSO: P5 rifiuta programmi giusti quando si tengono tutte le parole
**Dove:** §4 P5 ("ogni casella … letta da qualcuno", "0 errori, su ogni programma di P2") e P2 ("opzioni a caso").
Con l'opzione che tiene tutte le parole (quella di P1) le parole non lette hanno per forza una casella che nessuno legge.
**Prova** (`/tmp/rv-es2/c.py`): fra 400 programmi giusti fatti così, 26 hanno almeno una parola `x:` mai letta (34 parole).
**Correzione:** la regola "letta da qualcuno" vale solo quando le parole non lette si tolgono.

### 3. BASSO: N = 1 non funziona con le funzioni di O8 usate "da fuori"
**Dove:** §1 (`posti_memoria` da fuori), §3 punto 4 ("N = 1 è la macchina di oggi"), P1, P2 e P7, che usano N 1.
**Prova:** `posti_memoria(96, 12, 8, 1)` dà `KeyError: 1`, perché `PASSO` ha solo 2, 4 e 8 (`o8.py`). In O8 la macchina di oggi si chiama N = 0 e prende un'altra strada (`dividi._memorie`,
`parole_per_core` originale). Si ferma con un errore, non sbaglia in silenzio.
**Correzione:** scrivere che N = 1 usa la strada N = 0 di O8.

### 4. BASSO: la regola di P8 non dice cosa si fa se i due passi costano
**Dove:** §4, "Regola scritta prima di misurare". Dice quando "non costano", ma non cosa succede sopra il 5 %. Nella prima parte lo scambio è a fine Vcycle: conta solo il VCPL, e i due passi non hanno
un vantaggio loro. Senza la conseguenza scritta prima, la scelta si farebbe dopo aver visto i numeri.
**Correzione:** nella prima parte anche la divisione in un passo è un candidato di §3 punto 7 (vince il VCPL più corto). Per la seconda parte, scrivere adesso cosa si decide sopra il 5 %.

## Conto
Critici 0, alti 0, medi 1, bassi 3. **PULITO.**
