# Revisore esterno, ultime correzioni (24/12/2026)

Ho ricevuto solo i file e la domanda. Commit guardato: `175b3454`, differenze da `940e037d`. Ho lavorato in copie sotto `/tmp/review-e6`. Nel repository ho aggiunto solo questo file.

## Cosa ha verificato / cosa NON ha verificato
**Verificato, eseguendo** (Verilator 5.054). In una copia ho fatto il riporto come dice il §3: core, ponte, macchina, top v4, `sorgenti.txt`, `lint_f2.sh`, `sources.txt`, `GENERATED` vuoto, cartella `rtl/` tolta. Poi:
- `lint_f2.sh`, `lint.sh`, `make_rtl.py --check` e alcuni programmi sulla CL intera;
- un errore messo nel core vero, per vedere quali prove lo trovano;
- il guasto "errori: si spengono tutti", nel ponte v4 e in quello della fase 3;
- `run_tests.py circuits:2`, cioè un gruppo con zero programmi fatti.

**Verificato, leggendo:** i numeri del core da solo (`/tmp/runs/model.txt`, `random.txt`, `pair.txt`); la sequenza per l'host contro `SCAMBIO.md` §4 regola 7, `rtl/fnx4_cl.sv` e `fnx_host.c`; la tabella del §4 contro i rapporti 07 e 07b.

**NON verificato:**
- `@FAULTS@` e `@FINAL@`: corsa in corso;
- `prove_ponte.py --guasti` fino in fondo: ho controllato solo che i 58 testi da cambiare ci siano;
- i cambi a `bench/core_alone.py`, `bench/bridge.py`, `run_faults.py` e `cl_files`: il §3 li chiede ma nessuno li ha ancora scritti;
- `rapporti.tcl`, `stima_yosys.py`, Vivado e la shell vera: non toccati da queste correzioni.

## I rilievi dei due rapporti
| Rilievo | Risolto? | Prova |
| --- | --- | --- |
| 07 M1 e 07b 1, prove che guardano la copia vecchia | **Sì** | la riga dice di togliere `rtl/` e nomina i quattro programmi. Con un errore nel core vero e `rtl/` rimasta: `20 programs, 0 wrong`, come scritto. Tolta `rtl/`, `core_alone.py` si ferma invece di dire "giusto", e la CL intera trova l'errore: `WRONG crashes 0: Difference` |
| 07 M2a e 07b 2, `lint_f2.sh` | **Sì** | fatti i tre cambi della riga: `passato (0 avvisi...)`, rc 0. Il top è davvero alla riga 14 |
| 07 M2b, `prove_ponte.py --guasti` | **In parte** | con il testo nuovo i 58 guasti si applicano tutti al ponte v4. Manca dove scriverlo: B1 qui sotto |
| 07 B1, sequenza per l'host | **Sì** | adesso si legge 0x08 prima di cancellarlo, si spengono tutti e 5 i bit con 0x1F, e alla fine si controlla 0. Un dettaglio: B2 |
| 07b 3, "ogni FPGA" | **Sì** | è scritto ai punti 2 e 3 |
| 07b 4, "ALL PASSED" con zero programmi | **Sì** | stesso comando: `WRONG circuits: 0 programs, 1 skipped`, `NOT PASSED`, rc 1 |

## Rilievi nuovi

### B1. BASSO: il guasto da riscrivere sta in un file che serve anche alla fase 3
**Dove:** `RISULTATI.md` §3, riga di `prove_ponte.py`. Dice "il suo testo va riscritto con `w_d[4:0]`", ma non dice dove. Il testo non è in `prove_ponte.py`: è in `fase3/banco/test_guasti_cl.py:56`. Quel file prova anche il ponte della fase 3, che resta com'è, con `w_d[3:0]` (`fase3/rtl/fnx_cl.sv:291`).

**Prova.** Ho cambiato il testo lì, dove si trova:
```
$ test_guasti_cl.py --programmi 0 --solo 'errori: si spengono'
senza guasti: tutte le prove passano
guasto non applicabile: "aw_a == OCL_ERRORI) err_spegni = w_d[4:0];" compare 0 volte in fnx_cl.sv
```
Si aggiusta la v4 e si fermano i guasti della fase 3. Si vede subito, quindi è basso.

**Cura:** scrivere "in `prove_ponte.py`: il nome del guasto va in `RISCRITTI` e il testo nuovo in `NUOVI`. `test_guasti_cl.py` non si tocca". È il modo già usato lì per gli altri quattro guasti riscritti.

### B2. BASSO: che cosa vuol dire il bit 4, detto troppo forte
**Dove:** `RISULTATI.md` §3, "Il `rst` dei core", punto 3: "Il bit 4 acceso qui vuol dire che il reset ha buttato una richiesta".

**Controesempio, dal circuito:** il bit resta acceso finché qualcuno non lo spegne (`rtl/fnx4_cl.sv:161`). Se un programma di prima l'ha lasciato acceso, al punto 3 si legge 1 anche se questo reset non ha buttato niente. Si accende anche quando una scrittura PCIS è già arrivata tutta e manca solo la conferma (`P_BRESP`, righe 287 e 337). Il commento del circuito (riga 151) dice infatti "**can** throw away".

**Quanto pesa:** niente sui risultati, perché dopo si ricarica comunque tutto. Chi legge però può cercare una richiesta persa che non c'è.

**Cura:** "può voler dire che un reset, questo o uno di prima, ha buttato una richiesta".

### B3. BASSO: tre parole mai spiegate per chi non è un tecnico
**Dove:** `RISULTATI.md:14` "la regola 7", righe 31 e 93 `rst`, riga 94 `fermo`. C'era già prima di queste correzioni.

**Prova:** `grep SCAMBIO.md RISULTATI.md` non trova niente. Il documento non dice mai di quale elenco è la regola 7, e la riga "Parole" non spiega `rst` né `fermo`.

**Cura:** nella riga "Parole": "**regola 7** è l'ordine per accendere e spegnere lo scambio (`scambio-pcim/SCAMBIO.md` §4); **`rst`** è l'azzeramento dei core; **`fermo`** è il segnale con cui una FPGA dice che il suo scambio è spento e vuoto".

## Controllato e giusto
- **Numeri:** `model`, `random` e `pair` danno 2.042 programmi, 0 sbagliati, 240 coppie. "0 differenze" è giusto.
- **Sequenza per l'host:** l'ordine è quello della regola 7. "Non si spengono mai da soli, nemmeno ricaricando" è giusto per i programmi: solo il reset della shell li azzera.
- **`run_tests.py`:** nelle corse vere di `run3.txt` nessun gruppo ha zero programmi, quindi il controllo nuovo non ferma niente di buono. In `run_faults.py` una riga "0 programs" non conta come guasto visto.
- **Tabella del §4, giro 2:** 0/0/2/1 e 0/0/1/3, come nei due rapporti.
- **Contraddizioni:** non ne ho trovate nel testo nuovo.

Voti: CRITICO 0, ALTO 0, MEDIO 0, BASSO 3.

PULITO
