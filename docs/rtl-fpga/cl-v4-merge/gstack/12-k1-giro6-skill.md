# K1, giro 6, skill gstack `review` completa: **PULITO**

Commit f021a7af, solo le correzioni del giro 5 (contro 9ec866d0). **0 critici, 0 alti, 0 medi, 1 basso.**

I cinque rilievi del giro 5 sono chiusi. Le correzioni non rompono niente: il basso è una frase sbagliata in testa a un file di risultati.

## Rilievo

### 1. BASSO: "Yosys si è fermato mentre partiva" non è quello che dice il registro
- **Dove:** `lab/rtl-fpga/cl-v4-merge/results/faults.txt:1`, "there Yosys stopped while it was starting".
- **Prova:** nel registro di GitHub (corsa 51701565621, lavoro 159824902101) l'ultimo testo di Yosys è "2.4.3. Executing PROC_PRUNE pass … Promoted 0 assignments to connections". Aveva già letto il circuito e lo stava sintetizzando. Il registro non dice perché si è fermato.
- **Che cosa cambia:** niente nell'esito. Il caso "core, memory" è stato rifatto qui e passa (`/tmp/firf.log`, 833 s, stesse righe del file).
- **Correzione:** "there Yosys stopped during the synthesis; the log does not say why".

## I rilievi del giro 5

| Rilievo | Stato | Come l'ho controllato |
| --- | --- | --- |
| Skill 1 (BASSO): i guasti di K1 non erano in `faults.txt` | **chiuso** | ogni riga di prova del file è, parola per parola, nei registri di GitHub (3 lavori) o, per "core, memory", nel registro locale. 8 guasti, 5 file, 14 prove senza guasto: come scritto |
| Skill 2 (BASSO): registri dei 183 guasti | **chiuso** | al commit 653ecef1 `faults.txt` è della corsa 51682277577, e quello di `cl-v4-merge` ha i 5 guasti, le 12 prove e le 11 senza guasto |
| Esterno 1 (MEDIO): Block RAM e LUT libere | **chiuso** | 1.034.432, 1.644 e 800 sono quelli di `synthesis_numbers.csv`. Tutte le percentuali di `RISULTATI.md` tornano. Nei file di K1 restano vecchie solo le due righe di `stima-yosys.txt` che si stanno rifacendo |
| Esterno 2 (BASSO): righe della sintesi del 24/12 | **chiuso** | adesso dice "righe scritte per la prova" e che il file vero non c'è |
| Esterno 3 (BASSO): "ogni prova che legge quel file" | **chiuso** | adesso nomina le prove, e sono quelle di `fault_in_real_file.py` |

## Prove fatte
- **`space_large.py` con i numeri salvati al posto di Yosys:** riscrive `space_large.txt` identico, uscita 0. Con un numero sbagliato apposta (consegna, raccolta, core, scambio) fallisce 4 volte su 4. Il controllo nuovo sul 92 % scatta.
- **Il 92 %:** 1.560 − 85 + 32 = 1.507 Block RAM, 91,7 % di 1.644. L'incarico ne contava 1.507,5.
- **Il limite di `lancia.sh`:** il suo controllo della taglia, provato su tutte le 239 taglie fra 300 e 400 core con lati sotto 60: si ferma sempre e solo sopra 342.
- **Passano:** `test_aws_finto.sh` intero, `test_macchina.sh fino_opt`, `prova_rapporti.py`, `regola.py --prova`, `fai_aws.py --controlla`, `make_rtl.py --check`.
- **Impronte di `sources.txt`:** 88 su 88 giuste.
- **Dati privati:** nessuna chiave, password o email nel diff.

## Note, non sono rilievi
- **LUT a 324 core:** adesso sono sulla stessa base dell'incarico, e sono l'81 % contro il suo 64 % (`synthesis_speed.txt:54`). `RISULTATI.md` confronta solo le Block RAM. La frase "il limite sono le Block RAM" resta vera.
- **Le 32 Block RAM di Vivado** per raccolta e consegna vanno insieme a 7 URAM (`SINTESI-V4-24-12.md`). A 324 core sarebbero 655 URAM invece di 648: ci stanno.
- `CONFRONTO-D4.md` e `PIANO-sintesi-v4.md` hanno ancora 1.680: sono conti di prima, non toccati da questo diff.

## Che cosa non ho provato
- `test_collect.py`: non finisce nei 60 secondi concessi, l'ho interrotto. Il diff non tocca né lui né `raccogli.sh`.
- `space_large.py`, `stima_yosys.py` e `space.py` con Yosys vero, `prova_design.py`, `run_faults.py`, Vivado vero.

## Come ho lavorato
Skill `review` in sola lettura. Prove allentate: nessuna (`gstack-gate-diff`: 0 in elenco). `Gate edits: none`. Il ruolo trasversale, l'unico specialista installato, l'ho fatto io in sequenza come chiesto: non è un lettore indipendente. Codex non è installato, quindi manca la seconda voce della skill. Nessuna domanda da decidere. Non ho lanciato i comandi di avvio, di chiusura e di registro di gstack: nessuna statistica mandata. `gstack-gate-diff` ha scritto un suo file in `~/.gstack`.
`/tmp/rk5` non è cambiato. Copie e prove in `/tmp/rev12`. Nessuna spesa, nessuna macchina accesa.
