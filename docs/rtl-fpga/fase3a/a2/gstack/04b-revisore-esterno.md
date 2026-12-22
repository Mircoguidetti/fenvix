# A2, piano v4: revisione esterna (revisore indipendente, 21/12/2026)

## Cosa ha verificato / cosa NON ha verificato

- **Verificato con prove eseguite** (file in `/tmp/a2-est4/`, comandi sotto):
  - le regole dei gruppi e degli indici sul FNX-IR vero `/tmp/a2/c64/rocket.fnx`;
  - un prototipo mio della trasformazione (sez. 2), riletto da `fnx.leggi_testo` e confrontato con il circuito di
    prima per 4 cicli su 2 semi;
  - velocità e memoria del modo `tabella`;
  - quanto si muovono i contatori partendo da uno stato a caso;
  - un mutante (un `extract` sul bit sbagliato in una foglia dell'albero), per vedere se la simulazione lo prende;
  - la regola del verdetto: due controesempi con i numeri e una simulazione del caso;
  - il conto dei tempi, con i tempi della fase 2.
- **NON verificato:** la matrice vera (9.792 B), perché non ho rifatto la compilazione; i tempi di KaHyPar
  (345-405 s) e del modo `generato`; le affermazioni su B2 (sez. 5); k 80 oltre ai numeri della fase 2.

## Esito: NON PULITO

1 ALTO, 2 MEDI, 3 BASSI. Nessun CRITICO.

## Confermati (con la prova)

1. **Gruppi e indici sul FNX-IR vero.** Prova: `python3 -I /tmp/a2-est4/idx.py` sui 2.242 registri che contengono
   `tl2axi4/count`. Tutti hanno il nome `<prefisso>/tl2axi4/count` oppure `..._N`, e i bus sono due:
   - `mbus`: 2.048 contatori, indici da 0 a 2.047 completi, tutti da 1 bit;
   - `sbus`: 194 contatori, indici da 0 a 193 completi; da 4 bit ci sono solo `count_64` e `count_65`;
   - `count_0` non c'è da nessuna parte.

   Con la regola del piano vengono 128 registri in `mbus` e 12 in `sbus`, e il registro 4 di `sbus` comincia da
   `count_66` (`pacco.py`, uscita: `registro 4 di sbus : ['count_66', 'count_67', 'count_68']`).
2. **I controlli della sez. 2 non scattano sul file vero.** Prova: `/tmp/a2-est4/tempo.py`, uscita
   `interni 0 init!=0 0` e `next diretti 0 uscite 0 memw 0`. In più nessun contatore è l'indirizzo di una `memr`
   (`memr indirizzo 0`).
3. **La trasformazione è accettata e fa la stessa cosa.** Prova: `/tmp/a2-est4/pacco.py` (prototipo mio, scritto
   dalla sola sez. 2). Il FNX-IR nuovo è riletto in modo stretto: 76.073 registri (78.173 − 2.240 + 140) e 1.473.234
   nodi (1.470.854 + 2.240 `extract` + 140 `concat`). In 4 cicli, con i semi 0 e 5, registri, memorie e uscite sono
   uguali. Il `concat` con il bit 15 per primo è giusto: in `ops.py` (r. 73) il primo argomento sono i bit alti.
4. **Il modo `tabella`** usa 1.185 MB e fa 3 cicli in 2,1 s, cioè 1,4 cicli al secondo (`tempo.py`). 800 cicli sono
   quindi circa 9,5 min: la stima del piano (9 min) regge.
5. **Il clock non cambia il verdetto.** Il margine è f × (ciclo − t_x) / VCPL, e in `otto.py` t_x non dipende da f.
   Tutti i margini si moltiplicano per 1,5, quindi l'ordine fra i margini resta lo stesso.
6. **`vcpl_prima` esiste** (`sposta.py` r. 134) e lo spostamento non cambia la divisione fra FPGA
   (`sposta_piu_lente` controlla `core_dividi` e `km1`). Quindi una corsa con lo spostamento dà tutti e due i VCPL con
   la stessa matrice.
7. **Tempi del passo 4 (5-7 h).** Il conto con i tempi della fase 2:
   - compilazione con lo spostamento, senza KaHyPar (1.331 − ~375 s a k 96 e 1.229 − ~375 s a k 80): circa
     956 s e 854 s;
   - 11 compilazioni per k: circa 5,5 h;
   - 6 divisioni di KaHyPar: circa 0,6 h;
   - 5 divisioni fissate `fissa=` (anticipa più coni, circa 250 s l'una): circa 0,35 h;
   - in tutto circa 6,5 h. Sta dentro 5-7 h, ma vicino al bordo alto. Se lo spostamento tiene passi su più FPGA si
     può andare un po' oltre.
8. **Conti della sez. 2 e della sez. 4.** 2.048 = 128 × 16 e 192 = 12 × 16. Le compilazioni sono 22: 24 meno 2
   (`oggi (a)` con l'ordine di oggi e `oggi (b)` con il seme 1 sono la stessa compilazione, perché KaHyPar con il
   seme 1 dà lo stesso km1 113.539 nelle corse della fase 2 a k 80 e a k 96).

## Rilievi

### R1 — ALTO: la regola del verdetto ha più di una lettura, e le letture danno esiti opposti

La sez. 3 usa "caso" in due sensi:
- "Un caso (k, chip, divisione, con o senza spostamento)";
- "caso pesante" e "caso leggero", che dipendono da t_x.

Poi scrive: "A2 tiene se ... nessun caso leggero del 64 core è 'peggio'". Non dice se si guardano:
1. solo le divisioni scelte, con lo spostamento;
2. tutte e due le divisioni, con lo spostamento;
3. tutti i casi come li definisce la stessa sezione, cioè (a) e (b), con e senza spostamento.

Il caso leggero è il controllo più stretto. Con i numeri misurati della fase 3a (L_w 208 ns, L_r 1.152 ns, B_w 14,31,
B_r 12,60, lettore più carico 9.792 B; `python3 -I /tmp/a2-est4/caso.py`), A2 ha un margine più alto solo se
VCPL_A2 / VCPL_oggi < **1,072** nel caso leggero, contro < **1,132** nel caso pesante. Il prototipo dei revisori,
con la divisione rifatta, ha già dato 5.838-5.965 / 5.376 = **1,086-1,110**, quindi sopra 1,072.

Controesempio (`python3 -I /tmp/a2-est4/esempio.py`), a k 96 con lo spostamento:

| | divisione (a) | divisione (b) |
| --- | --- | --- |
| VCPL di oggi | 5.135 / 5.200 / 5.250 | 5.135 / 5.180 / 5.220 |
| VCPL con A2 | 4.900 / 4.950 / 5.000 | 5.650 / 5.750 / 5.800 |

Che cosa dà:
- divisioni scelte: oggi (b), A2 (a); caso pesante "meglio", caso leggero "meglio";
- caso leggero con la divisione (b): "peggio";
- con la lettura 1 → **A2 tiene**; con le letture 2 e 3 → **piano B**.

È la decisione che manda A2 avanti o al piano B, quindi la regola va scritta con una sola lettura. Proposta: "nessun
caso leggero, con lo spostamento e con le divisioni scelte, è peggio", e i casi senza spostamento e con la divisione
non scelta solo stampati.

### R2 — MEDIO: la scelta fra (a) e (b) per oggi non dice cosa fare a parità, e la parità capita spesso

Per oggi, (a) con l'ordine di oggi e (b) con il seme 1 sono la stessa compilazione, quindi i due campi hanno un
punto in comune. Se quel punto è il più basso di tutti e due i campi, i "punti più bassi" sono uguali e la regola
non dice quale divisione prendere.
- Quanto spesso: se i 5 valori di oggi sono a caso, il punto in comune è il più basso 1 volta su 5. La simulazione
  dà 0,1995 (`caso.py`, 400.000 prove).
- Controesempio (`esempio.py`, ultime righe), VCPL di oggi (a) 5.135 / 5.100 / 5.080, (b) 5.135 / 4.700 / 4.650,
  A2 (a) 5.300 / 5.350 / 5.400:
  - i punti più bassi sono 1,2239 e 1,2239;
  - se per oggi si prende (a), il caso pesante dice "meglio"; se si prende (b), dice "uguale".

Proposta: a parità vince il punto più alto più alto (oppure, per oggi, sempre (b)), scritto nella regola.

### R3 — MEDIO: la simulazione del passo 3 quasi non muove i contatori e non prende un `extract` sbagliato nell'albero

Cosa si è misurato:
- partendo da uno stato a caso con reset a 0, in 20 cicli cambia **1, 1 e 0** contatori su 2.240 (semi 100-102,
  `/tmp/a2-est4/attivita.py`);
- con il prototipo, 0 cambi in 4 cicli sui semi 0 e 5.

Il mutante "un `extract` sul bit sbagliato" è messo solo nelle letture dei `mux` di `mbus/count`, che legge il bit 1
invece del bit 0. Sui semi 0, 16 e 1, per 20 cicli, la simulazione **non vede nessuna differenza**
(`/tmp/a2-est4/mutante.py`, uscita senza `DIFFERENZA`). Questo succede anche ai semi 0 e 16, dove lo schema "posto
s mod 16 = 1" rende diverse le due foglie. Quindi la frase "così uno spostamento di un bit si vede sempre" vale per
le letture degli `add` (dove next ≈ valore), non per le foglie dell'albero.

Quel mutante lo può prendere solo il "controllo diretto". Ma il piano lo scrive al singolare: "l'`extract` che lo
sostituisce". Un contatore ha più letture (`add`, `mux`, `eq` e `ne`), e nel mutante ha due `extract` diversi.
Proposta: il controllo diretto diventa un confronto nodo per nodo fra il FNX-IR vecchio e quello nuovo. Ogni nodo
vecchio ha il nodo nuovo con la stessa operazione, e ogni argomento che era il contatore c diventa
`extract(count_pacco_n, j)` con 16 n + j = c. Ogni `concat` mette il next di c al bit j. È una prova completa, costa
poco, e i due mutanti devono farla fallire.

### R4 — BASSO: "1 volta su 20" vale per 3 contro 3, non per la regola con la scelta

Con la scelta fra (a) e (b) per tutti e due i circuiti (e un punto in comune per oggi), se A2 non cambiasse niente,
"meglio" uscirebbe per caso **0,067** volte per k (circa 1 su 15), non 0,05. Prova: `caso.py`, 400.000 prove; lo
stesso programma senza scelta dà 0,0500. Chiedere sia k 80 sia k 96 abbassa il numero, ma i due k non sono
indipendenti, perché le divisioni (b) sono le stesse. Proposta: scrivere il numero vero.

### R5 — BASSO: il caso fatto a mano non prova il salto dei contatori larghi nel mezzo

Nel 64 core i due contatori da 4 bit stanno nel mezzo (`count_64`, `count_65`), e la regola dice che dopo
`count_63` viene `count_66`. Il caso a mano (17 da 1 bit e 1 da 4 bit) non dice dove sta quello da 4 bit. Se sta in
fondo, un errore che numera con l'indice del nome invece che con il posto fra quelli da 1 bit passa:
- passa il caso a mano;
- passa anche la prova di uguaglianza, che è uguale per qualsiasi abbinamento coerente;
- in `sbus` darebbe 13 registri invece di 12.

Proposta: nel caso a mano, il contatore da 4 bit va nel mezzo. Lo stesso vale per lo schema "posto s mod 16", che è
uguale in tutti i registri: un abbinamento sbagliato fra registri interi non si vede in simulazione (vedi R3).

### R6 — BASSO: citazione delle righe

"Ogni registro scambiato occupa `ceil(larghezza / 16)` caselle ... `compila_fpga.py` (`unisci` e `info['coppie']`,
r. 278-288)". La regola delle caselle sta alle r. 238-241. Alle r. 278-282 c'è solo il conto delle coppie.
Prova: `grep -n` su `compila_fpga.py`.

## Aperti (non provati, da guardare)

- Il passo 5 non dice come si calcola il "lettore medio" con la matrice vera: con i blocchi da 64 B o senza (oggi è
  34.865 × 2 / 8, senza blocchi). Se i due modi (py e awk) fanno scelte diverse, la prova lo prende; ma la scelta va
  scritta.
- Il margine a 7-13 % fra il caso leggero e quello pesante (R1) dice che, con la divisione rifatta, A2 può perdere
  nel caso leggero anche se guadagna 13 % nel pesante. La cosa da guardare per prima è B1 (divisione (a)).

## Comandi

```
cd /tmp/a2-est4
python3 -I idx.py                                    # gruppi e indici (su c.txt, estratto con grep dal FNX-IR)
(ulimit -v 12000000; python3 -I tempo.py)            # controlli, memoria e velocità di tabella
(ulimit -v 12000000; python3 -I pacco.py)            # prototipo e uguaglianza, 2 semi x 4 cicli
(ulimit -v 12000000; python3 -I attivita.py)         # contatori che cambiano in 20 cicli
(ulimit -v 12000000; python3 -I mutante.py)          # mutante nell'albero, 3 semi x 20 cicli
python3 -I caso.py; python3 -I esempio.py            # regola del verdetto
```
