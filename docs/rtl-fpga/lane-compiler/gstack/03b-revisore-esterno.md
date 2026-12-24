Esito: PULITO. 0 / 0 / 2 / 5

("Pulito" secondo la regola del progetto: zero critici e zero alti. I due medi vanno corretti o motivati.)

# Revisore esterno, giro 1 del codice, 23/12/2026

## Risposta alla domanda
- **Può scrivere un programma che calcola una cosa diversa dal chip?** Non ho trovato nessun caso. Ho però trovato un difetto vero del compilatore: su certi chip prepara un programma sbagliato. Il controllo finale lo ferma e non si scrive niente, quindi un chip giusto viene rifiutato (M1).
- **I controlli e le prove possono dire giusto un programma sbagliato?**
  - I due controlli insieme (contratto più `verify_program`): nessun caso trovato.
  - `verify_program` da solo sì, ma il compilatore non lo usa mai da solo (B4).
  - La prova P4 (`mutations.py`) sì: può dire "tutti visti" senza aver provato niente (M2).

Un limite da sapere: `verify_program` confronta con il FNX-W, non con il FNX-IR. Un errore dei passi prima (`fronte`, `legalizza`, `lut`) non lo vedrebbe. Per questo i miei confronti partono sempre dal FNX-IR; lì non ho trovato differenze.

## Che cosa ho verificato
Script miei in `/tmp/rv1b`. Confronto: interprete FNX-IR contro `fast_run.py` a ogni ciclo (uscite, registri, memorie) e contro la macchina di riferimento (uscite di ogni ciclo, stato alla fine).

| Prova | Quanto | Risultato |
| --- | --- | --- |
| Chip piccoli a caso (`fuzz.py`): tutte le operazioni, senza ingressi, senza stato, senza uscite, solo memorie, parole fino a 200 bit, indici fuori dalla memoria, un core, 5 gruppi di latenze, banchi da 2, 4 e 256 | semi 0-399 e 1000-1421 | 0 programmi diversi; 1 chip rifiutato per errore (seme 1093, M1) |
| Gli stessi, sulla copia con M1 corretto | semi 4000-4890 | 0 diversi, 0 rifiuti per errore |
| Chip più grandi, fino a 5.102 istruzioni, corsia spesso riempita a forza (`stress.py`) | semi 0-29 e 1000-1019 | 50 su 50 uguali |
| Programmi rovinati: un bit di una parola o un punto qualunque del documento (`spoil.py`) | 27.251 guasti, semi da 0 a 224 e da 5000 in poi | 1.584 accettati dal controllo completo. 1.532 eseguiti e tutti uguali al chip; 52 non eseguiti, perché il guasto era `F` = 2 e `fast_run` non parte |
| PicoRV32, stato e ingressi a caso (`real.py`) | 3x3 con corsia, 600 cicli; 2x1 senza corsia, 300 cicli | uguali |
| Rocket piccolo, stato e ingressi a caso | 5x5 con corsia, 150 cicli, 719 registri per ciclo | uguali |
| P7: un bit girato a un ciclo a caso fra 1 e 59 (`p7.py`), sulla parte che confronta con l'interprete | 89 fra registri, copie e uscite | 89 visti, tutti nello stesso ciclo |
| P2 dell'autore su semi nuovi | 20000-20157, 178 programmi | 0 falliti |
| Impronte dei file (`sources.py check`) | 68 file | uguali |

In P7 ho girato anche i riporti fra un ciclo e l'altro, 31 volte: nessuna differenza, ed è giusto, perché un riporto non passa da un Vcycle al successivo.

## Che cosa NON ho verificato
- P1, P5 e P8: letti nel codice, non rifatti. Non ho usato Verilator, quindi la metà di P7 contro Verilator non l'ho provata.
- P4 intera: ho provato solo 6 cambi, per M2. Non so se i risultati di P4 già fatti hanno il problema di M2.
- Il circuito vero e i programmi per più FPGA.
- Un banco della corsia riempito davvero oltre 256 valori: non ho misurato se nei miei chip succede.
- Tori grandi: un contatore su 64x32 non ha finito in circa 2 minuti e l'ho fermato; su 40x40 dopo 25 secondi era ancora in `o8-memorie/o8.py:80`, fuori da questa revisione. Su 20x20 ci mette 5 secondi.

## Rilievi

### M1 — MEDIO. Un ingresso che è anche uscita può far rifiutare un chip giusto
**Dove:** `lane_registers.py:32`.
**Che cosa succede:** se una parola di ingresso va dritta a un'uscita e la legge anche la corsia, il suo registro di uscita può stare fra gli arrivi della corsia. Quel registro deve restare occupato per tutto il Vcycle. La riga 29 lo fa per i risultati (`end = None`), la riga 32 no: dopo l'ultima lettura il posto passa a un altro valore.
**Prova:** `passthru.py`, latenze e opzioni normali: 13 chip su 200 rifiutati. Dalla riga di comando, `/tmp/rv1b/cli/pt.fnx --torus 1x2 --seeds 1 2 3`:
`CheckFailed: the program does not compute the chip: {'output register without its value': [('copia4', 0)]}`, uscita 1. Con `--no-lane` lo stesso chip passa.
**Correzione:** alla riga 32, al posto di `last_read[z.x]`:
`None if graph.plan.posto_uscita.get(z.x) == lane else last_read[z.x]`.
Provata in una copia: 200 su 200 passano, e anche il seme 1093. Aggiungere un test con questo caso: le prove di oggi non lo fissano.

### M2 — MEDIO. P4 può dire "tutti visti" senza aver provato niente
**Dove:** `mutations.py:162` (e `:156`, `:144`).
**Che cosa succede:** la prova che la copia senza cambi passa si fa solo se il file dei risultati è vuoto. Se si riprende un lavoro con `--results`, cioè il comando del README, e l'ambiente è rotto, ogni cambio fallisce e conta come "visto". Inoltre:
- i risultati vecchi restano validi anche se il resto del codice è cambiato (la chiave della riga 156 non ha l'impronta della cartella);
- un cambio fermato dal tempo massimo conta come visto (letto nel codice, non provato).

**Prova:** `mut.py`, con `CXX=/bin/false` e un file dei risultati con una riga. La copia senza cambi non passa, ma il programma stampa `6 changes: {'seen': 6, 'equal': 0, 'ESCAPED': 0}` ed esce con 0.
**Correzione:** controllare la copia senza cambi a ogni avvio; mettere nel file l'impronta di tutti i file della cartella e rifiutare un file con impronta diversa; contare a parte i tempi scaduti. Dopo la correzione di M1, P4 va rifatta da un file vuoto.

### B1 — BASSO. "Tutto o niente" non è vero se la scrittura si ferma a metà
**Dove:** `compile_lane.py:151-167`.
**Prova:** con un limite di 1.000 byte per file (`full.py`) l'uscita è 1 e restano `full.fnxp.bin.tmp`, `full.fnxp.json.tmp` e `full.report.json.tmp`. Con un errore simulato al quarto `os.replace` restano al loro posto `.fnxp.bin`, `.fnxp.json` e `.report.json`, senza `.fnxc.bin`. Il caricatore apre sempre `.fnxc.bin` (`modello_v5.py`, `da_file`), quindi un programma così non parte.
**Correzione:** se c'è un errore, chiamare `remove_old(name)` e rilanciare; mettere `.fnxp.json` per ultimo.

### B2 — BASSO. Con un'opzione sbagliata restano i file della corsa prima
**Dove:** `compile_lane.py:187-193`. Il testo in cima al file dice che i file vecchi si tolgono prima.
**Prova:** dopo una compilazione riuscita, `--torus 2by1` e `--seeds uno` escono con 2 e i quattro file `p.*` sono ancora lì.
**Correzione:** togliere i file prima di controllare il toro; per gli errori di `argparse`, che arrivano prima di conoscere `--out`, scrivere nel README che con uscita 2 i file non si toccano.

### B3 — BASSO. In `sources.txt` mancano due file usati
**Dove:** `sources.py:15-36`.
**Prova:** `audit.py` segna i file aperti: `lab/rtl-fpga/fase1/banco/banco_pico.py` (il banco di P7, `chips.py:70`) e `docs/rtl-fpga/contratti/isa.csv` non ci sono. Se cambiano, `sources.py check` dice "all the same".
**Correzione:** aggiungerli in `used()`.

### B4 — BASSO. `verify_program` promette più di quello che fa, e P3 chiede meno del piano
**Dove:** `verify_program.py:3-4`, `proofs.py:570`.
**Prova:** `bank.py` sposta tutti gli arrivi della corsia nel banco 0. `verify_program` accetta 56 programmi su 56; il contratto li rifiuta tutti (per esempio `K5: ciclo 33, banco 0, campo a: registri 0 e 6`). Il piano (§4, P3) dice che ogni programma accettato da `verify_program` lo accetta anche l'interprete; P3 invece conta i casi contrari e passa: 10 su 1.772 guasti, semi 5000-5073.
**Correzione:** scrivere nel file che vale solo insieme ai controlli del contratto, e scrivere nel piano il criterio che P3 usa davvero.

### B5 — BASSO. Un messaggio consiglia opzioni che qui non esistono
**Dove:** `compile_lane.py:57-58`.
**Prova:** con `/tmp/rv1b/cli/dead.fnx` il messaggio dice "Usare --osserva NOME oppure --tieni-stato-morto"; qui l'opzione è `--keep-dead-state`. Un file non in UTF-8 (`bad.fnx`) esce invece con un errore Python non gestito, senza lasciare file.
**Correzione:** cambiare il testo in `front_end`; aggiungere `UnicodeDecodeError` agli errori gestiti in `main`.
