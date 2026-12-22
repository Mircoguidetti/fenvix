# Revisione tecnica del piano e del codice "quanto scambio si nasconde con V = 1", giro 2 (22/12/2026)

**Esito: NON PULITO.** 0 critici, 2 alti, 2 medi, 6 bassi, tutti con la prova. Nessuna correzione applicata.

La base è buona: il calendario in C++ è uguale al compilatore e la regola con le fasi è giusta. I due alti sono in due punti precisi, da
chiudere prima di scrivere un numero.

- **Skill:** gstack `plan-eng-review`, solo il testo di `SKILL.md`: nessuno script, niente rete, nessuna domanda. Di `sections/review-sections.md` ho visto solo l'indice.
- **Oggetto:** `PIANO.md` (md5 `73dfaf81…`), `lista.cpp` (`c94c74dc…`), `rete.py` (`a849637b…`), `scambio.py` (`3a5c80a5…`), `verifica.py` (`d7e3d281…`), `prepara.py` (`769ce4c8…`).

## Cosa ho verificato / cosa NON ho verificato
- **Provato (MISURATO):** 12 circuiti a caso divisi a caso su 8 FPGA da 4 x 3 core, con i programmi veri del compilatore (legalizza, bilancia, LUT, `pianifica`). Script in
  `/tmp/rev2` (`prova.py`, `guasti.py`, `fasi.py`, `altro.py`, `reg.py`), non nel repo.
- **Solo letto:** `prepara.py`, confrontato con `compila_fpga.py`: stessi passi. Non eseguito.
- **NON verificato:** niente su Rocket, niente su `carica4` e RTL con questi calendari (il codice che li lega non c'è ancora). Quanto pesano i rilievi su Rocket non lo so.

## Cosa funziona
| Controllo | Risultato |
| --- | --- |
| `lista.cpp` contro `calendario.py`, senza scambio | **49.171 nodi su 49.171** allo stesso ciclo; stesso VCPL in 96 FPGA |
| `periodo_fasi` contro il giro di media massima (Karp) | 300 matrici a caso, 0 differenze |
| Coda max(L, L + X + fase(o) − fase(g) − scadenza) | è la regola del §2 girata; lotti ricontrollati a parte in 48 casi: 0 in ritardo |
| `verifica.py` su calendari giusti | 0 falsi allarmi (96 senza scambio, 384 con `XRCV`) |
| `verifica.py` con un nodo spostato a caso | 1.634 sbagliati, **presi tutti**; 251 ancora giusti, nessun falso allarme |

## Rilievi ALTI

### A1. `verifica.py` non controlla i lotti in tempo
`(10/10)` Il piano §4 chiede "lotti in tempo" e "Guasti messi apposta: devono essere presi tutti". `verifica(g, t, P, a=None)` non riceve X, né fasi, né l'altra FPGA: guarda solo
che l'`XRCV` non parta prima della scadenza. **Prova:** 998 `XSEND` spostati apposta oltre il tempo del loro lotto: **presi 0**.
**Effetto:** la regola che decide P la controlla solo `scambio.py`, cioè lo stesso codice che la usa. Oggi lì è giusta (48 casi su 48), ma un errore futuro passerebbe in silenzio.
**Correzione:** in `verifica.py` una funzione sulle 8 FPGA insieme: per ogni parola di `arrivi`, fase(o) + s + L + X ≤ fase(g) + P + primo `XRCV`, con s e `XRCV` riletti dai tempi e non da `leggi`. Guasto: `XSEND` un ciclo oltre.

### A2. Senza `XRCV` lo scambio sparisce e P esce uguale al VCPL
`(10/10)` Il §5 promette il numero per "il core di oggi che manda mentre calcola (livello i, senza costo delle `XRCV`)", e `rete.grafo(None)` serve a quello. Ma in `Scambio.leggi` la
scadenza parte da `-MENO` (10^9) e senza nodi `XRCV` ci resta: ogni lotto risulta sempre in tempo. **Prova** (stesso chip):

| X | P che esce | Ultimo `XSEND` | P giusto con a = 0 |
| --- | --- | --- | --- |
| 900 | 1.272 (= VCPL) | 730 | 1.644 |
| 5.000 | 1.272 (= VCPL) | 730 | 5.744 |

**Effetto:** direbbe "nascosto tutto" con qualunque X. **Correzione:** scadenza 0 per i lotti di un grafo senza `XRCV`, e una prova con X molto grande che deve dare P > VCPL.

## Rilievi MEDI

### M1. Con le fasi, la prova sull'RTL "dopo il primo periodo 0 pause" fallisce anche se P è giusto
`(8/10)` Piano §3 passo 4. Le FPGA partono insieme e arrivano alle loro fasi proprio facendo pause, un passo della catena per periodo. **Prova:** simulazione della regola, 300 matrici a caso, P da
`periodo_fasi`: l'ultimo periodo con una pausa va da 0 a **7** (258 casi su 300 dopo il primo). In più il modello rifiuta un calendario che sta solo grazie alle fasi, se nel documento X è quello intero
(`modello_v4.py`: `fine + self.X <= self.vcpl + x['scadenza']`), e `carica4` ci passa sempre (letto, non provato).
**Correzione:** "0 pause dopo che le fasi si sono messe a posto (almeno F periodi)", con le pause contate per periodo; X del documento piccolo e trasporto vero nel banco. Oppure la prova sull'RTL con il P senza fasi.

### M2. I limiti di registri, cassetta e programma si contano ma non fermano niente
`(9/10)` Piano §4: "se il calendario nuovo non sta, il numero non vale". `verifica.py` torna `conti` a parte e la lista degli errori resta vuota anche oltre 1.792, 256, 256 e 4.096: "vuota = giusto" non è vero. Con `modo='tutti'` nemmeno `entrate`
guarda i 256 posti. **Correzione:** quattro errori in `verifica.py`, e un guasto per ognuno.

## Rilievi BASSI
- **B1. Registri del primo core contati in meno.** Contro `alloca_v2`: 19 core con qualche registro in meno, tutti il core c0, tutti spiegati da costanti e ingressi che nessuno legge lì. Conta solo se c0 è al limite. Aggiungere `P.cost` e `P.ingr`.
- **B2. "Con fasi" può uscire peggio di "senza fasi".** 808 contro 807 e 1.374 contro 1.372: sono due trattative diverse. Un calendario senza fasi vale anche con le fasi: tenere il più piccolo dei due.
- **B3. La spiegazione di `tratta` non è quello che fa.** Dice "a metà fra il minimo di chi manda e il massimo che chi riceve regge"; il codice fa la media fra la scadenza di prima e quella che serve a chi manda. Chi riceve pesa solo perché si tiene il giro migliore. Correggere il testo.
- **B4. Il livello (i) non è il giro 0 di `tratta`.** Al giro 0 P usa il primo `XRCV` vero, non a = 0: è già meglio del livello (i). Calcolarlo a parte o cambiargli nome.
- **B5. Credito e numero di lotti.** Il §4 dice "Q = 4 (il core lo regge)" ma non c'è il conto con le fasi (una differenza di fase si somma ai 4.544 cicli del giro 1). I 9 lotti per coppia valgono senza fermata: con la fermata, nella FPGA che la manda, sono 7.
- **B6. Il §3 passo 5 promette troppo.** Un P uguale al limite dice "è la divisione"; un P sopra il limite **non** prova che è l'ordine. Scriverlo. Il limite però è stretto: rifatto qui su 4 chip, P trattato 1.145 / 1.519 / 1.374 / 1.553 contro limite 1.140 / 1.518 / 1.372 / 1.540.

## I rilievi del giro 1
| Rilievo | Piano | Codice |
| --- | --- | --- |
| gstack A1, esterno M2: limite su tutte le FPGA | chiuso, vedi B6 | **non c'è ancora** (solo `teste` e `jackson`) |
| gstack A2, esterno A1: dove va l'`XRCV` | chiuso | chiuso (`entrate`, `grafo`); il limite è in M2 |
| esterno A2: confronto con il core di oggi | chiuso | il numero del §5 è sbagliato: A2 |
| gstack M1: fasi | chiuso | chiuso; la prova sull'RTL no: M1 |
| gstack M2, esterno M1: quale X | chiuso | **non c'è ancora** |
| gstack M3, esterno B1: coda mai sotto L | chiuso | chiuso; un effetto oltre la fine lo prende `verifica.py` |
| gstack M4, esterno B2: registri con le `XRCV` | chiuso | contati, ma non fermano: M2 |
| esterno M3, gstack B3: host e fermata | chiuso: dichiarati fuori | — |
| esterno M4, gstack B2: trasporto con più lotti | chiuso, vedi B5 | non c'è ancora |
| esterno M5: rifare lo spostamento | chiuso | non c'è ancora |
| gstack B1, esterno B3: numeri che escono | chiuso | non c'è ancora |
| gstack B4, esterno B5: credito | **a metà**: B5 | non c'è |
| gstack B5, esterno B6: Rocket da rifare | chiuso | `prepara.py` si ferma se VCPL o parole per coppia sono diversi da A2 |
| gstack B6, esterno B4: parole perse, 4.096 | chiuso | parole in `prepara.py`; 4.096 contate, non fermano: M2 |

**Aperto:** `prove.py`, citato in `lista.cpp`, non esiste. Mancano anche il limite, il giro con `carica4` e RTL, i guasti e il conto in awk: vanno rivisti quando ci sono.
**Scelte mie, da rivedere:** A1 è alto anche se oggi il calcolo è giusto, perché è il controllo che il piano dichiara e che non c'è.
