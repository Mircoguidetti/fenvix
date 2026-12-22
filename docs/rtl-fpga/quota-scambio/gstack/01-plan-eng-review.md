# Revisione tecnica del piano "quanto scambio si nasconde con V = 1", giro 1 (22/12/2026)

**Esito: NON PULITO.** 0 critici, 2 alti, 4 medi, 6 bassi, tutti con la prova. Nessuna correzione applicata.

La misura è quella giusta e la formula del §2 è uguale a ISA-v4 §5.4. Così com'è, però, il piano può dare la risposta sbagliata alla domanda 3
(quale rimedio): il limite non è un limite (A1) e la scelta sugli `XRCV` gonfia proprio lo scambio che si vuole nascondere (A2).

- **Skill:** gstack `plan-eng-review` 1.0.0, solo il testo: nessuno script, niente rete, niente registri, nessuna domanda.
- **Oggetto:** `PIANO.md` (md5 `37a5580c…`). "P r. N" è una riga del piano. Le scelte qui sotto sono **decise da Claude, da rivedere**.

## Cosa ha verificato / cosa NON ha verificato
- **Letti:** il piano; ISA-v4 §2, §5, §9; progetto e risultati del core v4; risultati A2; `calendario.py`, `compila_fpga.py`, `compila.py`,
  `carica4.py`, `scambio_a2.py`, `rtl4.py`, `misura.py`, `otto.py`, `compila_v2.py`, `limite_calendario.py`; in parte `modello_v4.py`.
- **Provato (MISURATO):** programmi piccoli a 2 FPGA sul modello dell'ISA (`modello_v4.py`, usato da fuori) e il caricatore `carica4` con la matrice
  di A2. Gli script sono in `/tmp/rev-quota`, non nel repo.
- **NON verificato:** niente sul Rocket vero (il FNX-IR non è su questa macchina, B5). Quindi non so quanto pesano A1, A2 e M1 su Rocket: so che la regola
  o il conto del piano, lì, può sbagliare. Niente RTL: Verilator non è ancora installato.

## Risposte alle quattro domande
1. **La misura risponde al §1?** Alla domanda 2 sì, con A2, M1 e M2 corretti. Alla 3 no, finché il limite è quello di P r. 43 (A1). La 1 si
   misura ma non è fra i numeri che escono (B1).
2. **La regola del §2 è giusta?** La formula sì: il modello fa lo stesso controllo (`modello_v4.py` r. 302, `fine + self.X <= self.vcpl + x['scadenza']`).
   La traduzione in code no quando a > X (M3). Ed è una regola che basta, non che serve: la macchina vera può andare più veloce (M1).
3. **Manca un costo che fa il numero troppo bello?** Sì: M2 (se si usa l'X dell'RTL), M3, M4, B2, B3. In senso opposto, troppo brutto: A2 e M1.
4. **I controlli prendono gli errori probabili?** Dipendenze, rete, lotti in tempo: sì. Registri con gli `XRCV`: no (M4). Limite: no (A1).

## Rilievi ALTI

### A1. Il limite "per ogni FPGA" non è un limite, e su quello si sceglie il rimedio
`(9/10)` P r. 43-44: "Per ogni FPGA, il P sotto il quale nessun calendario di quella divisione può scendere". Con lo scambio, il minimo di una FPGA dipende
dalle scadenze a, che stanno nelle altre. Il piano non dice quale a usa:
- con a = 0 è falso per i livelli ii e iii. **Prova:** 2 FPGA, VCPL 300, L 14, trasporto 100, ultimo `XSEND` a 250, `XRCV` a 200. Il limite con a = 0 fa
  250 + 14 + 100 = 364; il modello ISA fa **300,0** cicli per Vcycle;
- con a libero la coda dell'`XSEND` torna L, e il limite è quello senza scambio: non può mai dire "è colpa della divisione".

**Effetto:** la frase "se è colpa dell'ordine o della divisione" sceglie fra 0 giorni e i 3 g della voce D, su un numero che non lo dice. Il controllo
"Limite ≤ P" (P r. 53) scatterebbe a torto nel primo caso e passerebbe sempre nel secondo.
**Correzione.** Un limite solo, su tutte e 8 le FPGA insieme. Per un P dato: teste a 0; per ogni parola scambiata, la testa del suo `XRCV` sale a testa(`XSEND`) +
L + X − P; si propaga nella FPGA e si ripete finché non cambia più. P non è raggiungibile se le teste crescono senza fine, o se testa + coda, o Jackson su un
core, supera P. Si cerca il P più piccolo. Con le fasi di M1 si aggiunge un'incognita per FPGA. È lo stesso conto di `sovrapposizione/ricorrenze.py` (Bellman-Ford)
con il Jackson di `fase2/analisi/limite_calendario.py`: tutti e due esistono. Le teste trovate sono anche il punto di partenza per la trattativa del livello ii.

### A2. Un `XRCV` in ogni core che legge: può non stare nel core, e allunga lo scambio
`(8/10)` P r. 37: "Ogni parola che arriva da fuori costa un `XRCV` in ogni core che la legge". I 381-788 cicli del §1 valgono per **una** parola in **un** core
(`scambio_a2.py`: `posti=[[c, …]]`). Ogni core in più è un posto di cassetta e una corsia della consegna in più (`carica4.py`, `_consegna`).
**Prova 1 (MISURATO),** `carica4` con la matrice di A2, core scelti a caso, senza trasporto:

| Core che leggono ogni parola | 1 | 2 | 4 | 8 | 13 |
| --- | --- | --- | --- | --- | --- |
| Passi di consegna | 336 | 668 | 1.335 | 2.666 | 4.214: rifiutato (massimo 4.096) |
| Scambio dentro la macchina, limite alto, `XSEND` in fondo | 1.228 | 1.560 | 2.227 | 3.558 | — |
| lo stesso, `XSEND` sparsi | 693 | 1.025 | 1.691 | 3.022 | — |

**Prova 2 (MISURATO, già nel repo),** `fase2/risultati/registri-k80.txt`, FPGA 0 a k 80, prima di A2: fra i 10 core con più registri, gli ingressi letti sono 2.049, 551, 520,
459, 324… Il core v4 ha 256 posti (`carica4.LIMITI`, CP = 256): almeno 5 core su 80 non starebbero. A2 toglie i contatori, quindi a k 96 dopo A2 va contato, non supposto.
**Effetto:** il piano può rispondere "non si nasconde" per una sua scelta, non per Rocket, o fermarsi con `NonAdatto`.
**Correzione.** Prima del calendario contare, per ogni parola, i core che la leggono, e per ogni core i posti. Poi due varianti: `XRCV` in ogni lettore, e `XRCV` in un
core solo più `SEND` agli altri (ISA §9: "può entrare in uno solo e girare con i `SEND`"). Scegliere per parola: un core solo se i lettori sono più di 1-2 o se la
cassetta è piena. I `SEND` vanno contati nella rete e nei 256 registri della parte di rete.

## Rilievi MEDI

### M1. Manca la terza leva: le FPGA non devono cominciare il periodo insieme
`(9/10)` P r. 23 "Due leve, non una" e r. 13 "quanto dura **davvero** il periodo". Le FPGA si aspettano solo con i lotti (ISA §2.1). Se una manda tardi e l'altra presto, la
seconda si sposta una volta e poi vanno tutte e due a pieno ritmo. Quello che conta è la media sul giro, non il lotto peggiore.
**Prova (MISURATO sul modello ISA):** 2 FPGA, VCPL 300, a = 0, `XSEND` a 250 e a 20.

| Trasporto | P con la regola del §2 | Media sul giro | Modello |
| --- | --- | --- | --- |
| 100 | 364 | 300 | **300,0** |
| 200 | 464 | 349 | **349,0** |

Con tutte e due a 250 (caso simmetrico) regola e modello danno 364. Quindi il P del piano è un limite alto: su Rocket il guadagno dipende da quanto sono diverse le FPGA
(in a1: 5.040 la più lenta, 4.327 la seconda, `A2-k96-a-a1.txt`).
**Correzione.** Accanto a P dare P_fasi: il massimo, sui giri di FPGA, della media di s + L + X − a, e mai sotto il VCPL della FPGA più lenta. È un conto di poche righe su s e a già trovati.

### M2. Non è scritto quale X decide, e la differenza vale quanto la perdita da misurare
`(9/10)` P r. 40-42 usa due X (caricatore e RTL) e si ferma quando "l'X usato copre quello trovato": quale? In `scambio-a2.txt` sono 1.228 contro 788 e 692 contro 381: **440 e 311
cicli** di differenza, contro una perdita di 381-788. L'X dell'RTL non comprende DP e agenda (`PROGETTO-core-v4.md` §3: "li aggiunge il conto del caricatore"): usarlo da solo dà un P troppo bello.
**Correzione.** Due numeri dichiarati: P con `scambio_massimo` (sicuro), e P con l'X più piccolo che l'RTL regge. Prova finale: il calendario trovato gira su `rtl4` al suo P, con
`ritardo=(T, T)` e T = trasporto intero (oggi `scambio_a2.py` usa 1): dopo il primo periodo **0 pause**. È il controllo più forte, perché prova tutta la risposta e non solo X.

### M3. La coda di un `XSEND` non può scendere sotto L
`(9/10)` P r. 26: "un `XSEND` ha una coda lunga L + X − a **invece di** L". Se a > X la coda è più corta di L, e il calendario mette l'`XSEND` oltre la fine permessa. ISA §2.2: t + L ≤ VCPL.
**Prova.** VCPL 300, `XSEND` a 295, a = 250, X = 100: per il §2 va bene (159 ≤ 300); il modello lo rifiuta: "effetto dell'ultimo stadio dopo la fine del periodo (§2.2)".
**Correzione.** Coda = max(L, L + X − a). Un guasto apposta nel controllo: togliere il max.

### M4. Il controllo dei registri non vede gli `XRCV`
`(9/10)` P r. 52 usa `alloca_v2`. Quella funzione conta le vite solo dei nodi `op` e `invio` (`compila_v2.py` r. 77 e 80) e dichiara "Solo F = 1". Il risultato di un nodo nuovo `XRCV`
non entra in nessun conto: il controllo dice "sta" anche quando non sta. I registri qui sono un limite vero: a k 80 un core ne chiedeva 2.604 su 2.048 (`registri-k80.txt`).
**Correzione.** Aggiungere la vita di ogni `XRCV` (dal suo ciclo all'ultima lettura, parte della pipeline) e togliere quelle parole dagli ingressi fissi. Controllo: un programma con troppi `XRCV` vivi insieme
deve essere rifiutato. Fare lo stesso conto sul calendario di oggi, per sapere se il punto di partenza sta.

## Rilievi BASSI
- **B1. La domanda 1 non ha un numero in uscita** (P r. 46-47 elenca P, quota nascosta, velocità). Aggiungere: per ogni FPGA e per ogni coppia, ultimo `XSEND` in % di P, e la scadenza a.
  In più il 57-82 % di P r. 24 conta solo il trasporto (`conti_v4.py`: X = t_x). Con i 381-788 cicli dentro la macchina la soglia con a = 0 è **40-74 %**:
  (4.450 − 14 − 1.878 − 788) / 4.450 e (5.040 − 14 − 890 − 381) / 5.040.
- **B2. Più lotti costano righe.** Con la formula di `otto.py` e la matrice di A2: 1 lotto per coppia 890-1.877 cicli, 4 lotti 903-1.900, 7 lotti 932-1.935, 9 lotti 982-2.032. E i 64 posti in partenza
  comprendono i lotti della fermata (9 dalla sua FPGA) e delle uscite: (64 − 9 − 1) / 7 = 7 per coppia, non 9. Correzione: trasporto del livello iii rifatto con i lotti veri.
- **B3. Fermata, uscite e ingressi del chip non sono nominati.** Nella v4 costano `XSEND`, `XRCV` e lotti; la fermata ha la sua scadenza (ISA §5.4: s + L + X ≤ VCPL). Correzione: contarli, o scriverlo nel §5.
- **B4. Il credito non c'è** (ISA §5.4). Serve: ultimo `XSEND` + L + X + ritorno ≤ Q · P + primo `XSEND`. Con Q = 2, scadenze tarde e i capi alti: 1.878 + 788 + 1.878 = 4.544, sopra 4.450 (ritorno lungo
  come il trasporto: ipotesi). Correzione: Q = 4 (il core lo regge; 84 righe × 4 = 336 su 1.024) e il controllo nel programma.
- **B5. Manca il punto di partenza.** Sulla macchina non c'è nessun file `.fnx`, né `verilator` nel PATH, né `numpy` nel venv (MISURATO, 22/12 ore 18). Vanno rifatti strumenti, Rocket a 64 core (picco 10,2 GB,
  `RISULTATI-fase1.md`) e A2. Non è nelle 5 h del §7. Correzione: una riga nella stima, e il controllo che lo sha del FNX-IR sia `cc58e7341675cf68` e quello di A2 `a451a2f9bd10dbab`.
- **B6. Due controlli facili mancano.** (a) Nessuna parola persa: le parole per coppia uguali alla matrice di A2 (20.165 in tutto) e un `XRCV` prima di ogni lettura. Un `XRCV` dimenticato abbassa P senza altri segnali.
  (b) Programma di ogni core ≤ 4.096 parole, NOP compresi: `carica4` riceve solo `XSEND` e `XRCV`, quindi non lo vede.

## Prove del piano: cosa è coperto
```
compilazioni A2 rifatte ........ [COPERTO] VCPL per FPGA uguali al repo
calendario C++ senza scambio ... [COPERTO] stessi tempi nodo per nodo
calendario con teste e code .... [COPERTO] controllo Python a parte; [MANCA] coda sotto L (M3)
XRCV ........................... [MANCA] parole perse (B6), registri (M4), cassetta (A2)
X .............................. [IN PARTE] quale X (M2); [MANCA] 0 pause al P trovato
limite ......................... [MANCA] limite su tutte le FPGA insieme (A1)
```
**Errori che passerebbero in silenzio:** registri con gli `XRCV` (M4) e parole perse (B6). Gli altri li ferma il modello ISA, perché `carica4` ci passa sempre.

## Portata, riuso, ordine
- **Portata:** va bene, non si taglia. L'ordine dei livelli è giusto: se il livello i basta, ii e iii non servono.
- **C'è già:** `limite_calendario.py`, `ricorrenze.py`, `scambio_a2.programma` (come base per dare i cicli veri a `rtl4`), `calendario._percorso`.
- **Fuori:** V = 2, compilatore v4, 8 FPGA vere, lr10. Giusto così.
- **Lavoro in parallelo:** no, un pezzo dopo l'altro (una sola compilazione sta in memoria).

## Punti
- **Confermati:** la formula del §2 (uguale a ISA §5.4 e al modello); le teste degli `XRCV`; 890 e 1.878 (3,56 e 7,51 µs × 250 MHz); la perdita, che con questi numeri è il 5,2-12,9 % della velocità
  se non si nasconde niente (VCPL + trasporto contro VCPL + trasporto + 381-788); il controllo nodo per nodo; una compilazione alla volta.
- **Da correggere prima di scrivere codice:** A1, A2, M1, M2, M3, M4. Poi B1-B6, che sono righe di testo o controlli piccoli.
- **Aperti:** quanti core leggono ogni parola a k 96 dopo A2 (lo dice il primo passo di A2 qui sopra); quanto valgono le fasi su Rocket; il trasporto con 8 FPGA, che resta STIMATO.
