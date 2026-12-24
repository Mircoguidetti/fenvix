Esito: PULITO. 0 / 0 / 1 / 4

("Pulito" secondo la regola del progetto: zero critici e zero alti. Il medio va corretto o motivato.)

# Revisore esterno, giro 3 del codice, 24/12/2026

## Risposta alla domanda
- **Può scrivere un programma che calcola una cosa diversa dal chip?** Non ho trovato nessun caso.
- **I controlli possono dire giusto un programma sbagliato?** Non ho trovato nessun caso, con i due controlli insieme (`compile_lane.check`).
- **Rifiuta chip che dovrebbe compilare?** **Sì** (M1, B1). Il caso nuovo è un chip con molte uscite e un periodo corto: basta allungare il periodo e passa tutto. Succede con le opzioni normali. PicoRV32 e Rocket piccolo non ci arrivano.
- **Il rapporto è vero?** I numeri del programma scritto sì. Il numero dell'**altro** programma (quello non scelto) a volte è di un programma che non esiste (B2).

## Che cosa ho verificato (MISURATO)
Script miei in `/tmp/rv3b`, un processo alla volta. Il generatore di chip e il confronto sono miei (`common.py`): interprete del FNX-IR contro `fast_run.py` e contro la macchina di riferimento, a ogni ciclo: uscite, registri con le copie, memorie.

| Prova | Quanto | Risultato |
| --- | --- | --- |
| Chip a caso (`fuzz1.py`): tutte le operazioni tranne le divisioni, larghezze 1-80, memorie di ogni profondità con 0-3 scritture. Compilati con le opzioni vere, **scritti su disco e riletti**, 30 cicli | semi 0-288, 1000-1181, 5000-5255 | 554 programmi (476 con la corsia), 0 diversi, 0 errori Python |
| Ripiego su una corsia più piccola (`fall.py`, `fall1.py`): i primi 0-30 calendari rifiutati apposta | semi 30000-30120, 50000-50088 | 210 programmi, 190 con `do_not_fit`, 8 finiti senza corsia: 0 diversi. `vcpl`, `vcpl_with_lane`, `lane_instructions`, `seed`, `warning` coerenti con il programma scritto |
| Banchi piccoli, da 4 a 12 registri (`found2.py`) | dal seme 20000 | 103 programmi, 0 diversi |
| Vicino ai limiti (`limits.py`, `big.py`): 2.100 copie, 4.500 e 5.500 istruzioni in fila, 256 e 257 parole di ingresso, somme da 4.096 bit, 300 e 600 registri in un core, memoria da 32.768 parole | 16 forme, con e senza corsia; ricerca corta (al più 2 passi) | quelli compilati sono tutti giusti; rifiuti giusti, tranne B1 |
| Programmi rovinati (`spoil.py`): un bit di una parola, un punto qualunque del documento, da 1 a 3 insieme | 107 programmi, semi da 0 e da 6000 | 6.420 guasti, 816 accettati, 0 sbagliati |
| Rovinati a mano (`handspoil.py`): due uscite nella stessa casella, parola in più, lotto di fermata, registro derivato, nome in più, ecc. | 11 | 3 rifiutati, 8 accettati e giusti (la fermata solo sulla macchina di riferimento: `fast_run` non la legge) |
| I due chip ricompilati con il codice di adesso, 8 × 8, semi 1 2 3 | tutti e tre i file | **uguali byte per byte** a `/tmp/work` |
| Gli stessi due contro l'interprete con il `fast_run.py` di adesso, ingressi a caso | 4.000 e 150 cicli | uguali |
| `--no-lane` sui due chip | PicoRV32 semi 1 2 3; Rocket seme 2 | 708 e 1.226: i programmi esistono e passano i controlli |
| `equal_changes.txt` | 72 righe lette una per una; nessuna orfana | un motivo falso (B4) |
| `sources.py check` | 71 file | tutti uguali |

**Bozza dei risultati.** I numeri del §1 sono quelli di `/tmp/work/*/program.report.json`, `/tmp/p7-pico.txt` e `/tmp/p7-rocket.txt`: li ho ritrovati tutti, e il 4% è giusto (4,05%). Mancano i limiti di M1 e B1.

## Che cosa NON ho verificato
- P7 e P8 non li ho rifatti: ho letto le uscite. P7 è delle 22:46 e 22:51, `fast_run.py` delle 22:59: va rifatto, o va scritto che cosa è cambiato.
- P1, P2, P3, P5 e P6 dell'autore: letti, non rilanciati. P5 sui chip nemmeno. P4 è ancora in corso: non giudico il suo esito.
- Divisione e resto: il compilatore v4 li rifiuta dicendolo, e io li ho tolti dai chip a caso.
- lr10, Rocket grandi, più FPGA, circuito vero, i numeri fra @.
- `05-review.md`: visto il nome nella cartella, non letto.

## Rilievi

### M1 — MEDIO. Un chip con molte uscite e un periodo corto viene rifiutato, ma basta allungare il periodo
**Dove:** `emit_v5.py:96` (`vcpl=max(result.vcpl, graph.L)`), `compile_lane.py:129-137` (il ripiego guarda solo `finish`) e `:147-152` (se `check` dice "troppo grande" si passa al seme dopo).
**Che cosa succede:** il core costruito raccoglie al più 8 parole di uscita per ciclo. Se i passi di raccolta sono più dei cicli del periodo, `carica4` rifiuta. Il compilatore non allunga il periodo e non prova gli altri calendari dello stesso seme. Contano le parole, quindi bastano uscite da 1 bit.
**Prova 1** (`outs3.py`, uscite da **1 bit**, 4 × 4, semi 1 2 3): con 300 uscite è rifiutato con e senza corsia: `173 passi di raccolta in un periodo di 120 cicli`. Con 200 uscite è rifiutato con `--no-lane`.
**Prova 2** (`outs2.py`): stessi chip da 200, 400 e 600 uscite da 16 bit, cambiando **solo** `doc['vcpl']` nel numero di passi (per esempio 91 per 400 uscite): passano tutti i controlli, e 6 cicli sono uguali all'interprete, con e senza corsia.
**Prova 3** (`outs2.py`, `deep(200, 12)`, 4 × 4, seme 1): con la corsia rifiutato (84 passi in 75 cicli), con `--no-lane` compilato (VCPL 202). Il piano (§3, passo 6) dice che si scende fino a "senza corsia": qui non succede.
**Correzione:** portare `vcpl` ad almeno il numero di passi di raccolta (un lotto solo: si calcola con `Caricatore._raccolta`), e mettere il controllo "troppo grande" dentro il giro di `from_best`. Aggiungere i chip delle prove 1 e 3 a `tests.py`. Se non si vuole, scriverlo fra i limiti nei risultati.

### B1 — BASSO. Il B1 del giro 2 (`04b`) è ancora aperto, e il piano dice "corretti tutti"
**Dove:** `schedule.cpp:130`, scelta del posto per un `OP` (guarda solo i registri vivi); `PIANO.md:98`.
**Prova** (`slots.py`, ricerca corta): 5.500 istruzioni in fila su 1 × 1: `a program of 5502 words, more than the 4096 of a core`. Con 4.500 la corsia si riduce a 3.938 istruzioni: posti da 3.940 e 3.938 parole, gli altri sei vuoti, VCPL 23.695. Con il posto che ha meno parole: compilati tutti e due, giusti, VCPL 18.049 (4.500) e 22.049 (5.500), al più 1.381 parole per posto.
**Correzione:** a parità di registri vivi, il posto con meno parole (e lo stesso nel riferimento di P1); oppure scrivere il limite nei risultati e correggere "corretti tutti". Serve un periodo di migliaia di cicli: nessun chip vero misurato ci arriva.

### B2 — BASSO. Il rapporto dà il VCPL di un programma che non esiste
**Dove:** `compile_lane.py:126-128` e `:160-161`: il VCPL dell'altro programma è quello del calendario, e nessuno guarda se sta nel core.
**Prova:**
- `limits.py`, 2.100 copie su 2 × 2, `--no-lane`: scrive `vcpl_with_lane` 8.412 e, nella riga del seme, 2.099 istruzioni. Quel calendario non sta; quello che si compila davvero fa **11.049** con 1.836.
- `limits.py`, 4.500 istruzioni su 1 × 1, con la corsia: scrive `vcpl_without_lane` 63.042, ma `--no-lane` è rifiutato (9.020 parole).
- `outs3.py`, 200 uscite: avvisa "with the lane this program is longer than without" (92 contro 66), ma il programma da 66 è rifiutato. Con `--no-lane` lo stesso avviso esce su un programma che la corsia non ce l'ha.
**Correzione:** passare anche l'altro calendario da `finish` e dal controllo dei limiti; se non sta scrivere `null` e il motivo, e dare l'avviso solo se tutti e due esistono. Il confronto dei due chip veri (708 e 1.226) è giusto: quei programmi li ho compilati.

### B3 — BASSO. Nessuna prova vede se il ripiego usa davvero i calendari già trovati
**Dove:** `search.py:48` (`self.found.append(...)`); `tests.py`, `test_from_best` riempie `found` a mano e `test_when_the_best_schedule_does_not_fit` passa anche senza.
**Prova:** nella corsa di P4 sulla versione di adesso (`/tmp/m7.txt`) il cambio in `pass` è `ESCAPED`. Non è un cambio uguale: `fall1.py`, primo calendario rifiutato, 72 programmi su 89 vengono più lunghi (seme 50000: 276 invece di 207; seme 50001: 261 invece di 168). I programmi restano giusti.
**Correzione:** un test con `finish` che rifiuta solo il primo calendario e chiede che il VCPL sia quello del secondo in `s.found`. Non metterlo in `equal_changes.txt`.

### B4 — BASSO. In `equal_changes.txt` il motivo su `IDLE` è falso per i tori lunghi
**Dove:** `equal_changes.txt:4` e `:95`, "far more than the longest wait of a node" e "one more or half of them changes nothing"; `schedule.cpp:20` e `:196`, `IDLE = 2000`.
**Prova** (`idle.py`, solo il calendario, non un chip intero): toro N × 1, ogni core manda un valore al core 0 al ciclo 0, e il più vicino ne manda un secondo. Il secondo aspetta circa N cicli mentre nessun altro parte. Con N = 2.002 il calendario c'è (2.017 cicli); con N = 2.004 e 2.047, permessi dal contratto, rende `no node can issue any more, the lane banks are full`: falso, e qui la corsia non c'è. Con il cambio "la metà" (`idle + 2`) il limite scende a circa 1.000 (calcolato, non provato).
**Correzione:** `IDLE` legato al toro, per esempio 2.000 + 2 · (NX + NY), e il motivo riscritto. Sul toro 8 × 8 non cambia niente.

## I rilievi del giro 2 (04 e 04b)
| Rilievo | Stato |
| --- | --- |
| 04b M1: seme buttato quando i registri non bastano | risolto: 2.100 copie si compilano con e senza corsia, e sono giuste. Il ripiego non copre i limiti guardati in `check` (M1) |
| 04b B1: posti della corsia riempiti male | **aperto** (B1) |
| 04b B2: attesa oltre 65.535 | risolto: `77042 cycles, more than the 65535 of a program` |
| 04b B3 e 04-1: motivi falsi (`ready_at`, `Chains`) | risolto: righe tolte. Ne resta un altro (B4) |
| 04b B4 e 04-4: 1.226 sul Rocket, "sul Rocket si ferma" | risolto nella bozza |
| 04b B5 e 04-2: cambi mancanti in C++, processi uccisi | risolto (letto): moltiplicazioni, nomi soli, chiamate; `SIGKILL` si riprova una volta |
| 04-3: catena critica non confrontata in P1 | risolto (letto) |
| 04-5: il calendario con più FPGA | risolto nella bozza, §4 |
| 04-6: `prova_corsia.py` in `sources.txt` | risolto |
| 04-7: librerie mai tolte | risolto per P4 (letto): cartella propria per ogni copia di `schedule.cpp` |
