# Review del terzo cambio di metodo (compilatore v4, giro 9, 24/12/2026)

Skill gstack `review`, "full review" con `--all-specialists` (specialisti fatti uno dopo l'altro da chi scrive), su `git diff d8ea0e3e a5e90ee0` di
`lab/rtl-fpga/compilatore-v4` e `docs/rtl-fpga/compilatore-v4` (senza i file dei lotti). I file che finiscono in "b" non li ho letti.

**Esito: PULITO. Critici 0, alti 0, medi 1, bassi 4**

In breve: nessun programma sbagliato, nessun buco nel controllo a parte, nessuna regola del §3 che si possa togliere con tutte le prove verdi, in quello che ho provato.
Il rilievo alto del giro 8 è chiuso. Quello sui motivi falsi in `mutants.txt` è chiuso quasi tutto: restano 4 righe false, e la misura nuova (`reasons`) su alcune righe non può vedere niente (M1).

## Cosa ha verificato / cosa NON ha verificato
- **Verificato, eseguendo in una copia (`/tmp/rv-c9gs`, al più 2 processi, `ulimit -v 4000000`):**
  - Codice di oggi, tutto verde: `golden.py` (553 uguali), `coverage_check.py rules` ed `errors` (stessi numeri dei log), `prove.py` `mano`, `comando`, `divisione`, `morti`, `riparto`, `uguale`, `disco`, `caso`.
  - 1.700 circuiti strani, scritti da me (F fino a 8, N da 1 a 8, tori 1 × 8, 7 × 1, 6 × 5, L da 1 a 30, memorie con profondità 1, 3 e 5, nomi uguali fra ingressi e registri): 1.448 eseguiti e uguali all'interprete, 0 sbagliati, 252 rifiutati con un motivo previsto (pochi registri, o nessuno stato vivo). A parte, altri circuiti con divisioni: rifiutati (B4).
  - 52.679 programmi rovinati a caso, su opzioni che `coverage_check.py` non usa: 49.221 rifiutati dal controllo, 3.458 accettati e con gli stessi risultati, 0 buchi.
  - 34 guasti di `prove.py guasti` su 181, compresi tutti quelli su come si spostano gli alberi: presi.
  - Una ventina di regole rotte a mano, e 106 cambi a macchina (su 790) di tipi che `coverage_check.py` non ha: tutti quelli che rompono una regola sono visti (sotto).
  - `coverage_check.py mutants` su `morti`: 64 su 64 visti. `reasons` su 24 righe con 44 circuiti: trova le 9 righe tolte dall'elenco che quei circuiti possono vedere.
- **NON verificato:**
  - `coverage_check.py mutants` e `reasons` interi (3 ore e 1 ora e mezza): ho letto i log e rifatto i conti. Su `tempi` e `processi` la mia corsa di `mutants` si è fermata al limite di 9 minuti, senza risultato.
  - Gli altri 147 guasti, e quelli con i semi da 5.000: solo letti nei log.
  - lr10, 64 core, 3x3, Rocket e PicoRV32 non ricompilati: il compilatore non è cambiato in questo diff.
- Nel repo ho scritto solo questo file.

## Rilievi

### M1 - MEDIO - quattro righe di `mutants.txt` sono ancora false, e `reasons` non le vede
`mutants.txt:1`, `:37`, `:346`, `:349`, `:352`; `coverage_check.py`, `reasons`; `RISULTATI-compilatore-v4.md:36` e `:109`.

`mutants.txt` dice "ogni riga è misurata", i risultati dicono che per ognuna delle 216 righe si è misurato che non cambia niente. Quattro un effetto ce l'hanno:

| Righe | Che cosa c'è scritto | Che cosa succede (provato) |
| --- | --- | --- |
| 346, 349 (`tempi`, `exist_ok=True` tolto) | "stesso codice, solo più lento" | se la cartella della libreria c'è e la libreria no (basta cambiare `lista.cpp`), il compilatore si ferma. Lo stesso al primo uso con 2 processi, partendo da niente |
| 37 (`togli_vecchi`, l'ultimo file dell'elenco saltato) | "l'ultimo è il file di blocco, o uno che nessuno legge" | con F 8 e `--semi 1 2 3 4 5 6` l'ultimo dell'elenco è un candidato, e quello vecchio resta |
| 352 (`tempi`, `max(1, ...)`) | con L 1 e una sola istruzione verrebbe 2 invece di 1: il motivo stesso dice che un effetto c'è | VCPL 2 invece di 1 |

**Prova.** La riga 349 messa in una copia (`os.makedirs(COSTRUITI)`), con il compilatore vero:

```
FNX_COSTRUITI=cost compila4.py c.fnx --F 1 --toro 2x2 --memorie-ogni 1 --tieni-stato-morto --processi 2 ...
  oggi:         VCPL 115 (3 volte su 3)
  con la riga:  exit 1, NON COMPILATO ... FileExistsError: [Errno 17] File exists: 'cost'   (2 volte su 2)
```
Con la stessa riga restano verdi `golden.py`, `prove.py mano` (che contiene `library_from_nothing`), `prove.py comando` e `coverage_check.py rules`.
Le altre due: `F 8, --semi 1 2 3 4 5 6 -> resta ['cand-4-2-6.pkl']`; `combinational, L 1: VCPL today 1 with the listed change 2`.

**Perché `reasons` non le vede.**
- 41 righe su 216 hanno nel log "none seen to reach it": sono misurate su 380 circuiti che nessuno sa se passano di lì. Il §4 dei risultati lo dice, la tabella P6, il LEGGIMI e la prima riga di `mutants.txt` no.
- Le quattro righe di `tempi.libreria` non girano né in un altro processo né al caricamento, come dice il §4: non girano affatto, perché `coverage_check.py` costruisce la libreria prima di cominciare.
- Controprova: ho dato a `reasons` le 10 righe della libreria che la prova nuova prende, compresa quella che toglie il compilatore C++. Risposta: `the same (44 tried, none seen to reach it)` per 9 di loro, `the same (41 tried, 41 reach it)` per la decima.
- Le righe 37 e 352 invece sono raggiunte, ma nessun circuito misurato ha tanti semi, o L 1 con una sola istruzione.
- Le righe 346 e 349 erano già nell'elenco del giro 8 (`gstack/18` M1, righe 379 e 382 di allora).

**Effetto:** nessuno sul compilatore di oggi e su nessuna regola del §3. È una frase che dice più di quello che la misura guarda.

**Correzione:**
1. `library_from_nothing` anche con una cartella che c'è già ma è vuota. Oggi parte solo da una cartella che non esiste.
2. In `disco` o `comando`, una corsa prima con tanti semi (F 8, sei semi) e poi i file vecchi cercati uno per uno.
3. Un caso in `golden.py` con L 1 e una sola operazione.
4. `reasons` deve segnare a parte le righe che nessun circuito raggiunge, e non chiamarle "the same". Poi correggere le tre frasi.

### B1 - BASSO - il piano dice ancora 542 casi
`PIANO-compilatore-v4.md:86` (P6): "quello che esce da 542 casi". `golden.py` ne ha 553, come dicono risultati e LEGGIMI. **Correzione:** 553, o nessun numero.

### B2 - BASSO - "su cinque circuiti ... lo stesso programma": sono quattro
`RISULTATI-compilatore-v4.md:110`. Rifatto il confronto con la fase 2 sui cinque circuiti di `moves`:

```
big trees 102, 21, 6, 89   same instructions: True
one tree                   VCPL 78 e 78, same instructions: False
```
La prova è giusta: sull'ultimo guarda che resti la divisione di prima, come vuole il piano. **Correzione:** "su quattro lo stesso programma, sul quinto la parità di Vcycle".

### B3 - BASSO - i numeri di P1 e P2 non escono dal comando scritto nel LEGGIMI
`LEGGIMI.md`, "Prove"; `RISULTATI-compilatore-v4.md`, P1 e P2. `python prove.py` senza opzioni fa 500 circuiti in `uguale`, 799 riparti e 2.000 circuiti in `caso`; i risultati dicono 400, 642 e 2.400.
I numeri scritti sono veri: escono uguali con `--quanti 1600` (`uguale`, `riparto`) e `--quanti 2400` (`caso`, `disco`). Il comando però non è scritto da nessuna parte. **Correzione:** il comando in testa a ogni log.

### B4 - BASSO - un chip con una divisione non si compila, e il LEGGIMI non lo dice
Un registro con `divu` si ferma con `NON COMPILATO: errore nel processo ...` e, dopo 20 righe di traccia, `divisione e resto non supportati in v1 (LEGALIZZAZIONE.md L6, piano B scritto)`.
Il limite è della fase 2 ed è scritto lì (`fase2/LEGALIZZAZIONE.md:69`), quindi non è un difetto nuovo. **Correzione:** una riga nel LEGGIMI, e se si vuole il motivo senza la traccia.

## Che cosa è confermato
**Rilievi del giro 8 (`gstack/18`):**

| Rilievo | Stato | Che cosa fallisce se la regola si rompe |
| --- | --- | --- |
| A1 (§3.8, parametri dello spostamento) | chiuso | `moves`: S 64, 127, 256, V 3, 5, passi 2, 7, 9, tutti presi (rifatti qui) |
| M1 (motivi falsi) | chiuso per 17 righe su 19 | restano le due di `exist_ok` (M1 qui) |
| M2 (parità con la fase 2) | chiuso | scritto nel piano; `moves` e il guasto "spostamento tenuto anche se non scende" |
| B1 (`FAILED` nel log) | chiuso | spiegato in `RISULTATI:36` e nel log |
| B2 (due durate) | chiuso | |
| B3 (log di PicoRV32) | chiuso | `p3-pico-recompiled.txt`, impronte uguali |

**Regole del §3 rotte a mano, tutte viste da una prova:**
- sbilanciamento di KaHyPar 0,031 invece di 0,03; pesi del lavoro urgente presi dal gruppo intero; divisione fra le FPGA con un altro `alfa`;
- "core vicini" a 3, 5 o 6 salti invece di 4;
- divisione salvata sbagliata; candidato spostato scritto sopra quello di partenza; 131.072 caselle invece di 65.536; ogni limite dei parametri;
- spostamento fermato dopo due FPGA invece che quando non scende più: passa `golden.py` e quasi tutto `prove.py`, ma lo prende `caso` (seme 1217, "spostamento fermato quando poteva ancora provare").

**Conti rifatti dai log:** 3.162 = 2.946 + 216; 30 righe tolte = 11 + 19; 201.433 confronti, da 39 a 2.068 per riga; le 216 righe di `mutants.txt` sono le stesse del log; 181 guasti presi con tutti e due i gruppi di semi; 65 pezzi = 56 + 9; 20.130 programmi rovinati, 1.278 accettati, 48 tipi di errore. Il limite delle memorie nel LEGGIMI è vero: rifiutate a 85 % e 90 % di pieno, senza istruzioni.

**Regole del progetto:** il §3 cambia in una frase sola (la parità del §3.8, chiesta dal giro 8) e `rules.txt` la segue; codice nuovo in inglese; numeri con l'etichetta; la sezione "Cosa ha verificato / cosa NON ha verificato" c'è nel piano e nei risultati. Nel diff nessuna prova è stata allentata: `golden.py` ora non guarda l'ordine dei motivi di un rifiuto, ma solo con più processi, dove l'ordine cambia da solo.

## Specialisti
| Specialista | Esito |
| --- | --- |
| Testing, testing-reliability | M1 |
| Reliability | M1 (libreria), niente nel compilatore |
| Maintainability, documenti contro log | B1, B2, B3 |
| API (riga di comando) | B4 |
| State machines (blocco del nome, giri dei rimedi) | niente |
| Performance, security, simplification, cross-cutting, targeted | niente di serio |
| Data migration | non si applica |

Passi diversi dal solito: la skill installata dice di non fare lista e specialisti; li ho fatti lo stesso, uno per uno, perché lo chiede `CLAUDE.md`. Niente Codex, PR, altri agenti, telemetria e programmi di servizio della skill. Il revisore esterno è lanciato a parte.
