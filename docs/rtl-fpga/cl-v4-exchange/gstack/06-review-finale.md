# Revisione finale di E2, con `review` (24/12/2026)

**Critici 0 / alti 0 / medi 5 / bassi 3. PULITO.**
Le correzioni al codice sono giuste e non rompono niente. I numeri delle prove in `RISULTATI.md` sono veri. I medi sono tutti nel documento: quattro nell'elenco dei cambi da riportare (§3), che oggi non basta a chi lo segue, uno nella frase sul guadagno.

Skill: gstack `review`, tutta, con `--all-specialists`, fatta a mano, senza altri agenti. Diff: `a7b7e45f..126a10d9`. Copie di lavoro in `/tmp/review-g4`.

## Cosa ha verificato / cosa NON ha verificato
**Verificato eseguendo** (Verilator 5.054, Yosys):
- le correzioni di M1 e B1, rifacendo gli stessi casi del giro prima;
- il §3 di `RISULTATI.md`, seguendolo in una copia: core, ponte, macchina e `sorgenti.txt` cambiati, poi lanciati gli strumenti delle altre cartelle;
- le somme dei programmi, dei cicli e dei lotti dalle righe di GitHub (`/tmp/runs/run3.txt`).

**Verificato leggendo:** il diff, `RISULTATI.md` riga per riga contro `results/space.txt`, `make_rtl.py`, `bench/`, i rapporti 01-05b, `SINTESI-V4-24-12.md`, `SCAMBIO.md` regola 7, `CL.md`, `test_cl.py`, `regola.py`, `equivalenze.py`, `rapporti.tcl`, `fai_aws.py`.

**NON verificato:**
- le serie intere `model`, `pair`, `random`, i guasti del core e il caso "niente cambiato": girano adesso, e i segnaposto @...@ li aspettano. In `run3.txt` quelle righe sono fallite, come dice il documento;
- `rapporti.tcl` eseguito: qui il programma Tcl non c'è più. Le sue espressioni le ho provate in Python;
- che cosa farebbe Vivado;
- `results/tests.txt` e `results/faults.txt`, citati nel documento: non ci sono ancora. GitHub non li salva (`run.txt` non usa `--save`): vanno aggiunti prima di chiudere.

## Sezioni e specialisti
- Passi 1-3 e passo 4 (`cross-cutting.md`): fatti. Danno che non si annulla: nessuno nel codice; nel §3 c'è il rischio di pagare una sintesi del circuito sbagliato (M4).
- `gate-integrity.md`: il numero atteso passa da 1.528 a 2.022, quindi il controllo è più severo. **Gate edits:** none.
- Non si applicano: passo 5 (qui si rivede soltanto), registro e script di gstack, secondo modello, dati di utenti, permessi, database, modelli di linguaggio.

## I rilievi di prima
| Rilievo | Risolto? | Prova |
| --- | --- | --- |
| M1 (05), banco che non parte = guasto "visto" | **Sì** | `g++` finto che fallisce: guasto 162 `UNSEEN ... it does not build`, 0 su 1. Tolto `public_flat_rw`: `whole` dice `WRONG ... does not build: 20 programs never ran` |
| M1 (05), prove sulla copia senza guasti | **Sì, nel codice** | c'è il caso "nothing changed" con tutte le prove. L'esito arriva con l'ultima corsa |
| B1 (05), `space.py` senza `--check` | **Sì** | core di partenza cambiato: `has changed since these tests`, rc 1, Yosys non parte |
| 1 (05b), "and across two" | **Sì** | tolto da `core_alone.py:7` |
| Errori di GitHub (1.528; gruppi non accettati) | **Sì** | `--only` funziona (`whole` lo usa). Le righe giuste di GitHub arrivano con l'ultima corsa |

## Rilievi nuovi
| # | Voto | Dove (`RISULTATI.md`) | In breve |
| --- | --- | --- | --- |
| M1 | **MEDIO** | §3, righe 59-70 | mancano file che si rompono |
| M2 | **MEDIO** | §3, righe 62 e 65 | fatto il riporto, le prove "di qui" non partono più |
| M3 | **MEDIO** | §3, riga 70 | la riga su `rapporti.tcl` può far dire "si tiene la v4" quando è sotto |
| M4 | **MEDIO** | §3, righe 66 e 69 | con la copia del top, i comandi AWS mandano alla sintesi quello vecchio |
| M5 | **MEDIO** | riga 4 | "da 21 a 5 Block RAM": nella sintesi vera sono già 12,5 |
| B1 | BASSO | §3, riga 63 | `fnxs_crc.svh` nell'elenco ci deve stare |
| B2 | BASSO | riga 73 | il bit 4 non si spegne da solo |
| B3 | BASSO | riga 4 | "non si allunga", ma la CL arriva a 1,01 |

### M1. MEDIO: nel §3 mancano file che si rompono
Prove nella copia con i cambi riportati:

| File che manca | Che cosa succede |
| --- | --- |
| `core-v4/guasti4.py:164` | cerca `mem[m_wa[WB-1:0]] <= m_wd`, che non c'è più. Si ferma prima di cominciare: `guasto "memoria: 6 bit di indirizzo": il testo da cambiare c'è 0 volte`. **Nessuno dei guasti del core si prova più** |
| `core-v4-shell/prove_ponte.py`, `banco/macchina_finta.sv` | il ponte ha porte e misure nuove, le macchine finte no: `%Error: Exiting due to 33 error(s)` |
| `core-v4-shell/aws/prova_rapporti.py:35` | la sua tabella non ha i registri nuovi: `KeyError: 'mem_oltre'` |
| `core-v4-shell/stima_yosys.py:41` (c'è, ma solo per le URAM) | ha un pezzo `anello`: `'fnx4_anello' is not a valid top-level module` |

- **Rimedio:** aggiungere queste righe. Per il ponte i cambi sono già scritti in `bench/bridge.py` (`FAKE`, `SCRIPT`, `PORT`).

### M2. MEDIO: dopo il riporto le prove di questa cartella non partono più
Il §3 dice di usare "quelle di qui" e "`lint.sh` di qui". Tutte chiamano `make_rtl.py --check`, che cerca il testo di prima.

**Prova,** riportato solo il core:
```
$ make_rtl.py --check       core-v4/rtl/fnx4_core.sv: this text is there 0 times, not once    rc 1
$ run_tests.py lint         core-v4/rtl/fnx4_core.sv: this text is there 0 times, not once
```
Anche la riga nuova in `CL.md` ferma tutto: la sua impronta è in `sources.txt`.
- **Rimedio:** una riga nel §3: nello stesso commit del riporto si vuotano le sostituzioni in `make_rtl.py`, si puntano i file ai posti nuovi e si rifanno le impronte.

### M3. MEDIO: la riga su `rapporti.tcl` può dare una risposta sbagliata
**a) Le memorie nuove nel pezzo `memoria`.** Quel pezzo è nella classe `oggi`, che vuol dire "pezzi che ci sono uguali nel core di oggi" (`rapporti.tcl:95`). La memoria nuova non è uguale: nel core di oggi è di parole da 16 bit, senza scelta del quarto dopo (`fnx_core.sv:207, 241`). Il documento dice che contarla come "solo v4" è sbagliato: per la regola è il contrario.

**Prova,** la URAM è il punto lento, 150 MHz, tutto il resto 200:
```
regola.py 200 150 200 200   (URAM contata "oggi", come dice il §3)      V4: si tiene il core v4
regola.py 150 200 200 200   (URAM contata "solo v4")                    SOTTO: si corregge il pezzo peggiore solo v4
```
**b) Il pezzo nuovo per `u_exchange`.** Aggiungerlo all'elenco non basta: `pezzo` risponde `ponte` a ogni nome fuori da `u_fnx/u_m/`, prima di guardare l'elenco (`rapporti.tcl:91`). Provata l'espressione con `WRAPPER/CL/u_exchange/...`: nessuna corrispondenza. Uno scambio lento risulterebbe "porta dell'host".

- **Quanto pesa:** la scelta fra v4 e B è già fatta. Conta se la prossima sintesi si legge ancora con `regola.py`.
- **Rimedio:** un pezzo a parte per le memorie nuove, contato "solo v4"; per lo scambio cambiare anche `pezzo` e dire in che classe va. Oppure scrivere che la regola del 95 % non vale più e si guarda solo il clock.

### M4. MEDIO: i comandi AWS prendono ancora il top vecchio
Il §3 consiglia una copia del top per la v4 (riga 66), e per AWS dice solo "i file dello scambio" (riga 69). Ma il top è scritto a mano in `fai_aws.py:18`: `F2 = ['lab/rtl-fpga/fase3/f2/fnx_cl_f2.sv', ...]`.

**Prova,** nella copia con tutto il resto riportato: l'elenco per la macchina ha i file dello scambio e il top della fase 3. Verilator lo accetta: rc 0, con 24 avvisi `Instance has missing pin: 'tx_v'`...
- **Effetto:** si può pagare una sintesi senza lo scambio dentro. Se Vivado si fermerebbe non l'ho verificato.
- **Rimedio:** nella riga AWS aggiungere "`F2` deve indicare il top nuovo". Nella stessa riga: l'elenco dei pezzi da stampare (`fai_aws.py:141`) ha `u_anello` e non `u_exchange`.

### M5. MEDIO: il guadagno detto in cima è più grande di quello vero
"Ogni core passa da 21 a 5 Block RAM e prende 2 URAM". La sintesi vera del 24/12 dà già **12,5 Block RAM e 1 URAM** per core (`SINTESI-V4-24-12.md`: 11 + 3/2, RIPORTATO). Il 21 è di Yosys, che già si sapeva sbagliare (1.429,5 contro 833 in tutto, `CONTROLLO-24-12-sintesi.md:39`).
- **Effetto:** chi legge crede a 16 Block RAM risparmiate per core. Sono circa 7,5.
- **Rimedio:** "nella sintesi vera erano 12,5 e 1 URAM (RIPORTATO); adesso Yosys ne conta 5 e 2".

### B1. BASSO: `fnxs_crc.svh` deve stare in `sorgenti.txt`
"Si include e non si compila da solo" fa pensare di lasciarlo fuori. **Prova:** fuori dall'elenco, `prova_rapporti.py` e `lint_f2.sh` si fermano: `'fnxs_crc.svh': No such file or directory`. Dentro, Yosys legge tutto e Verilator non dà avvisi nostri. **Rimedio:** scrivere "va nell'elenco anche lui".

### B2. BASSO: il bit 4 resta acceso finché non lo si spegne
"Se dopo il caricamento il bit 4 di 0x08 è acceso [...] si ricarica". Il bit si spegne solo scrivendo 0x10 in 0x08 (`rtl/fnx4_cl.sv:161`: `err <= (err & ~err_spegni) | err_set`). Chi segue la ricetta alla lettera lo ritrova acceso e ricarica per sempre. **Rimedio:** dopo aver rimesso 0 in 0x30, leggere il bit, spegnerlo e poi caricare.

### B3. BASSO: "Il percorso più lungo non si allunga"
`results/space.txt`, CL 2 × 2 con fili da 0,4 ns: 7,05 contro 7,01. La riga 38 dice giusto "1,00-1,01". **Rimedio:** "resta uguale, al più 1 % in più".

## Controllato e giusto
- **Prova 1:** 271 programmi, 29 saltati, 0 sbagliati, 13.818.842 cicli, 31.026 lotti: rifatta la somma. Anche nella prova di partenza i saltati sono 29.
- **Prove 3 e 4:** 24 semi del registro 0x30, 4 della porta, 32 + 32 casi di scambio pieno, 16 su 16 senza `rst`; tutti i numeri del §2.
- **Prova 6:** 5 e 2, 21 e 0, 13 e 1, 0,92-0,94, 1,00-1,01, 0 avvisi: come nei file.
- **Guasti 0-161:** 162 su 162 come devono, in `run3.txt`. Il circuito da allora non è cambiato, quindi rilanciare solo il core basta.
- **§4:** i voti sono quelli dei dieci rapporti. Nessun revisore ha trovato errori nel circuito.
- **"Nessun file degli altri cambiato":** vero; fuori dalle due cartelle c'è solo il nostro workflow.
- **§3, il resto:** giuste le righe su `fai_ponte.py`, `fai_top.py`, `test_cl.py` (0x30 fa fallire `prova_mappa`) e sul numero dei file. `equivalenze.py` non è toccato: legge solo raccolta e consegna.
- **Ricetta del `rst`:** stesso ordine della regola 7 di `SCAMBIO.md`.

Pre-Landing Review: 8 issues (0 critical, 8 informational). Gate edits: none.

PULITO
