# gstack `plan-eng-review` 1.114.0.0 sul piano corretto, giro 3 (23/12/2026)

**0 critici / 0 alti / 0 medi / 1 basso. PULITO.** Un'altra istanza di Claude, senza domande a nessuno: a ogni bivio la scelta raccomandata, segnata "decisa da Claude, da rivedere".
Bersaglio: `docs/rtl-fpga/exchange-shell/PIANO.md` (md5 `1569bd561b68d4651a8aec779a2bb569`), sul commit 86e3ac6a. SDK di AWS al commit c0671419. Verilator 5.054, un processore. Esperimenti in `/home/claude/tmp-review-gstack3`; nel repository cambia solo questo file.

## Cosa ha verificato / cosa NON ha verificato
- **Verificato con una prova:** §2 passi 1-6 e ricarica dell'AFI (codice in scrittura, SDK finto con il vero `fpga_pci_sysfs.c`), rubinetto e porte del §3, prove 1, 2 e 7 in forma corta.
- **Solo letto:** §1 (già provato nel giro 2), prove 0, 0b, 3, 4, 5, 6 e 9: non rifatte, sulla macchina girano prove lunghe.
- **NON verificato:** la F2 vera; la prova 8 (qui le pagine grandi sono 0 e `/proc/sys` non si tocca); la regola "DOVE GIRA IL LAVORO", che non è nel repository; il sì di Mirco alla partenza, che il piano non cita. Il codice nuovo ha la sua revisione a parte: qui serve solo a vedere se il piano si può costruire.

## Rilievo

### L1 BASSO (confidenza 9/10): dopo una ricarica dell'AFI l'ordine scritto è rovesciato
[INFORMATIONAL] `PIANO.md` r. 31: "**Dopo ogni ricarica dell'AFI si fa `xs_close` e poi `xs_open`:** il caricamento può spegnere il bus master e togliere il dispositivo PCI."
Ma `xs_close` parla con le FPGA ("spegne tutte"), e a ricarica fatta lo fa attraverso un BAR0 che può essere muto o non esserci più.

**Prova 1, eseguita** (`h/plan_order.c`: programma host in scrittura, `fake_sdk.c` del banco, 2 FPGA accese; la ricarica finta spegne bus master e memoria):

| Ordine | `xs_close` | `xs_open` dopo |
| --- | --- | --- |
| `xs_close`, ricarica, `xs_open` | 0, subito | 0 |
| **quello del piano:** ricarica, `xs_close`, `xs_open` | **−1 dopo 7,24 s:** "FPGAs that do not stop, load their AFI again: slot 1" | 0 |

L'errore è falso: la FPGA è ferma e l'AFI è appena stata ricaricata.

**Prova 2, letta:** se cambiano gli identificativi PCI, l'SDK toglie e rimette il dispositivo (`fpga_mgmt.c` r. 435-460 per la pulizia, r. 630-655 per il caricamento). Da noi cambiano: `0x9048` da vuota (`hdk/README.md` r. 175), `0xF010` nel `cl_id_defines.vh` di CL_TEMPLATE. Nel kernel 4.18 la mappatura vecchia viene staccata e l'accesso dopo dà `VM_FAULT_SIGBUS` (`fs/kernfs/file.c`): il programma muore dentro `xs_close`. La macchina della 3a è Rocky 8.10 (`fase3a/aws/lancia.sh` r. 15), che parte dal 4.18; se Red Hat abbia cambiato quel punto non l'ho potuto provare senza la macchina. Nei kernel 5.15 e 6.8 quel distacco non vale per i BAR (`f_mapping` diverso).

**La prova 7 non se ne accorge:** il caso `reload` di `host_test.c` (r. 201-211) fa `xs_close`, ricarica, `xs_open`, cioè l'ordine giusto, non quello scritto nel piano.
**Perché basso:** si vede subito, la memoria non corre rischi (i file restano), e l'`xs_open` dopo funziona.
**Rimedio:** "Prima di ricaricare un'AFI si fa `xs_close`, dopo si fa `xs_open`". La stessa frase è nel commento di `exchange_platform.h`. Il caso della prova 7 resta com'è.

## Punti confermati
- **Le correzioni del giro 2 ci sono tutte e otto:** elenco prima dello stato (M1), `h_req` a 0 (L1), percorsi come campi (L2), script nella prova 8 (L3), lettura mai ferma (B1), ricarica (B2, ma nell'ordine sbagliato: L1 qui sopra), FPGA chieste e non trovate (B3), posto di `ring-host` (B4).
- **Passo 2:** `fpga_pci_get_all_slot_specs` dà errore se una FPGA dell'elenco non si legge, e si ferma al primo posto vuoto (`fpga_pci_sysfs.c`). I sette stati sono quelli di `fpga_common.h`.
- **Lettura che non resta mai ferma:** 200 corse a caso del rubinetto, 91.450 scritture e 50.845 letture; con scritture continue una lettura aspetta al più 12 cicli. Nel giro 2 non arrivava mai.
- **Host sull'SDK finto:** 20 casi su 20 con ASan e UBSan. Con l'SDK tutto vero, senza FPGA: errore 20, pulito.
- **Porte e larghezze:** `verilator --lint-only -Wall` senza avvisi, e la CL della fase 3 con `cl_ports.vh` di AWS senza avvisi nei nostri file.
- **Righe citate:** `fnx4_per_cl.sv` r. 21 e 57, `prove.sh` r. 35, `cl_dram_hbm_dma.sv` r. 278, `cl_ports.vh` r. 62-107: giuste. Durata 791-819 in `durata.txt`.
- **Conti:** 0x200 + 4 × 103 = 0x39C; 16 × 64 × 2^11 = 2 MiB; 0,25 + 0,25 + 0,35 + 0,15 = 1.
- **Regole 7 e 8 del contratto:** spegni tutte, 1 ms (dentro `fnxs_spegni`), file, registri, accendi. `rst` e caricamento restano a chi chiama, ed è scritto.

## Passi della skill

| Passo | Esito |
| --- | --- |
| Scelta del bersaglio | piano indicato per nome, nessuna domanda |
| Preambolo | eseguito, telemetria spenta, stato in `/home/claude/tmp-review-gstack3/gstack-state` |
| Contesto, lezioni passate, documento di disegno | niente di salvato; lezioni solo di questo progetto; `office-hours` saltato (c'è il contratto) |
| Storia dei file | sei commit di `scambio-pcim`, nessun ritorno indietro |
| Ricerca | Aside spento; letti solo i sorgenti pubblici del kernel per L1 |
| Step 0, ambito | accettato com'è. Più di 8 file: disposizione originale tenuta, ogni file ha un compito solo |
| 1 Architettura | 1 rilievo (L1) |
| 2 Qualità | nessuno |
| 3 Prove | nessuna mancanza oltre a L1 |
| 4 Prestazioni | nessuno: il costo del registro lo misura la prova 6 |
| Voce esterna | non lanciata, come chiesto: c'è un revisore a parte |
| TODO | nessuno |

**Due forme a confronto.** Rubinetto davanti alla CL (scelta) o porta dei registri dentro la CL: tengo la prima, perché `fnx_cl.sv` e `fnx4_cl.sv` non cambiano e vale per le due strade. Per l'host, una chiamata sola (`xs_open`) nasconde l'ordine dei passi: è la forma giusta, e L1 è l'unico punto in cui l'ordine torna a chi chiama. Nessuna delle otto bandiere rosse.

```
xs_open: lucchetto ─► elenco e stato ─► spegni tutte ─► file e memoria ─► bus master   [prove 7 e 8]
ricarica: xs_close ─► carica AFI ─► xs_open     [prova 7; il testo del piano dice un altro ordine: L1]
OCL ─► rubinetto ─┬─ 0x200-0x3FF ─► scambio     [prove 2, 4, 5]
                  └─ il resto ────► CL          [prova 2]
scambio ─► registro AXI ─► shell                [prove 3, 4, 5, 6]
```

**Guasti possibili sul campo.** FPGA illeggibile, sparita, che non si ferma, pagine finite, permessi, secondo programma: provati, con errore chiaro. Ricarica nell'ordine del piano: errore falso o programma morto, mai in silenzio. Buchi critici: 0.
**Già esistente:** `fnxs_host.h` e il banco si riusano. **Fuori ambito:** core, CL, sintesi, AWS (§6 del piano). **In parallelo:** modulo e host sono indipendenti; la prova 5 aspetta tutti e due.

### Controlli di realtà

| Premessa | Fonte | Esito |
| --- | --- | --- |
| l'elenco distingue slot vuoto e FPGA rotta | `fpga_pci_sysfs.c`, `fpga_pci_get_all_slot_specs` | vera |
| il caricamento può togliere il dispositivo PCI | `fpga_mgmt.c:630` | vera |
| dopo la ricarica `xs_close` funziona | `PIANO.md` §2 | falsa (L1) |
| Actions permesso dalla regola del 23/12 | `PIANO.md` §4 | non verificabile da qui |

REALITY: premise-table finding unverified=1, una premessa falsa docs/rtl-fpga/exchange-shell/PIANO.md:31
REALITY: already-done pass nessun commit su exchange-shell, ramo remoto a 03241b12 guardato docs/rtl-fpga/exchange-shell/PIANO.md:11
REALITY: surface-check pass funzioni dell'SDK lette e compilate docs/rtl-fpga/exchange-shell/PIANO.md:25
REALITY: binding-decisions pass niente spese, file di altri non toccati docs/rtl-fpga/exchange-shell/PIANO.md:7
REALITY: numbers pass registri, zona, durata e stima ricontrollati docs/rtl-fpga/exchange-shell/PIANO.md:45
REALITY: deferred-asks pass i punti (a) e (b) del compito ci sono tutti docs/rtl-fpga/exchange-shell/PIANO.md:6
REALITY: pr-count pass nessuna pull request, un ramo solo docs/rtl-fpga/exchange-shell/PIANO.md:1

## Decision ledger

| Scelta | Raccomandata | Scartata |
| --- | --- | --- |
| R1 (L1) | cambiare la frase: `xs_close` prima della ricarica, `xs_open` dopo | far reggere a `xs_close` un BAR0 sparito: più codice per un caso che non serve |

Risposta di Mirco: nessuna, scelta automatica autorizzata dal compito. Il piano non è stato toccato. Approval readiness: PASS (R1).

## Implementation Tasks
- [ ] **T1 (P3, persona: ~10 min / CC: ~1 min)**: `PIANO.md` §2 e commento di `exchange_platform.h`, da L1. Verifica: testo uguale all'ordine del caso `reload` della prova 7.

Il file JSONL dei compiti non è stato salvato: la skill lo scrive dentro il repository.

## Riassunto
Ambito accettato com'è; righe di realtà 7 su 7, 1 premessa non verificata; architettura 1, qualità 0, prove 0, prestazioni 0; buchi critici 0; decisioni aperte 0; voce esterna saltata.

## Conto e verdetto

| Critici | Alti | Medi | Bassi |
| --- | --- | --- | --- |
| 0 | 0 | 0 | 1 |

**PULITO.** Il piano si può costruire com'è scritto. L1 è una frase da girare.

## GSTACK REVIEW REPORT

| Review | Trigger | Why | Runs | Status | Findings |
|--------|---------|-----|------|--------|----------|
| CEO Review | `/plan-ceo-review` | Scope & strategy | 0 | — | — |
| Outside Review | revisore a parte | Independent 2nd opinion | — | skipped | non lanciata da qui |
| Eng Review | `/plan-eng-review` | Architecture & tests (required) | 3 | ISSUES OPEN | 1 issue (basso), 0 critical gaps |
| Design Review | `/plan-design-review` | UI/UX gaps | 0 | — | — |
| DX Review | `/plan-devex-review` | Developer experience gaps | 0 | — | — |

- **OUTSIDE COVERAGE:** skipped su richiesta di chi ha lanciato la revisione; un revisore a parte è in corso.
- **VERDICT:** PULITO con la regola del progetto (zero medi, alti e critici). Per gstack lo stato resta "issues open" finché L1 non è corretto: eng review required.

NO UNRESOLVED DECISIONS
