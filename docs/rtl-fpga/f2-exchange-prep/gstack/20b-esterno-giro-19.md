# Esito: PULITO — critici 0, alti 0, medi 1, bassi 4

## Cosa ha verificato / cosa NON ha verificato
**Verificato, rifacendo il conto o la prova:**
- **`not_seen.txt` viene dai 12 log.** `stuck.py --merge held0..11.log` → `not_seen.txt is right: 6693 of 20191 bits`, rc 0. Somma delle parti 20.191; mai a 1: 20.191 − 17.900 = 2.291; il resto 4.402; visti 13.498. Per file: invio 2.283, ricezione 1.371, resto dello scambio 951, shell 961 (866 + 95), core 1.127. 11 voci mai scritte, 4 non provate. 566 voci, 559 registri.
- **Le parti 0 e 5 fatte con lo strumento di dopo sono valide.** I log delle altre dieci mostrano il checkout di `cfb1ab14`. Su GitHub la 0 e la 5 si sono fermate con `cycle 5: bus | RREADY or BREADY low`. Fra `cfb1ab14` e `34550287` cambiano solo due cose che toccano questa prova: l'arbitro muto dal primo ciclo invece che da `r_how`, e un errore nella creazione contato come "visto". Con lo strumento vecchio un caso toccato da questa differenza chiude il programma con un errore: non può dare una risposta sbagliata. Le dieci parti sono arrivate in fondo, quindi non ne hanno incontrati.
- **Il core cambiato dall'ultima merge: i risultati valgono ancora.** In `rtl/` cambiano solo l'attributo `ram_style`, il parametro `CAS_STYLE` (di norma `"block"`) e un controllo in elaborazione. `scambio-pcim`, `exchange-shell` e `installa.sh` non cambiano. Nomi e numeri dei registri uguali fra core vecchio e nuovo; tutti i testi dei 305 difetti si trovano ancora una volta sola. In `tests.txt`, prima e dopo la merge, sono diversi solo i tempi, il numero di processi e 25 → 27 prove AWS: cicli, lotti e riletture uguali.
- **`aws/on_machine.sh` è giusto.** `test_pack_nothing_out` passa; con il file di `34550287` fallisce ("restano fuori 0 file"). Passano anche `pack`, `machine_too_much`, `machine_archive`.
- **`tests/stuck.py` è giusto.** La parte tolta non serviva: la creazione di `Replay` non usa la porta dell'host (il caricamento è dentro `many`). I cinque tagli noti del programma `early`, rifatti sul core di adesso, danno la risposta attesa, compresi i tre che bloccano il circuito.
- **Difetti del circuito, parti 0-18:** 290 difetti, 189 visti (uno era `STALE`) e 101 non mostrati, tutti e 101 in `not_shown.txt`; nessun `HOLE`, nessun `UNDECLARED`. Il difetto `STALE` è proprio quello tolto dall'elenco. Totale 305 = 179 + 107 + 19; liste 179 e 137. L'elenco ha 106 nomi: i 5 che mancano sono nella parte 19.
- `faults.txt`: 115 su 115. `tests.txt`: 960 corse, 27 programmi, 27 e 214 prove, 82.500 lotti, byte e cicli come nei documenti. Costi rifatti con `cost.py`. Pagine grandi: letto il log della corsa 51805479202, 9 pagine e 2 difetti su 2. Tabella delle misure rifatta con `--sizes`. Voti dei giri 14-18 uguali ai rapporti.

**NON verificato:** la parte 19, ancora in corso, e quindi i tre segni `@@…@@`; con quale commit sono stati fatti i log 0 e 5 (il file non lo dice); le prove intere `run_tests.py` e `run_faults.py` e `stuck.py --check` intero, non rilanciati; i numeri storici dei giri 1-13. L'elenco `not_seen.txt` intero sul core nuovo: rifatto solo a campione, 60 bit a caso con il programma `early` e la prima FPGA, 6 giri: 0 visti, come dice l'elenco; gli altri programmi li ho fermati per il tempo.

## 1. MEDIO — I documenti dicono due cose opposte sullo stato del lavoro
**Dove:** `docs/rtl-fpga/f2-exchange-prep/RISULTATI.md:3`; `PASSAGGIO.md:5`; `PIANO-metodo.md:5`; `PIANO.md:105`.

**Prova:** `RISULTATI.md:3` dice "Lavoro non ancora chiuso (25/12/2026) … mancano la prova larga su GitHub, il giro 14 e le prove intere finali". `PASSAGGIO.md:5` dice "Il lavoro è finito (26/12/2026)" e manda a `RISULTATI.md` per lo stato. Nessuna delle due è vera adesso: i giri 14-18 sono nella tabella dello stesso `RISULTATI.md`, le prove intere sono in `tests.txt`, e `gh api …/runs/51805479202/jobs` dà `circuit (19) in_progress`. `PIANO-metodo.md:5` rimanda ancora al giro 14, e la tabella di `PIANO.md` si ferma al 13.

**Correzione:** quando finisce la parte 19, togliere la riga 3 insieme ai tre segni e scrivere il giro 19. Pubblicare "finito" solo nello stesso commit. Aggiornare `PIANO-metodo.md:5` e, in `PIANO.md`, rimandare alla tabella di `RISULTATI.md`.

## 2. BASSO — Non è scritto che le prove lunghe sono state fatte con il core di prima
**Dove:** `docs/rtl-fpga/f2-exchange-prep/RISULTATI.md:59` e `:155`.

**Prova:** `git diff --stat cfb1ab14 HEAD -- lab/rtl-fpga/core-v4/rtl` → `fnx4_core.sv`, `fnx4_macchina.sv` cambiati; i log `held` e `circuit` sono di `cfb1ab14`. I risultati valgono (vedi sopra), ma chi legge non può saperlo, e il commento in testa al workflow dice di rilanciarle a mano dopo un cambio del circuito.

**Correzione:** una riga: "fatte al commit `cfb1ab14`; dopo, nel core è cambiato solo dove Vivado mette la cassetta, non il comportamento; `run_tests.py` rifatto sul core nuovo dà gli stessi cicli".

## 3. BASSO — `run_tests.py` non dura 26 minuti
**Dove:** `docs/rtl-fpga/f2-exchange-prep/PASSAGGIO.md:24`.

**Prova:** `tail -1 results/tests.txt` → `ALL PASSED in 1768 s with 4 processes`, cioè 29 minuti e mezzo.

**Correzione:** "circa 30 minuti".

## 4. BASSO — "La sintesi di prova in programma il 25/12" non è più in programma
**Dove:** `docs/rtl-fpga/f2-exchange-prep/RISULTATI.md:75`.

**Prova:** `docs/rtl-fpga/lavori-lanciabili/CONTROLLO-25-12-k1-sintesi.md:3`: "La sintesi: non adesso. Una sola, dopo due lavori gratis". Resta vero che i comandi usano `--no-encrypt` (`core-v4-shell/aws/sulla_macchina.sh:166`, `fase3/aws/sulla_macchina.sh:157`).

**Correzione:** togliere la data: "Le sintesi di prova usano `--no-encrypt` e non salvano il file: restano valide come misura".

## 5. BASSO — "Ogni bit ha 6 giri" non vale per tre programmi
**Dove:** `docs/rtl-fpga/f2-exchange-prep/RISULTATI.md:156`; `PIANO-metodo.md:12`.

**Prova:** `tests/circuit_faults.py:35` → `ROUNDS = {k: 2 for k in ('l-code', 'l-index', 'l-period')}`, e `stuck.py` fa `rounds = min(rounds, cf.ROUNDS.get(kind, rounds))`. Con quei tre programmi i giri sono 2. L'errore resta dalla parte prudente: l'elenco può solo allungarsi.

**Correzione:** "6 giri invece di 24 (2 per i tre programmi che provano solo un core)".
