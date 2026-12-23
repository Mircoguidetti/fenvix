# gstack `plan-eng-review` 1.114.0.0 sul piano corretto, giro 2 (23/12/2026)

**0 critici / 0 alti / 1 medio / 3 bassi. NON PULITO.** Un'altra istanza di Claude, senza domande a nessuno: a ogni bivio la scelta raccomandata, segnata "decisa da Claude, da rivedere".
Bersaglio: `docs/rtl-fpga/exchange-shell/PIANO.md` (92 righe, md5 `c0d190ac75fe6906fbebe869c7a41717`), sul commit 86e3ac6a. SDK di AWS al commit c0671419. Verilator 5.054, 2 CPU. Esperimenti in `/home/claude/tmp-review-gstack2`; nel repository cambia solo questo file.

## Cosa ha verificato / cosa NON ha verificato
- **Verificato con una prova:** §1 punti 1 e 2, §2 passi 1 e 2, §3 (RTL in bozza), prove 0, 0b e 4 (la 4 in parte), dove gira la prova 8.
- **Solo letto:** §2 passi 3-6, prove 1, 2, 3, 5, 6, 7 e 9, stima del §5.
- **NON verificato:** la F2 vera; la prova 8 (qui le pagine grandi sono 0 e non si scrive in `/proc/sys`); il testo della regola "DOVE GIRA IL LAVORO", che nel repository non c'è (`git grep`: nessun risultato). Il piano lo dichiara.

## Rilievi

### M1 MEDIO (confidenza 9/10): il passo 2 non dice come si riconosce uno slot che la macchina non ha
`PIANO.md` r. 25: "Pulita (`CLEARED`) o slot che la macchina non ha: non c'è", con lo stato preso da `fpga_mgmt_describe_local_image`. Il piano elenca i sette stati, ma non che cosa fare quando **la chiamata stessa** dà errore. E l'errore non distingue uno slot vuoto da una FPGA che c'è e non si legge.

Prova: SDK vero, cambiati solo i percorsi `/sys/bus/pci/...` verso una cartella finta (`sdk/slot2.c`):

| Slot | Che cosa c'è | `describe` dà |
| --- | --- | --- |
| 0 | FPGA che non risponde ai comandi | −110, tempo scaduto |
| 1 | FPGA con la sola parte di gestione | 25, `unresponsive` |
| 2 | FPGA con la parte applicativa senza BAR | **20, `pci-device-missing`** |
| 3-7 | **niente** | **20, `pci-device-missing`** |

Il codice dello slot vuoto cambia anche con il resto della macchina: senza il dispositivo `0000:00:00.0` gli slot vuoti danno 25, uguale allo slot 1. Il motivo: `fpga_pci_get_slot_spec` (`fpga_pci_sysfs.c` r. 636-642) cerca la parte applicativa **prima** di controllare se lo slot esiste.

Conseguenze: se ogni errore vale "non c'è", una FPGA accesa e illeggibile si salta e i file si aprono lo stesso, contro la regola 8 del contratto. Se ogni errore ferma tutto, `xs_open` non parte mai su una macchina con meno di 8 FPGA. La prova 7 non se ne accorge: l'SDK finto risponde quello che si aspetta chi lo scrive.

**Rimedio:** prima `fpga_pci_get_all_slot_specs`. Provata sugli stessi casi: 0 e un solo slot segnato quando c'è una FPGA sana; 25 quando una FPGA presente è rotta. Quindi: errore = ci si ferma; slot non segnato = non c'è; slot segnato = `describe` deve dare 0, se no errore con slot e codice. Nella prova 7 il finto deve dare 20 e 25 per gli slot vuoti, come l'SDK vero.

### L1 BASSO (10/10): la prova 0b, fatta come è scritta, sbaglia circa metà dei programmi
`PIANO.md` r. 53: "copia del banco che aspetta `h_ack`". Con `HR` = 1, `DT` = 2 e solo quell'attesa: **138 sbagliati su 271**, tutti "il core costruito ha L = 0". `vera.cpp` non mette mai `h_req` a 0 alla partenza, e con `--x-initial unique` parte a caso: con `HR` = 1 restano richieste in fila e la prima lettura prende la risposta di un'altra. Con `h_req = h_we = 0` nel costruttore: **271 su 271 giusti, 386 s con 2 processi**.
**Rimedio:** scrivere anche questa riga nella 0b e nella 5.

### L2 BASSO (9/10): il lucchetto a percorso fisso ferma la prova 5
`PIANO.md` r. 24: `flock` su `/run/fnx-exchange.lock`. La prova 5 usa il programma host vero; il banco di partenza fa girare più processi insieme (`prove.py`, `ProcessPoolExecutor`) e in `v_cade` fa cadere e ripartire l'host **nello stesso processo**. Prova: due aperture dello stesso file nello stesso processo, il secondo `flock` dà −1 (`sdk/dma.c`).
**Rimedio:** percorso del lucchetto e cartella dei file come campi di `xs_open`, con quelli del piano come valori di partenza; la caduta nel banco chiude il descrittore senza passare da `xs_close`.

### L3 BASSO (9/10): `prepare_machine.sh` non ha una prova
`PIANO.md` r. 34 lo crea. Nessuna riga del §4 lo lancia, ma la prova 9 vuole "un guasto alla volta in ogni file nostro: almeno una prova se ne accorge", e dice "qui". Qui non può girare: `nr_hugepages` è 0, e riservare pagine è vietato da `CLAUDE.md`. Se è sbagliato si vede subito all'avvio (passo 4), per questo è basso.
**Rimedio:** la prova 8 prepara la macchina con questo script; i suoi guasti, e quelli del controllo di hugetlbfs, si provano su GitHub insieme alla 8.

## Punti confermati
- **Le correzioni del giro 1 ci sono tutte e sei** (H1, M1, L1, L2, L3 e il bit di memoria).
- **§1 punto 1:** su un file già scritto `fpga_dma_mem_map` azzera i primi 4 byte (`00 00 00 00 41 41 41 41`).
- **§1 punto 2:** senza permessi ritorna 0 (nessun errore) con indirizzo fisico 0. Provato con l'utente 65534.
- **Prova 0:** rifatta, 271 programmi e 0 sbagliati, 173 s con 2 processi (il piano: 78 s).
- **Prova 4:** la bozza dell'RTL dietro l'OCL, con il banco cambiato come dice il piano (registri, sonda, `niente` prima del registro AXI). Casi diretti: 42 su 43; l'unico fuori è il 25, con 5.005 cicli, come previsto. A caso: 86 corse su sette famiglie, 0 sbagliate. Con la posizione vicino al giro: 18 a caso e 20 casi diretti, 0 sbagliati.
- **RTL in bozza:** `verilator --lint-only -Wall` senza avvisi. Larghezze uguali a `cl_ports.vh` r. 62-107.
- **Registri:** 104, l'ultimo a 0x39C; da 0x3A0 si legge 0 (`fnxs_scambio.sv`, `c_part`). In `CL.md` 0x200-0x3FF non è usato.
- **Dove girano le prove:** la 8 qui non si può. Il repository è pubblico (`gh api`: `private` = false). I due workflow di oggi partono solo per percorsi loro: un push di `exchange-shell` non li accende.
- **Numeri:** 791-819 e 644-661 sono in `durata.txt`; la somma del §5 fa 1.
- **Header dell'SDK:** compilano in C11 con `-Wall -Wextra -Werror`.

## Passi della skill

| Passo | Esito |
| --- | --- |
| Scelta del bersaglio | piano indicato per nome, nessuna domanda |
| Preambolo | eseguito, telemetria spenta; stato di gstack tenuto in `/home/claude/tmp-review-gstack2/gstack-state` |
| Contesto, lezioni passate, documento di disegno | niente di salvato; lezioni solo di questo progetto; `office-hours` saltato (c'è già il contratto) |
| Storia dei file | cinque commit recenti di `scambio-pcim`, nessun ritorno indietro |
| Ricerca sul web | non serve: il modello c'è già nel repository e nell'SDK |
| Step 0, ambito | accettato com'è. Più di 8 file: disposizione originale tenuta, perché ogni file ha un compito solo |
| 1 Architettura | 1 rilievo (M1) |
| 2 Qualità | 1 rilievo (L2) |
| 3 Prove | 2 rilievi (L1, L3) |
| 4 Prestazioni | nessuno: il registro costa cicli, e la prova 6 li misura |
| Voce esterna | non lanciata: c'è già un revisore a parte |
| TODO | nessuno |

**Due forme a confronto.** Scelta: rubinetto davanti alla CL. Alternativa: porta dei registri dentro la CL. La prima lascia stare `fnx_cl.sv` e `fnx4_cl.sv` e vale per le due strade. Costo dichiarato nel §7: se la CL non risponde, aspettano anche i registri dello scambio. Nessuna delle otto bandiere rosse.

```
xs_open: lucchetto ─► slot 0-7 ─► spegni tutte ─► file ─► memoria per nodo ─► bus master
            [L2]        [M1]        [prova 7]    [7 e 8]       [7]              [7]
prepare_machine.sh ─► [L3: nessuna prova]
OCL ─► rubinetto ─┬─ 0x200-0x3FF ─► scambio   [prove 2, 4, 5]
                  └─ il resto ────► CL        [prova 2]
scambio ─► registro AXI ─► shell              [prove 3, 4, 5, 6]
core HR = 1, DT = 2 ─► [0b e 5, con la correzione L1]
```

**Guasti possibili sul campo.** FPGA presente e illeggibile: oggi può passare in silenzio (M1, l'unico buco vero). Pagine finite, permessi, FPGA che non si ferma, secondo programma: il piano li prova e dà un errore chiaro.
**Già esistente:** `fnxs_host.h` e il banco si riusano; `piattaforma_vera.c` ha una pagina senza file, non basta. **Fuori ambito:** core, CL, sintesi, AWS (§6 del piano). **Lavoro in parallelo:** modulo e host sono indipendenti; la prova 5 aspetta tutti e due.

### Controlli di realtà

| Premessa | Fonte | Esito |
| --- | --- | --- |
| la CL usa `HR` 1 e `DT` 2 | `fnx4_per_cl.sv:57` e `:21` | vera |
| `describe` dice se uno slot c'è | `fpga_pci_sysfs.c:636` | falsa (M1) |
| Actions permesso dalla regola del 23/12 | `PIANO.md:66` | non verificabile da qui |

REALITY: premise-table finding unverified=1, una premessa falsa docs/rtl-fpga/exchange-shell/PIANO.md:25
REALITY: already-done pass nessun commit su exchange-shell, ramo remoto fermo a 86e3ac6a docs/rtl-fpga/exchange-shell/PIANO.md:11
REALITY: surface-check finding codici di errore di describe docs/rtl-fpga/exchange-shell/PIANO.md:25
REALITY: binding-decisions pass niente spese, file di altri non toccati docs/rtl-fpga/exchange-shell/PIANO.md:7
REALITY: numbers pass prova 0, durata e registri ricontrollati docs/rtl-fpga/exchange-shell/PIANO.md:52
REALITY: deferred-asks pass i punti (a) e (b) del compito ci sono tutti docs/rtl-fpga/exchange-shell/PIANO.md:6
REALITY: pr-count pass nessuna pull request, un ramo solo docs/rtl-fpga/exchange-shell/PIANO.md:1

## Decision ledger
Nessuna risposta di Mirco: raccomandazioni prese da Claude, da rivedere. Il piano non è stato toccato.

| Scelta | Raccomandata | Scartata |
| --- | --- | --- |
| R1 (M1) | elenco degli slot con `fpga_pci_get_all_slot_specs`, poi `describe` | interpretare i codici 20 e 25 |
| R2 (L1) | aggiungere `h_req = h_we = 0` | lasciare che lo scopra chi scrive |
| R3 (L2) | percorsi come campi di `xs_open` | far girare la prova 5 con un processo solo |
| R4 (L3) | script e suoi guasti nella prova 8 | togliere lo script |

Approval readiness: PASS (R1-R4, scelte automatiche autorizzate dal compito).

## Implementation Tasks
- [ ] **T1 (P2)**: §2 passo 2 e prova 7, da M1. Verifica: slot vuoti con codice 20 e 25, FPGA presente e illeggibile = errore.
- [ ] **T2 (P3)**: prove 0b e 5, da L1. Verifica: 271 su 271.
- [ ] **T3 (P3)**: §2 passo 1 e prova 5, da L2. Verifica: più processi insieme, caduta nello stesso processo.
- [ ] **T4 (P3)**: prove 8 e 9, da L3. Verifica: un guasto in `prepare_machine.sh` fa fallire la 8.

## Conto e verdetto

| Critici | Alti | Medi | Bassi |
| --- | --- | --- | --- |
| 0 | 0 | 1 | 3 |

**NON PULITO**, per M1. Il resto del piano si può costruire come è scritto: le prove 0, 0b e 4 le ho fatte girare. Sono quattro correzioni di testo; nessuna cambia il disegno.

## GSTACK REVIEW REPORT

| Review | Trigger | Why | Runs | Status | Findings |
|--------|---------|-----|------|--------|----------|
| CEO Review | `/plan-ceo-review` | Scope & strategy | 0 | — | — |
| Outside Review | revisore a parte | Independent 2nd opinion | — | skipped | non lanciata da qui |
| Eng Review | `/plan-eng-review` | Architecture & tests (required) | 2 | ISSUES OPEN | 4 issues, 1 critical gap (M1, silent) |
| Design Review | `/plan-design-review` | UI/UX gaps | 0 | — | — |
| DX Review | `/plan-devex-review` | Developer experience gaps | 0 | — | — |

- **OUTSIDE COVERAGE:** skipped su richiesta di chi ha lanciato la revisione; un revisore a parte è in corso.
- **VERDICT:** NON PULITO, eng review required.

NO UNRESOLVED DECISIONS
