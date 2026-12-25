# Review del compilatore v4, prima parte (giro 19, commit e2ac52b3)

**Esito: PULITO. Critici 0, alti 0, medi 3, bassi 2.**

Skill gstack `review`, "full review" con `--all-specialists` (oggi la skill ha un solo specialista, `cross-cutting`, fatto da chi scrive). Diff del giro: `c6c5abfc..e2ac52b3`, nel contesto di tutta la prima parte.

In breve: nessun programma sbagliato e nessun chip rifiutato dove il LEGGIMI dice che il posto è certo. Le correzioni del giro 18 fanno quello che dicono. Restano una prova che manca, la riga P6 dei RISULTATI che su questo codice non è vera, e una frase nuova del LEGGIMI che consiglia un rimedio che lì non può funzionare.

## Cosa ha verificato / cosa NON ha verificato
**Verificato, eseguendo sul commit:**
- `golden.py`: tutto uguale. `prove.py mano`: stesse righe del log. `coverage_check.py rules` (80 pezzi, 70 con guasti, 256 guasti diversi) ed `errors` (20.130 programmi rovinati, 48 errori su 48).
- **Guasti:** i 36 di `GUASTI` che non trovo con lo stesso nome nel log salvato, compresi i due nuovi: tutti presi (semi da 0).
- **Cambiamenti a macchina** su `prepara`, `separate_reads` e `_spread.choices` di `fronte.py` (235): 3 non visti (M1, M2).
- **Semi nuovi:** `caso --quanti 300 --da 1900000` (266 eseguiti), `room --quanti 400 --da 190000`, `disco --quanti 100 --da 1900000`, `certain_chip` 5000-5399 (396 su 396, 4 troppo piccoli): tutto bene.
- **Chip a caso miei** (`fuzz.py`, gruppi contati da me dal chip): 2.188 compilati e uguali all'interprete, 0 diversi, 0 rifiutati dove il posto è certo; 4 rifiutati oltre quel limite.
- **PicoRV32**, 2 FPGA: VCPL 616, stesso sha256 del log per programma e documento.
- **Correzioni del giro 18:** la seconda divisione anticipa 8 letture su 18 e 12 su 25 nei due chip nuovi; nel caso -2 di `disco` ci sta solo il seme 2, che è l'ultimo; percentuali 67-88 % rifatte (67,3-88,1 %); nomi `anticipa/N` provati su registri, memorie, ingressi e uscite: si ferma solo per una memoria, 3 volte su 60.

**NON verificato:**
- `guasti`, `mutants` e `reasons` interi (girano altrove); i guasti con i semi da 5.000.
- Rocket, 3x3, lr10, 64 core; `memory_limits.py` non rilanciato. PicoRV32 non eseguito (vale lo sha256).
- La corsa dei 235 cambiamenti è stata fermata dal limite di tempo e ripresa a pezzi (`mut.log`, `r1.log`, `r2.log`, `rest.log`): qualcuno dei primi 98 potrebbe non essere arrivato in fondo.

## Rilievi

### M1 - MEDIO - Se `separate_reads` perde `& good` il compilatore non finisce più, e nessuna prova lo vede
`fronte.py`, `separate_reads`: `lost = users[stack.pop()] & good`. Il codice di oggi è giusto.

**Le prove restano verdi.** `python coverage_check.py mutants --modules fronte --functions prepara _spread.choices separate_reads --processes 2` (`mut.log`):
```
NOT SEEN: fronte | separate_reads | BitAnd: only the left side | users[stack.pop()] & good | lost = users[stack.pop()] & good
```
**Il cambio fa danno** (`python loop.py`). 2 FPGA, toro 2x1, N 1; 12 memorie da 4.000 parole, ognuna letta a (quello che dice una tabella) xor (quello che lei ha detto il ciclo prima):
```
today: compiled 0.0s [... 'memories moved to FPGAs with more room'] equal
without "& good": NEVER ENDS (stopped after 60 s)
```
Serve una lettura che torna su se stessa: nei chip delle prove non c'è.
**Correzione:** il chip di `loop.py` in `own_memories`, più il guasto in `GUASTI` e in `rules.txt`.

### M2 - MEDIO - RISULTATI, riga P6: "passa" non è vero per il codice di oggi
`RISULTATI-compilatore-v4.md:37` e `:172`. Il piano (§4, P6) chiede che `coverage_check.py` passi.
1. **Oggi `mutants` fallisce.** Oltre a M1 ci sono due cambiamenti non visti e non elencati, tutti e due senza effetto sul programma:
```
NOT SEEN: fronte | _spread.choices | constant + 1 | 1 | sign = 1 if stay or max(words) > wide else -1 #2     (mut.log)
144 NOT SEEN fronte | prepara | if always | other | if other: #2                                            (rest.log)
```
   Il primo è il gemello della riga aggiunta a `mutants.txt` in questo commit: è stato elencato l'1 e non il -1. Il secondo rifà la stessa divisione di prima.
2. **I numeri sono del giro 8.** "3.255 cambiamenti", "gli altri 214 stanno in `mutants.txt`", "`dividi4`, l'unico modulo cambiato". Oggi i cambiamenti possibili sono 3.837 e le righe elencate 240 (contati con `coverage_check.mutations`). Da `a5e90ee0` sono cambiati anche `fronte.py`, `compila4.py` e `documento.py` (`git diff --stat`). Già segnalato al giro 12.
3. **"La corsa sul codice corretto è nel log `coverage-mutants.txt`" (riga 172) è falso.** Quel log non cambia da `a5e90ee0` (giro 8) e dice "mutants: 3162".

**Correzione:** elencare i due senza effetto, chiudere M1, e finché la corsa intera non è finita scrivere "in corso sul codice di oggi; l'ultima completa è del giro 8".

### M3 - MEDIO - LEGGIMI: "o una divisione migliore" non può funzionare proprio nel caso descritto
`LEGGIMI.md:43`, frase nuova: "se supera `C × S`, più scelte non bastano, servono più core con memoria o una divisione migliore". Anche il rifiuto consiglia `--divisione` (`fronte.py:258-259`).

`--divisione` accetta solo i due chip che il compilatore ha già provato (tutte le letture anticipate, o senza quelle che legano). Il numero scritto è il più piccolo dei due gruppi più grandi: se supera `C × S`, quel gruppo non entra in una FPGA in nessuno dei due casi.

**Prova** (`python remedy.py`). 8 FPGA, toro 4x1, N 4, `C × S` = 32.768:
```
... more cores with memory, or --divisione; the biggest group of memories kept together has 42000 words
all reads : ... fits alone in an FPGA: False | partitions with room, out of 300: 0
without those that tie : ... fits alone in an FPGA: False | partitions with room, out of 300: 0
middle way: a partition with room exists: True
given with --divisione: ErroreFronte ... divisione fatta su un altro FNX-IR (impronta diversa)
middle way from inside: compiled, against the interpreter: None      <- None = uguale
```
Con più core funziona: lo stesso chip su 8x1 compila ed è uguale all'interprete (`morecores.py`).
Medio e non alto: il primo rimedio è giusto, e la frase dopo dice bene che il chip potrebbe starci.
**Correzione:** "servono più core con memoria: `--divisione` qui non basta"; nel messaggio, togliere "or --divisione" quando il gruppo supera il posto di una FPGA.

### B1 - BASSO - "259 su 259 presi" cita due log che ne hanno 224
`RISULTATI-compilatore-v4.md:36`. `grep -c "^   preso"` dà 224 sia per `prove-guasti.txt` sia per `prove-guasti-5000.txt`: sono del commit `06a689a6` (giro 12). Anche "l'elenco è in `prove-guasti.txt`" non vale per quelli nuovi.
Il numero sembra giusto con i semi da 0: i 36 che mancano nel log li ho lanciati e sono tutti presi (`faults_missing.py`).
**Correzione:** salvare i log nuovi, o scrivere che quelli nel repo sono del giro 12.

### B2 - BASSO - RISULTATI: il rifiuto non dice che le vie di mezzo non si provano
`RISULTATI-compilatore-v4.md:120`: "è un limite scritto nel LEGGIMI, e il rifiuto lo dice". Il messaggio intero (prova di M3) parla di scelte cambiate, core, `--divisione` e gruppo più grande, non delle letture.
**Correzione:** togliere "e il rifiuto lo dice", o aggiungerlo al messaggio.

## I rilievi del giro 18
| Rilievo | Esito |
| --- | --- |
| "Non può starci" (alto) | chiuso; la frase nuova accanto ha M3 |
| Quali letture nella seconda divisione (alto) | chiuso: due chip misti, e il guasto è preso |
| Terzo seme dalla riga di comando (medio) | chiuso: guasto preso |
| Gruppo più grande senza prova (basso) | chiuso: 4.008 e 20.016 parole nei casi nuovi |
| Log di `disco`, percentuali, nomi (bassi) | chiusi, rifatti |

## Specialista e formato della skill
Pre-Landing Review: 5 issues (0 critical, 5 informational), con i voti chiesti per questo giro.
Cross-cutting, danni che non si annullano: nessuno. Il diff non tocca rete, segreti o file dell'utente; `github/run.txt` cambia solo la riga che fa partire le prove.
Gate edits: none. Letti a mano: le prove cambiate sono più severe; le due righe nuove di `mutants.txt` sono davvero senza effetto (`alfa` non la passa nessuno, e di `sign` conta solo il segno).

**Saltato:** preambolo, telemetria, registro e programmi della skill (`gstack-review-log`, `gstack-gate-diff`, `gstack-review-precision`); Codex e secondo modello; altri agenti; rete, aggiornamento della base e PR; correzioni del codice (revisione in sola lettura).

Tutti i programmi e i log citati sono in `/tmp/g19-w` (di `fuzz.py` non ho salvato il log). Nessun file seguito da git è cambiato; in `/tmp/g19` ci sono due cartelle ignorate da git, scritte dalle prove (`fase1/fnxir/__pycache__`, `fase3/modello/costruito`).
