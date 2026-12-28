# Scrivere una memoria per nome dal banco UVM, e il reset già acceso: risultati (26/12/2026)

Incarico: `docs/rtl-fpga/lavori-lanciabili/CONTROLLO-26-12-sera-uvm.md`, paragrafo 3. Piano e motivi: `PIANO.md`. Revisioni: `gstack/`. Codice: `lab/rtl-fpga/g1-g2/`; prove: `lab/rtl-fpga/uvm-memory-write/`.

## Cosa ha verificato / cosa NON ha verificato
- **Verificato (MISURATO):** le prove della tabella, sul codice finale, sempre contro lo stesso chip in Verilator.
- **NON verificato:** altri simulatori oltre a Verilator; una FPGA vera (qui il motore è simulato in C++); banchi di un cliente; chip più grandi del Rocket piccolo.

## Che cosa fa adesso
1. **Un banco UVM scrive una memoria del chip per nome**, anche attraverso il guscio: `uvm_hdl_deposit("tb.dut.ram[5]", x)`, una parte di una parola (`ram[5][31:20]`), o `uvm_mem` con `poke`. Così si carica un programma in un processore senza passare dal bus. Prima il guscio rifiutava.
2. **Due modi comuni di dare il reset non fermano più il guscio:** `reg rst = 1;` (acceso dalla dichiarazione) e `rst_n` che parte da 1 e scende prima del primo fronte.

Quando il guscio non può dare il valore giusto rifiuta o si ferma, con un messaggio che dice perché. In due casi avvisa e va avanti (limiti 3 e 4).

## Le prove di chiusura
| # | Prova | Risultato |
|---|---|---|
| 1 | Scritture a caso per nome, chip contro guscio; dopo ogni scrittura di memoria si rileggono tutte le memorie e i registri | **Uguali.** PicoRV32, 1.500 cicli: con 1 FPGA 1.486 scritture (731 parole di memoria), con 2 FPGA 1.481 (758). Rocket piccolo: 511 parole, 35 memorie rilette |
| 2 | Un test UVM carica un programma per nome in un chip con PicoRV32 e lo fa girare, due volte; durante il secondo cambia un'istruzione e un dato | Con 1 e 2 FPGA le stesse 1.108 righe del chip e 82 uscite, 0 errori UVM. Il primo programma dà i numeri calcolati a parte in Python |
| 3 | Scrittura a chip fermo e mentre il chip usa quella parola, prima e dopo il fronte | 52 casi: 36 uguali al chip, 12 rifiutati e 4 fermati, sempre con un messaggio. Nessuno in silenzio |
| 4 | Memoria divisa fra più core; memorie lette in anticipo dal compilatore, anche in catena | Divisa (65.536 parole): 107 parole scritte, 0 differenze. Letture in anticipo: tre chip con 2 FPGA (PicoRV32 e due fatti apposta, uno con letture in catena), 3.006 parole scritte, 148 scritture che cambiano una lettura già fatta, 0 differenze |
| 5 | Chip con reset asincrono e più orologi | 56 chip a caso con una memoria scritta per nome e reset che partono da 0 o da 1: 46 uguali in tutte le corse che arrivano in fondo, 1 fermato con un messaggio, 8 rifiutati dal traduttore e 1 da `genera.py` (come prima di questo lavoro), 0 diversi. Letture in anticipo: 8, in 5 chip. Rocket piccolo con i suoi reset asincroni: 1.000 cicli uguali (qui si scrivono i registri). In più 40 chip a caso con accesso per nome: 37 uguali, 2 rifiutati dal traduttore, 1 fermato con un messaggio |
| 6 | Le due forme di reset uguali al chip in ogni istante; le altre fermate restano | 48 forme di banco su 48 come attese: 7 che prima si fermavano ora sono uguali al chip, 2 nuove si fermano. Orologi, reset e ingressi mescolati a caso: 6.400 corse, 4.800 rifatte sul codice finale, 0 diverse dal chip; circa 7 su 10 finiscono con una fermata con messaggio, e fin lì sono uguali |
| 7 | Il guscio di prima e quello di adesso | Senza `--backdoor`: 112 chip a un orologio, tutti identici byte per byte (107 gusci uguali; 5 chip si fermano prima e dopo, con lo stesso messaggio). Con `--backdoor`: 100 chip cambiano in una frase di un messaggio ("a register **or a memory**") e nella riga di rapporto; 3 anche nell'avviso del `full_case`; 12 si fermano prima e dopo. Con reset asincrono: vedi sotto |
| 8 | Guasti messi apposta, e le prove di prima | 27 guasti nel codice nuovo, 27 visti; altri 24 su 24 in `multi-clock-wrapper/`. `rifai_g12.sh`: 17 passi su 17 (216 casi). `rifai_uvm.sh`: tutte le parti, guasti 76 su 76 come attesi, casi di G3 60 su 60, messaggi 55 su 55, modello dei registri UVM 2017 e 2020 con memorie scritte. Banco UVM pubblico del sommatore: uguale. `memory-images/proofs/uvm.py`, `big-memories/proofs/outside.py` (con `uvm`) passano senza cambiarle; `by_name.sh` in parte, vedi in fondo |
| 9 | gstack e revisore esterno | Codice: 4 giri, l'ultimo pulito per tutti e due. Foglio: 3 giri, l'ultimo pulito |

**Prova 7, chip con reset asincrono** (3 fissi e 23 a caso; 2 a caso si fermano prima e dopo). Quando il motore ha lo stesso programma (12 chip) nel guscio cambiano solo le righe del reset: la tabella dei valori di reset, la funzione che li scrive nel motore, la chiamata prima del primo passo, e la fermata, che ora vale solo se il reset è stato dato **e tolto**. Il programma del motore cambia in 12 chip, tutti con un reset attivo alto e un registro che non parte dal valore di reset. Passi per ciclo prima e dopo: `mix.v` 101 e 112; quelli a caso 140 e 154, 142 e 156, 141 e 155 (due volte), 168 e 183, 113 e 141, 154 e 155 (due volte), 100 e 127, 154 e 154, 140 e 154. Il caso peggiore è +27%, su chip di pochi registri: il costo è un registro da 1 bit e due operazioni per ogni reset così.

## Limiti
1. **Una memoria riempita da file** (`$readmemh` nel chip) si legge soltanto: la scrittura è rifiutata. Se quel programma ha anche letture fatte in anticipo, sono rifiutate tutte le memorie.
2. **Una memoria che può scegliere il ramo di un `case` con `full_case`** si legge soltanto, se il traduttore ha bisogno di quel `full_case` e non è provato che ogni valore ha un ramo. Per un PicoRV32 è provato.
3. **Se un `full_case` può arrivare a un valore senza ramo**, la prima scrittura per nome lo dice, nel registro della simulazione: in quello stato chip e guscio possono dare valori diversi. Prima di questo lavoro succedeva già con i registri, e lo diceva solo `genera.py`.
4. **Se un indice può uscire dalla sua memoria o dal suo vettore** per colpa di quello che il banco scrive, la prima scrittura avvisa: lì fuori chip e motore possono leggere valori diversi. L'avviso dice che può succedere, non che succede. Sul Rocket piccolo vale per 632 nomi su 672 (30 memorie su 35), su PicoRV32 per nessuno. Era già così per i registri.
5. **Momento della scrittura:** fra due fronti. Un registro con il reset asincrono ancora acceso rifiuta la scrittura, come prima: si scrive dopo il reset. Nello stesso istante di un fronte è rifiutata, o la simulazione si ferma, con un messaggio.
6. **Una memoria che il chip non scrive mai** la rifiuta già il traduttore. Una dentro un blocco `generate` non ha un nome per il banco: non si legge e non si scrive per nome, come prima.
7. **Un reset dato e tolto prima del primo fronte** ferma ancora il guscio, e così tutte le altre forme che si fermavano già.
8. **I chip con un reset attivo alto e un registro che non parte dal valore di reset** hanno un programma del motore un po' più lungo: vedi la prova 7.
9. La memoria azzerata da un reset asincrono resta una fermata di `genera.py`, finché non c'è il traduttore nuovo.

## Revisioni
| Giro | gstack | Revisore esterno |
|---|---|---|
| piano | 2 medi, 5 bassi (pulito) | 1 medio, 1 basso (pulito) |
| codice 1 | 2 medi, 1 basso (pulito) | 1 medio, 1 basso (pulito) |
| codice 2 | 1 basso (pulito) | 1 medio, 1 basso (pulito) |
| codice 3 | nessuno (pulito) | nessuno (pulito) |
| codice 4 | 1 medio (**pulito**) | 1 medio, 1 basso (**pulito**) |
| foglio 1 | 4 medi, 4 bassi (pulito) | 3 medi, 3 bassi (pulito) |
| foglio 2 | | 1 medio, 1 basso (pulito) |
| foglio 3, solo le frasi corrette | | nessuno (**pulito**) |

Un problema l'ha trovato una prova e non un revisore: la memoria di un chip con PicoRV32 era rifiutata senza bisogno. Corretto, e la regola nuova è passata ai giri 2 e 3. Il giro 4 rilegge una correzione nata dalle prove lunghe. Tutti i rilievi provati sono stati corretti.

## File cambiati
| File | Righe | Perché |
|---|---|---|
| `fase2/modello/motore.cpp` | +12 | una funzione nuova, `fnxm_scrivi_m`; nient'altro |
| `g1-g2/nomi.cpp`, `.h` | +253 | scrivere una parola e rifare le letture in anticipo |
| `g1-g2/early_reads.py` | nuovo, 50 | come si calcolano gli indirizzi di quelle letture |
| `g1-g2/guscio_comune.cpp`, `.h`, `cone.py` | +52 −6 | la scrittura nel guscio e la sua copia della memoria |
| `g1-g2/deposit_check.py`, `.cpp` | +117 −41 | quali memorie si possono scrivere |
| `g1-g2/genera.py`, `multi_clock.py` | +77 −23 | le tabelle nuove e le due forme di reset |
| prove che si aspettavano il rifiuto: `uvm-registers/prova_errors.py` (una riga), `uvm-registers/reg_model/`, `multi-clock-wrapper/prova_forms.py` (oltre alle righe del foglio anche `n4`, `o1`, `o3`, per la stessa causa, e due forme nuove: deciso da Claude, da rivedere) e `prova_faults.py` | +32 −22 | ora si aspettano i valori del chip |

`fnxn_scrivi` rifiuta ancora tutte le memorie; `fase3/`, il traduttore, `core-v4` e `lane-circuit` non sono stati toccati.

## Come rifare le prove
L'uso è nel commento in cima a ogni file di `lab/rtl-fpga/uvm-memory-write/`: `random_memory.py`, `prova_program.py`, `prova_moments.py`, `prova_clocks.py`, `prova_refused.py`, `prova_operations.py`, `prova_before.py`, `prova_warning.py`, `prova_faults.py`. Le tre prove degli altri lavori: `memory-images/proofs/uvm.py` e `big-memories/proofs/outside.py` vogliono un albero fatto con `memory-images/build_tree.py ALBERO --at COMMIT --front --only 7 --patches ported` e un Python con `numpy==2.2.6`; `by_name.sh`, vedi sotto.

## Da sapere per chi viene dopo
- **`big-memories/proofs/by_name.sh` non arriva in fondo nell'albero di oggi**, e non per questo lavoro: copia quattro cartelle, ma dal lavoro sui più orologi `g1-g2` ha bisogno anche di `n5-clock`. La parte con il motore rotto apposta si ferma quindi per un altro motivo. Le altre due parti passano così com'è. Con `n5-clock` aggiunta alla riga che copia, in una copia dello script, passano tutte e tre. Non l'ho cambiato: il file è dell'altro account.
- `memory-images/proofs/opening.py --scan` dà errori già senza questo lavoro (38 al commit di partenza; 45 dopo l'unione di oggi, i 7 in più sono file nuovi di `lane-circuit` e `rich-instructions`): nessuno è nuovo per questo lavoro.
- Nessuna prova controlla l'impronta di `fase2/modello/motore.cpp`: quelle scritte in `fase2/risultati/` erano già di una versione più vecchia, e `cl-v4-exchange/sources.txt` segue quello di fase 3, che non è cambiato.
- Le prove finali hanno riusato la libreria di Verilator già compilata (stesso testo e stesse opzioni, stesso file oggetto), per finire prima: non cambia che cosa si prova.
