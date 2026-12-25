**NON PULITO.** 0 CRITICO, 1 ALTO, 3 MEDIO, 2 BASSO.

# gstack `plan-eng-review` su `PIANO.md` (25/12/2026)

- **Piano guardato:** `docs/rtl-fpga/uvm-bench-wrapper/PIANO.md`; incarico: paragrafo 3 e testo 3 di `CONTROLLO-25-12-prossimi-lavori.md`.
- **Modo:** gli script di gstack non sono installati, quindi modo ridotto: niente telemetria, registro e configurazione iniziale. Il revisore esterno della skill è **saltato qui**: gira a parte. Le scelte sono "deciso da Claude, da rivedere".
- **Il piano non è stato cambiato.** Le correzioni sotto sono proposte.

## Cosa ha verificato / cosa NON ha verificato
- **Verificato:** lettura di `genera.py` (uguale al commit 73e28dc2), `confronto_casuale.py`, del banco e del chip in `/tmp/w/chip`; due prove piccole con le funzioni vere di `genera.py`; conti sui file di risultati già salvati.
- **NON verificato:** nessun chip costruito e nessuna corsa (Verilator non era ancora pronto). La velocità del guscio a 6 core è un calcolo, non una misura.

## Le due domande
**Una prova può passare con il guscio sbagliato?** La 2 da sola sì (difetto 2). L'insieme no, per quanto ho trovato: la 3 confronta tutte le porte a ogni ciclo, con circa 171.000 cicli per corsa.
**C'è un punto dell'incarico senza prova?** I punti da 1 a 6 hanno la loro. Il punto 7 non è nella tabella (difetto 6).

## Difetti

### 1. ALTO: con il nome `fnx_fault_sel` il guscio guasto non si genera
Sicurezza 10/10. Il piano, paragrafo 1, chiama così il nuovo ingresso. `genera.py` rifiuta ogni porta che comincia con `fnx_` (r. 69 e 1219):

> `RISERVATI = re.compile(r'fnx_')`
> `if not NOME_OK.match(n) or RISERVATI.match(n):`

Provato con la funzione vera `classifica`, un ingresso da 3 bit:
```
fnx_fault_sel -> ErroreGuscio: porta fnx_fault_sel: nome che il guscio generato non sa scrivere (o che comincia con fnx_)
fault_sel     -> ([('fault_sel', 3)], [])
```
**Vale anche per i nomi interni.** La riga 1925 ferma ogni nome `fnx_` o `FNX_` scritto nei moduli del chip. `faults.py` ne usa molti (`fnx_acks`, `fnx_drop`, `fnx_d_valid`, `fnx_flip`). Provato: `_marked_names` su un modulo con `fnx_acks` e `fnx_drop` li restituisce tutti e due, e il controllo li rifiuta. Questa fermata arriva dopo il confronto e la compilazione, quindi dopo decine di minuti.

**Conseguenza:** `wrapf` non esiste e la prova 4c non si può fare.
**Correzione:** nessun nome `fnx_` nel chip `fault`: porta `fault_sel`, fili `flt_...`. In `tiles_connect.svh`: `.fault_sel(fnx_fault_pkg::sel[2:0])`; il package resta solo dalla parte del banco. Prima della generazione lunga, un `grep` che non trovi nomi `fnx_` o `FNX_` nei file dati a `genera.py`.

### 2. MEDIO: le prove 1b, 2 e 2b possono passare con il chip fermo
Sicurezza 9/10. Il piano riduce i cicli "dopo aver misurato quanto dura", senza un minimo.
- La L2 accetta richieste solo quando ha finito di pulirsi, 128 cicli dopo il reset (`Directory.sv` r. 306: `assign io_ready = wipeCount[7];`).
- Ho rifatto i tre modi di reset di `confronto_casuale.py` (seme 7) e contato il tratto più lungo senza reset:

| Cicli | Tutto a caso | Reset rari sempre | Reset rari nel primo quarto |
| --- | --- | --- | --- |
| 100 | non contato, al massimo 100 | 97 | 87 |
| 1.000 | non contato | 106 | 753 |
| 8.000 | 13 | 201 | 6.043 |

**Controesempio:** con `--cicli-confronto 100` la L2 non si apre in nessuna corsa, ma `genera.py` esce con 0 e il resoconto dice "100 cicli uguali". La riga 2 passa. Con 8.000 cicli il modo "tutto a caso" non la apre comunque.

**Secondo buco della riga 2:** se i nomi dei registri non si traducono, `confronto_casuale.py` confronta solo le uscite, esce lo stesso con 0 e scrive `SOLO SULLE USCITE`. Il piano non dice che cosa fare in quel caso.

È MEDIO perché la prova 3 copre comunque il guscio, con traffico vero.
**Correzione:**
- riga 2: almeno 1.000 cicli per corsa; il numero di registri e memorie confrontati è maggiore di zero e scritto. `SOLO SULLE USCITE` non passa da solo: si scrive come limite;
- righe 1b e 2b: contare le richieste accettate su `mem` e su `mmio` e le risposte prese. Almeno una corsa deve averne più di zero su `mem`. Se `mmio` resta a zero, si scrive.

### 3. MEDIO: manca `--rapporto`, quindi gli avvisi del convertitore si perdono
Sicurezza 9/10. Il paragrafo 2 elenca `--fnx`, `--verilog` e `--accetta-rapporto`. Senza `--rapporto`, `genera.py` (r. 2410) scrive solo:

> `the FNX-IR comes from --fnx without --rapporto: what its converter dropped or warned about is not known`

e `--accetta-rapporto` accetta anche questa riga. Gli `assert` si vedono lo stesso, perché si contano dal Verilog. Si perdono invece gli avvisi sulle memorie con un indice che può uscire: sono i casi in cui `genera.py` dice che il motore può andare diverso. La prova G4 passa `--rapporto` (`prova_g4.sh` r. 51). `converti_lr10.py` stampa gli avvisi ma non ha un'opzione per salvarli.
**Correzione:** un piccolo script nella cartella del lavoro chiama lo stesso convertitore e salva il rapporto in JSON, con le voci `scartate` e `avvisi`; poi `--rapporto`. In `RISULTATI.md` l'elenco di quello che si è accettato.

### 4. MEDIO: le corse sul guscio sono lunghe, e 6 superano il limite di `run.sh`
Sicurezza 7/10: la velocità è calcolata, non misurata.
- **Misura già salvata** (`lab/rtl-fpga/g4/risultati/grande.txt`): guscio da 31.502 operazioni, 24.215 cicli in 57,461 s, cioè 421 cicli al secondo.
- **Calcolo:** il chip a 6 core ha 188.842 operazioni. Se il tempo cresce con le operazioni: 421 × 31.502 / 188.842 = **circa 70 cicli al secondo**.

| Che cosa | Cicli | Tempo calcolato |
| --- | --- | --- |
| Una corsa normale | 171.033 | circa 41 minuti |
| Una corsa che arriva al limite di cicli | 300.001 | circa 71 minuti |
| Prove 3 e 4c insieme (senza contare 3 corse che nel file non hanno il ciclo di fine) | 7.655.425 | circa 30 ore di un processore, 7,6 ore se 4 insieme non si rallentano |
| Prova 6, solo 3 corse del guscio a 1 agente e 3 a 8 | circa 1.026.000 | circa 4 ore a macchina libera |

`run.sh` ferma ogni corsa dopo 3.600 s (`timeout "${LIMIT:-3600}"`). Nei risultati del banco 6 corse su 32 arrivano al ciclo 300.001: sul guscio sarebbero chiuse prima della fine e segnate FAIL. L'errore si vede, ma costa ore. Il rimedio del piano, "si dividono in parti brevi", divide la lista e non la singola corsa, che non si può interrompere e riprendere.
**Correzione:**
- misurare i cicli al secondo su una corsa breve (`+MAX_CYCLES=2000`) appena `wrap` esiste, prima di lanciare le altre;
- `LIMIT` scelto da quella misura, con margine;
- ogni corsa scrive subito la sua riga, e lo script salta quelle già fatte;
- prova 6: fermare chip e guscio allo stesso numero fisso di cicli, per esempio 20.000, perché serve il tempo per ciclo e non la corsa intera.

### 5. BASSO: i 6 fili `z` si possono dire "non usati" leggendo il chip
Sicurezza 9/10. Il piano dice di no. Ho seguito i 6 moduli in cui entrano: sono tutti `OptimizationBarrier`, senza registri, con ogni uscita uguale al suo ingresso. In `DCache.sv` le loro 17 uscite per modulo compaiono solo due volte, dichiarazione e collegamento: **0 usi su 102 uscite**.
**Correzione:** aggiungere questo conto alla prova 1. Vale per ogni ingresso, mentre le corse valgono solo per gli ingressi provati. Le prove 1a e 1b restano, perché le chiede l'incarico.

### 6. BASSO: il punto 7 dell'incarico non è nel piano
Sicurezza 9/10. L'incarico chiede "gstack e revisore esterno puliti". Il piano ha solo la cartella `gstack/`.
**Correzione:** una riga 7: revisione gstack e revisore esterno sul codice e sui risultati, zero CRITICO e zero ALTO.

## Le quattro parti della revisione
- **Misura del lavoro:** accettata com'è. Un guscio solo per i 7 guasti è giusto: ne evita altri 6 da generare. Due disegni possibili: guasto come ingresso, o fissato nel sorgente. Resta il primo.
- **Architettura:** difetti 1 e 3. La scelta di mettere la riga in `tiles_connect.svh` funziona: `tb.sv` lo include dentro l'istanza del chip.
- **Codice:** nessun altro difetto. Da riusare: `-DFNXG_RITARDO` per le uscite in ritardo, e il modo di `prova_g4.sh` di cambiare un bit in un solo ciclo.
- **Prove:** difetti 2, 5 e 6.
- **Velocità:** difetto 4.

```
orig --z a 0--> zero --converti, genera--> wrap       1a 1b: orig=zero   2b 3: orig=wrap
oldfault --riscritto--> fcount --senza contatore, z a 0--> fault --> wrapf
          4a: fcount=file salvato        4b: fault=fcount   [DIFETTO 1]  4c: wrapf=fault
```

| Punto dell'incarico | Prova | Basta? |
| --- | --- | --- |
| 1. copia senza `z` uguale | 1a, 1b | sì, con il conteggio del traffico |
| 2. guscio con confronto | 2, 2b | no, finché manca un minimo di cicli |
| 3. banco su chip e guscio | 3 | sì |
| 4. sette guasti | 4a, 4b, 4c | sì, dopo il difetto 1 |
| 5. guasto nel guscio | 5 | sì |
| 6. tempo per ciclo | 6 | sì, con corse più corte |
| 7. revisioni | nessuna | da aggiungere |

## Che cosa può andare male
| Caso | Si vede? |
| --- | --- |
| Nome vietato nel chip | sì, `genera.py` si ferma, anche se tardi |
| Confronto a caso con il chip fermo | **no**, passa: difetto 2; lo copre in parte la prova 3 |
| Avviso del convertitore perso | **no**, resta solo una riga generica: difetto 3 |
| Corsa oltre 3.600 s | sì, FAIL ed `exit 124` |

Nessun caso è insieme muto e senza prova.

## Che cosa esiste già
`prepare.sh`, `build.sh`, `run.sh`, `faults.py`, `genera.py`, `converti_lr10.py`, le impronte e i guasti di `lab/rtl-fpga/g4/`. Il piano ne riusa la maggior parte.

## Fuori da questo lavoro
Correzioni a `genera.py`, lr10, `assert` del chip nel motore, velocità del motore.

## Ordine del lavoro
Una fila sola: le prove dipendono dai due gusci. Mentre si generano possono girare 1a, 1b, 4a e 4b, con al massimo 4 processi in tutto.

## Implementation Tasks
- [ ] **T1 (P1)** Togliere i nomi `fnx_` dal chip `fault`. Verifica: `grep` a zero prima di `genera.py`. Difetto 1.
- [ ] **T2 (P1)** Minimo di cicli, registri confrontati e conteggio del traffico. Verifica: una corsa da 100 cicli deve essere rifiutata. Difetto 2.
- [ ] **T3 (P2)** Salvare e passare il rapporto del convertitore. Verifica: il resoconto non dice "is not known". Difetto 3.
- [ ] **T4 (P2)** Misura breve, `LIMIT`, corse che riprendono dalla lista. Verifica: nessun `exit 124`. Difetto 4.
- [ ] **T5 (P3)** Conto degli usi dei fili `z` e riga 7. Difetti 5 e 6.

## Decisioni (deciso da Claude, da rivedere)
D1 misura del lavoro accettata. Da D2 a D7: le correzioni dei difetti da 1 a 6 come scritte sopra. Le applica chi ha il piano, non questa revisione.

## GSTACK REVIEW REPORT
| Review | Trigger | Why | Runs | Status | Findings |
|--------|---------|-----|------|--------|----------|
| CEO Review | `/plan-ceo-review` | Scope & strategy | 0 | non fatta | non chiesta |
| Outside Review | separato | Independent 2nd opinion | 0 | saltato qui | gira a parte |
| Eng Review | `/plan-eng-review` | Architecture & tests (required) | 1 | ISSUES OPEN (registro non salvato) | 6 difetti, 0 critici |
| Design Review | `/plan-design-review` | UI/UX gaps | 0 | non serve | nessuna interfaccia |
| DX Review | `/plan-devex-review` | Developer experience gaps | 0 | non fatta | non chiesta |

- **OUTSIDE COVERAGE:** saltato in questa revisione, gira a parte.
- **VERDICT:** NON PULITO. Dopo la correzione del difetto 1 serve un altro giro; eng review required.

NO UNRESOLVED DECISIONS
