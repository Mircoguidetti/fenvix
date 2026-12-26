# gstack `review` completa, giro finale (25/12/2026)

Modifica letta: `git diff ef3cb1ef 2edad2a8` su `lab/rtl-fpga/g1-g2`, `lab/rtl-fpga/uvm-registers`, `PIANO.md`, `RISULTATI.md`.

## Cosa ha verificato / cosa NON ha verificato
**Verificato, rifatto da me** (cartella `/tmp/rev-gstack-c9`):
- `prova_binds.py` intera sul codice di 2edad2a8: 37 righe `ok`, `0 wrong` (`pb.log`).
- 9 guasti dell'elenco più la prova senza guasti: 10 su 10. Ci sono tutti e 4 quelli nuovi, compreso "due istanze in un `bind` con una macro", quello che prima non si vedeva.
- 500 banchi a caso con `bind` dentro macro (`fuzz.py`). Ogni banco si confronta con lo stesso banco senza macro (testo di `verilator -E`): stessi `bind` tenuti e tolti, stesso numero di asserzioni, nessun errore di costruzione in più. 62 banchi non sono Verilog valido. Degli altri 438: 129 uguali, 309 fermati con un messaggio, **0 differenze in silenzio**.
- 24 banchi scritti a mano (`adv.py`, 3 non sono Verilog valido) e 3 con una costante che ha lo stesso nome nel chip e fuori: nessun `bind` tenuto per errore, nessuna asserzione persa.
- Il controllo corretto di `g3_idle_arbiter`, rifatto sulle uscite salvate della corsa intera (`/tmp/w/f6g3`) e di quella dopo (`/tmp/w/f6g3b`): 3 su 3 in tutte e due (`replay.py`). Chip `0,0,1,1`, guscio `1,0,1,1`, uguale al chip con `--public-flat-rw`.
- I log delle 9 prove di chiusura, riga per riga, con le date dei file.

**NON verificato:** non ho rifatto le prove lunghe (gusci, Rocket, `rifai_g12.sh`, le 60 prove UVM intere, gli altri guasti): per quelle ho letto i log. Il log con "33 su 34" è stato riscritto e non si può leggere: ho rifatto 9 dei 33 guasti dell'elenco.

## Come è stata fatta
Skill `review` di gstack, "full review" con `--all-specialists`, fatta da un solo revisore, in fila, senza altri agenti: piano e perimetro, lista di controllo, passata critica, specialisti (testing, testing-reliability, reliability, security, maintainability, simplification, performance, api-contract, data-migration, state-machines, targeted, cross-cutting), codice da riusare, casi limite. Saltate, come chiesto: domande, telemetria, aggiornamenti, rete. Il secondo modello (Codex) non c'è. Non si applicano: database, interfacce web, macchine a stati, schermate.

- **Perimetro:** solo i file dell'incarico. Le cartelle vietate del modello cambiano solo per l'unione con l'altro account.
- **Prove indebolite?** No. La prova "un `bind` in una macro si ferma" è diventata "resta se legge solo porte", con 9 casi nuovi e 4 guasti nuovi. Il controllo di G3 ora cerca la riga giusta per nome, e se manca si ferma con un errore.
- **Specialisti:** nessun rilievo, tranne quello sotto.

## Le 9 prove di chiusura
| # | Che cosa dicono i log | Esito |
|---|---|---|
| 1 | `f6.log`: 8 confronti a caso uguali. PicoRV32 con 1 e 2 FPGA 998.556 valori su 998.556, Rocket 1.788.416 su 1.788.416 | soddisfatta |
| 2 | `errors` 55 su 55; `rules` 0 sbagliati | soddisfatta |
| 3 | `dev`, `c2`, `blocking` uguali a ogni ciclo; guasto "uscite non ricalcolate" visto | soddisfatta |
| 4 | `pbf.log` e la mia corsa: 25 `bind`, 11 restano, 52 asserzioni, 82 righe uguali | soddisfatta |
| 5 | 59 su 60, più la sessantesima con il controllo corretto. 53 righe di G3 e 7 prove dei limiti; i limiti 5, 6, 7 e 9 hanno la riga che dice dove si vedono | soddisfatta |
| 6 | 69 guasti visti in `f6.log`, più i 4 nuovi rifatti da me: 73 | soddisfatta |
| 7 | P0 e P1 su 5 gusci: uscita 0 | soddisfatta |
| 8 | 17 nomi diversi su 17 "come atteso" nei tre gruppi; `casi` vero in `g13d`: 216 su 216. Girati dopo l'unione (19:00) | soddisfatta |
| 9 | Questa lettura è pulita; l'altro revisore scrive il suo rapporto a parte e non l'ho letto | per la parte gstack, soddisfatta |

## Rilievi
**1. BASSO: una frase di `RISULTATI.md` non è completa** (riga 6). Dice che dopo `ef3cb1ef` "è cambiato solo `list_binds.py` con le sue prove".
- Prova: `git diff --name-only ef3cb1ef 2edad2a8 -- lab/rtl-fpga/g1-g2 lab/rtl-fpga/uvm-registers` dà anche `lab/rtl-fpga/uvm-registers/g3/prova_g3_uvm.py`.
- Danno: quasi nessuno, perché la riga 5 della tabella racconta quella correzione. Nessun numero cambia.
- Correzione: aggiungere alla frase "e un controllo di `prova_g3_uvm.py`, vedi la riga 5".

**Visto e non contato, perché è già scritto in `PIANO.md`:** un `bind` buono con una macro può fermare lo strumento se aggiunge due istanze o se un altro `bind` ha un'istanza con il nome di una porta (per esempio `x`). In 65 dei 500 banchi a caso, fatti apposta con forme e nomi così, lo strumento si ferma e senza macro li terrebbe; esce sempre un messaggio. Le cause le ho guardate solo nei primi 16.

## Conto
0 CRITICI, 0 ALTI, 0 MEDI, 1 BASSO.

**PULITO**
