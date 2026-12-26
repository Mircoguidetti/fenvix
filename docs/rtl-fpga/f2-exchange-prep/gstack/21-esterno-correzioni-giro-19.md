# Esito: PULITO — critici 0, alti 0, medi 1, bassi 2

## Cosa ha verificato / cosa NON ha verificato
**Verificato, rifacendo i conti:**
- **I 305 difetti, dai 20 log `circuit`:** 198 `seen` + 1 `STALE` = 199 visti, 106 non mostrati, zero `HOLE`, zero `UNDECLARED`, "missed by some program: 0" in tutte le parti. 179 core + 107 scambio + 19 nostri.
- **I 106 nomi e i loro gruppi** in `not_shown.txt` sono gli stessi dei log, uno per uno: 36 / 19 / 14 / 14 / 9 / 7 / 2 / 2 / 1 / 1 / 1. I numeri di `RISULTATI.md:174` tornano. Lo `STALE` non è più nell'elenco.
- **I bit dei registri:** `stuck.py --merge` sui 12 log dà `not_seen.txt is right: 6693 of 20191 bits`. Le 12 righe in `circuit_faults.txt` sono quelle dei log.
- **Commit della prova larga:** nei log c'è `cfb1ab14`. Da lì a HEAD, in `core-v4/rtl` cambiano solo l'attributo `ram_style`, il parametro `CAS_STYLE` e il controllo sul suo nome. In `tests.txt`, prima e dopo l'unione, cambiano solo i tempi.
- **Durate:** `run_tests.py` 1.768 s, `run_faults.py` 1.476 s; parti `held` di GitHub da 79 a 221 minuti, parti `circuit` da 90 a 296; dalla prima all'ultima 20 ore e 48 minuti.
- **`pack.py --check` passa:** `small-sources.tar.xz: 39520 bytes`, rc 0. Il commento di `host/replay.h` è tornato com'era.
- **Rilievi dei due rapporti del giro 19:** corretti tutti nella sostanza (stato del lavoro, commit, durata, data della sintesi, 2 giri per tre programmi, righe in `results/`, `small-cl`). Restano i rilievi 2 e 3 qui sotto, su due di quelle correzioni. I voti nella riga del giro 19 sono quelli dei rapporti. Nei quattro documenti non ci sono più segni `@@`.
- **`[skip ci]` e merge:** su GitHub le quattro merge guardate con `[skip ci]` hanno zero corse, quella senza ne ha una. È coerente con la frase nuova di `PASSAGGIO.md`, non la dimostra.
- **Registro 5 nel `README.md`:** giusto, nel banco è `G_DONE = 5` ed è quello confrontato con i Vcycle chiesti.
- **Dati privati e chiavi** nelle righe aggiunte: nessuna chiave; cercati con una ricerca di testo.

**NON verificato:** le prove intere, non rilanciate; con quale commit sono state rifatte le parti `held` 0 e 5 (i loro log non lo dicono); AWS e FPGA vere.

## 1. MEDIO — Il motivo di 36 difetti su 106 è descritto in modo falso
**Dove:** `docs/rtl-fpga/f2-exchange-prep/RISULTATI.md:174`: "36 un controllo che scatta solo se arriva roba dal partecipante sbagliato".

**Prova:** `tests/not_shown.txt`, gruppo `[wrong partner]`: "acts only when the core, another participant, the host or the bus does something wrong: here they are all right". Non è un messaggio arrivato da quello sbagliato: è uno qualunque dei quattro che sbaglia. Nel gruppo ci sono per esempio `core, host: comando vietato non segnalato` (l'host), `exchange, BRESP ignored` (il bus), `exchange, registers written while on` (l'host).

**Danno:** è il gruppo più grande. Chi legge crede che manchi solo la prova del mittente sbagliato, invece mancano anche gli errori del bus, dell'host e del core.

**Correzione:** "36 un controllo che serve solo se il core, un'altra FPGA, il computer o il bus sbagliano: qui nessuno sbaglia". Nella stessa frase conviene spiegare "errore 6" ("un messaggio che resta sbagliato per 2 millesimi di secondo") e il gruppo da 19 ("si vedono solo fermando tutto con qualcosa ancora in viaggio").

## 2. BASSO — 162 righe di `circuit_faults.txt` sono tagliate e il file non lo dice
**Dove:** `lab/rtl-fpga/f2-exchange-prep/results/circuit_faults.txt`, righe dei difetti.

**Prova:** confronto con i log: 325 righe, 163 uguali, 162 tagliate a circa 230 caratteri. In 22 difetti visti il taglio toglie proprio il programma che li vede:
```
file: seen     exchange, read without room in the buffer | … pauses 0 2: not seen; many 0 8
log:  … many 0 8: not seen; dense 14 8: not seen; code 0 2: not seen; host 0 8: not seen; dense 0 2: not seen; l-lines 0 2: seen 2/2 | round 0 …
```
**Danno:** gli esiti sono giusti, ma con il solo repository non si sa quale programma vede quei 22, né si rilegge l'esito dei 24 programmi per i non visti.

**Correzione:** salvare le righe intere. In alternativa scrivere in testa al file che sono tagliate e aggiungere, per i visti, il nome del programma.

## 3. BASSO — `PIANO-metodo.md` dice che la risposta l'ha data il giro 14
**Dove:** `docs/rtl-fpga/f2-exchange-prep/PIANO-metodo.md:5`: "se l'elenco che ne esce chiude davvero questo tipo di rilievo: lo diceva il giro 14. Com'è andata (26/12): in `RISULTATI.md`, paragrafo 7".

**Prova:** al giro 14 l'elenco non c'era: `gstack/15-review-giro14.md:24` "`not_seen.txt` intero … si fanno dopo", `gstack/15b-revisore-esterno-giro14.md:20` "`not_seen.txt` … che mancano". Inoltre la durata, che la stessa riga dà come non verificata, non è nel paragrafo 7: è in `PASSAGGIO.md`, paragrafo 3.

**Correzione:** "**Com'è andata (26/12):** l'elenco è stato finito dopo i giri 14-18 e controllato nel giro 19; la durata è in `PASSAGGIO.md`, paragrafo 3; i numeri in `RISULTATI.md`, paragrafo 7".

## Nota, non è un rilievo
`docs/rtl-fpga/small-cl/PASSAGGIO.md`, paragrafo 3, dice ancora che `f2-exchange-prep` "non è chiuso". È il foglio di un altro lavoro: va avvisato chi lo segue.
