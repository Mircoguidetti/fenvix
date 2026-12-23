# Quanti riporti spezzano i calendari pubblicati della corsia: piano (23/12/2026)

**Cosa vendiamo e a chi** (`../PIANO-v4.md` r. 40-42): ore di simulazione RTL più veloci di Verilator, dentro la CI, a startup di chip. Qui non ci sono numeri di mercato.
Costo 0 €. Chiesto dal coordinatore il 23/12, 07:07 ora italiana. Solo il conto: niente rimisure, niente file di altri toccati.

## Cosa ha verificato / cosa NON ha verificato

- **Verificato** (letto nel codice): il compilatore tiene insieme le catene di riporto (`dividi.Grafo` r. 50-53); `calendario_corsia.divisione_con_corsia` sposta le istruzioni una a una (r. 100-108), `assegna_separati` e
  `divisione_da_gruppo` pure; un `SEND` porta il valore e azzera il riporto (ISA §4); `verifica` guarda tempi, posti e rete, non i riporti.
- **Verificato** (prova): i due chip rifatti hanno la stessa impronta dei `.json` pubblicati (`5bacdd29…`, `c85b82ce…`) con il convertitore del 19/12 (commit 670f5008; quello di oggi rifiuta il Rocket piccolo, regola Q5).
  Il conto trova i 2 legami spezzati già noti su 879 nel vecchio calendario della FPGA 5 di lr10, 0 in quello corretto, e 3 guasti messi apposta (`prova_conto.py`).
- **Cercato, non c'è:** un conto già fatto (`docs/rtl-fpga/`, `lab/rtl-fpga/`, storia del ramo). `../corsia-lr10/RISULTATI.md` §6 dice "non misurato".
- **NON verificato:** quanti sono. È la domanda.

## La domanda

Un `ADDC`/`SUBB` legge il riporto di un'altra istruzione (campo `c`), un `GETC` pure (campo `a`). È un **legame**. È **spezzato** se nel calendario finale le due istruzioni stanno in core diversi: il riporto arriva 0.
Quante catene e quanti legami sono spezzati in ogni calendario pubblicato con la corsia di PicoRV32 (k 16, poi k 4) e di Rocket piccolo (k 64)?

## Come

1. `conta_riporti.py` rilancia la corsa pubblicata con lo stesso programma, le stesse opzioni e lo stesso seme, usato da fuori. Si aggancia a `verifica`, che la corsa chiama su ogni calendario di cui pubblica il VCPL (a lista, piani B 1, B 2, B 3).
2. **Il calendario contato è quello pubblicato:** tutti i numeri rifatti (VCPL a ogni passo, istruzioni nella corsia, nodi, limiti, registri: tutto tranne tempi e memoria) e l'impronta del chip devono essere uguali a quelli
   pubblicati, altrimenti il programma si ferma. Il compilatore e il modello del giro 4 non sono cambiati da allora (`git diff 7ecb292f HEAD` vuoto su `fase2/compilatore` e `luce-giro4`).
   Per `separati_da_gruppo` la corsa controlla solo il VCPL del piano B 1 (889) e non quello a lista (913): grafo e core sono gli stessi, quindi il conto vale per tutti e due.
3. Conta dai nodi finali (istruzione, core), divisi per dove passa il riporto: normale → corsia, corsia → normale, **corsia → corsia** (solo in `separati`: è il caso in più dedotto dalla lettura).
   Controlla anche che il compilatore senza corsia ne abbia 0 e che ogni riporto spezzato passi davvero da un `SEND`.
4. **`separati` con la correzione di lr10:** sullo stesso insieme di istruzioni applica `con_catene` e conta quante catene `assegna_separati` divide ancora fra core veloci. Solo la divisione, nessun calendario; non per `separati_da_gruppo`,
   che assegna i core in un altro modo (`assegna_da_gruppo`): lì vale il conto corsia → corsia del punto 3.
5. **Le verifiche lascerebbero passare l'errore?** (a) `verifica` su ogni calendario contato: si scrive cosa rende; (b) `verifica_banchi` su ogni calendario con i banchi (la corsa pubblicata lo guarda solo sul B 2);
   (c) `prova_da_capo.py` rifatta in Verilator, contando i legami spezzati proprio nel calendario che usa: se ce ne sono e dice "0 diverse", li lascia passare. Usa solo la forma `gruppo` del piano B 2: se lì sono
   zero, la risposta è "non provato", non "sì".
6. **Fa danno?** Un ciclo del chip con stato, ingressi e memorie a caso, eseguito giusto e poi con il riporto a 0 nei legami spezzati, 1.000 volte sul PicoRV32 e 200 sul Rocket: in quanti cicli si perde un riporto che valeva 1 e in quanti cambia il
   risultato. Zero non vuol dire innocuo: uno stato a caso può non passare mai di lì.
   Il ciclo giusto è controllato contro l'interprete della fase 1 (`prova_esegui.py`: 0 valori diversi).
7. **Secondo modo:** ogni calendario contato si scrive in un file di testo e `conta.sh` (awk, senza Python) rifà il conto; `corri.sh` si ferma se i due non sono uguali calendario per calendario o se
   manca una corsa. È indipendente nel conto, non nei dati: istruzioni e core li scrive lo stesso Python. `con_catene` e la divisione per tipo hanno un conto solo.

Corse (14, `corri.sh`): PicoRV32 k 16 (4 varianti), k 16 con i banchi (gruppo con 4 e 2 copie, due gruppi), prova da capo, k 4; Rocket piccolo Lf 2, Lf 4, 16 posti, `dagruppo`, con i banchi (gruppo, due gruppi), prova da capo Lf 2 e Lf 4.

## Come si legge il risultato, scritto prima

- **Tutti zero:** nota valida solo per le corse contate.
- **Non zero:** si elencano i VCPL pubblicati che vengono da un calendario con riporti spezzati. Quei numeri descrivono un programma che sbaglierebbe i conti: non si ritirano e non si correggono qui, si segna che vanno rifatti con
  la catena intera, e si scrive la rimisura più piccola che basta. Non si avvia.
- **La raccomandazione sulla corsia** (`../corsia-lr10/RISULTATI.md`) usa calendari con la catena intera, tutti con 0 riporti spezzati (`ricontrolla.py`): cambia solo se si scopre che lì c'è un caso non coperto.
- **Se `separati` resta spezzato anche con `con_catene`:** si scrive che lì la correzione di lr10 non basta, e cosa serve.
- Quanto cambierebbe il VCPL non si misura e non si indovina. Il solo dato vicino (lr10, FPGA 5, 315 core: 2.029 prima, 2.027 dopo la correzione) si riporta con la sua etichetta e non si estende.

**Fuori:** 16 PicoRV32, Rocket grande, Rocket a 6 core, Rocket a 64 core. Si dice che non sono contati.

**Tempo** STIMATO dai tempi pubblicati: circa un'ora di macchina con 4 processi, più le revisioni. **Piano B:** se una corsa non ridà il numero pubblicato, si rifà con l'albero dei file del 19/12 (`git archive 670f5008` o il commit che l'ha pubblicata).

## Revisioni del piano

| Giro | gstack `plan-eng-review` | Revisore esterno | Esito |
| --- | --- | --- | --- |
| 1 | 0 CRITICO, 1 ALTO, 4 MEDIO, 3 BASSO (`gstack/01-…`) | 0 / 0 / 2 / 3 (`gstack/02-…`) | NON PULITO: 5 corse su 14 non partivano, una corsa fallita restava nascosta, il secondo conto non era confrontato. Corretti tutti |
| 2 | 0 / 1 / 0 / 0 (`gstack/03-…`) | 0 / 0 / 1 / 2 (`gstack/04-…`) | il conto è giusto; la prova da capo usava una cartella fissa in `/tmp` e si fermava. Corretto, con i due bassi |
