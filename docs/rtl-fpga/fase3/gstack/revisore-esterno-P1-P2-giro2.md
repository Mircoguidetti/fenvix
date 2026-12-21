# Revisore esterno, P1-P2, giro 2: rilettura delle correzioni del commit `0d5084c4` (21/12/2026)

**Esito: PULITO.** 0 CRITICO, 0 ALTO, 1 MEDIO, 3 BASSO (tutti provati, sotto).

Revisore: un'altra istanza di Claude, che ha ricevuto solo i file e la domanda. Non ho cambiato nessun file del repo
tranne questo (`git status` pulito dopo le prove). Le prove che rompono il codice le ho fatte su una copia in
`/tmp/rev-est-f3-p1g2/` (copia di `lab/rtl-fpga/fase2`, `fase3` e `docs/rtl-fpga/contratti`). L'installazione in
corso (mill, `rocketchip.assembly`) non l'ho toccata.

`python` = `/home/claude/strumenti/venv/bin/python`, dopo `source /home/claude/strumenti/ambiente.sh`.

## Prove rifatte (MISURATO, questa macchina, comandi del documento P1-P2)

Da `lab/rtl-fpga/fase3/modello`:

| Prova | Comando | Risultato mio | Documento |
|---|---|---|---|
| test_modello v1 | `python test/test_modello.py` | 27 passate | 27 |
| test_modello v2 | `FNX_ISA=2 python test/test_modello.py` | 20 passate | 20 |
| test_v2 | `python test/test_v2.py` | 26 passate | 26 |
| test_isa | `python test/test_isa.py` | 7 passate | 7 |
| test_doppio | `python test/test_doppio.py`, `FNX_ISA=2 python test/test_doppio.py` | 38 e 31 | 38 e 31 |
| test_corri | `python test/test_corri.py` | passata (48 / 224 / 28) | passata |
| fuzz v2 | `python test/test_fuzz.py 3000 1` | 2.710 programmi, 515 senza errore, 0 differenze | uguale |
| fuzz v1 | `python test/test_fuzz.py 1000 2` | **891 programmi, 109 rifiutati: è il fuzz v2** (rilievo M1) | "0 differenze" |
| fuzz v1 vero | `FNX_ISA=1 python test/test_fuzz.py 1000 2` | 1.000 programmi, 0 rifiutati, 0 differenze | — |
| guasti Python | `python test/test_guasti.py` | 80 su 80 presi | 80/80 |
| guasti C++ | `python test/test_guasti_cpp.py` | 98 su 98 presi, 1 facendo cadere la libreria ("casella fuori tabella non controllata", segnale 11; rifatto 3 volte: cade sempre), 5 min 7 s | uguale |

Da `lab/rtl-fpga/fase3`:
- `python programmi/prova_v2.py /tmp/prova_pico/pico.fnx --pico /tmp/prova_pico/fw/firmware.bin`: sha256
  42c73f1085104117, v1 k 8 (toro 3×3), VCPL 587, max 163 registri; v2 stesso k, VCPL e istruzioni; pipeline fino a
  r118, SEND fino a r1835; **621.533 cicli** uguali all'interprete; firmware `ok`, fine 3331305460, uguale alla fase 1;
  8.223 Vcycle/s; uscita 0; 4 min 23 s. Uguale al documento ("circa 8.100").

## Correzioni del giro 1: confermate (con prova)

- **gstack R1 (pytest):** i comandi `python test/NOME.py` danno i numeri scritti (tabella sopra). Resta sbagliata una
  riga che il giro 1 non aveva visto: M1.
- **gstack R2 (uscita di prova_v2):** `prova_v2.py ... --pico ... --cicli 50` stampa `DIVERSO` ed esce con **1**
  (prima 0). La corsa completa esce con 0. Senza `--pico` (`--cicli-rif`) il controllo non c'è e non cambia niente.
- **gstack R3 = esterno B2 (tetto Rn ≤ R/2 nel C++):** il guasto della lista (`<= p.R / 2` → `<= p.R`) è preso
  (log di `test_guasti_cpp`). Il mio guasto M1 (tetto tolto del tutto: `p.Rn <= p.R / 2 &&` → niente) è preso. Un
  guasto più fine non è preso: rilievo B1.
- **gstack R4 (core e ciclo nel C++):** il messaggio ora è
  `file .fnxm: core 0 ciclo 1: registro di un'emissione (ISA v2, parti) fuori dai limiti`. Guasti miei presi da
  `test_v2`: core e ciclo scambiati (M3), testo senza core e ciclo (M5). Altri due non presi (B2); e il numero del core
  non è quello del core (B3).
  Ho controllato anche la regola che sta sotto il messaggio nuovo: regola tolta (`if (false)`, M7), confine della
  pipeline `<` → `<=` (M8), confine del `SEND` `>=` → `>` (M9): tutti presi. Nessun altro file dipende dal testo
  vecchio (`grep "ISA v2, parti"`: solo `motore.cpp`, `test_v2.py` che cerca una parte che c'è ancora, e il documento).
- **esterno B1 (commento di compila_v2):** il commento nuovo è vero. `compila._riparando`
  (`fase2/compilatore/compila.py` r. 97-107) prende `ErroreRegistri` e chiama `registri.ripara`; questa conta con
  `pianifica(..., solo_conto=True)` → `_conta_registri` (`calendario.py` r. 174-175), che `compila_v2` non sostituisce;
  con il conto v1 nessun core supera 2.048 e il primo giro esce subito (`registri.py` r. 88-92), poi la ricompilazione
  ridà `ErroreParti`.
- **esterno B3 (righe citate):** `fase2/modello/motore.cpp` r. 7-9 e `fase3/modello/motore.cpp` r. 12-14 hanno la
  stessa frase ("le scritture di un ciclo si applicano quando tutti i core hanno eseguito quel ciclo") (`sed -n`).

Guasti miei sulla copia: `/tmp/rev-est-f3-p1g2/aggiungi.py` li aggiunge alla lista di `test_guasti_cpp.py` della
copia, risultati in `/tmp/rev-est-f3-p1g2/mut.txt` (M1, M3, M5, M7, M8, M9 presi; M2, M4, M6 non presi).

## Rilievi (provati)

### M1 — MEDIO: il comando "fuzz v1" del documento fa girare il fuzz v2

- **Dove:** `docs/rtl-fpga/fase3/P1-P2-modello-e-programmi-v2.md`, riga della tabella
  `| fuzz v1 | python test/test_fuzz.py 1000 2 | 0 differenze |`.
- **Prova:** `test/test_fuzz.py` r. 29: `VERSIONE = int(os.environ.get('FNX_ISA', '2'))` (predefinito 2, come scritto
  anche nella sua testata r. 11). Eseguito:
  ```
  $ python test/test_fuzz.py 1000 2
  test_fuzz (seme 2): {'programmi': 891, 'senza errore': 162, 'errore al primo Vcycle': 716, 'errore dopo': 13, 'rifiutati': 109}, nessuna differenza fra i due modelli
  $ FNX_ISA=1 python test/test_fuzz.py 1000 2
  test_fuzz (seme 2): {'programmi': 1000, 'senza errore': 171, 'errore al primo Vcycle': 815, 'errore dopo': 14, 'rifiutati': 0}, nessuna differenza fra i due modelli
  ```
  I 109 rifiutati del primo sono gli errori della regola v2 (in v1 i rifiutati sono 0).
- **Perché MEDIO:** è lo stesso tipo di errore di R1 (MEDIO al giro 1), nella tabella che la correzione di R1 ha
  riscritto apposta per poter rifare le prove: chi segue il documento crede di aver rifatto il fuzz v1 e invece rifà un
  pezzo del fuzz v2, senza nessun segno. Il risultato v1 in sé regge (0 differenze con `FNX_ISA=1`, sopra).
- **Correzione:** `FNX_ISA=1 python test/test_fuzz.py 1000 2`.

### B1 — BASSO: il tetto Rn ≤ R/2 nel C++ ha ancora un guasto che nessuna prova prende

- **Dove:** `fase3/modello/motore.cpp` r. 148; la prova nuova in `test_v2.prova_fnxm_fatto_a_mano` usa solo R = 2.048
  e Rn = R.
- **Prova:** guasto M2 `p.Rn <= p.R / 2 &&` → `p.Rn < p.R &&`: `test_guasti_cpp` della copia (test_doppio, test_v2,
  fuzz semi 11 e 12) dice `1 guasti non presi: ['REV M2 tetto R/2 -> < R']`. Non è un guasto equivalente: con R non
  potenza di 2 cambia il risultato. `/tmp/rev-est-f3-p1g2/m2.py`, stesso `.fnxm` con la riga P cambiata in R = 24,
  Rn = 16 (potenza di 2, più di R/2 = 12, meno di R):
  ```
  giusto carica R=24 Rn=16: False file .fnxm: parametro Rn fuori dai limiti
  guasto carica R=24 Rn=16: True
  ```
  R = 24 è permesso (ISA §1: R ≤ 2.048, nessun obbligo di potenza di 2; `modello_rif` non lo chiede).
- **Perché BASSO:** come R3 del giro 1: è il secondo controllo, dopo `modello_rif`, e serve solo per un file fatto a
  mano.
- **Correzione:** nella prova aggiungere un file con R non potenza di 2 e Rn potenza di 2 fra R/2 e R (per esempio
  R = 24, Rn = 16, oppure R = 2.047 e Rn = 1.024).

### B2 — BASSO: la prova del messaggio con core e ciclo usa numeri che coincidono con altri campi

- **Dove:** `test_v2.prova_fnxm_fatto_a_mano`, ultime righe (`assert f'core {campi[1]} ciclo {campi[0]}:' in msg`).
- **Prova:** le righe di emissione del file della prova sono (ciclo, core, codice, rd, a, …):
  ```
  0 0 13 1792 1 ...   (SEND, emissione 0)
  1 0 15 1791 0 ...   (SET, emissione 1: quella rotta dalla prova)
  ```
  La `SET` ha ciclo 1 = indice dell'emissione 1, e core 0 = campo `a` 0. Guasti non presi da `test_v2` né dal resto
  del giro di `test_guasti_cpp`: M4 (`std::to_string(e.ciclo)` → `std::to_string(i)`, il numero della riga) e M6
  (`std::to_string(e.core)` → `std::to_string(e.a)`) (`/tmp/rev-est-f3-p1g2/mut.txt`).
- **Perché BASSO:** riguarda solo il testo di un errore del lettore per file fatti a mano.
- **Correzione:** rompere un'emissione con ciclo diverso dal suo indice e core diverso dagli altri campi (per esempio
  un programma con un `NOP` iniziale e due core).

### B3 — BASSO: nel C++ "core X" è la posizione nella lista del file, non il core

- **Dove:** `motore.cpp` r. 199-201 usa `e.core`, che `esporta.py` r. 25-33 scrive come "indice del core = posizione
  nel documento". Il documento P1-P2 dice "Errore con core e ciclo, nel Python e nel C++".
- **Prova:** `/tmp/rev-est-f3-p1g2/indice_core.py`: due core nel documento nell'ordine (0, 1), (0, 0); `SET` del core
  (0, 1) spostata nella parte della rete:
  ```
  ordine dei core nel documento: [(0, 1), (0, 0)]
  C++   : file .fnxm: core 0 ciclo 1: registro di un'emissione (ISA v2, parti) fuori dai limiti
  Python: ErroreModello core (0, 1) ciclo 1 SET r1792, #3: la pipeline scrive solo nella parte della pipeline (registri 0-1791, ISA v2)
  ```
  Il C++ dice "core 0" per il core (0, 1).
- **Perché BASSO:** il numero è giusto rispetto al campo del file `.fnxm` (la riga dell'emissione dice `0`), e l'errore
  si vede solo con un file fatto a mano; ma chi legge "core 0" va a guardare il core sbagliato.
- **Correzione:** scrivere nel messaggio il core vero (`p.fc[e.core]`, cioè FPGA e core) oppure il testo `chi` che il
  file porta già per ogni emissione (esadecimale di "core (0, 0) …"); o scrivere nel documento che nel C++ è
  l'indice del core nel file.

## Aperti

Nessuno di voto CRITICO o ALTO. M1, B1, B2, B3 sono da correggere (o da scrivere con il motivo) e da far rileggere.

Notato, non è un rilievo: il giro 1 diceva "97 guasti, 0 cadute"; oggi il guasto "casella fuori tabella non
controllata" fa cadere la libreria (segnale 11) a ogni corsa (3 su 3). Conta come preso (nessuna prova passa) e il
documento lo dice già.

## Conteggio del giro

Giro 2: CRITICO 0, ALTO 0, MEDIO 1 (M1), BASSO 3 (B1, B2, B3). Esito: **PULITO**.
