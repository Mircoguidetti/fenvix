# Piano del test 3 di Fable: knock-out (16/12/2026)

Sì di Mirko: "Parti con il test 3" (16/12, 19:50 UTC). Costo 0 €. Regola nuova del progetto: niente modifiche ai
file del motore, del compilatore, dell'interprete e della fase 2; si scrive solo in `lab/rtl-fpga/idee-fable/` e
`docs/rtl-fpga/idee-fable/`. Gli altri strumenti si usano come sono.

## Cosa ha verificato / cosa NON ha verificato

- Verificato prima di scrivere: testo del test (`LISTA-FABLE.md:44-56`), critica (`REVISIONE.md:137-150`), strumenti
  del lavoro comune (`RISULTATI-LAVORO-COMUNE.md`), `compila_fpga(f, 1)` dà istruzioni dopo la LUT e VCPL
  (`fase2/compilatore/compila_fpga.py:150-158`).
- NON verificato: il tempo di `compila_fpga` su Rocket grande (si misura al passo T4); che i due Rocket (ROM diverse)
  abbiano la stessa mappa delle istanze (si controlla al passo T1).

## Il test di Fable e le correzioni

Test (Fable): per ogni istanza conta i cicli in [K, N] in cui una porta d'uscita cambia; SPENTA se 0; tieni le più
alte; riporta costo SPENTO in % del totale, la parte in istanze con registri che cambiano, le 20 più costose; ripeti
sul secondo carico e tieni le SPENTE in entrambi. Regola: ≥ 15% VIVA, < 5% MORTA, in mezzo INCERTA.

Correzioni (da `REVISIONE.md`):
1. **Due carichi, il secondo obbligatorio**: A = programma intero (ROM `64`, `gen-default-prova2`), B = programma
   con la FPU (ROM `64fpu` con `fcsr` azzerato, `gen-default-fpu`). Il verdetto si dà sulle istanze SPENTE in
   **entrambi**.
2. **Niente coda in `wfi`**: N = ciclo del segno di fine (A: 11.869, B: 18.106, MISURATI con l'interprete), K = N/10.
   Ripetere il programma in ciclo (rimedio del problema 4) vorrebbe cambiare `fase1/rocket/prova`: fuori dalla
   regola nuova, quindi non si fa; si scrive come limite (carichi corti).
3. **Costo vero, non solo attribuito**: oltre al costo di Fable (somma dei costi L2 delle operazioni, `next` e `memw`
   dentro l'istanza e i suoi figli) si misura il costo **dopo il knock-out**: si costruisce il FNX-IR con le porte
   d'uscita delle SPENTE sostituite da costanti, si tolgono le parti morte, si compila. Questo conta i pezzi
   condivisi fra istanze (l'`extract` e il CSE della review L5), che la somma attribuita sbaglia.
4. **VCPL**: il guadagno per il nostro motore è il cammino critico, non il lavoro (problema comune 6). Si riporta
   VCPL prima e dopo.
5. **Prova che il knock-out è giusto e quanto spesso il modulo "si sveglia"** (pezzo mancante dell'idea).

## Passi

**T1. Dati.** Con `converti.py --mappa-istanze` i due `.fnx` e `.ist.json` (A e B); costo L2 con `costo.py`.
Controllo: stesse istanze e stesse porte nei due `.ist.json` (le chiavi sono percorsi, quindi il confronto non
dipende dai numeri dei nodi).

**T2. Traccia delle porte** (`idee-fable/knockout.py`, nuovo). Una copia in memoria del FNX-IR con un'uscita in più
per ogni porta marcata che è un'operazione (l'interprete restituisce solo uscite, registri e memorie: così non si
tocca); le porte che sono un registro si leggono da `R`, quelle che sono un ingresso da `reset`. Interprete in modo
generato, reset nei primi 20 cicli come `prova_rocket.py`, cicli [0, N]. Per ogni porta: numero di cambi in [K, N] e
valore in [K, N] se non cambia. Per ogni istanza: registri che cambiano in [K, N].
- Porte senza valore (249 su Rocket grande, nessuno le legge) e porte clock (16): contano come "non cambia" e si
  riportano a parte. Istanze senza porte marcate: SPENTE per la regola di Fable, riportate a parte.

**T3. SPENTE e costo di Fable.** Le memorie del banco di prova (`mem`, `mmio_mem`, circa il 3,3% del costo) non
sono il chip: escluse da S e riportate a parte. La cima (`""`) non è un'istanza e si esclude (la sua sola uscita è costante: la
regola alla lettera la darebbe SPENTA con il 100% del costo). SPENTA = 0 cambi su tutte le porte marcate; si tengono le più alte (nessun
antenato SPENTO). Costo attribuito = somma su istanza e figli. Riporto: % del totale, parte con registri che
cambiano, le 20 più costose. Per A, per B e per A ∩ B.

**T4. Costo dopo il knock-out (MISURATO).** Per un insieme S di istanze SPENTE (A, B, A ∩ B):
- FNX-IR nuovo: ogni porta marcata di un'istanza di S **il cui valore nasce dentro l'istanza o nei suoi figli**
  diventa una costante. Le porte che passano un valore nato fuori (un ingresso, un registro o un'operazione di
  un'altra istanza: 1.024 su 3.497 su Rocket grande, MISURATO sul `.ist.json` di L3: 891 operazioni, 117 registri,
  16 ingressi) non si toccano: quel valore
  si calcola comunque fuori, e sostituirlo cambierebbe anche chi lo legge direttamente (per esempio `reset`).
  Ogni operazione o registro sostituito diventa una costante (il suo valore in [K, N]; per A ∩ B il
  valore deve essere lo stesso nei due carichi, altrimenti l'istanza esce da A ∩ B); poi si tolgono a punto fisso le
  operazioni, i registri e le memorie che non servono più. **Radici della pulizia**: le uscite della cima, tutti i
  registri e tutte le memorie **fuori** dalle istanze di S. Registri e memorie dentro S restano solo se qualcuno di
  vivo li legge. (Le radici contano: la cima di Rocket ha una sola uscita, costante, `FnxRocket.scala:71`; con le
  sole uscite come radici si toglierebbe tutto, con tutti i registri come radici quasi niente: revisore esterno
  giro 1.)
- Riferimento: lo stesso FNX-IR con S vuoto, cioè con tutti i registri e le memorie come radici.
- Limite che fa sottostimare il guadagno: un'operazione condivisa dal CSE è data alla prima istanza convertita, quindi
  una porta può risultare "nata fuori" anche se la calcola l'istanza stessa.
- Si contano: istruzioni dopo la legalizzazione (`costo.py`); istruzioni dopo la LUT **senza `nop` e senza copie** e
  VCPL con `compila_fpga(f, 1, k=k_rif)`, dove **k_rif è lo stesso per riferimento e knock-out** (il k che sceglie
  il riferimento). Con k libero il compilatore può cambiare k e falsare il conto: su Rocket grande, A, istruzioni
  46.246 con k = 32, 49.022 con k = 64, 53.246 con k = 128 (revisore esterno giro 1, MISURATO). Si riporta a parte
  anche il VCPL con k libero. `compila_fpga` gira solo con il Python di `/home/claude/strumenti/venv` (KaHyPar),
  circa 110 s per compilazione su Rocket grande (MISURATO dal revisore).
  Calcolo tolto = 1 − nuovo / riferimento, per ognuno.
- Il VCPL di una sola compilazione oscilla: togliendo 68 operazioni morte (0,2%) il VCPL è sceso del 5,4% per la sola
  divisione di KaHyPar (revisore esterno giro 2, MISURATO). Quindi il VCPL si riporta per k = 32, 64 e 128 (circa 6 s
  ciascuno a k fisso) e un guadagno di VCPL sotto il 6% si scrive come "non distinguibile dal rumore". Il verdetto
  resta sulle istruzioni.

**T5. Il knock-out è giusto?** Interprete originale fino al ciclo K, poi lo stato (registri per nome, memorie)
copiato nel FNX-IR nuovo; i due vanno avanti insieme fino a N confrontando a ogni ciclo tutti i registri e le
memorie che restano e le uscite della cima. Con il carico da cui vengono le costanti: devono essere uguali a ogni
ciclo (se no, errore nel passo e ci si ferma). Il knock-out si costruisce sempre sul `.fnx` del carico
che si fa girare (A e B differiscono nelle costanti della ROM e nel suffisso numerico di 19 registri interni; i numeri
dei nodi e la mappa sono uguali). Con l'altro carico (S e costanti di A applicati al `.fnx` di B, nomi dei registri
interni confrontati senza il suffisso): primo ciclo
diverso e quante istanze di S "si svegliano" (porta diversa dalla costante) = quanto spesso servirebbe il ritorno
indietro.

**T5-bis. Prova scritta a mano** (`idee-fable/test_knockout.py`): un FIRRTL piccolo nella cartella `idee-fable/`
con un'istanza che dentro lavora ma ha l'uscita fissa, una con l'uscita che cambia e una porta che passa un ingresso.
Attesi scritti nel test: quali istanze sono SPENTE, quali porte diventano costanti, costo tolto, knock-out uguale
all'originale. Più guasti: una costante sbagliata deve far fallire T5.

**T6. Risultati** in `docs/rtl-fpga/idee-fable/RISULTATI-TEST3.md` e uscite in `lab/rtl-fpga/idee-fable/risultati/`.

## Verdetto (deciso da Claude, da rivedere)

Regola di Fable sul calcolo tolto **dopo il knock-out** (T4) per A ∩ B, istruzioni dopo la LUT: ≥ 15% VIVA,
< 5% MORTA, in mezzo INCERTA. Accanto: lo stesso con la regola di Fable alla lettera (costo attribuito, T3), il VCPL,
e la velocità con la tabella di `REVISIONE.md` (calcolo tolto → 3,99× / 3,08× di oggi). Se T3 e T4 danno verdetti
diversi lo scrivo. Se un risultato è vicino alla soglia, propongo come arrivarci con i numeri.

## Limiti noti

- Carichi corti (circa 10.700 e 16.300 cicli in [K, N]) e un solo core: un modulo SPENTO qui può svegliarsi con un
  carico più lungo. T5 misura solo lo scambio A ↔ B.
- I 74 moduli fusi nel padre da firtool non hanno un confine: le loro operazioni contano nel padre.
- Il ritorno indietro (rollback) e il controllo in ritardo sull'host non si costruiscono: si misura solo se servono.

## Revisione (plan-eng-review)

Skill gstack `plan-eng-review` (gstack v1.111.7.0, aggiornamento a 1.112.0.0 non fatto: cambierebbe gli strumenti).
- Scope: 2 file nuovi di codice (`knockout.py`, `test_knockout.py`) più un caso FIRRTL e i risultati; nessuna classe
  o servizio nuovo: sotto la soglia di complessità, scope accettato com'è.
- Reality: premesse verificate nel codice (`costo.py`, `--mappa-istanze`, `compila_fpga(f, 1)`, API
  dell'interprete `imposta/valuta/fronte`, `R`, `M`); N_A e N_B MISURATI; nessun lavoro uguale già fatto
  (`git log` della cartella); nessun TODOS.md.
- Architettura: [CRITICAL] (confidence: 9/10) piano T4 — sostituire con costanti anche le porte che passano valori
  nati fuori avrebbe cambiato il resto del chip (1.008 porte su 3.497, MISURATO). Corretto sopra (deciso da Claude,
  da rivedere). Un solo modulo nuovo, nessuna interfaccia pubblica: niente "due forme".
- Qualità: [INFORMATIONAL] (confidence: 8/10) T5 copia lo stato per nome: i registri tolti dal knock-out non si
  confrontano, quelli rimasti sì; scritto in T5.
- Test: mancava una prova scritta a mano → T5-bis (deciso da Claude, da rivedere).
- Prestazioni: tempi di `compila_fpga` su Rocket grande non misurati → piano B già scritto.
- Voce esterna (altra istanza di Claude, Codex non installato), giro 1: NON PULITO. CRITICO radici della pulizia non
  scritte (il risultato andava da 1,7% a 15,3% sullo stesso esempio a seconda della lettura); ALTO k scelto dal
  compilatore che cambia le istruzioni del 6-9%; ALTO la cima risultava SPENTA; BASSO 1.024 e non 1.008 porte nate
  fuori. Tutti corretti sopra (T3, T4).
- Voce esterna giro 2: PULITO (0 CRITICI, 0 ALTI, 1 MEDIO, 2 BASSI): VCPL rumoroso del 5% fra compilazioni, carico
  da cui si costruisce il knock-out in T5, banco di prova nel totale. Corretti sopra; si rileggono con la revisione
  del codice.

## Stima (ore di Claude e di macchina, con il motivo)

| Passo | Claude | Macchina | Motivo |
|---|---|---|---|
| T1 | 10 min | 2 min | due conversioni da circa 30 s |
| T2-T3 | 40 min | 15 min | 30.000 cicli di interprete con circa 3.500 uscite in più |
| T4 | 40 min | 15 min | 8 compilazioni di Rocket grande da circa 110 s (MISURATO dal revisore) |
| T5 | 30 min | 20 min | 4 corse doppie dell'interprete |
| Review e revisori | 1 h | - | skill `review` completa e revisore esterno |
| Totale | circa 3 h | circa 1 h | |

Piano B: se l'interprete con 3.500 uscite in più è troppo lento, uscite solo per le porte delle istanze ai primi 4
livelli e poi scendere solo dove serve. Se `compila_fpga` su Rocket grande non finisce in 20 minuti, si riporta solo
la legalizzazione (T4) e si dice. Se T5 trova una differenza sul carico delle costanti, si cerca l'errore prima di
dare numeri.
