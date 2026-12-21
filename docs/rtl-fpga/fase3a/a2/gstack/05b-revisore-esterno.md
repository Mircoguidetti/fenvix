# Revisore esterno, piano A2 v5 (21/12/2026)

Revisore indipendente (altra istanza di Claude). Ho ricevuto solo i file e le domande. Non ho letto la cartella `gstack/`.
Programmi e prove in `/tmp/a2-est5/` (`verdetto.py`, `controesempio.py`, `falso.py`, `cont.txt`).
Non ho fatto commit né push, e non ho cambiato altri file.

**Esito: NON PULITO.** Rilievi: 1 ALTO, 0 MEDI, 4 BASSI.

## Rilievi

### R1 — ALTO: la regola del verdetto si può leggere in due modi, e le due letture danno verdetti opposti

Sez. 3: "Per oggi (a) con l'ordine di oggi e (b) con il seme 1 sono la stessa divisione, e il suo rumore è quello di (a)".
Questa frase si legge in due modi:
- **L1:** oggi (b) = {compilazione comune a0, seme 2, seme 3}, cioè 3 punti (come il conto delle 22 compilazioni);
- **L2:** il seme 1 porta con sé il rumore di (a), quindi oggi (b) = {a0, a1, a2, seme 2, seme 3}, cioè 5 punti
  (è il senso letterale di "il suo rumore è quello di (a)").

Ho costruito un controesempio con numeri fisici. Il margine è 250 × (35,96 − t_x) / VCPL, come in `otto.py`:
- in (a) t_x è lo stesso e cambia solo il VCPL;
- il rumore è circa 5 %, come i 5.058-5.314 del giro 2;
- con A2 il VCPL sale del 4-6 % e il t_x pesante scende.

Numeri: `python3 /tmp/a2-est5/controesempio.py`

```
oggi (a)      [(1.0212, 1.3002), (0.9804, 1.2482), (0.9982, 1.2709)]   t_x 8,0/14,0; VCPL 5376 5600 5500
oggi semi 2-3 [(1.0933, 1.3552), (1.0594, 1.3283)]                     t_x 7,5/13,0 V 5250; 7,8/13,5 V 5300
A2 (a)        [(1.1143, 1.2929), (1.1044, 1.2814), (1.0947, 1.2702)]   t_x 7,0/11,0; VCPL 5600 5650 5700
A2 (b)        [(1.0364, 1.2186), (1.0192, 1.1983), (1.0277, 1.2084)]   t_x 7,2/11,5; VCPL 5900 6000 5950
L1: ('meglio', 'peggio', False)   -> si va al piano B
L2: ('meglio', 'uguale', True)    -> A2 tiene
```

Perché succede:
- in L1 oggi sceglie (b), perché il suo minimo 1,0212 è più alto di 0,9804, e il campo leggero è [1,3002; 1,3552];
- in L2 il minimo di (b) è uguale a quello di (a), cioè 0,9804, quindi decide il massimo (1,0933 > 1,0212) e oggi
  sceglie di nuovo (b). Ma ora il campo leggero è [1,2482; 1,3552];
- il campo leggero di A2 è [1,2702; 1,2929]: con L1 sta tutto sotto (peggio), con L2 tocca (uguale).

Con gli stessi numeri a k 80 e k 96, il verdetto finale cambia.
**Correzione:** scrivere esattamente quali punti formano (b) di oggi, per esempio "(b) di oggi = a0, seme 2, seme 3".

### R2 — BASSO: il "1 volta su 15 (6,7 %)" non torna con la regola scritta

Ho simulato la regola sotto l'ipotesi nulla (margini pesanti indipendenti e con la stessa legge), con 0,4-1 milione di
prove (`/tmp/a2-est5/verdetto.py`, `/tmp/a2-est5/falso.py`):
- 5,2 % con L1;
- 4,3 % con L2;
- 6,1 % se (b) di oggi non condividesse a0 con (a);
- senza la scelta, 1/C(6,3) = 5 %, e questo è giusto.

Quindi 6,7 % non esce in nessuna lettura. L'errore va nel verso prudente, per questo il voto è basso. Il numero va
corretto, o va scritto il modello da cui viene.

### R3 — BASSO: la precisione del confronto non è scritta

"Si toccano" dipende da quante cifre si usano. `otto.py` stampa i margini con 2 decimali.
Esempio: A2 con minimo 1,0301 e oggi con massimo 1,0299.
- A precisione piena il verdetto è "meglio".
- Con i numeri stampati è 1,03 contro 1,03: i campi si toccano, quindi "uguale".

Va scritto che il confronto si fa sui numeri interi del programma, non su quelli stampati.

### R4 — BASSO: la prova del passo 3 non controlla il valore iniziale dei registri nuovi

- Con lo "stato a caso" e il reset a 0, in nessun seme il valore iniziale (`init`) viene letto.
- Il controllo nodo per nodo, come è scritto, guarda le operazioni, il `concat` dei next e gli `extract`. Non guarda
  l'`init`.
- Quindi un `impacchetta.py` con l'`init` sbagliato (per esempio 0xFFFF invece di 0) passa la prova.
- Sul VCPL e sulle parole non cambia niente. Ma sez. 2 promette che i valori iniziali sono messi "al loro bit".

Basta aggiungere al controllo nodo per nodo l'uguaglianza bit per bit degli `init`. Lo stesso vale per l'ordine delle
`memw`: con lo stato a caso è raro che due scritture vadano allo stesso indirizzo nello stesso ciclo.

### R5 — BASSO: due frasi del piano non tornano con i dati

1. **"I prototipi ne avevano 142, perché usavano il numero nel nome."**
   - Se si raggruppa per indice del nome, `sbus` dà 13 gruppi e `mbus` 128, cioè 141, non 142.
   - Con l'elenco dei soli contatori da 1 bit, invece, i registri sono 12 + 128 = 140, e questo è giusto.
   - Conto in `/tmp/a2-est5/cont.txt`: indici 0-193 in `sbus` e 0-2047 in `mbus`, senza buchi; `count` vale 0;
     solo `count_64` e `count_65` sono da 4 bit.
   - La spiegazione del 142 non si può controllare: i prototipi non sono salvati.
2. **I tempi "9-15 min senza spostamento (545-923 s)" e "20-22 min con lo spostamento (1.229-1.331 s)".**
   I due numeri non misurano la stessa cosa. Nei file della fase 2:
   - `t8-64core-k96-senza-sposta.txt`: senza spostamento, 1.151 s in tutto (anticipa 45, dividi 557, compila 548);
   - `t8-64core-k80-sposta.txt`: con lo spostamento, 1.229 s, di cui dividi 583 s;
   - `t8-64core-k96-cpp.txt`: con lo spostamento, 1.152,1 s.

   Quindi la differenza viene quasi tutta dalla divisione, non dallo spostamento. Il totale di 5-7 h resta credibile
   se la divisione si riusa: circa 22 × 800-1.000 s + 6 × 375 s ≈ 6 h. È una stima mia, non misurata.

## Confermati (controllati nel codice o con un conto)

- **La regola, letta con L1 (o con L2), dà un solo esito per ogni insieme di numeri.** La scelta fra (a) e (b) ha
  due regole per i pari e alla fine prende (a). Il confronto è a tre esiti, e il verdetto è un "e" su k 80 e k 96.
  L'unico punto che lascia due esiti è R1 (più R3 sui decimali).
- **Il clock non cambia il verdetto:** il margine è f × (periodo − t_x) / VCPL (`otto.py` r. 160-166), con t_x in ns
  che non dipende da f. Quindi f si semplifica in ogni confronto.
- **Oggi (a) con l'ordine di oggi è la stessa compilazione di oggi (b) con il seme 1:**
  - `dividi_fpga` ha `seme=1` di serie (`dividi_fpga.py` r. 58);
  - `compila_fpga` senza divisione usa proprio quella (r. 180);
  - con `fissa` lo stesso `blocco` dà gli stessi `ops` e `letti` (r. 186-242);
  - KaHyPar si ripete uguale: km1 113539 e le operazioni per FPGA uguali nelle corse k 80 e k 96 della fase 2.
- **Lo spostamento non cambia la matrice:**
  - `scambi` e `coppie` vengono da `caselle`, fatte prima dello spostamento;
  - `sposta_piu_lente` ricompila con gli stessi `W` ed `esporta` (`compila_fpga.py` r. 120-141 e 228-288);
  - `vcpl_prima` c'è (`sposta.py` r. 134). Esempio: k 80 `spostate [(3, 6084, 6084, False)]`.
- **`concat` mette il primo argomento nei bit alti** (`ops.py` r. 73; modo generato in `interprete.py`). Quindi
  "il bit 15 per primo" è giusto.
- **Con i semi s = 0..19, s mod 16 copre tutti i posti 0-15.**
- **Il caso a mano** (indici 0-3 e 5-17 da 1 bit, indice 4 da 4 bit) dà 17 contatori da 1 bit, cioè un registro da
  16 bit e uno da 1 bit.
- **B2:**
  - in `mbus`, 1.024 `mux` hanno come dati la coppia `count_{2k}` / `count_{2k+1}`;
  - in `sbus`, 64 `mux` hanno coppie a distanza 64, per esempio (129, 193) e (128, 192).
- **Il mutante "due bit scambiati nel `concat`"** si vede anche nella simulazione quando i due contatori hanno la
  stessa abilitazione. Il mutante "extract sbagliato in una foglia" si vede solo nel controllo nodo per nodo, e il
  piano lo dice. Il controllo nodo per nodo, come è scritto (ogni lettura di c → `extract` del bit di c; ogni posto
  del `concat` → next vecchio di c), prende tutti e due i mutanti, se la corrispondenza c → (registro, bit) viene
  dalla regola dei nomi e non dall'uscita di `impacchetta.py`.
- **Le 24 compilazioni meno 2 uguali danno 22; le 6 divisioni di KaHyPar si riusano** (`compila_fpga` accetta una
  `DivisioneFpga` già fatta, r. 182-188).

## Aperti (non provati come errori)

1. **L'ordine dei registri potrebbe non creare rumore.** Il giro 2 ha visto che il VCPL dipende da "nomi o
   posizioni". Il piano, per oggi (a), cambia solo l'ordine; per A2 cambia ordine e nomi.
   - Se l'ordine da solo non cambia il VCPL, il campo di oggi (a) è un punto solo e quello di A2 (a) no: le due
     parti non sono trattate allo stesso modo.
   - Non l'ho provato: servono due compilazioni da 15-20 min.
   - Proposta: cambiare i nomi anche per oggi, oppure controllare prima che l'ordine da solo cambi il VCPL.
2. **"Si confrontano tutti i registri".** `Interprete.stato()` salta i registri `interno`, e nel 64 core sono 964
   (`grep -c '^reg .* interno$'`). `uguali.py` deve confrontare `R` direttamente, non `stato()`. Non è un errore del
   piano, che dice "tutti", ma è facile sbagliarlo quando si scrive il codice.
3. **Il controllo nodo per nodo non nomina i next dei registri che non sono contatori, le `memw` e le uscite.** La
   simulazione li copre, tranne l'ordine delle `memw` (vedi R4).
