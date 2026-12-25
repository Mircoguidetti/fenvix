# Review del compilatore v4, giro 20 (commit 8b4e1c05)

**A. Correzioni alla prima parte: PULITO.** Critici 0, alti 0, medi 1, bassi 2.
**B. Lotti e ordine degli invii: NON PULITO.** Critici 0, alti 2, medi 1, bassi 5.

In breve: nessun programma sbagliato e nessun periodo più lungo di quello di oggi. I due alti sono:
- il controllo nuovo dei lotti gira anche **senza** `--exchange` e può esaurire la memoria su un chip valido che prima compilava;
- `prove.py guasti`, la prova dei guasti della prima parte, su questo codice si ferma con un errore.

Skill: gstack `review`, "full review" con `--all-specialists`. Oggi la skill ha un solo specialista, `cross-cutting`, fatto da chi scrive.

## Cosa ha verificato / cosa NON ha verificato
**Verificato, eseguendo:**
- **Senza `--exchange` esce tutto come prima (L1):** `golden.py --against` con il `golden.txt` di 5714919c: 563 su 563. `golden.py` di oggi: 753 su 753.
- **Regole:** `coverage_check.py rules` passa (80 pezzi e 49 pezzi). Cambiamenti possibili: 3.838 e 4.869. Righe di `mutants.txt`: 242, tutte ancora nel codice.
- **Semi nuovi (da 700.000) di `test_batches.py`:** `programs` 600 (504 eseguiti e uguali, periodo mai più lungo), più `roads`, `cuts`, `queues`, `pace`, `check`, `disk`, `stopped` (150 l'uno) e `command`: tutto bene.
- **Raccolta con il periodo appena più lungo dei passi**, dove la prova L6 non arriva (`s/tight.py`): 400 su 400 uguali a `carica4.py`.
- **PicoRV32 dalla riga di comando** con `--exchange`, 2, 4 e 8 FPGA, anche con `--sposta` e costo per riga: uguale all'interprete per 2.000 cicli.
- **Guasti della prima parte:** i 37 che mancano nei log e che entrano ancora nel codice sono presi (semi da 0), compresi i due nuovi. I 10 che non entrano più, riscritti da me, sono presi tutti (`s/ten.py`).
- **Tabelle della misura:** controllate contro `batches-measure.txt` e `.json`, e il Rocket contro il suo log: tornano, tranne le frasi di B5, B6 e B7. Rifatti a mano anche lr10 senza i dati (1.329 e 2.216) e la strada B del Rocket (4.964).
- **Correzioni del giro 19:** `separate_reads`, ricerche corte, messaggio di `--divisione`, comandi d'uso in una shell pulita (con il `venv-v4` che c'è già): vanno. Resta A1.
- **Maschera** per 12 × 8, N 4: il valore scritto.

**NON verificato:**
- Rocket a 64 core e lr10 non ricompilati: solo i log.
- Le corse intere di guasti, cambiamenti a macchina e motivi (si fanno altrove). I guasti della prima parte con i semi da 5.000.
- Cambiamenti a macchina sui file nuovi: solo un pezzo di `batches` e `check_batches`, fermato dal limite di tempo (vedi Note).
- **Cercato e non trovato:** un chip dove con `--exchange` il periodo è più lungo perché il calendario che manda presto ci sta al primo colpo e quello di oggi solo alla seconda sistemazione delle memorie (`s/longer*.py`, circa 8.300 chip, con tentativi al limite dei registri). In teoria può succedere; nessun caso.

---

## Ambito B: lotti e ordine degli invii

### B1 - ALTO - Senza `--exchange`, un chip valido che compilava ora finisce la memoria
`check_batches.py:71` (`collection`), chiamata a riga 176 prima di guardare il limite dei passi.

Quando la raccolta ha più passi dei cicli del periodo, il ritardo cresce a ogni Vcycle: il ciclo non trova mai la fine e simula 10.000 Vcycle, tenendo in memoria ogni evento. Succede anche con X = 0, perché il controllo gira sempre. `carica4.py:181`, da cui viene il conto, guarda prima i passi e si ferma.

Riguarda i chip con pochi cicli di calcolo e molto scambio. Rocket e lr10 no (1.882 passi contro 3.603 cicli).

**Prova:** `python /tmp/g20-w/s/mixer.py CARTELLA REGISTRI F NX NY 0 [random]`. Chip: ogni registro è la somma di tre registri a caso. Prima = 5714919c, oggi = 8b4e1c05, stesse opzioni, nessun `--exchange`:

| Chip | Divisione fra le FPGA | Prima | Oggi |
| --- | --- | --- | --- |
| 6.000 registri, 8 FPGA, 16 × 8 | di serie | 18,8 s, 243 MiB | 62,1 s, 1.289 MiB |
| 14.000 registri, 8 FPGA, 16 × 16 | di serie | 53,3 s, 509 MiB | 159,5 s, 2.905 MiB |
| 14.000 registri, 2 FPGA, 32 × 16 | di serie | 143,3 s, 456 MiB | 206,2 s, 5.638 MiB |
| 13.000 registri, 2 FPGA, 32 × 16 | a caso | 125,8 s, 443 MiB | 218,8 s, 10.963 MiB |
| 19.000 registri, 2 FPGA, 32 × 16 | a caso | **compila**, 193,6 s, 597 MiB | **`MemoryError`** con 12,5 GB |

```
  File ".../check_batches.py", line 176, in check
    steps, queue = collection(emitted[o], mine, math.ceil(period))
  File ".../check_batches.py", line 75, in collection
    events += [(free + TO_FREE_A_PLACE, 0, c) for c in freed]
MemoryError
```
(`/tmp/g20-w/big-old.txt`, `big-new.txt`.) La divisione a caso è quella che usano le prove; con quella di serie il fallimento non l'ho raggiunto, ma la memoria cresce di 12 volte.

Inoltre l'avviso stampa un numero senza senso, che dipende dai 10.000 giri: "too many values in the queue of a core: [(0, 6610), (1, 7929) ...]".

**Correzione, provata** in `/tmp/g20-w/fix`: in `collection`, prima di simulare, `if len(steps) > period: return len(steps), 0`. Il primo chip torna a 9,9 s e 249 MiB; `golden.py` (753), `queues` e `check` passano. Serve anche una prova con questo chip e il suo guasto.

### B2 - ALTO - `prove.py guasti` si ferma: 10 guasti su 261 non entrano più nel codice
`prove.py:2523` e le righe di `GUASTI`; la causa sono le righe di `compila4.py` cambiate in questo commit.

I guasti cercano un testo preciso nel codice. Dieci cercano righe che non ci sono più. Il primo che capita ferma tutta la corsa, quindi anche `faults-0` e `faults-5000` su GitHub Actions. `coverage_check.py rules` dice lo stesso `ALL GOOD`, perché confronta solo i nomi.

**Prova:** `python prove.py guasti --quanti 20 --processi 2` (`/tmp/g20-w/guasti.txt`):
```
AssertionError: compila4: 'scelti[p] = min(buoni, key=ordine)' c'è 0 volte
```
`python /tmp/g20-w/s/apply_faults.py CARTELLA`:
```
5714919c:  prove.py 261 faults, 0 cannot be put in the code
8b4e1c05:  prove.py 261 faults, 10 cannot be put in the code
```
I dieci: candidato più lungo; FPGA più svelta; spostamento tenuto anche se peggiora; spostamento tenuto anche se non scende; su disco lo spostamento non si tiene; il riparto cambia la divisione sotto; candidates are not written to disk; second try: only the first way to split; only the first seed; not on the command line.

Sono le regole §3.4, §3.7 e §3.8: oggi nessuna corsa prova che le prove le vedano. "261 su 261 presi" (`RISULTATI-compilatore-v4.md:36`) non vale per questo codice.

**Correzione:** riscrivere i dieci testi (`s/ten.py` li ha già, e sono presi tutti). In `coverage_check.py rules`, controllare anche che ogni guasto entri nel codice: è un attimo, e vede subito questo tipo di errore.

### B3 - MEDIO - `--row-cost` con 16 decimali: il compilatore cade, o sceglie tagli peggiori senza dirlo
`batches.py:54-55` (`size *= cost.numerator`, `last = ... * cost.denominator`) e `FAR = 1 << 60`.

Il piano (§2.5) vuole frazioni esatte e il LEGGIMI accetta un costo "anche decimale". I conti però sono in interi a 64 bit: con il denominatore 10^16 si esce dai limiti. È il numero che Python stampa per 157/134.

**Prova:** `compila4.py pico.fnx --F 2 --toro 4x4 --semi 1 --exchange 200 --row-cost C`:
```
C = 1.17                 period ... 828.34, 3 batches
C = 157/134              period ... 828.3432835820895
C = 1.1716417910447761   ValueError: min() iterable argument is empty      (exit 1, traceback)
```
`python s/overflow.py`, 40 casi per costo, contro il taglio migliore: fino a 14 decimali 40 giusti su 40; con 16, 21 errori, **18 tagli peggiori** e 1 giusto. Esempio (`s/worse.py`): fine 2.832,1 invece di 2.815,7.
Il periodo scritto resta vero per quei tagli, e il programma è giusto.

**Correzione:** in `cut`, se i numeri superano 2^60 usare interi di Python (`dtype=object`), oppure rifiutare in `Opzioni` un costo con il denominatore troppo grande, con un messaggio. Più una prova.

### B4 - BASSO - Con `--exchange` un chip che senza compila può essere rifiutato, e il LEGGIMI non lo dice
`LEGGIMI.md:33` e l'elenco dei motivi di rifiuto. È la regola §2.8 del piano (i limiti del core v4 fermano con X > 0), quindi non è un errore del codice.

**Prova:** `python s/mixer.py ... 6000 8 16 8 X`:
```
X = 0    compiled VCPL 92
X = 5    REFUSED controllo del programma finito: {'batches': {'too many steps of collection': [(0, 103), ...
X = 40   compiled VCPL 93, period 123
```
**Correzione:** una riga nel LEGGIMI: quali limiti fermano (passi, code, righe), e che cosa fare.

### B5 - BASSO - "Più corto in 699, più 23 solo spostando gli alberi" è falso
`RISULTATI-lotti-invii.md:34`. I 23 sono **dentro** i 699: `test_batches.py` conta "shorter period, trees moved" solo se il periodo è già più corto, e non prova che il merito sia dello spostamento.
**Prova:** `python s/ll.py`, 300 semi: `{'shorter': 218, 'shorter, trees moved': 8, 'trees moved and not counted in shorter': 0}`.
**Correzione:** "più corto in 699; in 23 di questi si sono spostati anche gli alberi".

### B6 - BASSO - "Tutti i 20 tipi di errore del controllo": sono 18
`RISULTATI-lotti-invii.md:37`. `test_batches.kinds()` ne trova 18, e 18 sono le righe `came out` in `risultati/test-batches.txt`.
**Correzione:** 18.

### B7 - BASSO - "Oggi 194 nel programma uscito": è 193
`RISULTATI-lotti-invii.md:72`. Il programma di oggi del confronto è quello con N 4 (VCPL 3.603): in `p7-c64-n4.rapporto.json` il massimo dei registri di rete è 193. 194 è quello con N 1.
**Correzione:** 193.

### B8 - BASSO - "Quei giri non hanno cambiato nessuno dei casi fissati che già compilavano (L1)" è falso
`RISULTATI-lotti-invii.md:39`, usato per non rifare il Rocket. L1 parte da 5714919c, quindi non dice niente dei giri 10-19. E il giro 10 (6863ab5a) ha cambiato il programma di tre casi che compilavano già; lo dice anche il suo messaggio di commit.
**Prova:** `python s/r9.py`, prima (53cc8cdd) e oggi:
```
edge memories placed again, N 4       VCPL 443 660c8a38...  ->  VCPL 443 48421cd5...
edge memories placed again, N 1       VCPL 206 e6004052...  ->  VCPL 220 e1711cf5...
```
Il terzo caso (`edge idle memories placed again, N 1`) ha le stesse istruzioni e un documento diverso.
Non vuol dire che il programma del Rocket sia cambiato: quei casi usano la seconda sistemazione delle memorie.
**Correzione:** scrivere che cosa è cambiato, o rifare la corsa del Rocket.

---

## Ambito A: correzioni alla prima parte

### A1 - MEDIO - "261 su 261 presi" cita ancora due log che ne hanno 224
`RISULTATI-compilatore-v4.md:36`. Lo chiedevano tutti e due i rapporti del giro 19 (`34` B1, `34b` 1). È cambiato il numero nel testo, non i log: sono ancora quelli del giro 12 (06a689a6), e non c'è scritto.
**Prova:** `python s/faults_log.py`:
```
prove-guasti.txt 224 in the log; 261 in prove.py; not in the log: 38
prove-guasti-5000.txt 224 in the log; 261 in prove.py; not in the log: 38
```
Anche "l'elenco, con la regola di ognuno, è in `prove-guasti.txt`" non vale per quei 38. Medio e non alto: quelli che entrano nel codice li ho lanciati con i semi da 0 e sono tutti presi.
**Correzione:** dopo B2, rifare le due corse e salvare i log; fino ad allora scrivere "log del giro 12, 224 guasti; la corsa di oggi non è finita".

### A2 - BASSO - "La seconda parte (`XRCV`, lotti, ...) non è cominciata" è falso
`RISULTATI-compilatore-v4.md:8`, e riga 284 ("primo pezzo, lotti e ordine degli invii: piano chiuso"). Lo stesso commit porta codice, prove e misura dei lotti, e la riga 35 dello stesso file ne parla già.
**Correzione:** "lotti e ordine degli invii fatti, in revisione; `XRCV`, scadenze e formato v4 no".

### A3 - BASSO - La frase nuova su PicoRV32 non funziona con il comando scritto sopra
`LEGGIMI.md:20`: PicoRV32 "vuole `--a-caso 10` in `esegui.py`". Con il comando d'uso (8 FPGA, 12 × 8) il compilatore anticipa delle letture, e la prova si ferma:
```
python esegui.py pico.fnx cli/f --tolti cli/f.tolti.txt --cicli 300 --a-caso 10
DIVERSO: registri a caso: il chip deve avere anche i registri delle letture anticipate (NOME.lavoro/chip.fnx)
```
Con 2 FPGA va. Con 4 e 8 va passando `NOME.lavoro/chip.fnx`.
**Correzione:** aggiungere "e come chip `NOME.lavoro/chip.fnx`".

---

## Note, non sono rilievi
- **`collection` nei Vcycle dopo il primo:** la corsa parziale dei cambiamenti a macchina ne ha lasciati 13 non visti, 12 lì (gli altri test usano sempre un periodo lungo). I RISULTATI dicono già che quella corsa non è finita. Aggiungere a `queues` i periodi stretti di `s/tight.py` porta le prove in quella zona, ma almeno uno dei 12 resta non visto anche così.
- **`--batches 7` è lento:** su 3.000 cicli diversi un taglio solo dura 42,5 s, contro 1,3 s con K 2 (`s/cuttime.py`).
- **`--exchange` oltre 2^31** finisce con un errore di Python: valore senza senso pratico.

## Formato della skill
Pre-Landing Review: 11 rilievi (2 bloccanti, 9 informativi), con i voti chiesti per questo giro. `gstack-review-precision gate --read-only` su B1 e B2: `/tmp/g20-w/gate.txt`.
**Cross-cutting, danni che non si annullano:** nessuno. Nessun segreto nel diff; `github/run.txt` cambia solo la riga che fa partire le prove.
**Gate edits:** `gstack-gate-diff` segna 0 punti in A e 3 in B, tutti `noqa` su import che servono così (l'ordine dei percorsi conta). `golden.txt` è riscritto, ma i 563 casi vecchi sono uguali. Nessuna prova allentata di proposito; dieci guasti non valgono più (B2).
**Saltato:** preambolo, telemetria e registro (`gstack-review-log`); Codex (non installato) e secondo modello; altri agenti; aggiornamento della base, PR e rete; correzioni del codice (sola lettura).

Tutto è in `/tmp/g20-w`: script in `s/`, copie del codice in `old/` (5714919c), `r9/`, `fix/` e `clone/`. Nessun file seguito da git è cambiato in `/tmp/g20`; le prove ci hanno scritto due cartelle ignorate da git (`fase1/fnxir/__pycache__`, `fase3/modello/costruito`).
