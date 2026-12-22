# A2, giro 7: revisore esterno (seconda opinione indipendente), 21/12/2026

## Cosa ha verificato / cosa NON ha verificato

- **Verificato (con comandi eseguiti, programmi in `/tmp/a2-est7/`, non salvati nel repo):**
  - `verdetto.py` contro una mia riscrittura della regola (dal commento in cima e dal piano sez. 3), su 30.000
    ingressi a caso (5 modi, con molte parità e molti casi in cui A2 passa), con le righe in ordine mescolato:
    0 differenze in divisione di oggi, "passa", divisione nominata e verdetto, per tutti e due i k; 0 differenze
    anche rifacendo i margini con le frazioni esatte invece dei float;
  - 22 ingressi sbagliati a mano (numeri, campi, righe, file, `dati.txt`);
  - 24 miei mutanti contro `prova_verdetto.sh`, diversi dai 47 di `mutanti_verdetto.py`; 4 dei 47 rifatti (presi);
  - `prova_verdetto.sh` sul programma vero: `PROVA VERDETTO: OK` in 58 s;
  - il modello "per caso" con un mio programma indipendente (numpy, 2 milioni di prove) e con un conto a mano nel
    caso senza rumore d'ordine;
  - le righe di `compila_fpga.py` citate dal piano (r. 236-241 e 279-288) e il seme 1 di KaHyPar di oggi
    (`dividi_fpga.py` r. 58, `seme=1`).
- **NON verificato:** il resto del piano fuori dalle sezioni 3, 4 (passi 3 e 5) e 5 (non ho riletto
  `impacchetta.py`/`uguali.py`/`misura.py`, che non esistono ancora); le stime di tempo oltre il conto di somma;
  `albero.py` e le misure della sez. 1; i file in `gstack/` (non letti, come chiesto).

## Confermati (provati giusti)

1. **La regola fa quello che dice il commento, con un solo esito.** Riscrittura indipendente (`/tmp/a2-est7/mia.py`):
   `ingressi 30000 diversi 0 diversi dal conto esatto (frazioni) 0`. Tutti i rami coperti (conteggio sui 60.000
   casi per k: oggi (a)/(b) × non passa / passa con (a) / passa con (b) = 28.498, 23.650, 2.060, 2.059, 1.895, 1.838).
   L'uscita non dipende dall'ordine delle righe (`diff` di due corse con righe mescolate: uguali) e il "per caso" ha
   seme fisso.
2. **Controlli dell'ingresso:** si fermano con 2 su esadecimale, `nan`, `inf`, `-0`, VCPL ≤ 0, t_x negativo,
   leggero > pesante, k `080`, circuito `Oggi`, 8 campi, id in più (`a3`), riga doppia, file vuoto, file mancante,
   cartella come file, `obiettivo_hz` mancante, senza valore, 0, `nan`, `inf`. `5_135` è accettato come 5135 (Python
   lo legge così): valore giusto, non è un errore.
3. **La prova prende gli errori della regola:** dei miei 24 mutanti, 16 sono presi, tutti quelli che cambiano un
   giudizio, una scelta di divisione, il verdetto, le unità (`tp/100`), il clock nel valore stampato o il modello
   del "per caso" (N1, N2, N4, N6, N8, N15, N19, N20, N22, N24, N26, N27, N28, N33, N34, N36). Quelli che sfuggono
   sono nei rilievi BASSO 1-2, più N37 (`obiettivo_hz` dall'ultima riga invece della prima), che è equivalente su
   ogni `dati.txt` con una sola riga.
4. **Numeri del "per caso":** mio programma (`/tmp/a2-est7/nullo_mio.py`, 2·10⁶ prove): sb/sa = 0 → 5,23 %
   (±0,03); 1 → 6,47 %; 2 → 7,90 %; 4 → 9,60 %; 8 → 11,00 %; 100 → 12,75 %. Il programma dà 5,2 e 9,6 %
   (`sb0.txt`, `sb4.txt`): giusti. Conta solo il rapporto sb/sa (sa 0,02 e sb 0,08004 → 9,598 %).
5. **Il modello è ragionevole e prudente:** (i) usare lo stesso numero per leggero e pesante dà un **massimo**,
   perché il leggero è solo una condizione in più ("e non peggio") e "meglio" nel pesante con margini proporzionali
   implica "non peggio" nel leggero; (ii) il numero, per sa > 0, sta sempre fra 5,2 % e circa 12,9 % qualunque sia la
   stima di sa e sb, quindi stimare i rumori da 3 valori non lo può portare lontano.
6. **Formula e codice citato:** margine = 250 × (ciclo − t_x) / VCPL come `otto.py` r. 178-186; 1 / 27.810 Hz =
   35,958 µs; caselle `ceil(larghezza/16)` in `compila_fpga.py` r. 239-241 e `info['coppie']` r. 279-288; seme 1 di
   KaHyPar di default (quindi oggi (b) seme 1 = a0 regge). 22 righe d'ingresso = 24 compilazioni − 2 (piano sez. 4).

## Rilievi (errori provati)

**MEDIO 1 — il "circa 18 %" senza rumore d'ordine è sbagliato: il programma dà 10,0 %.**
Il commento di `verdetto.py` (r. 29-30: "senza rumore d'ordine il 'per caso' sale, circa al 18 %") e il piano sez. 3
("se l'ordine non fa rumore (3 VCPL uguali in (a)) sale verso il 18 %") dicono 18 %. Prova: un ingresso con oggi (a)
= 3 margini uguali e oggi (b) diverso (`/tmp/a2-est7/sa0.txt`, `sa0b.txt`):
```
"passa" per caso se A2 non cambiasse niente: 10.0 % (... sa = 0, rumore del seme sb = 0.0825)
"passa" per caso se A2 non cambiasse niente: 10.0 % (... sa = 0, rumore del seme sb = 0.3)
```
Conto a mano con il modello del programma (sa = 0): se q1 non è il più basso dei 3 di oggi si sceglie (a) e
serve che le 3 divisioni nuove di A2 (b) stiano sopra q1: ∫(1−u)³[1−(1−u)²]du = 1/4 − 1/6 = 1/12; se q1 è il più
basso si sceglie (b) e servono 3 nuove sopra le 3 vecchie: 1/3 × 1/20 = 1/60. Totale 1/12 + 1/60 = **1/10**. Con
sa piccolo ma non zero il numero sale al più a circa 12,9 % (mio programma, sb/sa = 1000: 12,89 %). Nessuna
variante vicina del modello dà 18 % (oggi (b) senza a0: 11,4-14,6 %; A2 (a) su divisione nuova: 33 %). Il verdetto
non cambia, ma il numero che si scriverebbe a Mirco accanto all'avviso è sbagliato. Correzione: scrivere "circa
10 % (13 % al limite)" in tutti e due i posti, o togliere il numero.

**MEDIO 2 — chi calcola i margini a 375 MHz, senza spostamento e di lr10? Il piano dice "solo `verdetto.py`", ma
`verdetto.py` non li fa e non ha gli ingressi per farli.**
Piano sez. 4, passo 5: "Margini, campi del rumore e verdetto li fa solo `a2/verdetto.py` … così la regola ha un
codice solo". Piano sez. 3: "Tutti gli altri numeri (l'altra divisione, senza spostamento, 375 MHz) si stampano" e
"lr10 si stampa, come intervallo"; sez. 7: margini per lr10 a Mirco. Prova:
`grep -n -i "lr10\|375\|senza spostamento\|vcpl_prima" lab/rtl-fpga/fase3a/a2/verdetto.py` → nessuna riga; l'ingresso
ha un solo VCPL (con spostamento) e niente per lr10. Quindi o `verdetto.py` va allargato (nuovo formato d'ingresso,
nuova prova) o un altro programma calcola margini (oggi `otto.py` r. 178-186 lo fa già), contro la regola "un codice
solo". Anche sez. 3 r. 105 ("si confronta … a 250 e 375 MHz … e per lr10") contro r. 130/141 ("non entrano nel
verdetto"). Va deciso nel piano quale programma stampa questi numeri.

**BASSO 1 — controlli dell'ingresso che la prova non guarda.** Miei mutanti che sfuggono a `prova_verdetto.sh`
(uscita in `/tmp/a2-est7/miei_mutanti.txt`):
- N11 tolto il controllo di circuito/k/divisione: una riga `X 80 a a0 …` o `oggi 112 a a0 …` viene ignorata in
  silenzio (il controllo degli id guarda solo le terne note);
- N31 `len(r) < 7` invece di `!= 7`: righe con campi in più accettate;
- N23 commenti non tolti (fallisce in modo sicuro: si ferma);
- N35 leggero > pesante ammesso fino a 1,5 volte: la prova ha un solo caso, lontano dal confine.
Il programma vero fa giusto su tutti (provato sopra); manca solo il caso di prova. Correzione: 4 righe in
`prova_verdetto.sh`.

**BASSO 2 — la prova non guarda che il "per caso" sia ripetibile e abbastanza preciso.** N17 (`random.Random()`
senza seme) e N16 (1.000 prove invece di 100.000) sfuggono. Il programma vero ha il seme e 100.000 prove; il
verdetto non dipende da questo numero. Correzione: due corse uguali e confronto delle uscite.

**BASSO 3 — un errore di unità nei t_x (µs al posto di ns) passa in silenzio e cambia il verdetto.** Stesso
ingresso del caso 1 della prova: in ns `rc 0 VERDETTO: A2 tiene`; gli stessi t_x divisi per 1.000 (µs scritti nel
campo ns) `rc 0 VERDETTO: piano B`. `otto.py` stampa i t_x in µs (r. 138), quindi lo sbaglio è facile in
`misura.py`. Correzione: fermarsi se t_x pesante non sta fra, per esempio, 100 ns e il ciclo.

**BASSO 4 — avviso "3 VCPL uguali".** Scatta anche per A2 (b) con il testo "il rimescolamento non ha cambiato
niente?", ma in (b) cambiano i semi, non l'ordine (visto in uscita su `sa0.txt`). Testo da sistemare. Anche il mutante N32 (avviso con 2 VCPL uguali invece di 3) sfugge:
la prova controlla che l'avviso ci sia, non che manchi quando non serve.

**BASSO 5 — due ingressi patologici escono con 1 e una traccia Python invece di 2:** un byte non UTF-8 nel file
(`UnicodeDecodeError`) e VCPL `1e-320` (margine infinito, `ValueError: inf or nan encountered in data` in
`statistics.stdev`, dopo aver già stampato le righe di k 80). Nessun verdetto viene stampato, quindi non porta a un
esito sbagliato.

## Aperti (non provati)

1. "Per il verdetto il numero sta fra il quadrato e il numero stesso": il massimo è certo (passare a tutti e due i
   k implica passare a uno); il minimo p² vale solo se i due k vanno nello stesso verso. Lo decide una simulazione
   con il rumore dei due k legato (stesse divisioni, ordine diverso) o le 22 compilazioni vere.
2. La stima di 5-7 h di macchina: con i numeri del piano (22 compilazioni da 9-15 min con divisione pronta + 6
   divisioni da 6-7 min) il conto dà circa 3,9-6,2 h, quindi la stima è prudente; lo decide la misura vera.

## Esito

**PULITO** (0 CRITICO, 0 ALTO). Rilievi: CRITICO 0, ALTO 0, MEDIO 2, BASSO 5.
