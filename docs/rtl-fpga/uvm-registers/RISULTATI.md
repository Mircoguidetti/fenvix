# Registri per nome, asserzioni e prove UVM di G3 (U3, U4, U5b): risultati (25/12/2026)

Piano: `PIANO.md` (versione 11). Codice: `lab/rtl-fpga/g1-g2/` (`genera.py --backdoor`). Prove: `lab/rtl-fpga/uvm-registers/`.

## Cosa ha verificato / cosa NON ha verificato
- **Verificato (MISURATO):** le prove della tabella qui sotto, tutte rifacibili con `rifai_uvm.sh`. Il confronto è sempre con il chip originale in Verilator 5.054.
- **NON verificato:** altri simulatori oltre a Verilator 5.054 (servono P2 e P3 del piano); chip grandi oltre al Rocket piccolo; un banco UVM pubblico (è U5); la velocità con molti accessi ai registri. Sulla FPGA vera questa funzione non c'è: vedi i limiti.

## Che cosa fa
Un banco UVM legge e scrive i registri del chip per nome (`uvm_hdl_read`, `uvm_hdl_deposit`, il modello `uvm_reg`) anche quando il chip gira nel nostro motore e non nel simulatore. Le asserzioni legate alle porte funzionano come prima; quelle che guardano dentro il chip escono in un elenco. Quello che non si può fare dà un messaggio, non un valore sbagliato.

Come si usa: `genera.py ... --backdoor`, poi nel banco si compilano `fnx_uvm.sv`, `uvm_hdl_fnx.cpp` e `uvm_dpi_fnx.cpp` al posto del C di UVM. Per un chip che viene da FIRRTL (Chisel) serve prima `firtool_names.py`. `list_binds.py` dà l'elenco delle asserzioni e una copia del banco senza quelle che guardano dentro.

## Le prove di chiusura
| # | Prova | Risultato |
|---|---|---|
| 1 | Stesso banco a caso su chip e guscio (registri, nomi, momenti a caso), tutto riletto due volte per ciclo | @P1@ |
| 2 | Copie, nomi sbagliati, pezzi, misure, X e Z, scrittura al fronte, `force` | @P2@ |
| 3 | Uscite che sono logica, dopo una scrittura | si ricalcolano: provato a ogni ciclo della prova 1 sui chip `dev`, `c2` e `blocking`; il guasto "uscite non ricalcolate" è visto |
| 4 | Asserzioni con `bind` | @P4@ |
| 5 | Un test UVM per ogni caso di G3 e per ogni limite | @P5@ |
| 6 | Guasti messi apposta nel codice nuovo | @P6@ |
| 7 | Il lato C usa solo `svdpi.h` | @P7@ |
| 8 | Tutte le prove di G1-G3 rifatte alla fine | @P8@ |
| 9 | gstack e revisore esterno | @P9@ |

In più: il modello dei registri di UVM (`read`, `write`, `mirror`, `peek`, `poke` dal retro) dà le stesse righe su chip e guscio, con UVM 2017-1.0 e 2020.3.2.

## Limiti
1. **Solo nel simulatore.** Su una FPGA vera scrivere un registro da fuori non è previsto.
2. **Le memorie si leggono e non si scrivono:** la scrittura dà un messaggio (serve una funzione nel modello del motore, che è di un altro lavoro).
3. **Subito dopo la scrittura** il guscio dà già le uscite nuove, il chip in Verilator solo all'evento dopo. Se si scrive al fronte in discesa e non succede altro, al fronte in salita un'asserzione vede il vecchio sul chip e il nuovo sul guscio. Basta un'unità di tempo dopo la scrittura e sono uguali. Lo standard dà ragione al guscio.
4. **Una scrittura proprio al fronte del clock** dà un messaggio: il chip mescolerebbe valori vecchi e nuovi.
5. **Alcuni registri si leggono e basta**, con il motivo nel messaggio (su PicoRV32: `mem_wordsize`, e con 2 FPGA anche `decoded_rs1` e `decoded_rs2`; sul Rocket nessuno).
6. **Un indice che può uscire da una memoria o da un vettore:** la prima scrittura che lo può far uscire dà un avviso, perché lì il motore e Verilator possono dare valori diversi. Sul Rocket vale per quasi tutti i registri.
7. **Alcuni registri non hanno un nome** e danno un messaggio: quelli con il reset asincrono (3 sul Rocket piccolo), le memorie dentro un `generate` o un array di istanze, qualche nome strano. L'elenco è nel resoconto di `genera.py`.
8. **Un registro con una differenza rara può sfuggire** alla prova a caso di `genera.py`: le due cause conosciute sono coperte da regole, non dal caso.
9. **Alcune forme rare di `bind` buoni** vengono tolte lo stesso (per esempio una porta scritta `chip.y`): sono nell'elenco e basta riscriverle.

Il dettaglio di ogni limite, con la prova, è in `PIANO.md`.

## Come si rifà
```
SRC=CARTELLA_ROCKET bash lab/rtl-fpga/uvm-registers/rifai_uvm.sh CARTELLA gen quick falling p0p1 firtool random model faults
bash lab/rtl-fpga/g1-g2/rifai_g12.sh CARTELLA_G12
CASES=CARTELLA_G12/casi bash lab/rtl-fpga/uvm-registers/rifai_uvm.sh CARTELLA g3
```
`CARTELLA_ROCKET` è la cartella `src` che fa `lab/rtl-fpga/g4/prova_g4.sh`. I tempi sono all'inizio di ogni script.

@REV@
