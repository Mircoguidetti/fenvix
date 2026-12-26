# Scrivere una memoria per nome dal banco UVM, e il reset già acceso: risultati (26/12/2026)

Incarico: `docs/rtl-fpga/lavori-lanciabili/CONTROLLO-26-12-sera-uvm.md`, paragrafo 3. Piano e motivi: `PIANO.md`. Revisioni: `gstack/`. Codice: `lab/rtl-fpga/g1-g2/`; prove: `lab/rtl-fpga/uvm-memory-write/`.

## Cosa ha verificato / cosa NON ha verificato
- **Verificato (MISURATO):** le prove della tabella, sul codice finale, sempre contro lo stesso chip in Verilator.
- **NON verificato:** altri simulatori oltre a Verilator; una FPGA vera (qui il motore è simulato in C++); banchi di un cliente; chip più grandi del Rocket piccolo.

## Che cosa fa adesso
1. **Un banco UVM scrive una memoria del chip per nome**, anche attraverso il guscio: `uvm_hdl_deposit("tb.dut.ram[5]", x)`, una parte di una parola (`ram[5][31:20]`), o `uvm_mem` con `poke`. Così si carica un programma in un processore senza passare dal bus. Prima il guscio rifiutava.
2. **Due modi comuni di dare il reset non fermano più il guscio:** `reg rst = 1;` (acceso dalla dichiarazione) e `rst_n` che parte da 1 e scende prima del primo fronte.

Quando il guscio non può dare il valore giusto rifiuta o si ferma, con un messaggio che dice perché.

## Le prove di chiusura
| # | Prova | Risultato |
|---|---|---|
@@TABLE@@

## Limiti
1. **Una memoria riempita da file** (`$readmemh` nel chip) si legge soltanto: la scrittura è rifiutata. Se quel programma ha anche letture fatte in anticipo, sono rifiutate tutte le memorie.
2. **Una memoria che può scegliere il ramo di un `case` con `full_case`** si legge soltanto, se il traduttore ha bisogno di quel `full_case` e non è provato che ogni valore ha un ramo. Per un PicoRV32 è provato.
3. **Se un `full_case` può arrivare a un valore senza ramo**, la prima scrittura per nome lo dice: in quello stato chip e guscio possono dare valori diversi. Prima di questo lavoro succedeva già con i registri, e lo diceva solo `genera.py`.
4. **Momento della scrittura:** fra due fronti. Nello stesso istante di un fronte è rifiutata, o la simulazione si ferma, con un messaggio.
5. **Una memoria che il chip non scrive mai**, o dentro un blocco `generate`, la rifiuta già il traduttore: non arriva qui.
6. **Un reset dato e tolto prima del primo fronte** ferma ancora il guscio, come le altre 6 forme già fermate.
7. **I chip con un reset attivo alto e un registro che non parte dal valore di reset** hanno un programma del motore un po' più lungo: vedi la prova 7.
8. La memoria azzerata da un reset asincrono resta una fermata di `genera.py`, finché non c'è il traduttore nuovo.

## Revisioni
| Giro | gstack | Revisore esterno |
|---|---|---|
| piano | @@ | @@ |
| codice 1 | 2 medi, 1 basso (pulito) | 1 medio, 1 basso (pulito) |
| codice 2 | 1 basso (pulito) | 1 medio, 1 basso (pulito) |
| codice 3 | nessuno (**pulito**) | nessuno (**pulito**) |

Un problema l'ha trovato una prova e non un revisore: la memoria di un chip con PicoRV32 era rifiutata senza bisogno. Corretto, e la regola nuova è passata ai giri 2 e 3.

## File cambiati
@@FILES@@

## Come rifare le prove
L'uso è nel commento in cima a ogni file di `lab/rtl-fpga/uvm-memory-write/`: `random_memory.py`, `prova_program.py`, `prova_moments.py`, `prova_clocks.py`, `prova_refused.py`, `prova_operations.py`, `prova_before.py`, `prova_faults.py`.
