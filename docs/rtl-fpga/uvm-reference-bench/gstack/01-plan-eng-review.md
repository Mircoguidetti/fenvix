# plan-eng-review sul piano del banco UVM di riferimento, giro 1 (24/12/2026)

**Verdetto: NON PULITO. 0 CRITICO, 2 ALTO, 2 MEDIO, 2 BASSO.** I due ALTO si chiudono con poche righe nel piano.
Oggetto: `../PIANO.md`, con `../CRITERI.md` e `../SCELTA.md` (commit e7101fea). Il piano non è stato cambiato.

## Cosa ha verificato / cosa NON ha verificato
- **Verificato, facendo girare il chip:** 3×3 di Parendi in Verilator 5.054, dentro `TestHarness`, con un programma scritto per
  questa prova e simile a quello del piano: 6 core, zone private, atomiche, un blocco conteso. Registrati i 5 canali di ogni core e
  i due bus; i controlli 1, 2 e 3 rifatti in Python. Provati anche tre chip rotti.
- **Verificato, leggendo il Verilog di 3×3, 5×5 e lr10:** porte, numero dei core, collegamenti, cache, ROM di avvio.
- **NON verificato:** il banco UVM (non esiste ancora); il reset sincrono e `FnxTop` (ho usato il chip originale); 5×5 e lr10 in
  corsa; tempo e memoria di lr10; che le uscite in più "nel Verilator non contano" (PIANO r. 68: nessuna misura).
- Programmi e tracce sono in `/tmp/rev-uvm`, che non resta: i numeri che servono sono qui.

## Problemi

### 1. ALTO. La fine della prova non è definita: falso errore sul chip giusto, attesa infinita sul chip rotto
PIANO r. 40 ("niente resta aperto alla fine"), r. 24, r. 50. Confidenza 9/10.
- **Falso errore.** Quando il core 0 scrive "test finito", quella stessa scrittura è ancora aperta sulla sua porta. Chip giusto,
  due programmi: 1 e 2 richieste aperte in quel momento (ciclo 27.430: core 0, scrittura a `0x60000000`; ciclo 30.122: la
  scrittura più una lettura di istruzioni a `0x80000100`).
- **Attesa infinita.** Il chip giusto finisce al ciclo 30.124. Con una `ReleaseAck` persa, o con un permesso troppo forte, il core 0
  aspetta per sempre: fermato da me a 100.000 cicli. Sono due dei quattro guasti della prova 3, e il controllo "alla fine" non parte
  mai. Il piano non ha un limite di cicli.
- **Correzione:** dopo "test finito" si aspetta che le richieste aperte vadano a zero, al massimo N cicli, poi si controlla. In più
  un limite di cicli totale e un limite per ogni richiesta aperta: se scattano danno `UVM_ERROR` con core, canale e indirizzo, e la
  corsa si chiude con il riepilogo UVM.

### 2. ALTO. Con un programma in 64 KiB l'agente memoria resta senza lavoro dopo l'avvio
PIANO r. 26 ("Sta in 64 KiB"), r. 45, r. 52. Confidenza 9/10.
- La L2 è di 64 KiB nel 3×3, nel 5×5 e in lr10 (ROM del chip: `cache-size 0x10000`, `cache-sets 0x80`, blocchi da 64 byte, quindi 8
  vie). 64 KiB in fila sono 8 blocchi per ogni gruppo di 8 vie: prima o poi ci stanno tutti e la memoria non serve più.
- **Misurato su `mem_tl_0`, letture + scritture ogni 10.000 cicli:**

| Programma | 0 | 10.000 | 20.000 | 30.000 | 40.000 | 50.000 | 60.000 | 70.000 |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| salti dentro 64 KiB | 361 | 168 | 72 | 40 | 14 | 6 | 2 | 0 |
| salti dentro 128 KiB | 538 | 528 | 569 | 549 | 551 | 548 | 518 | fine |

- **Conseguenza:** con `+AGENTS=1`, che è solo la memoria, in un test lungo si misura un agente fermo. I ritardi a caso (prova 4) e
  i 3 semi agiscono solo all'avvio. Il controllo 5 passa lo stesso, perché conta anche l'avvio.
- **Correzione:** il programma usa tutti i 128 KiB del chip (`memory@80000000`, `0x20000`), con più di 8 blocchi per gruppo della
  L2. Il controllo 5 chiede traffico, letture e scritture, in ogni finestra di cicli fino alla fine.

### 3. MEDIO. Il numero `source` da solo non dice a quale richiesta va una risposta
PIANO r. 40 ("ogni richiesta ha la sua risposta"). Confidenza 9/10.
- La cache dati usa `source` 0 sia per chiedere un blocco (canale A) sia per restituirne uno (canale C), nello stesso momento: 709
  volte su 718 restituzioni nel chip giusto. Esempio: core 0, ciclo 29.740 `ReleaseData` di `0x80003440`, ciclo 29.753 `Acquire` di
  `0x80007440`, tutti e due con `source` 0.
- Un monitor con una tabella per `source` darebbe falsi errori o legherebbe la risposta sbagliata.
- **Correzione:** scrivere nel piano: due tabelle per porta, una per A (si chiude con `Grant`, `GrantData`, `AccessAck`,
  `AccessAckData`, `HintAck`) e una per C (si chiude con `ReleaseAck`).

### 4. MEDIO. "Un permesso sbagliato" può essere un guasto che nessun controllo vede
PIANO r. 50. Confidenza 9/10. Provati i due versi, cambiando `MSHR.sv` r. 972:
- **Più debole** (sola lettura dove la L2 darebbe la scrittura): test finito, 0 violazioni di coerenza, 0 errori sui dati, solo più
  lento (36.299 cicli contro 30.124). TileLink lo permette, quindi non è un vero guasto: la prova 3 fallirebbe.
- **Più forte** (scrittura data mentre altri hanno una copia): 19 violazioni guardando 6 core, 3 con 2 core, 0 con 1 core.
- **Correzione:** scrivere il guasto così: "la L2 dà il permesso di scrittura a chi chiede in lettura, mentre un altro core ha una
  copia". Si vede da 4 agenti in su. Il controllo 1 aggiunge: chi chiede la scrittura (`NtoT`, `BtoT`) riceve `toT`.

### 5. BASSO. Sul 5×5 e su lr10 il controllo dei dati comuni non parte mai
PIANO r. 43 e 49. 22 agenti sono 20 core su 22 nel 5×5 e 20 su 97 in lr10, e il controllo vale solo se si guardano tutti. La regola è
giusta: guardando 2 core su 6 nel chip giusto, senza la regola, ho avuto 35 falsi errori.
**Correzione:** una corsa in più sul 5×5 con 24 agenti; ogni corsa stampa quali controlli sono attivi e quanti blocchi hanno visto.

### 6. BASSO. Il ciclo di `TestHarness` non è un controllo del banco UVM
PIANO r. 26. La memoria di `TestHarness` ha tempi suoi, e quelli del banco sono a caso: i cicli non possono essere uguali. In più
`SimMMIOToHostSnooper.sv` stampa una riga a ogni ciclo dopo una scrittura diversa da "test finito" (il suo `wen_q` non torna a 0):
3.263 righe per 6 risultati.
**Correzione:** da `TestHarness` si prende solo l'esito. I risultati dei core stanno sotto 1 KiB da `0x60000000`, perché guarda solo i
bit 9-3 dell'indirizzo e oltre si confonde con "test finito".

## Obiezioni cercate e cadute (il piano regge)
- Le porte dei core si possono copiare con un `assign`: in 3×3, 5×5 e lr10 sono 42 fili e 435 bit per core, tutti nomi semplici, e
  l'ordine delle istanze è quello del numero del core. "Circa 440 bit" è giusto.
- Le porte di `DigitalTop` sono identiche nei tre chip.
- Tutti i core partono da soli: la ROM salta a `0x80000000` senza aspettare un interrupt. Era il programma di Parendi a fermarli.
- Il controllo di coerenza non dà falsi errori: 0 violazioni sul chip giusto, sia contando i permessi dal primo pezzo sia
  dall'ultimo. Fra l'ultimo pezzo reso da un core e il primo dato all'altro passano almeno 39 cicli (in questa prova).
- Il controllo dei dati è giusto: 1.006 blocchi, 0 errori guardando tutti i core.
- I controlli interni del chip non fermano la corsa prima di UVM con il permesso troppo forte: accesi, nessuno è scattato.

## Schema e prove che mancano
```
programma -> core -> porta TileLink del core -> rete -> L2 -> mem_tl_0  -> agente memoria   [problema 2]
                          |                              \-> mmio_tl_0 -> agente mmio, "test finito" [problema 1]
                          \-> agente passivo -> scoreboard: protocollo [1, 3]  coerenza [4]  dati [5]  risultati
```
| Percorso | Prova nel piano | Manca |
| --- | --- | --- |
| chip giusto finisce | sì (1, 2, 4) | attesa delle richieste aperte |
| risposta persa | sì (3) | limite di cicli, altrimenti silenzio (**buco critico**) |
| permesso sbagliato | sì (3) | il verso del guasto |
| scritture in memoria per tutta la corsa | no | programma da 128 KiB, minimo per finestra |
| dati comuni a tutti | solo 3×3 con 8 agenti | 5×5 con 24 |

## Passi della skill
- **Portata:** accettata com'è. Architettura 1 problema (n. 1), qualità 2 (n. 3 e 6), prove 2 (n. 4 e 5), prestazioni 1 (n. 2).
- **Due forme:** uscite copiate su `DigitalTop` (piano) o monitor legati ai moduli interni con `bind`. Resta la prima: il guscio vede
  solo le uscite, e l'elenco delle porte lo ricava lo script.
- **Decisioni (deciso da Claude, da rivedere):** D1-D6 = le correzioni dei problemi 1-6, tutte raccomandate. Le applica chi scrive il
  piano.
- **Lavori:** T1 (P1) fine prova e limiti; T2 (P1) programma da 128 KiB e traffico per finestra; T3 (P2) due tabelle; T4 (P2) guasto
  del permesso; T5 e T6 (P3). In fila, stesso banco: niente lavoro in parallelo. TODO: nessuno.
- **Fuori:** guscio, pacchetti UVM, costo per agente (come nel piano). **Già esistente da riusare:** `prepara.sh`, `involucro.py`, banchi di
  `g0-u0/`.
- **Non fatto:** programmi di gstack non configurati (modo ridotto, nessun registro salvato, `./setup` non lanciato perché vietato);
  seconda voce esterna non disponibile (`codex` non c'è e non potevo lanciare altri agenti). Il revisore esterno resta da fare.

## GSTACK REVIEW REPORT

| Review | Trigger | Why | Runs | Status | Findings |
|--------|---------|-----|------|--------|----------|
| CEO Review | `/plan-ceo-review` | Scope & strategy | 0 | — | — |
| Outside Review | codex | Independent 2nd opinion | 0 | unavailable | — |
| Eng Review | `/plan-eng-review` | Architecture & tests (required) | 1 | ISSUES OPEN (not persisted) | 6 issues, 1 critical gap |
| Design Review | `/plan-design-review` | UI/UX gaps | 0 | — | — |
| DX Review | `/plan-devex-review` | Developer experience gaps | 0 | — | — |

- **OUTSIDE COVERAGE:** codex, plan-review, unavailable (non installato; agente interno vietato in questo incarico).
- **VERDICT:** NOT CLEARED, eng review required: chiudere i problemi 1 e 2, poi un altro giro.

NO UNRESOLVED DECISIONS
