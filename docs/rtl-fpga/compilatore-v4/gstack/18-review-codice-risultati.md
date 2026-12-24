# Review del secondo cambio di metodo (compilatore v4, giro 8, 24/12/2026)

Skill gstack `review`, "full review" con `--all-specialists` (specialisti fatti uno dopo l'altro da chi scrive), su `git diff 3e218e8e d8ea0e3e` di
`lab/rtl-fpga/compilatore-v4` e `docs/rtl-fpga/compilatore-v4` (senza `PIANO-lotti-invii.md`). PR type: application. I file che finiscono in "b" non li ho letti.

**Esito: NON PULITO. Critici 0, alti 1, medi 2, bassi 3**

In breve: **nessun programma sbagliato e nessun chip valido rifiutato dal compilatore di oggi, in tutto quello che ho provato.** Le uscite fissate (`golden.py`) sono un controllo molto forte.
Resta una regola del §3 provata solo a metà (A1): lo spostamento di alberi "come oggi" può girare con altri parametri senza che nessuna delle prove rifatte se ne accorga.
Poi ci sono motivi falsi in `mutants.txt` (M1) e una frase troppo forte su `--sposta` (M2).

## Cosa ha verificato / cosa NON ha verificato
- **Verificato, eseguendo in `/tmp/rv-c8gs` (2 processi per volta, tranne alcuni minuti con 3; `ulimit -v 4000000`):**
  - Codice di oggi: `golden.py` (542 uguali), `coverage_check.py rules` ed `errors` (stessi numeri dei log), `prove.py` `mano`, `comando`, `divisione`, `morti`, `riparto`, `uguale`, `disco`: verdi.
  - 700 circuiti "ricchi" di `golden.py` (`rich_case`, 0-699), che nessuna prova confronta con l'interprete: 655 eseguiti e giusti, 45 rifiutati con un motivo previsto, 0 sbagliati.
  - 36.565 programmi rovinati a caso in modi che `coverage_check.py` non usa (qualunque numero del documento, elementi tolti, doppi o scambiati, istruzioni spostate): nessuno accettato dal controllo e dal modello dà risultati diversi.
  - `golden.py` contro cambi a macchina di tipi che `coverage_check.py` non ha (costante - 1, primo elemento saltato, istruzioni scambiate, ordine rovesciato, argomenti scambiati, voci di dizionario tolte): 38 non visti; quelli che ho letto non cambiano niente o li guarda un'altra prova. Serie fermata prima della fine.
  - Motivi di `mutants.txt`: 76 provati su 246, partendo dai più rischiosi; gli altri solo letti.
  - A1: le parti di `prove.py`, `golden.py` e `coverage_check.py rules` ed `errors` con il guasto dentro; di `guasti` solo gli 11 del §3.8.
- **NON verificato:**
  - `prove.py caso` e `guasti` sul codice senza modifiche: letti nei log. `caso` rifatto solo con il guasto di A1 dentro (stessi conti del log).
  - `coverage_check.py mutants` intero (3 ore): letto il log, i conti tornano (2.916 + 246 = 3.162). I 173 guasti con i semi da 5.000: solo letti nel log.
  - lr10, 64 core, 3x3, Rocket e PicoRV32 non ricompilati: `compila4.py` e gli altri moduli del compilatore non sono cambiati in questo diff. I loro numeri li ho confrontati con i log.
- Nel repo ho scritto solo questo file.

## Rilievi

### A1 - ALTO - §3.8 "spostamento di alberi come oggi": provato solo contro un guasto grosso
`compila4.py:122`, `prove.py:346` (`uguale_uno`), `prove.py:1751` (il guasto "trees moved with other parameters than today").

Il piano vuole lo stesso spostamento della fase 2, che usa S 128, V 4 e 8 passi. Il guasto della prova cambia tutti e tre i parametri insieme e di molto (S 8, V 1, 1 passo).
Con un cambio più piccolo la regola è rotta e le prove restano verdi.

**Prova.** In una copia ho cambiato solo la riga 122: `SP.sposta(W, r['div'], prova, S=64, passi=2, errori=NON_STA)`. Risultato:

| Prova | Con il guasto dentro |
| --- | --- |
| `golden.py` | 542 uguali |
| `prove.py uguale` (600 circuiti) e `caso` (2.400) | TUTTO BENE, 0 sbagliati |
| `prove.py` `disco`, `disco_ferma`, `mano`, `comando`, `divisione`, `morti`, `riparto` | TUTTO BENE |
| `coverage_check.py rules` ed `errors` | ALL GOOD |
| `prove.py guasti` | gli 11 guasti del §3.8: tutti presi. Gli altri 162 non li ho completati con il guasto dentro (sotto) |

Che il guasto rompa la regola si vede su quattro circuiti più grandi (F 1, opzioni spente, `--sposta`), confrontati con la fase 2:

| Circuito (seme) | Toro, L | VCPL fase 2 | Compilatore di oggi | Con un solo parametro cambiato |
| --- | --- | --- | --- | --- |
| 102 | 4x4, 14 | 300 | 300, stesse istruzioni | 2 passi: 312, diverso |
| 21 | 4x4, 3 | 117 | 117, stesse istruzioni | 2 passi: 118, diverso |
| 6 | 4x4, 14 | 232 | 232, stesse istruzioni | S 64: 231, diverso |
| 89 | 2x2, 14 | 556 | 556, stesse istruzioni | S 64: 550, diverso |

Anche S 64 da solo e 2 passi da soli passano `golden.py`, `uguale` e `caso`. V 2 da solo invece è visto (`golden.py` 3 diversi, `uguale` 4).
La corsa intera di `prove.py guasti` si è fermata per un motivo mio, non perché ha visto il guasto: il suo guasto "trees moved with other parameters" e il mio scrivevano `S` due volte nella stessa riga. Ho riscritto il mio in un altro modo e rifatto solo gli 11 del §3.8. Gli altri 162 guasti provano le prove, non cercano questo errore.

**Il compilatore di oggi è giusto:** manca la prova. È il rilievo alto del giro 7 su §3.8, chiuso a metà.

**Correzione:** aggiungere a `uguale` qualche circuito più grande con `--sposta` dove S e i passi contano (i quattro sopra bastano), e un guasto per ogni parametro: S, V, passi.

### M1 - MEDIO - 19 motivi di `mutants.txt` sono falsi
`RISULTATI-compilatore-v4.md:36` dice "246 senza effetto, ognuna con il motivo". Ne ho provati 76 e 19 un effetto ce l'hanno:

| Righe di `mutants.txt` | Che cosa c'è scritto | Che cosa succede (provato) |
| --- | --- | --- |
| 9 delle 14 `tempi \| libreria` (373, 374, 377, 378, 379, 382-385) | "stesso codice, solo più lento" | con la cartella della libreria vuota il compilatore si ferma: `OSError`, `FileNotFoundError`, `NameError`, `FileExistsError`, `TypeError`. Nessuna prova parte da una cartella vuota |
| 2, 3 (`sistema`, `<=` diventato `<`) | "al bordo si prova prima l'altro rimedio" | chip validi rifiutati: `caso` semi 955, 6979 e 8539 per la riga 2, semi 6979 e 8539 per la riga 3. La riga 2 la vede `riparto` con il seme 238 |
| 108, 112 e il primo `continue` tolto (`_riparti`) | "cambia solo quale programma giusto esce" | `caso` seme 1327: oggi compila (VCPL 73), con il cambio "nessun candidato sta nei limiti". `caso` lo conta come un rifiuto normale |
| 40 (`togli_vecchi` senza `.tolti.txt`) | "pulizia" | `disco` seme 12 lo vede |
| 69, 70, 71 (`controlla_scambi`, `doc['ingressi']`) | "questo danno dà sempre anche un altro errore" | con un posto di ingresso in una FPGA che non esiste oggi esce `FPGA that does not exist`, con il cambio nessun errore |
| 155 (`--passi` senza `choices`) | "lo dice dopo `argparse`" | con `--passi 3` il compilatore parte e cancella il programma vecchio |

Non è un difetto del compilatore. Le righe 2, 3 e quelle di `_riparti` però fanno rifiutare chip validi: è un effetto, e le prove non lo fissano.

**Correzione:** togliere o riscrivere quelle righe; una prova che costruisce la libreria in una cartella vuota; in `caso` l'elenco fisso dei semi rifiutati, così un rifiuto in più si vede; per i cambi a macchina gli stessi semi di `prove.py` in `disco` e `riparto`.

### M2 - MEDIO - "come la fase 2" non vale sempre con `--sposta`
`RISULTATI-compilatore-v4.md:119`, `compila4.py:125`.

Sul codice di oggi, senza guasti, ho trovato un circuito (seme 2, 200 nodi, toro 4x3, L 3) dove fase 2 e compilatore v4 hanno tutti e due VCPL 78 ma istruzioni diverse.
**La causa è provata:** con F 1, a parità di VCPL, la fase 2 tiene la divisione spostata e la v4 quella di partenza. Cambiando `>=` in `>` alla riga 125 le istruzioni tornano uguali. È una scelta voluta (il guasto "spostamento tenuto anche se non scende" la fissa), ma piano e risultati non la scrivono.
Il programma è giusto e lungo uguale, ed è raro: `uguale_uno` su altri 300 circuiti con `--sposta` (semi da 600 a 1.497) non ne trova nessuno.

**Correzione:** scrivere nel piano e nei risultati "uguale alla fase 2 quando il VCPL scende; a parità resta la divisione di partenza", e mettere il caso fra le prove.

### B1 - BASSO - il log dei cambi a macchina finisce con `FAILED` e i risultati non lo dicono
`risultati/coverage-mutants.txt`, ultime righe: `NOT SEEN: registri4 | _riparti | without element 2 ...` e poi `FAILED`. L'intestazione del log lo spiega (80 righe tolte e 1 aggiunta a mano dopo); `RISULTATI-compilatore-v4.md:36` scrive solo "passa ... 0 scoperte". È il B3 del giro 7, ancora aperto.
**Correzione:** una frase nei risultati, o rifare la corsa con l'elenco finale.

### B2 - BASSO - due durate diverse per `golden.py`
`golden.py:9` dice "about half a minute with 4 processes", i risultati e il LEGGIMI un quarto di minuto. Misurato qui: 24 secondi con 2 processi. **Correzione:** un numero solo.

### B3 - BASSO - "PicoRV32 ricompilato oggi ... uguali byte per byte" senza log
`RISULTATI-compilatore-v4.md:111`. In `risultati/` non c'è il log di questa ricompilazione. Non l'ho rifatta: il file di partenza che ho trovato sta in una cartella che non potevo toccare. **Correzione:** salvare il log con le impronte dei file.

## Che cosa è confermato
- **Rilievi del giro 7 (`gstack/17`):**

| Rilievo | Stato |
| --- | --- |
| A1 (`tolti.txt`) | chiuso: `disco` lo confronta e il suo guasto è preso |
| M1 (motivi falsi) | i quattro di allora sono corretti; lo stesso tipo di errore c'è ancora (M1 qui) |
| M2 (controllo a ogni giro) | chiuso, con il suo guasto |
| M3 (frasi) | chiuso |
| B1, B2 | chiusi |
| B3 (`FAILED` nel log) | **aperto** (B1 qui) |

- **Il compilatore di oggi:** 0 programmi sbagliati in tutte le prove rifatte e nei 700 circuiti in più.
- **`controlla4.py`:** 36.565 programmi rovinati, 0 buchi. 28.590 rifiutati; 3.934 accettati con gli stessi risultati; 2.857 accettati da lui ma fermati dal modello della ISA in lettura (solo la forma del documento); 1.184 fermano il controllo con un'eccezione, quindi non passano.
- **I conti tornano con i log:** 3.162 = 2.916 + 246; 173 guasti presi con tutti e due i gruppi di semi; 341 rifiutati = 292 + 49; 399 circuiti con le FPGA eseguite da sole; i numeri di P3, P4, P7 e P8.
- **Motivi veri:** quelli di `posti_memoria` (0 differenze fino a 24x24 e N 12), quelli di `documento` (0 differenze su 72 circuiti).
- **Regole del progetto:** il §3 del piano non è cambiato; codice nuovo in inglese; numeri con l'etichetta; la sezione "Cosa ha verificato / cosa NON ha verificato" c'è nel piano e nei risultati; nel diff di `prove.py` nessun controllo che ho letto è stato allentato.

## Specialisti
| Specialista | Esito |
| --- | --- |
| Testing | A1, M1 |
| Maintainability | M1, B2 |
| Reliability | M1 (libreria in una cartella vuota) |
| Documenti contro log | M2, B1, B3 |
| Performance, security, API, simplification, cross-cutting | niente di serio |
| Data migration, state machines | non si applicano |

Passi della skill diversi dal solito: la skill installata dice di non fare lista e specialisti in questo caso; li ho fatti lo stesso, uno per uno, perché lo chiede `CLAUDE.md`. Non ho usato Codex, altri agenti, la telemetria e i programmi di servizio della skill. Il revisore esterno è lanciato a parte.

## Come rifare i circuiti di A1 e M2
`P` è `prove.py`. A1: `f, r = chip(seme)`, poi toro e L nell'ordine `r.choice([(2, 1), (2, 2), (3, 2), (4, 4)])`, `r.choice([3, 14])`. M2: `tree(2, 200, 8)`, toro 4x3, L 3.
Il confronto è quello di `uguale_uno`: `Opzioni(NX, NY, 1, (1,), (1,), L, tieni_parole=True, sposta=True)` contro `CF.compila_fpga(f, 1, k=NX * NY, L=L, divisione=None, sposta=True, tab=TAB)`.

```python
def chip(seed):
    r = random.Random(seed); f = P.fnx.Fnx(); f.nome, f.clock = 'big', 'clk'
    reg = [f.registro(f'r{j}', 16, j) for j in range(r.choice([8, 30, 80]))]
    for t in range(r.choice([1, 2, 4])):
        lev = [r.choice(reg) for _ in range(r.choice([200, 500, 900]))]; ops = r.choice([['xor', 'add', 'sub'], ['mul', 'add']])
        while len(lev) > 1: lev = [f.op(r.choice(ops), 16, [lev[i], lev[i+1]]) if i + 1 < len(lev) else lev[i] for i in range(0, len(lev), 2)]
        f.prossimo(reg[t], lev[0])
    for a, b in zip(reg[4 if len(reg) > 4 else 1:], reg): f.prossimo(a, f.op('add', 16, [b, a]))
    for x in reg[:4]:
        if not f.regs[x].get('next'): f.prossimo(x, reg[5])
    f.uscita('o', f.op('xor', 16, [reg[0], reg[1]])); f.uscita('q', reg[-1]); return P.fnx.leggi_testo(f.testo()), r

def tree(seed, n, regs):
    r = random.Random(seed); f = P.fnx.Fnx(); f.nome, f.clock = 'tree', 'clk'
    reg = [f.registro(f'r{j}', 16, j) for j in range(regs)]
    lev = [f.op(r.choice(['add', 'mul', 'sub']), 16, [r.choice(reg), r.choice(reg)]) for _ in range(n)]
    while len(lev) > 1:
        lev = [f.op(r.choice(['add', 'mul', 'sub']), 16, [lev[i], lev[i+1]]) if i + 1 < len(lev) else lev[i] for i in range(0, len(lev), 2)]
    f.prossimo(reg[0], lev[0])
    for a, b in zip(reg[1:], reg): f.prossimo(a, f.op('add', 16, [b, a]))
    f.uscita('o', reg[0]); return P.fnx.leggi_testo(f.testo())
```
