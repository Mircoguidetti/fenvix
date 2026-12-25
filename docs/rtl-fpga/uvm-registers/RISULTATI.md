# Registri per nome, asserzioni e prove UVM di G3 (U3, U4, U5b): risultati (25/12/2026)

Piano: `PIANO.md` (versione 12). Codice: `lab/rtl-fpga/g1-g2/` (`genera.py --backdoor`). Prove: `lab/rtl-fpga/uvm-registers/`.

## Cosa ha verificato / cosa NON ha verificato
- **Verificato (MISURATO):** le prove della tabella qui sotto, rifacibili con i comandi in fondo, rifatte sul codice unito con `claude/agenti` (commit `ef3cb1ef`). Dopo quel commit è cambiato solo `list_binds.py` con le sue prove, rifatte: `prova_binds.py` intera e i guasti dell'elenco. In più è stato corretto un controllo di `prova_g3_uvm.py` (riga 5). Il confronto è sempre con il chip originale in Verilator 5.054.
- **NON verificato:** altri simulatori oltre a Verilator 5.054 (servono P2 e P3 del piano); chip grandi oltre al Rocket piccolo; un banco UVM pubblico (è U5); la velocità con molti accessi ai registri. Sulla FPGA vera questa funzione non c'è: vedi i limiti.

## Che cosa fa
Un banco UVM legge e scrive i registri del chip per nome (`uvm_hdl_read`, `uvm_hdl_deposit`, il modello `uvm_reg`) anche quando il chip gira nel nostro motore e non nel simulatore. Le asserzioni legate alle porte funzionano come prima; quelle che guardano dentro il chip escono in un elenco. Quello che non si può fare dà un messaggio, non un valore sbagliato.

Come si usa: `genera.py ... --backdoor`, poi nel banco si compilano `fnx_uvm.sv`, `uvm_hdl_fnx.cpp` e `uvm_dpi_fnx.cpp` al posto del C di UVM. Per un chip che viene da FIRRTL (Chisel) serve prima `firtool_names.py`. `list_binds.py` dà l'elenco delle asserzioni e una copia del banco senza quelle che guardano dentro.

## Le prove di chiusura
| # | Prova | Risultato |
|---|---|---|
| 1 | Stesso banco a caso su chip e guscio (registri, nomi, momenti a caso), i registri riletti tutti due volte per ciclo, delle memorie alcune parole ogni volta e tutte ogni 64 cicli | **Uguali.** PicoRV32 con 1 e 2 FPGA (3.000 cicli, 2.922 e 2.880 scritture, 142 registri e 1 memoria), Rocket piccolo (1.000 cicli, 946 scritture, 637 registri e 35 memorie) e 4 chip piccoli, uno anche con 2 FPGA (2.000 cicli ciascuno). Con le X a 0 sono uguali tutti i valori letti: 998.556 su 998.556 per PicoRV32, 1.788.416 su 1.788.416 per il Rocket. Con le X vere si confrontano solo i bit che non dipendono da una X (63% e 67% su PicoRV32, 99,87% sul Rocket): tutti uguali |
| 2 | Copie, nomi sbagliati, pezzi, misure, X e Z, scrittura al fronte, `force` | 55 messaggi o valori su 55 come attesi, e tutte le regole di scrittura giuste |
| 3 | Uscite che sono logica, dopo una scrittura | si ricalcolano: provato a ogni ciclo della prova 1 sui chip `dev`, `c2` e `blocking`; il guasto "uscite non ricalcolate" è visto |
| 4 | Asserzioni con `bind` | Un banco con 25 `bind`: 11 restano e danno le stesse righe con il chip e con il guscio, gli altri 14 sono nell'elenco con il motivo e tutte le loro asserzioni. Provati anche moduli scritti in modi rari e un banco UVM vero |
| 5 | Un test UVM per ogni caso di G3 e per ogni limite | 60 prove su 60 come attese: 53 righe di G3 e 7 per i limiti. Corsa intera: 59 su 60. Nella sessantesima (`g3_idle_arbiter`) i valori erano giusti e il controllo leggeva la riga sbagliata; corretto il controllo e rifatta quella con le due prove vicine: 3 su 3. Ogni limite di `RISULTATI-g3.md` ha una prova o la riga che dice dove si vede |
| 6 | Guasti messi apposta nel codice nuovo | 73 guasti, tutti visti |
| 7 | Il lato C usa solo `svdpi.h` | P0 e P1 passano su 5 gusci con `--backdoor` |
| 8 | Tutte le prove di G1-G3 rifatte alla fine | 17 prove su 17 come attese, sul codice unito. I casi piccoli sono 216 su 216. Girate in tre gruppi per usare tutti i core (`rifai_g12.sh CARTELLA PROVA...`), circa 2 ore e mezza in tutto con altre prove insieme |
| 9 | gstack e revisore esterno | Ultimo giro pulito: vedi in fondo |

In più: il modello dei registri di UVM (`read`, `write`, `mirror`, `peek`, `poke` dal retro) dà le stesse righe su chip e guscio, con UVM 2017-1.0 e 2020.3.2.

## Limiti
1. **Solo nel simulatore.** Su una FPGA vera scrivere un registro da fuori non è previsto.
2. **Le memorie si leggono e non si scrivono:** la scrittura dà un messaggio (serve una funzione nel modello del motore, che è di un altro lavoro).
3. **Subito dopo la scrittura** il guscio dà già le uscite nuove, il chip in Verilator solo all'evento dopo. Se si scrive al fronte in discesa e non succede altro, al fronte in salita un'asserzione vede il vecchio sul chip e il nuovo sul guscio. Basta un'unità di tempo dopo la scrittura e sono uguali. Lo standard dà ragione al guscio.
4. **Una scrittura proprio al fronte del clock** dà un messaggio: il chip mescolerebbe valori vecchi e nuovi.
5. **Alcuni registri si leggono e basta**, con il motivo nel messaggio (su PicoRV32: `mem_wordsize`, e con 2 FPGA anche `decoded_rs1` e `decoded_rs2`; sul Rocket nessuno).
6. **Un indice che può uscire da una memoria o da un vettore:** la prima scrittura che lo può far uscire dà un avviso, perché lì il motore e Verilator possono dare valori diversi. Sul Rocket vale per quasi tutti i registri.
7. **Alcuni registri non hanno un nome** e danno un messaggio: quelli con il reset asincrono (3 sul Rocket piccolo), i registri di porta che il compilatore Chisel aggiunge alle memorie lette al fronte (15 sul Rocket, per 5 memorie), le memorie dentro un `generate` o un array di istanze, qualche nome strano. L'elenco è nel resoconto di `genera.py`.
8. **Un registro con una differenza rara può sfuggire** alla prova a caso di `genera.py`: le due cause conosciute sono coperte da regole, non dal caso.
9. **Alcune forme rare di `bind` buoni** vengono tolte lo stesso (per esempio una porta scritta `chip.y`): sono nell'elenco e basta riscriverle. Un `bind` da togliere che ha una macro dentro ferma lo strumento con un messaggio: va tolto a mano.
10. **Memorie riempite da file** (`$readmemh`, lavoro dell'altro account unito qui): con `--backdoor` il guscio non si genera ancora, `genera.py` si ferma sempre (con `--fnx --firtool-names --senza-confronto` l'ultima riga è un errore di Python che dice il motivo, non un messaggio pulito: BASSO, `gstack/34`). La lettura per nome di queste memorie non è quindi provata, e va riletta quando il traduttore le accetterà.
11. **Elenco delle asserzioni:** un'istanza del chip in un file incluso, subito dopo una direttiva come `` `default_nettype``, ferma `list_binds.py` con un messaggio (BASSO, `gstack/34`). Si evita mettendo l'istanza nel file del modulo. Nessuna asserzione persa.

Il dettaglio di ogni limite, con la prova, è in `PIANO.md`.

## Da fare, non urgente
I due rilievi bassi dei limiti 10 e 11 non sono corretti adesso perché sono forme rare che si fermano, e ogni modifica a quei file chiede di rifare le prove.

Dal banco UVM sul guscio (`docs/rtl-fpga/uvm-bench-wrapper/RISULTATI.md`), nessun errore ma due scomodità di `genera.py`: rilegge lo stato del chip in Verilator lentamente (una versione veloce già provata è in `lab/rtl-fpga/uvm-bench-wrapper/genera_fast.py`) e non accetta le definizioni `-D`. Non prese qui: cambiano `genera.py` e obbligano a rifare tutte le prove. Deciso da Claude, da rivedere.

## Come si rifà
```
SRC=CARTELLA_ROCKET bash lab/rtl-fpga/uvm-registers/rifai_uvm.sh CARTELLA gen quick falling p0p1 firtool random model faults
bash lab/rtl-fpga/g1-g2/rifai_g12.sh CARTELLA_G12
CASES=CARTELLA_G12/casi bash lab/rtl-fpga/uvm-registers/rifai_uvm.sh CARTELLA g3
```
`CARTELLA_ROCKET` è la cartella `src` che fa `lab/rtl-fpga/g4/prova_g4.sh`. Tempi misurati il 25/12 con altre prove insieme sui 4 core: `rifai_g12.sh` in fila circa 4 ore e un quarto (la sola `vecchio` un'ora e mezza), meno se si divide in gruppi; tutto `rifai_uvm.sh` circa un'ora. I 28-47 minuti scritti all'inizio di `rifai_g12.sh` sono del 22/12: non basarsi su quelli per un limite di tempo.

## Revisioni
Skill gstack usate: `plan-eng-review` per il piano, `review` completa per il codice. Il revisore esterno è ogni volta un'altra istanza di Claude, nuova, che riceve solo i file e la domanda (Codex non è installato). I rapporti sono in `gstack/`. C = critici, A = alti, M = medi, B = bassi.

| Giro | gstack | Revisore esterno |
|---|---|---|
| Piano 1 | 0C 3A 2M 1B | 1C 1A 1M 1B |
| Piano 2 | 0C 2A 1M 1B | 0C 3A 1M |
| Piano 3 | 0C 2A 1M | 0C 1A 1M |
| Piano 4 | 0C 1A 2M 1B | 0C 2A 1M |
| Codice 1 (e piano 5) | 0C 2A 3M 4B | 0C 2A |
| Codice 2 | 0C 1A 1B | 0C 2A 2M 1B |
| Codice 3 | 0C 1A 1M 2B | 0C 1A 2B |
| Codice 4 | 0C 1A 1M 2B | 0C 0A 1M 1B, pulito |
| Codice 5 | 0C 1A 1B | 0C 1A 1B |
| Codice 6 | 0C 0A 1M 1B, pulito | 0C 0A 1M, pulito |
| Codice 7 | 0C 0A 2M 3B, pulito | 0C 1A 1M 1B |
| Riletture dell'elenco delle asserzioni | | 0C 1A 1M; 0C 1A 1M 1B; 0C 1A 2M 3B; 0C 0A 2M 2B, pulito; 0C 0A 2M 1B, pulito; 0C 0A 2M 4B, pulito; 0C 0A 2M 1B, pulito; 0C 0A 2M 1B, pulito; 0C 0A 2M 1B, pulito; 0C 0A 1M 1B, pulito |
| Unione con le memorie da file | 0C 0A 1M 1B, pulito | 0C 0A 0M 2B, pulito |
| Correzione di quel medio | | 0C 0A 0M 2B, pulito; 0C 0A 2M 1B, pulito; 0C 0A 0M 0B, pulito |
| Finale, con il foglio | 0C 0A 0M 1B, pulito | 0C 0A 0M 2B, pulito |

I rilievi alti e medi sono tutti corretti, tranne uno alto (`gstack/11`) che non si può correggere nel guscio ed è il limite 3. Quando lo stesso punto è tornato, il metodo è cambiato (cinque volte, scritte in `PIANO.md`): per esempio i nomi dei registri si costruiscono dalla struttura del chip invece di confrontare testi, e le asserzioni del testo si confrontano con quelle dell'albero di Verilator. Rifacendo tutte le prove di G1 è uscito anche che una prova vecchia (`prova_x.sh`) non si costruiva più con il guscio nuovo: mancavano due funzioni finte nella prova, aggiunte.

