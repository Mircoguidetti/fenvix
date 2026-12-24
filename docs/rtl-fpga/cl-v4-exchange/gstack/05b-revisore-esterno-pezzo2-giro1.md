# Revisore esterno, pezzo 2 (memorie dei core nelle URAM), giro 1 (24/12/2026)

Commit letto: `a7b7e45f`. Il revisore ha avuto solo i file e la domanda, e non ha letto le altre revisioni.

## Cosa ha verificato / cosa NON ha verificato
**Verificato (comandi eseguiti in un clone):**
- la differenza fra il core di prima e quello nuovo, riga per riga;
- un banco scritto da me, diverso da quello del progetto: core vecchio e core nuovo affiancati, ingressi a caso anche illegali, 200.000 cicli per ognuno di 2 semi, 15 misure;
- `run_tests.py --quick lint whole model`: tutto passato (493 s);
- `core_alone.py random` e `core_alone.py pair` sui gruppi `quarters`, `limiti`, `comandi in corsa`, `ricarica` (dentro c'è il reset a metà corsa): 88 programmi l'uno, 0 sbagliati;
- 6 dei 12 guasti `core` di `run_faults.py` (162, 163, 169, 170, 171, 172): tutti visti;
- 5 cambi miei nel core, sui gruppi `quarters` e `limiti`, con i circuiti `model` e `pair`;
- Yosys (`space.one`) sul core senza memoria, con W = 16.381 e con W = 32.768;
- le pagine AMD UG573 e UG901, lette con uno strumento che le riassume: le frasi fra virgolette vengono da lì.

**NON verificato:**
- Vivado e il chip vero: qui non ci sono;
- gli insiemi interi `model`, `pair`, `random` (1.548 programmi l'uno): lanciata solo una parte. Gli altri 6 guasti `core` (164-168, 173): non lanciati;
- `space.py` intero: ho letto il codice e `results/space.txt`, e lanciato solo i tre casi sopra;
- i programmi sulla CL intera.

## Rilievi
### 1. BASSO: la descrizione della prova dice una cosa che la prova non fa
- **Dove:** `lab/rtl-fpga/cl-v4-exchange/bench/core_alone.py:7`. Dice che `quarters` prova le coppie "in a Vcycle and across two".
- **Prova:** la funzione `quarters`, nello stesso file, dice il contrario ("Across two Vcycles it cannot happen: a write ends inside its own"), e il codice mette ogni `LLD` a L − 2 cicli dalla sua `LST`, nello stesso Vcycle. Anche PIANO §3 dice che a cavallo non può succedere.
- **Effetto:** nessuno sul circuito.
- **Correzione:** togliere "and across two" dalla riga 7.

Nessun rilievo CRITICO, ALTO o MEDIO.

## Risposte alle domande
**Il core nuovo è uguale a quello di prima?** Nelle prove sì, anche con ingressi illegali. Nel mio banco si confrontano a ogni ciclo tutte le uscite, la parola letta e le prime 4.096 parole della memoria.

| Misure | Esito |
| --- | --- |
| L = 4, W = 1, 2, 3, 4, 5, 7, 61, 64, 100 | uguali |
| L = 3, W = 64; L = 14, W = 61 | uguali |
| core senza memoria (MEM = 0) | uguali |
| L = 14, P = 2.048, W = 16.381, 16.384, 32.768 | uguali |
| controllo: tolto il `+ 3` da `RIGHE`, con W = 61 | diversi al ciclo 3.011 |
| controllo: quarto preso dalla scrittura | diversi ai cicli 3.011 e 3.014 |

- Lettura e scrittura sulla stessa riga: da 128 a 1.314 volte per corsa.
- Il banco accende e spegne `attivo` in mezzo al lavoro, e scrive programma e memoria dalla porta dell'host subito prima dell'avvio.
- Limite del banco: parte con registri e memorie a zero, non a caso (il contenuto a caso lo prova `banco4.cpp`).

**Su una URAM vera?** Dai documenti AMD non viene fuori nessun errore.
- **Ordine delle porte.** UG573, "UltraRAM Summary": "executing port A operation followed by port B operation in a single cycle". UG901: se A legge e B scrive si ha il valore vecchio, al contrario quello nuovo. I tre quarti non scritti sono giusti nei due casi. Il quarto scritto cambia, ma leggerlo in quel ciclo è vietato dal contratto. Il mio cambio D fa uscire il valore nuovo: i 48 programmi di `quarters` e `limiti` restano giusti.
- **Scritture a byte.** UG901: ci sono. Un quarto sono 2 byte interi.
- **Contenuto all'accensione.** UG573, "UltraRAM Key Features": "initialized to all 0's during power up or device reset" e "There is no user defined INIT attribute". Il core non ha valori iniziali, e il caricatore scrive tutta la memoria, anche gli zeri (`carica4.py:311`), e tutte le parole di programma che si leggono (`:303`).
- **Host.** La macchina ferma le richieste dell'host ai core quando il motore va (`fnx4_macchina.sv:249`), quindi una scrittura del programma non incontra una lettura che serve.

**Le prove provano quello che dicono?** Sì, per quello che ho lanciato.

| Cambio mio | `model` | `pair` |
| --- | --- | --- |
| A. si legge solo per `LLD` o a motore fermo (i programmi non cambiano) | passa, giusto | visto |
| B. scrittura persa se cade sulla riga letta | visto | visto |
| C. il dato nuovo esce in tutta la riga | visto | visto |
| D. esce il valore nuovo del solo quarto scritto (permesso) | passa, giusto | visto |
| E. righe oltre 4.096 ripiegate | visto | visto |

- "Tutta la riga a caso" (`whole`): 20 programmi su 20 la vedono.
- I guasti 163, 170 e 171 li vede solo `pair`: toccano indirizzi oltre la memoria, che un programma valido non usa.
- Yosys: senza memoria 1 URAM, con W = 16.381 due, con W = 32.768 tre; sempre 5 Block RAM.

## Conto
CRITICO 0, ALTO 0, MEDIO 0, BASSO 1.

PULITO
