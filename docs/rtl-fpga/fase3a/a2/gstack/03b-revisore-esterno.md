# A2, piano v3: revisore esterno (terzo giro, 21/12/2026)

Revisore: un'altra istanza di Claude, indipendente. Ha ricevuto solo i file e la domanda. Non ha letto la cartella
`gstack/`. Non ha cambiato file del repo, a parte questo. I temporanei sono in `/tmp/a2-est3/`.

**Esito: PULITO.** Zero CRITICO e zero ALTO provati. Ci sono 1 MEDIO e 4 BASSI, sotto.

## Prove fatte (comandi e risultati)

1. `sha256sum /tmp/a2/c64/rocket.fnx` → `cc58e7341675cf68bb8e...`, come dice il piano.
2. `/tmp/a2-est3/cont.py` (lettore della fase 1 usato da fuori):
   - `mbus` ha 2.048 contatori, tutti da 1 bit, indici da 0 a 2.047 senza buchi;
   - `sbus` ha 194 contatori, indici da 0 a 193: 192 da 1 bit, più `count_64` e `count_65` da 4 bit;
   - tutti hanno valore iniziale 0, nessuno è interno, nessuno è next diretto, uscita o scrittura di memoria;
   - gli id crescono con l'indice;
   - l'unico ingresso del chip è `reset` (1 bit);
   - il next di un contatore è `mux(reset, 0, sub(...))`, quindi il reset sta dentro il next.
3. `/tmp/a2-est3/matrice.py`, con il venv della fase 2 e `ulimit -v 12000000`. Fa la divisione di oggi (KaHyPar con
   seme 1, poi X1 voce B con `fissa`), come `compila_fpga`. La matrice viene dalle letture fra FPGA (`d.letti`), senza
   compilare.
   - **Oggi:** 34.865 parole, uguali a quelle misurate nella fase 2. Lo scrittore più carico è la FPGA 3 con 35.840 B.
     Il lettore più carico è la FPGA 1 con **9.792 B**, il numero del piano.
   - **Padroni dei contatori:** FPGA 3 per tutti i 2.048 di `mbus`, FPGA 6 per tutti i 194 di `sbus`.
   - **A2 con la stessa divisione:** **20.165 parole**. La FPGA 3 scrive **8.960 B** ed è ancora lo scrittore più
     carico (la FPGA 6 scrive 6.784 B). Il lettore più carico riceve 5.632 B.
   - **Tempi:** KaHyPar sul grafo intero 345 s; anticipa parziale 17 s; divisione `fissa` 60 s. In tutto 466 s, picco
     4.424 MiB. Questo conferma i "6-8 min per divisione" del piano.
4. `/tmp/a2-est3/prova_int.py tabella 3`: l'interprete in modo `tabella` usa 1.185 MiB (il piano dice circa 1,2 GB) e
   fa **1,54 cicli al secondo** sul 64 core.
5. `/tmp/a2-est3/b2.py`:
   - le memorie del chip hanno in tutto 157.374 parole, quindi uno stato a caso costa poco;
   - in `mbus` i 1.024 `mux` del primo livello leggono tutti la coppia (`count_2k`, `count_2k+1`): la premessa di B2
     regge.
6. `stima.py` rifatto a mano: le parole tolte sono 7 × (2.048 − 128) + 7 × (192 − 12) = 14.700, e 34.865 − 14.700 =
   20.165. Per la FPGA 3: (2.545 parole × 2 B) arrotondato a blocchi da 64 B fa 5.120 B per coppia, cioè 35.840 B in
   tutto; dopo A2, (625 × 2) arrotondato fa 1.280 B per coppia, cioè 8.960 B. I conti tornano.

## Confermati

- **`fissa`** (`dividi_fpga.py` r. 184-191): cerca `fissa[chiave(g, t, i)]` per ogni pozzo, senza un valore di
  riserva. Serve quindi la FPGA di **tutti** i pozzi: se ne manca uno, il programma si ferma con `KeyError`. Due pozzi
  dello stesso vertice in FPGA diverse danno `ErroreDividiFpga`.
- **`vcpl_prima`** (`sposta.py` r. 131-134 e 157, `vcpl_dopo`) esiste.
  - `sposta_piu_lente` (`compila_fpga.py`) mette in `info['sposta']` una voce per ogni FPGA spostata, con
    `vcpl_prima`. Le FPGA non spostate tengono il loro VCPL.
  - Quindi una corsa con lo spostamento dà tutti e due i numeri. Anche la matrice non cambia, perché `scambi` dipende
    solo dalla divisione fra FPGA.
- **Divisione riusata fra i k:** `dividi_fpga(g, F, alfa, seme, ...)` non prende k. `compila_fpga(divisione=...)`
  accetta una `DivisioneFpga` già fatta e controlla solo l'impronta del FNX-IR. Non cambia l'oggetto: dopo X1 voce B
  rifà una divisione nuova con `fissa`. Il riuso fra k 80 e k 96 è quindi possibile.
  - I semi diversi di (b) si passano solo così: `compila_fpga` non ha un parametro `seme` e da sola usa sempre il
    seme 1.
- **Conto delle parole:**
  - `compila_fpga.py` r. 236-241: una casella per ogni (registro, parola), con ceil(w / 16) parole per registro;
  - r. 278-288: `coppie` conta, per ogni (padrone, casella), le FPGA di destinazione diverse;
  - `dividi_fpga.py` r. 49 e 177: `_parole` usa la stessa regola, solo per i pesi di KaHyPar;
  - i riferimenti di riga del piano sono giusti.
- **Costo delle istruzioni:** in `legalizza.py` r. 396-409, l'`extract` di 1 bit costa `SHR` + maschera (2
  istruzioni; 1 sola per il bit 0). Il `concat` di 16 pezzi da 1 bit passa da `pezzi_in`, cioè `SHL` + `OR` per ogni
  pezzo: circa 30 istruzioni.
- **Clock:** il margine si calcola come `fr * (periodo - t) / vcpl` (`otto.py`), e t_x non dipende dal clock.
  - Il rapporto fra i margini di A2 e di oggi è quindi lo stesso a 250 e a 375 MHz: in una prova vale 1,16495 a tutti
    e due i clock.
  - Moltiplicare tutti e due i campi per lo stesso numero non cambia chi sta sopra. Il clock non cambia il verdetto.
- **k 80 si compila:** nella fase 2, `t8-64core-k80-*.txt` ha k 80 dato, con VCPL 6.084. In `dividi.py` il toro
  per k 80 è 9 × 9.
- **Numeri della sez. 1:** confermati, come risulta dalle prove 2 e 3.
- **Le stime della sez. 2 reggono.** Parole, byte della FPGA 3 e lettore più carico sono rifatti in modo indipendente
  dalla divisione (prova 3).

## Rilievi

### MEDIO 1: la regola di verdetto non dice in modo univoco cosa si confronta

Prova: il testo della sez. 3.
- Il verdetto si dà "nella divisione che il compilatore userà (la migliore fra (a) e (b) per quel k)". Il piano non
  dice:
  - (i) "migliore" secondo cosa: VCPL più basso, margine pesante o margine leggero, minimo o massimo del campo;
  - (ii) se la divisione si sceglie una volta sola per tutti e due i circuiti o una per circuito;
  - (iii) con o senza spostamento, anche se il "caso" lo nomina;
  - (iv) per quale modo di scambio si calcola t_x. `otto.py` dà un t_x per il PCIM diretto e uno per ogni via con
    l'host. "Pesante" e "leggero" sono i due estremi del PCIM diretto solo nel vocabolario della fase 3a
    (`fase3a/RISULTATI.md` r. 81-86).

Controesempio con i numeri (k 96, caso pesante, margini a 250 MHz). È realistico: nei prototipi A2 è venuto meglio
in (a) (VCPL 5.058-5.314) che in (b) (5.838-5.965).

| Campo dei margini | (a) | (b) |
| --- | --- | --- |
| oggi | [1,10; 1,15] | [1,20; 1,26] |
| A2 | [1,22; 1,28] | [1,05; 1,12] |

- **Lettura 1, una divisione per circuito, la migliore di ognuno:** A2 in (a) [1,22; 1,28] contro oggi in (b)
  [1,20; 1,26]. I campi si toccano: "uguale", e A2 non tiene.
- **Lettura 2, la stessa divisione per tutti e due, la migliore per A2:** A2 in (a) contro oggi in (a) [1,10; 1,15].
  Il verdetto è "meglio", e A2 tiene.

Le due letture danno verdetti opposti sugli stessi dati.

Correzione proposta, una frase: "per ogni circuito si prende la divisione con il margine pesante più alto (a quel k,
con lo spostamento se tiene); A2 si confronta con il migliore di oggi; t_x è quello del PCIM diretto".

### BASSO 1: due tempi di macchina diversi per il passo 4

La tabella della sez. 4 dice "circa 2-3 h di macchina". Il testo del passo 4 dice "circa 5-6 h".
- Conto: 24 compilazioni da 545-923 s fanno 3,63-6,15 h.
- In più ci sono le 6 divisioni di (b), da 405 s l'una (misurato qui, prova 3): 0,68 h.
- In tutto 4,3-6,8 h. La tabella sbaglia; il testo è più vicino.

### BASSO 2: velocità dell'interprete

Il piano dice 5-14 cicli al secondo. Nel modo `tabella`, quello che il piano propone per stare nella memoria, ho
misurato **1,54 cicli al secondo** (prova 4).
- 20 semi × 20 cicli × 2 circuiti fanno 800 cicli, cioè circa 9 minuti di calcolo.
- La prova resta fattibile, ma i "pochi minuti" sono circa 10 e la velocità citata vale per un altro modo.

### BASSO 3: in `sbus` i contatori da 1 bit hanno un buco negli indici

In `sbus` mancano 64 e 65 fra i contatori da 1 bit (prova 2: sono quelli da 4 bit). La sez. 2 dice che i gruppi sono
"i contatori da 1 bit" e che "il programma si ferma se un indice manca".
- Letto alla lettera, il controllo fatto solo sui contatori da 1 bit ferma il programma sul 64 core vero.
- Va scritto che il controllo degli indici si fa su tutti i contatori del bus, poi si tolgono quelli più larghi.
- Con questa regola i gruppi restano allineati: 0-63 sono 4 gruppi, 66-193 sono 8 gruppi.

### BASSO 4: la lista dei casi di prova del passo 3 non copre tutti i controlli della sez. 2

La sez. 2 dice "Ognuno di questi controlli ha un caso di prova che lo fa scattare (passo 3)". Nel passo 3 mancano i
casi per tre controlli:
- l'indice doppio;
- l'ordine topologico;
- "un gruppo solo con contatori dello stesso padrone".

Per l'ultimo il piano non dice nemmeno da dove `impacchetta.py` prende la divisione di oggi.

## Aperti (non provati, da guardare nella misura)

- **"È un massimo" (istruzioni in più).**
  - Il conto non mette i `SEND` fra core dentro la FPGA. Se i 16 next di un gruppo, o i lettori dei suoi bit, stanno
    in core diversi, servono `SEND` (`compila.py`, `_programma`, tipo `invio`).
  - Nel verso opposto, gli `XSEND` della FPGA 3 scendono da 2.048 a 128.
  - Non ho compilato, quindi non so quale dei due effetti vince. La misura (a) lo dice comunque.
- **Il programma A2 compilato non gira sul modello.** Il piano prova l'uguaglianza solo fra i due FNX-IR. Il
  programma A2 per 8 FPGA non passa da `prova_rocket_cpp.py`, come i programmi della fase 2. Per una misura di VCPL e
  parole non serve; serve se i numeri vanno al compilatore vero.
- **Rumore:** 3 compilazioni per caso danno un campo stretto. Non ho misurato quanto il rumore sia più largo.

## Risposte alle domande

- **Si esegue come scritto?** Sì.
  - Le API che servono ci sono: `fissa`, `divisione=` con l'impronta, `vcpl_prima`, `info['coppie']`.
  - k 80 si compila.
  - La divisione fissata riproduce i 20.165 della stima.
  - La memoria basta: divisione 4,4 GB, interprete `tabella` 1,2 GB.
- **La regola di verdetto:** è giusta nell'idea, perché confronta margini e non VCPL, con il rumore e con il clock
  che non conta. Non è univoca: vedi MEDIO 1.
- **Le affermazioni sul codice:** vere tutte e quattro.
- **Le stime:** le parole e i byte reggono. Il tempo di macchina nella tabella è basso (BASSO 1), e la velocità
  dell'interprete in `tabella` è più bassa di quella citata (BASSO 2).
- **Cosa manca di serio:** niente di CRITICO o ALTO. Il punto da chiudere prima della misura è la frase del verdetto
  (MEDIO 1).
