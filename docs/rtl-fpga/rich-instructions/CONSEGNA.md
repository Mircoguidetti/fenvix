# Istruzioni più ricche, prova del guadagno: consegna a metà (26/12/2026)

**Foglio superato, tenuto per la storia:** il lavoro è stato ripreso e finito. Gli esiti sono in `RISULTATI.md` (la prova), `SPAZIO.md` e `MODELLO-E-COMPILATORE.md`.

**Fermato all'inizio per passare il lavoro all'altro account. Nessun numero ancora: non c'è nessuna misura su lr10 e nessuna stima di Yosys.**
Incarico e regola (8% / 4%): `../lavori-lanciabili/CONTROLLO-26-12.md` §1, §3, §7. Spesa: 0 €.

## Cosa ha verificato / cosa NON ha verificato
- **Verificato (letto nel codice e nei risultati):** le cose dei due paragrafi "Che cosa ho trovato" e "Numeri di partenza".
- **NON verificato:** i quattro programmi in `lab/rtl-fpga/rich-instructions/`. Sono **bozze mai eseguite**, nemmeno una volta. Nessun passaggio di gstack e nessun revisore esterno: il piano va ancora scritto e rivisto.

## Che cosa c'è
| File | Che cosa fa (bozza) |
| --- | --- |
| `rich.py` | usa `road/fuse.py` da fuori; `plain_lane` rimette nella corsia le istruzioni di oggi; `check_schedule` ricontrolla il calendario senza usare gli archi del compilatore |
| `measure.py` | rifà solo divisione, scadenze, calendario e registri con `../multi-fpga`: `plain` (oggi), `rich` (nuove ovunque), `rich-cores` (nuove solo nei core normali) |
| `circuit.py` | copia del core v4 fatta per sostituzioni di testo, in quattro forme: oggi, passo in più prima dell'ALU, ALU in uno stadio suo, tutte e due |
| `longest_path.py` | percorso più lungo delle quattro forme, stimato con Yosys |

## Che cosa ho trovato leggendo
- **A 5 stadi il core ha due stadi vuoti** (`fnx4_core.sv`: l'ALU è nel primo, il secondo sceglie la parola della memoria, poi solo ritardo). Il passo in più può forse stare in uno stadio suo senza allungare l'attesa. Da provare con Yosys, confrontando anche il core di oggi con l'ALU spostata: quel guadagno di clock non è merito delle istruzioni nuove.
- Anche la corsia (`corsia.v`, Lf 4) ha due registri dopo l'ALU: lì la stessa cosa sembra possibile.
- L'istruzione più larga chiede 67 bit (conto di `fuse.py`): non sta nei 64 di oggi, sta nei 72 di una riga di URAM. Cambierebbero file del programma e programma host.

## Numeri di partenza
`words-1`, scambio 1.919, 5 stadi, semi 1 / 2 / 3 (`lab/rtl-fpga/multi-fpga/github/results/run2-86c3a8fd2.txt`): con la corsia, 306 core, **2.065 / 2.080 / 2.064**; senza, 324 core, **2.414 / 2.228 / 2.239**. `plain` deve ridare questi numeri: è la prova che il programma di misura è giusto. Lì una compilazione è durata da 24 a 43 minuti.

## Passi che restano
1. Piano, con `plan-eng-review` e un revisore esterno. Da decidere prima di misurare: la regola si legge con o senza corsia (proposta mia: con la corsia).
2. Provare le bozze su un chip piccolo; provare il circuito contro un modello con valori a caso.
3. Yosys sulle quattro forme.
4. lr10: 3 semi, con e senza corsia, sulle macchine gratuite di GitHub (serve un workflow nuovo).
5. Risultati, `review` completa, revisore esterno, salvataggio su `claude/agenti`.
