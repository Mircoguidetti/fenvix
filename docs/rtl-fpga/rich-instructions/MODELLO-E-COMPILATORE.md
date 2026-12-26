# Istruzioni più ricche: modello e compilatore, risultati (26/12/2026)

**Cosa vendiamo e a chi** (`../PIANO-v4.md`): ore di simulazione RTL più veloci di Verilator, dentro la CI, a startup di chip. Qui non ci sono numeri di mercato. Spesa: 0 €, nessuna macchina GitHub.

**Esito: funzionano. Il compilatore scrive lr10 intero con le istruzioni nuove in 1.856 cicli, contro i 2.064 di oggi, e il programma dà gli stessi valori del chip.** Le sei prove del piano passano. Il circuito vero non c'è ancora.

## Cosa ha verificato / cosa NON ha verificato
- **Verificato:** i bit delle istruzioni sono gli stessi nel modello e nei circuiti di `circuit.write_machine`, core e corsia, in Verilator (284 programmi); i programmi del compilatore danno i valori del chip, su 901 programmi piccoli e su lr10 intero (30 cicli); un passo sbagliato, messo apposta nel compilatore o nel programma finito, è fermato, tranne quando dà comunque lo stesso valore (3 casi).
- **NON verificato:** il clock vero e lo spazio vero (li dà solo la sintesi); il circuito dentro la shell e il caricatore dell'host in C, che non esistono ancora. La prova contro i circuiti è su macchine piccole, da 1 a 27 core: lr10 intero gira nel modello, non in Verilator.

## 1. Che cosa c'è
Tutto in `lab/rtl-fpga/rich-instructions/`, senza toccare nessun file dell'altro account. Il formato è in `CONTRATTO.md`, il piano in `PIANO-LAVORO.md`.

| Programma | Che cosa fa |
| --- | --- |
| `rich_isa.py` | l'unico posto dove stanno i bit e il significato del passo |
| `rich_model.py` | l'interprete di riferimento, l'esecutore veloce per lr10, la lettura dei file con tutti i controlli, il confronto con il chip |
| `rich_names.py` | il controllo dei nomi: vedi sotto |
| `rich_compile.py` | il compilatore: le opzioni sono quelle di `compile_multi.py`; `--today` spegne le istruzioni nuove |
| `rich_tests.py`, `rich_circuits.py` | le prove |

**Una cosa in più del piano: il controllo parte dalle istruzioni di prima.** Il piano chiedeva di confrontare il programma fuso con quello di prima su valori a caso. Si fa ancora, ma adesso c'è anche una prova che non dipende dai valori: `rich_names.py` dà lo stesso nome a tutti i modi di fare lo stesso passo (SLICE, SHL, SHR, AND con una maschera, un passo dentro un'istruzione, due passi di fila), e il programma finito si confronta con le istruzioni **prima** della fusione. Un errore della fusione è un nome sbagliato, per ogni ingresso e ogni stato.

## 2. Le prove del piano
| | Prova | Esito |
| --- | --- | --- |
| 1 | Parole: ogni istruzione con ogni forma del passo va e torna; tutto il resto è rifiutato | 16.560 parole scritte e rilette uguali (8.640 core, 7.920 corsia); 153.360 istruzioni fuori misura e 536.585 parole sbagliate rifiutate; le parole di oggi non cambiano |
| 2 | Modello contro circuito in Verilator, core e corsia, dalla porta a 64 bit | **284 programmi, 0 differenze**; altri 16 lasciati fuori perché il passo messo a caso li rende non validi per il contratto (`results/circuits.txt`) |
| 3 | Chip piccoli a caso, 1-8 FPGA, con e senza corsia | 1.000 casi, **901 programmi, 0 sbagliati**; gli altri 99 il compilatore li rifiuta perché troppo piccoli o senza posto, come fa oggi |
| 4 | Guasti messi apposta | 200 casi. Nei programmi finiti e nel compilatore: **tutti visti**, tranne 3 che davano lo stesso valore. Nei due interpreti: **ogni tipo di guasto è visto**, ma non in ogni programma (sotto). Nei circuiti: 17 su 17 (`results/circuit-faults.txt`) |
| 5 | lr10 intero | §3 |
| 6 | Istruzioni nuove spente | 200 casi: 179 programmi identici a quelli di oggi, 21 rifiutati da tutti e due |
| in più | File: scritti, riletti, rovinati | 18 casi: 17 programmi riletti uguali; 238 documenti rovinati e 17 file con un bit sbagliato, tutti rifiutati; una coda troppo piena rifiutata, anche con le memorie già piene |

- **Un guasto che non era un guasto.** Il primo giro nei circuiti ne ha lasciato uno non visto. Toglieva un controllo che nella corsia non serve: il bit scelto lo guarda solo un MUX. Al suo posto adesso c'è un guasto vero, il MUX che guarda sempre il bit 0, ed è visto.
- **I guasti nei due interpreti.** Si vedono solo se il programma usa quella parte e se il valore sbagliato arriva a un'uscita: quello di riferimento ne ha visti 890 su 1.140, quello veloce 341 su 405. Due nascosti su tre (205 su 314) sono sul bit del MUX, che molti programmi piccoli non hanno. Qui la prova chiede che ogni tipo di guasto sia visto, e lo è. Chi garantisce il singolo programma è il controllo dei nomi, non l'interprete.
- **I 1.000 chip sono girati in quattro parti da 250.** In due parti non è mai capitata una LUT della corsia con il passo su a, e quelle due da sole escono con "mai successo"; nelle altre due c'è.
- **I valori a caso da soli non bastano.** Nelle prove 4, 28 fusioni sbagliate su 190 passano il confronto sui valori a caso, e le ferma il controllo dei nomi.

## 3. lr10 intero
lr10 è il chip da 100 core, su 8 FPGA da 306 core con la corsia, seme 3, scambio previsto di 1.919 cicli. Il file della prova è `lab/rtl-fpga/rich-instructions/results/lr10-model.txt`.

- **Il compilatore dà 1.856 cicli, gli stessi della misura** (`RISULTATI.md`), con gli stessi numeri FPGA per FPGA. Con le istruzioni di oggi sono 2.064.
- **Il programma dà gli stessi valori del chip:** 30 cicli da stati a caso, 172.243 registri (82.127 cambiati), 9.773 memorie (3.846 cambiate), 43 uscite (26 cambiate), a ogni ciclo. Nessuna differenza.
- **Prima di girare, il file passa da tutti i controlli del contratto.** La coda degli XSEND arriva al più a 12 posti, su 256.
- **Il confronto sa dire di no:** con 5 passi spostati di un bit, su 3.565.246 istruzioni (`wrong_steps.py`), risulta diverso al ciclo 22, su 2 registri, e lì il confronto si ferma. Il revisore esterno è andato avanti fino al ciclo 29: i valori diversi arrivano a 29, anche in core senza guasti; in tutto toccano i core di tre dei cinque guasti. Un errore così può quindi restare nascosto per 22 cicli: la garanzia sul singolo programma la dà il controllo dei nomi.
- **Le istruzioni nuove ci sono davvero:** 1.197.575 su 3.565.246 hanno un passo o un bit del MUX scelto (1.175.875 nei core, 21.700 nella corsia).
- **Tempi:** 67 minuti per compilare, con 2 processi e altre prove in corso; 5 minuti per il confronto.
- **Che cosa non dice:** lo scambio di 1.919 cicli è quello previsto, non quello garantito (il conto prudente del caricatore è 2.651), come nella prova del guadagno.

## 4. Che cosa manca prima di usarle
1. **Il circuito.** Quello della corsia è su `claude/agenti` dalla sera del 26/12, quindi si può cominciare quando Mirco lo dice: il passo nel core e nella corsia, l'ALU nello stadio vuoto, la coda da 256, la porta dell'host per i bit alti. `circuit.write_machine` è la bozza provata qui. Va messo insieme alla divisione del core di `../clock-250/`, che usa gli stessi stadi.
2. **Il caricatore dell'host in C** per i file nuovi.
3. **La sintesi**, che dice clock e spazio veri. A pagamento: serve il sì di Mirco.

## 5. Come si rifà
```
python rich_tests.py all                                    le prove 1, 3, 4, 6 e i file
python rich_circuits.py REPO --count 100                    la prova 2; REPO: questo repository, che viene solo letto (il circuito della corsia è su `claude/agenti` dal 26/12)
python rich_circuits.py REPO --faults --count 8            i guasti nel circuito
python rich_compile.py CHIP.fnx --partition SPLIT.json --torus 18x17 --lane --seeds 3 --L 5 --exchange 1919 --transport 2032 --levels 3 --processes 2 --work FOLDER --out NOME
python rich_model.py CHIP.fnx NOME --cycles 30 --held HELD.json
```

## 6. Revisioni
| Giro | Chi | Critici / alti / medi / bassi |
| --- | --- | --- |
| piano | gstack `plan-eng-review` | 3 critici e 1 informativo, tutti messi nel piano prima di scrivere il codice (`gstack/01-plan-eng-review-lavoro.md`) |
| programmi nuovi | gstack `review`, dieci specialisti e la caccia ai casi limite | 0 critici, 20 informativi, corretti tranne uno. I più utili: il comando che confronta con il chip non rifaceva i controlli del contratto sul file; con le memorie già piene la coda da 256 non era controllata; con 3 stadi il circuito non esiste e il compilatore non lo diceva; a due guasti del piano mancava la prova. La caccia ai casi limite ha confrontato 61.774 coppie di espressioni con lo stesso nome: valori sempre uguali |
| *non corretto, con il motivo* | | `fused()` si rifà a ogni compilazione anche con la cartella di lavoro: circa 160 secondi su 40-60 minuti (stima dello specialista). Tenerlo da parte aggiunge un file da invalidare: non conviene adesso |
| programmi nuovi e questo foglio, senza lr10 | revisore esterno nuovo | **pulito**: 0 critici, 0 alti, 1 medio, 2 bassi, corretti. Il medio: il foglio diceva "tutti visti" anche dei guasti negli interpreti. Con programmi suoi ha rovinato altri file a caso: 1.468 accettati, tutti con i valori giusti del chip |
| lr10 intero e correzioni | revisore esterno nuovo | **pulito**: 0 critici, 0 alti, 1 medio, 2 bassi, corretti. Il medio: una frase di §3 diceva che gli altri quattro guasti non arrivavano a un registro, e non era vero. Ha rifatto da sé il confronto di lr10 con il chip: uguale |
| le ultime frasi | revisore esterno nuovo | **pulito**: 0 critici, 0 alti, 0 medi, 1 basso, corretto con le sue parole |
