# Codice, giro 2: skill gstack `review` completa (28/12/2026)

Un'istanza nuova, sola lettura.

# Codice, giro 2: skill gstack `review` completa (28/12/2026)

Commit letto: b8fb26b3 (HEAD) contro `base` cb017864, copia review2a. Lette per intero le correzioni `round1..HEAD`, poi `base..HEAD`. Sola lettura.

**CRITICO 0, ALTO 0, MEDIO 0, BASSO 3. Verdetto: PULITO** (zero critici e zero alti provati).
Pre-Landing Review: 3 issues (0 critical, 3 informational). Nessun difetto nel codice C né nelle prove corrette: i tre rilievi sono su documenti e workflow.

## Rilievi

### 1. BASSO (9/10): "per i programmi di oggi non cambia una parola" è misurato solo per `isa` 4
`docs/rtl-fpga/host-memories/RISULTATI.md:5` e riga 2 della tabella.
- La prova citata è `host-lane/same.py`. Prende solo `programs.dense(...)` e chiama `loader.ours` senza corsia; il suo testo dice "a program without the lane, on a machine without the lane". Nessun programma `isa` 5 passa di lì, e il documento non lo dice.
- "5.200 programmi ... uguali" sono 400 programmi per 13 varianti. Il log dice `{'good': 2132, 'wrong': 3040, 'unsuitable': 28}`: le parole sono di 2.132 programmi accettati, gli altri 3.068 sono rifiutati allo stesso modo. `host-lane/RISULTATI.md` riga 24 fa questa distinzione, qui manca.
- **La frase è vera anche per `isa` 5.** L'ho misurata io: 816 casi (`programs5.sources`, 6 varianti), libreria di partenza contro quella di oggi, stesse prove. I 206 casi accettati con la corsia (e i 41 `isa` 4) hanno le stesse parole nello stesso ordine; cambiano 4 casi, solo nel testo del rifiuto di un `isa` sconosciuto.
- Rimedio: scrivere "2.132 accettati e 3.068 rifiutati, `isa` 4" e aggiungere una prova o una riga per `isa` 5.

### 2. BASSO (9/10): il limite di macchine scritto nel workflow e nel piano non è imposto da niente
`.github/workflows/host-memories.yml:2` e `:13`, `PIANO.md:47`.
- La correzione cambia `group: host-memories` in `group: host-memories-${{ github.sha }}`. Il gruppo è diverso per ogni commit, quindi due avvii non si aspettano più.
- `max-parallel: 3` vale dentro un solo avvio. Due push che cambiano `memories.txt` mentre il primo gira danno 3 + 3 = 6 macchine (tre push 9). Il commento dice "at most 3 together (4 with one left from another start)", il piano "al più 4 macchine insieme".
- Prima della correzione il limite c'era davvero: un gruppo solo, `max-parallel: 4`.
- Effetto: nessuna spesa (macchine standard, repo pubblico). Può togliere macchine ai lavori degli altri rami.
- Rimedio: tornare al gruppo unico, o scrivere che il limite vale per ogni avvio.

### 3. BASSO (9/10): tre frasi di `RISULTATI.md` non corrispondono a codice e documenti
- Riga 5 della tabella: "Una parola cambiata apposta **nel riferimento**". In `big.py` `--lie` cambia un bit dell'immagine data al programma host (`fnxrt_image` riceve `b` modificato); il riferimento di Verilator resta quello. L'esito è giusto: rifatto, `--lie first` e `--lie last` danno WRONG. Nessuno dei log copiati contiene `--lie`.
- §3: "Nessuno nel programma host". Il giro 1 ne ha trovato uno, basso, corretto qui: il testo "isa 5" dato anche a un programma 105 (`host-v4/src/image.c:47`, `runtime-host/src/program.c:813`; rilievo 5 del rapporto 03 e 4 del rapporto 04).
- §3 segnala come superato solo `host-lane/RISULTATI.md:38`. Dicono la stessa cosa superata anche `big-memories/INNESTO.md:12` ("`carica4.py` e `host-v4` la rifiutano") e `memory-images/INNESTO-B.md`, elenco "NON verificato" ("`host-v4` con un'immagine: la rifiuta apposta").

## Le correzioni del giro 1, una per una
| Correzione | Controllo | Esito |
| --- | --- | --- |
| `loader.py`, quattro controlli sul caricatore Python | `loader.py` intero | 93 su 93, RIGHT |
| `cl.cpp`, valori sbagliati dopo una DMA fallita | `faults.py --only dead` | 5 su 5 visti. Le sequenze a caso non si spostano: nessuna estrazione in più |
| `filled.py runs8`, `runs.py most` | 60 sequenze; 16 con ASan e UBSan; un guasto mio | RIGHT. Con le FPGA dalla 4 in su scritte tutte sulla 3, `runs8` dà WRONG (19 su 40), `runs` e `runs5` non lo vedono: la prova nuova serve |
| `runs.py`, valore di partenza `most=3` | letto | sequenze di prima invariate |
| `known-faults.txt` | log `lines_1_1` | 63 guasti, 0 sbagliati. Il cambio è davvero equivalente: `isa` può essere solo 4, 5, 104, 105 |
| `memories.sh opening` | letto con `opening.py`, e log | verde solo con 14 righe OK, nessuna BAD e la stessa lista di 19 file. `\|\| true` non nasconde errori: li riprende l'ultima riga |
| `memories.sh big`, seconda volta con ASan | rifatto su `pair`, 2 FPGA, 105 | RIGHT |
| testi "isa 5 or 105" e guasto K1 di `host-lane/faults.py` | log `--only K1` | 25 su 25 |

bd0a267a (corsa 2) e HEAD differiscono solo per tre documenti: i log della corsa 2 valgono per il codice di oggi.

## Numeri di RISULTATI.md rifatti
| Frase | Fonte | Esito |
| --- | --- | --- |
| 4.084 = 1.846 + 2.238; 692 su FPGA diverse | log `loader --programs 1500` e `words --programs 3000`, sommati | tornano |
| 70,6 milioni di parole, 14 rifiuti con altro testo | log `same` | tornano (vedi rilievo 1) |
| 4.000 + 4.000 sequenze; migliaia con derivati | log `runs`, `runs5` | tornano: 644 + 2.693 programmi con derivati |
| 4.000 sequenze su 4-8 FPGA | non nei log: `runs8` girava ancora | non è un rilievo, come chiesto |
| 380 sequenze sulla CL, 100 e 120 | cinque log della corsa 1 e uno della 2 | tornano |
| 16 corse da 3.000 cicli; 1.486-2.310 chiamate | log `big` | tornano |
| 17 su 17, 131 su 131, 64 su 64 | cinque parti di `faults.py`: 146 su 148 nella corsa 1, i due mancanti visti nella 2; due parti della corsia | tornano |
| 63 guasti, 62 visti e 1 uguale | log `lines` (61 presi, 1 che non finisce, 1 noto) | tornano |
| 50 passi e 35 guasti; 14 prove; 19 file | log `pieces`, `pieces-faults`, `opening` | tornano |
| `reset`, `pico`, `credits`, `map` per la corsia | non nei log; rifatti | `reset` 24 casi, `pico` 640.000 cicli e `map --groups lane`: RIGHT. `credits` finisce; stampa misure, non un esito |
| i due guasti della DMA: visti sul container, non su GitHub, anche alla partenza | log `before` (3 su 5) e rifatto qui con l'albero di partenza (2 su 2) | vero |
| piano 4 alti, 5 medi, 3 bassi; codice 1 medio, 8 bassi | rapporti 01-04 | tornano |

## Eseguito in più
- `same.py`, 40 programmi: 520 casi, 6.110.798 parole, 0 diverse.
- `big.py`, `pair`, 2 FPGA, 105, 200 cicli contro Verilator: RIGHT.
- `run_tests.py lane programs images`: ALL PASSED. `host-lane/words.py --only machine`: RIGHT.
- `gstack-gate-diff`: 30 pezzi elencati.

Gate edits: none: i pezzi elencati sono prove nuove, o attese di rifiuto diventate "caricato giusto" come dice il piano; i quattro controlli tolti nel giro 1 sono tornati.

## Passaggio cross-cutting (Step 4)
- **Fatto da me in un secondo passaggio**, con `sections/review-army.md` e `specialists/cross-cutting.md`: non ho uno strumento per lanciare sotto-istanze. Non è un lettore indipendente. Letti per intero anche i file di prova.
- Danni che non si annullano: nessuno. Workflow solo sul ramo del lavoro, `ubuntu-24.04`, `contents: read`, `persist-credentials: false`; nessuna chiave o token nel diff.
- Errore a metà delle immagini: la libreria lo dice e chiede di ricaricare. Limiti: core a pezzi controllati uno per uno; FPGA fino a 8 provate.
- Esito: il rilievo 2 viene da qui. Nient'altro.

**Secondo modello (Codex):** assente, saltato come chiesto; lo sostituisce il revisore esterno lanciato altrove.

## Non fatto, e limiti
- Non eseguiti `gstack-skill-start`, `gstack-skill-end`, `gstack-review-log` (niente telemetria). `gstack-review-precision gate` non serve: zero critici.
- Non rifatte qui: le righe lunghe di `memories.txt`, `cl` e `cl5` con programmi nuovi sulla CL intera, `pieces`, `pieces-faults`, `opening`, tutti i guasti oltre a quelli detti. Per queste ho letto i log.
- `map.py` intero fermato dal mio limite di 140 s; rifatto solo il gruppo `lane`.
- `run_tests.py` ha girato 11 s con 4 processi (limite chiesto: 2).
- F2 vera: non verificabile qui.

## Che cosa si è fatto dei rilievi
Frasi di `RISULTATI.md` corrette; `same5.py` confronta i programmi con la corsia con la versione di prima; il workflow ha di nuovo un gruppo solo, quindi al più 4 macchine anche fra due lanci; quello che la libreria accetta e Python no è scritto in `host-v4/README.md`.
