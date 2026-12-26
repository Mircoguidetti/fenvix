# gstack `plan-eng-review` sul piano "lr10 dal reset alla fine con i programmi nuovi" (26/12/2026)

**Esito: non pulito. 0 critici, 3 alti, 6 medi, 2 bassi.** L'impianto regge: P3 si può fare e può fallire davvero. Da correggere prima delle corse sono soprattutto P5 e P6: una regola è sbagliata, le altre non dicono quando si fallisce.

**Come:** gstack 1.115.0.0, commit `759ed424`, `plan-eng-review/SKILL.md` e le sue sezioni `preamble.md` e `review-sections.md`, applicate a mano. Obiettivo: `../PIANO.md`, sul commit `dd8dc4df`. Il codice in `lab/rtl-fpga/lr10-v4-run/` non è stato guardato.
**Saltato:** avvio e telemetria, rete (Aside, ricerche, `git fetch`), domande all'utente, seconda voce (vuole un altro agente), ricerca di documenti di progetto, memoria e lezioni di gstack, registro delle revisioni, file del piano di prova e dei compiti. Le correzioni sono proposte: nessuna è stata approvata o applicata.
**Provato qui:** 8 programmi piccoli a caso di `multi-fpga/tests.py` (2-8 FPGA) nei modelli di riferimento, 12 cicli l'uno. Niente su lr10. Conf. = quanto sono sicuro, su 10.

## Rilievi

### ALTO 1. P5: la regola delle pause è sbagliata in due casi su programmi giusti (conf. 10)
- **Piano, riga 27:** "**zero pause** con trasporto X; pause con trasporto più lungo".
- **Più lungo di X non vuol dire pausa.** Il compilatore scrive la scadenza più larga possibile: "it costs nothing, and forgives a slower exchange" (`emit_multi.py:56`). Il limite vero è `exchange_tolerated`. Su lr10 `words-1` con X = 1.919 è sempre più alto: da 1.942 a 2.375 in 12 programmi su 12 (`github/results/run2-86c3a8fd2.txt`). MISURATO qui: con X + 1 zero pause in 3 programmi su 8.
- **Con trasporto X le pause ci sono, all'avvio, se gli ingressi viaggiano.** `tests.py:127` conta "without the start and the end of a run". MISURATO qui: con ingressi mandati a ogni ciclo, da 2 a 583 pause in 8 programmi su 8; con ingressi fermi, 0 su 8. Il chip a 6 core dal reset riceve il programma dagli ingressi.
- **Correzione:** usare la regola già scritta in `tests.py:201-208`: zero pause con trasporto = `exchange_tolerated`, almeno una con `exchange_tolerated` + 1. Ingressi fermi; se viaggiano, si toglie l'avvio come fa `six_more`.

### ALTO 2. P5: non dice quanti cicli, e così non può fallire (conf. 8)
- **Piano, righe 27 e 30:** "chip a 6 core e finestre corte di lr10"; per lr10 vale "quello che ci sta in 5 ore". Per il chip a 6 core la durata non c'è, e per lr10 non c'è un minimo.
- **Conto (STIMATO)** dai 325 giorni di `lavori-lanciabili/gstack/34-gstack-26-12.md:31`: 57 secondi per ciclo di lr10, quindi circa **315 cicli in 5 ore**, da dividere fra 2 programmi e 3 trasporti: una cinquantina l'uno. Il chip a 6 core (320.296 istruzioni nel programma di prima) fa circa 4,5 secondi per ciclo: gli 83.331 cicli interi sono **più di 4 giorni** per ogni caso.
- **Correzione:** scrivere prima il minimo. Proposta: lr10, almeno 30 cicli per ognuno dei 6 casi, da almeno 2 punti con i core al lavoro; 6 core, almeno 500 cicli per caso, a finestre. Sotto il minimo P5 è "non fatta", non "passata".

### ALTO 3. P6 non ha numeri, e un guasto a caso può non avere effetto (conf. 9)
- **Piano, riga 28:** "un'istruzione cambiata a caso, un bit di un registro a metà corsa"; passa se "le impronte dei registri di P3 li vedono".
- **Prova:** nel lavoro prima 33 guasti su 112 non li ha visti nessuna prova, e non si sa se cambiano qualcosa (`lr10-all-cores/RISULTATI.md:21`). Con un guasto solo la prova può fallire con lo strumento giusto, o passare scegliendone un altro. Lo stesso per un registro di passaggio, che viene riscritto prima di essere letto. Le impronte dei registri sono lo strumento nuovo su cui poggia P3: questa è la sua unica verifica.
- **Correzione:** elenco fissato da un seme, per esempio 50 istruzioni e 20 bit di registri **con un nome**, sul chip a 6 core, più 3 su lr10 che si fermano alla prima differenza. Passa se: ogni bit di registro con nome è visto nel ciclo in cui è messo; ogni istruzione che cambia lo stato finale è vista anche dalla serie; le altre si contano e si scrivono.

### MEDIO 1. P5 usa stati che, con le regole del piano, non può avere (conf. 8)
- **Piano:** P5 parte "da stati salvati nella corsa P3" (riga 27), ma "Lo stato salvato non si pubblica, quindi una corsa sta tutta in un lavoro da 6 ore" (riga 34).
- **Conto:** P3 (1,1-4,5 ore), più conversione e compilazione (516 e 2.079-2.961 secondi, nei log), più 5 ore di P5: non sta in 6 ore. Se P3 gira su GitHub, i suoi stati spariscono con la macchina.
- **Correzione:** P5 rifà con `run_v4` solo il tratto fino alla finestra e controlla che l'impronta dei registri sia quella di P3 a quel ciclo. Oppure P3 e P5 girano nel container. Lo stato entra nei modelli con `ripristina` (`modello_v4.py`), non con `deposita`, che rifiuta le memorie senza `loadable`.

### MEDIO 2. Ripartenza, thread e fermate di `run_v4` non hanno una prova (conf. 9)
- **Piano, riga 17:** "si salva e riparte. Si ferma se un indirizzo esce dalla memoria o se si legge una parola con una scrittura in volo". Nessuna riga da P1 a P6 lo prova, ma la riga 30 permette di fare P3 a pezzi.
- **Correzione**, in P1: una corsa spezzata in 3 dà la stessa traccia e la stessa serie di una intera; 1 e 4 thread danno lo stesso; un programma rovinato apposta per ognuna delle due fermate deve fermarsi con quel messaggio.

### MEDIO 3. P1 e P4 non dicono quanti casi (conf. 9)
- **Piano, righe 23 e 26:** "chip a caso da 1 a 8 FPGA"; "ritardi a caso"; "una finestra che comprende l'inizio del lavoro dei core". Mancano numero di chip, cicli, semi dei ritardi, fine della finestra. Per la fine, "stato uguale" non dice a che cosa.
- **Perché conta:** le prove del programma host arrivano a 3 FPGA (`host-v4/README.md`, "1-3 FPGAs"): con 8 è la prima volta, e un seme solo è poco.
- **Correzione:** per esempio 300 chip, almeno 20 con 8 FPGA per tipo, 8 cicli; P4 con 3 semi sul chip a 6 core e 1 su lr10; finestra fino a un ciclo scritto prima; stato confrontato per nome con `run_v4` allo stesso ciclo.

### MEDIO 4. Manca una cosa chiesta al lavoro 2 (conf. 9)
- **Incarico, `CONTROLLO-26-12.md:98`:** "Che cosa manca rispetto a `../compilatore-v4/PASSAGGIO.md` §5 lo dice il lavoro 2, che usa il caricatore vero". Nel piano `PASSAGGIO` non compare.
- **Correzione:** una riga nel §4: i punti di quel §5, uno per uno, con chiuso / resta / non provato e la prova. Costa solo lettura.

### MEDIO 5. Su lr10 i registri non sono mai confrontati con il chip, e il piano non lo dice (conf. 8)
- **Piano, riga 17:** i due programmi "sono compilati in modi diversi e devono dare la stessa serie". È vero solo in parte: la prima metà del compilatore è la stessa (`compile_multi.py:271`), e con la stessa divisione dà lo stesso risultato con e senza corsia (`work_folder.py:130`). Un errore lì darebbe due serie uguali e sbagliate: resterebbero a vederlo i 40 segnali, fermi in 27 finestre su 50 (`lr10-all-cores/RISULTATI.md:20`).
- **Correzione:** scriverlo fra i limiti. Meglio ancora, e costa poco: da 2 stati della corsa P3, 50 cicli contro l'interprete del chip, tutti i registri per nome (100 cicli hanno preso 222-238 secondi, `local-100-cycles.txt`).

### MEDIO 6. Non si misura prima quello che c'è già (conf. 9)
- **Incarico, riga 40:** "Per prima cosa si misura quanto dura, anche con quello di `multi-fpga/`". Il piano (riga 33) misura solo il motore nuovo, e i "30-100 cicli al secondo" non hanno una fonte.
- **Prova:** sullo stesso lr10 il motore di prima, con 4 thread, fa **128,6 cicli al secondo**, cioè 1,1 ore (`lr10-all-cores/results/lr10-model.txt`).
- **Correzione:** 200 cicli con `fast_multi` senza leggere lo stato, e scrivere il numero. Citare i 128,6 come base e dire sotto quale velocità si passa al container.

### BASSO 1. "Il programma scelto dal lavoro 3" non è un programma (conf. 8)
- Il lavoro 3 sceglie una **divisione** (`CONTROLLO-26-12.md:45`). Restano seme, scambio (1.919 o 2.700) e core (324 o 330): `github/lr10.sh` ne scrive 2 con la corsia e 4 senza, per ogni seme.
- **Correzione:** fissare adesso: X = 1.919, 324 core senza corsia e 306 con, il seme con meno cicli; scrivere le impronte dei file prima di P3.

### BASSO 2. Il revisore esterno non è nel piano (conf. 9)
- `CONTROLLO-26-12.md:106`: ogni thread "passa da gstack e da un revisore esterno". Nel piano non c'è. **Correzione:** una riga con i giri e quando si chiude.

## Le prove mostrano quello che il lavoro chiede?
| Richiesta | Prova | Giudizio |
| --- | --- | --- |
| lr10 intero, segnali uguali a ogni ciclo | P3 | **sì.** `bus_fingerprint.py` controlla anche fine e valore 1; `check_memory.py` la memoria |
| Con e senza corsia | P2, P3 | sì, con il limite del medio 5 |
| Ritardi, finestre e 6 core | P5 | non ancora: alti 1 e 2, medio 1 |
| Caricatore vero e host con 8 FPGA, senza corsia | P4 | sì, dopo il medio 3. `model.cpp` accetta 8 FPGA; i suoi ritardi cambiano l'ordine, non contano cicli |
| Durata misurata prima; che cosa resta di A3 | nessuna | mancano: medi 6 e 4 |

**Resto della revisione.** Architettura: motore nuovo ragionevole, una FPGA per thread va bene perché si parlano solo a fine ciclo. Codice e prestazioni: nessun altro rilievo. Fuori dal lavoro, giusto: FPGA vera, clock, host con la corsia. Lavoro in fila, niente da dividere.
