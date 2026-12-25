# Revisione esterna del compilatore v4, prima parte (commit e2ac52b3)

**Verdetto: PULITO** — 0 critici, 0 alti, 2 medi, 1 basso. I tre rilievi riguardano documenti, istruzioni d'uso e una prova. Nessun programma sbagliato, nessun chip rifiutato contro quello che c'è scritto.

Script in `/tmp/x19-w/s/`. Le copie con i guasti stanno in `/tmp/x19-w/t/`; `/tmp/x19` non è stato toccato.

## Che cosa ho verificato
| Che cosa | Come | Esito |
| --- | --- | --- |
| Programmi giusti | `fuzz.py`: generatore mio (larghezze 1-100, memorie con 0-3 scritture, indirizzi fuori misura, tutte le operazioni tranne divisione e resto), F 1-8, N 1-7, L 1-20, registri pochi e tanti, contro l'interprete | 2.078 chip: 1.908 uguali, 140 senza stato vivo, 30 rifiutati con un motivo previsto, 0 sbagliati |
| Tori grandi | `fuzzbig.py`: da 37 a 324 core, un processo per chip | 76 su 76 uguali, KaHyPar non cade mai |
| "Dove il posto è certo" | `certain.py`: chip miei, gruppi contati dal testo del LEGGIMI, il numero più piccolo di core che la formula ammette | 2.541 chip dove il posto si trova (le divisioni fra FPGA, o una FPGA sola) e altri 816 compilati ed eseguiti: 0 rifiuti, 0 sbagliati |
| PicoRV32 | F 1, 2, 4, 8 su 4 x 4 | stesse impronte sha256 di `p3-pico-recompiled.txt`; 3.000 cicli a caso uguali all'interprete |
| Prove fisse | `golden.py`; `coverage_check.py rules`; il §3 cambiato in una parola | 563 uguali; passa; la parola cambiata si vede |
| Guasti che mancano nei log (rilievo 1) | `faults36.py` | 36 su 36 presi |
| Guasti miei, scritti a mano | `mut.py`, `muts.txt`: 14 in `fronte`, `dividi4`, `compila4` | 12 visti (uno solo perché ferma la prova con un errore di Python); 2 non finiti nel tempo dato, quindi senza esito |
| Cambiamenti a macchina su `separate_reads` | un terzo: `mutants --part 0 3` | 22 su 22 visti |
| Tabelle di P3, P4, P7, P8 | rapporti e log nel repo | i numeri che ho confrontato tornano |
| LEGGIMI | tre memorie da 10.000 parole con N 1 e N 2, divisione, `anticipa/5`, uscita costante, 67-88 % di pieno | come scritto |

## Che cosa NON ho verificato
- Il Rocket a 64 core, lr10, il 3x3 e il Rocket piccolo non li ho rieseguiti: ho letto solo i log. Il firmware di PicoRV32 nemmeno.
- La corsa completa dei guasti e dei cambiamenti a macchina (si fa altrove).
- "Un chip con 54 memorie per core rifiutato con i semi di serie, e compila con il seme 19" (LEGGIMI r. 54): nel repo non c'è il chip né il suo seme. Con il generatore di `room` riportato a 40-60 (`chip54.py`, `chip54b.py`) quelli provati con 54 compilano tutti con i semi 1-3. Non prova che la frase sia falsa.
- Le percentuali di `memory-limits.txt`: ho confrontato il LEGGIMI con il log, non ho rifatto la misura.

## Rilievi

### 1. MEDIO — RISULTATI cita come prova dei log che non sono del codice di oggi
`RISULTATI-compilatore-v4.md` r. 36, 37 e 172.

Comando: `. /tmp/env.sh; python /tmp/x19-w/s/doc_logs.py`
```
prove-guasti.txt: 224 guasti nel log, 259 in prove.py; mancano nel log 36; nel log ma tolti dal codice ['3.2 memories moved between FPGAs: the biggest group first, not the biggest memory']
prove-guasti-5000.txt: 224 guasti nel log, 259 in prove.py; mancano nel log 36; (lo stesso tolto dal codice)
coverage-mutants.txt: mutants: 3162, listed in mutants.txt 325, to try 3162
coverage-reasons.txt: 216 lines, all the same as today
oggi: 3837 cambiamenti, 240 righe in mutants.txt; dividi4 559, fronte 531, compila4 644
```
Frasi false:
- r. 36: "259 su 259 presi [...] `prove-guasti.txt`, `prove-guasti-5000.txt`. L'elenco, con la regola di ognuno, è in `prove-guasti.txt`". Nei log ce ne sono 224, e uno descrive come guasto l'ordine che oggi è quello giusto.
- r. 37: "3.255 cambiamenti [...] gli altri 214 stanno in `mutants.txt`" e "`dividi4`, l'unico modulo cambiato". Oggi sono 3.837 e 240, e lo stesso documento dice che dal giro 10 sono cambiati anche `fronte.py` e `compila4.py`.
- r. 172: "La corsa sul codice corretto [3.595 righe, giro 13] è nel log `coverage-mutants.txt`". Quel log ha 3.162 righe ed è la corsa del giro 8.

Effetto: per 36 guasti e per il codice nuovo delle memorie nel repo non c'è la prova citata. I 36 li ho provati io con i semi da 0 e sono tutti presi: è sbagliato il documento, non il compilatore.

Correzione: mettere nel repo i log delle corse di oggi e rifare le righe 36, 37 e 172 con quei numeri. Finché mancano, scrivere di quale giro è ogni log.

### 2. MEDIO — I comandi di "Uso" del LEGGIMI, copiati così, non compilano nessun chip
`LEGGIMI.md` r. 11-13. Il commento dice "KaHyPar 1.3.7 nel venv", ma `ambiente.sh` (scritto da `installa.sh` r. 56-61) non mette nessun venv nel PATH.

Comando: `env -i HOME=/root PATH=/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin bash /tmp/x19-w/s/leggimi_uso.sh`
```
/usr/local/bin/python
    import kahypar
ModuleNotFoundError: No module named 'kahypar'
```
Gli stessi argomenti con `/home/claude/strumenti/venv-v4/bin` nel PATH compilano (VCPL 859 su PicoRV32).

Correzione: aggiungere al LEGGIMI `export PATH=/home/claude/strumenti/venv-v4/bin:$PATH`, e scrivere come si crea `venv-v4` (`installa.sh` crea solo `venv`).

### 3. BASSO — Restano file di una corsa vecchia, e la prova che dice "nothing old is left" non li guarda
`compila4.py`, `togli_vecchi`: "se la compilazione si ferma non resta niente di vecchio". `prove.py` r. 1546, `old_files`: "leaves nothing of an earlier run".

Comando: `bash /tmp/x19-w/s/old_files.sh` (stesso nome, prima con 8 FPGA poi con 1)
```
VCPL 615 (per FPGA [615], semi [1]); 0 s
cand-0-2-1.pkl chip.fnx divisione.json fpga0.pkl occupato pezzo0.fnx pezzo1.fnx ... pezzo7.fnx stati.json
F in divisione.json: 8
```
`divisione.json` e `pezzo1`-`pezzo7` sono della corsa con 8 FPGA. La prova mette nella cartella solo `cand-`, `fpga` e `unito`, quindi non può vederlo. Il danno è piccolo: il programma vecchio si toglie davvero, e una divisione vecchia si rifiuta se cambiano F o il chip.

Correzione: togliere anche `pezzo*`, `chip.fnx`, `stati.json`, `w*.pkl` e `divisione.json` (quest'ultimo dopo averlo letto, se è quello dato con `--divisione`), e aggiungerli alla prova. Oppure correggere le due frasi.
