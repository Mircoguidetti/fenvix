# Revisore esterno, giro 3: `PROGETTO-fase3.md` (21/12/2026)

Revisore: un'istanza di Claude nuova, che ha ricevuto solo i file e la domanda. Ho letto il piano e i file che cita:
`contratti/ISA.md` v2 e `isa.csv`, `fase2/motore/modello_rif.py`, `fase2/modello/motore.cpp`,
`fase2/compilatore/calendario.py`, `n4-memoria/banco-diviso/rf_diviso_rete256_lutram.v`,
`corsia-calendario/registri/corsia.v` e `controllo-piano/CONTROLLO.md` §N1. Ho guardato anche
`fase2/modello/test/test_fuzz.py`, `test_compilati.py`, `fase2/motore/test/test_modello.py` r. 185-189, i rapporti
dei giri 1 e 2, e gli strumenti installati su questa macchina.

## Esito: PULITO

| Voto | Quanti |
| --- | --- |
| CRITICO | 0 |
| ALTO | 0 |
| MEDIO | 1 |
| BASSO | 1 |

## Cosa ho controllato e regge

- **Tempi del §4 contro l'ISA, per ogni programma valido.** Il banco N4 (`rf_diviso_rete256_lutram.v`) ha la lettura
  sincrona e legge il valore vecchio nello stesso ciclo della scrittura: `if (we) m[wa] <= wd; rd <= m[ra];`, con
  assegnazioni non bloccanti. Per questo:
  - una scrittura della pipeline al ciclo t + L − 1 la vede chi legge da t + L, come dice ISA §2 punto 3;
  - un arrivo scritto a t + L + h lo vede chi legge da t + L + h + 1, come dice ISA §4.
  `LLD`: per un `LLD` emesso a t che legge la memoria a t + d, con d ≤ L − 2 perché deve scrivere a t + L − 1, una
  `LST` valida emessa a t_s scrive a t_s + L − 1. Questo valore cade fuori da [t, t + d] in tutti i casi:
  - se t_s ≤ t − L, la scrittura è fatta entro t − 1;
  - se t_s ≥ t + 1, la scrittura arriva da t + L in poi;
  - se t − L + 1 ≤ t_s ≤ t − 1, la `LST` è in volo a t, quindi il programma è un errore per ISA §2.
  Le porte bastano:
  - una scrittura della pipeline per ciclo, perché si emette un'istruzione per ciclo e L è fisso;
  - un arrivo per ciclo (ISA §4), e i due vanno in parti diverse del banco (v2);
  - 4 porte di lettura, perché `LUT` legge 4 valori e `ADDC`, `SUBB`, `MUX` e `LST` ne leggono 3.
  Fine del Vcycle: tutte le scritture RTL avvengono entro VCPL − 1, perché t + L ≤ VCPL e t + L + h + 1 ≤ VCPL.
- **Modello C++ come riferimento.** Nel modo veloce le scritture si applicano alla fine del ciclo di emissione
  (`motore.cpp` r. 470-545). In un programma valido nessuno legge un registro in volo, quindi lo stato è lo stesso.
  Lo stato alla fine del Vcycle è uguale perché tutti gli effetti arrivano entro VCPL. I controlli che dipendono
  dai dati restano, cioè l'indirizzo ≥ W e il `LLD` con una `LST` in volo, anche quando il predicato è 0, come nel
  modo controllato. L'host scrive gli ingressi con C = 0 (`veloce.py` r. 171-172), come vuole ISA §6.
- **Metodo del §2.** Il confronto per insiemi di effetti in ogni ciclo ha chiavi uniche: per core e per ciclo c'è al
  più una scrittura della pipeline, un arrivo (in un'altra parte) e una `LST`. Il confronto prende:
  - le scritture sbagliate, mancanti o in più;
  - le letture fatte un ciclo troppo tardi, perché la soglia chiede letture proprio a t + L e a t + L + h + 1.
  Una lettura un ciclo troppo presto non si vede con un programma valido, e quindi non è un errore.
  Il confronto di tutto lo stato a ogni Vcycle è fattibile. Conto (STIMATO): su PicoRV32 sono
  8 × 18.432 parole per Vcycle contro 587 cicli simulati di 8 core, cioè un costo dello stesso ordine della corsa,
  non di più.
- **Generatore di P4.** È fattibile: il compilatore fa già lo stesso lavoro, cioè collegamenti, arrivi e registri in
  volo (`calendario._calendario`). Il modello v2 ricontrolla tutti i programmi.
- **Trucco di P2.** `pianifica` chiama `_registri(P, W)` per nome globale, quindi si sostituisce nel processo.
  `_calendario` fissa `P.vcpl` prima, quindi il calendario non cambia. Le categorie sono giuste:
  - il padrone lo scrive la pipeline (`OR stato, next, next`), quindi sta sotto 1.792;
  - le copie le scrive un `SEND` (`copia`), quindi stanno sopra;
  - gli `invio` hanno una vita a parte nel core di arrivo, quindi stanno sopra.
- **Totale.** 0,5 + 1,5 + 1 + 5 + 3 + 1 + 1,5 + 1 + 2,5 = 17 g, come scritto.
- **Numeri e citazioni controllati.** 26 istruzioni in `isa.csv`. `_alloca` alle r. 278-320. `test_modello.py`
  r. 187 (`SEND rd=5`). 621.533 cicli (`STIMA-fasi-0-1.md` r. 71). Rocket k 64 / VCPL 1.232
  (`confronto-verilator-oggi.txt` r. 13). Verilator 5.054 e firtool installati. `jdk17` e `src-rocket` presenti.
  `verilator-veloce/` esiste. Il modello v1 non rifiuta la chiave `Rn` (controlla solo `isa`, `modello_rif.py`
  r. 59-60), quindi il piano B di P1 funziona.

## Rilievi

### M1 (MEDIO): il conto della lettura con N1 è vecchio, e la regola "al più il 10%" non regge sulla corsa di Rocket in P5

Il piano, §2 punto 2, dice:
- leggere tutto lo stato costa "116-385 volte un Vcycle (RIPORTATO, `gstack/02-plan-eng-review-giro2.md` B1)";
- "N si sceglie per ogni chip perché le letture con N1 costino al più il 10% della corsa (STIMATO: per Rocket N di
  qualche migliaio)";
- le letture con N1 si fanno sempre ai Vcycle 0, 1, 2 e all'ultimo.

Prova:
1. Il conto 116-385 viene da PicoRV32 a k 4 / VCPL 635 e da Rocket a k 32 / VCPL 1.531 (giro 2, B1). Il piano stesso,
   r. 25, dice che questi numeri non sono di oggi. Con i suoi numeri più recenti la lettura costa 251 Vcycle per
   PicoRV32 (k 8, VCPL 587) e **957 Vcycle per Rocket** (k 64, VCPL 1.232). Questo vuol dire 64 × (2.048 + 16.384)
   parole contro 1.232 cicli.
2. P5 corre Rocket per 24.000 Vcycle. Le 4 letture fisse (0, 1, 2 e l'ultimo) costano, da sole:
   - con k 64: 4 × 957,5 / 24.000 = **16,0%**, più del 10% con qualsiasi N;
   - con il numero vecchio di k 32: 6,4%. Per restare entro il 10% servirebbe allora N ≥ 10.764, non "qualche
     migliaio". Con N = 3.853, cioè "qualche migliaio", il costo arriva al 16,1%.

Comando: `python3 -I /tmp/rev3/n1.py`, rifatto in un secondo modo con `awk`:
```
rocket k32 VCPL 1531 (vecchio): lettura = 385.3 Vcycle; corsa 24000: 4 letture fisse = 6.4%; ... N per stare al 10% con le fisse = 10764; costo con N = 3853 e fisse = 16.1%
pico k8 VCPL 587 (oggi, giro2 M1): lettura = 251.2 Vcycle; corsa 621533: 4 letture fisse = 0.2%; N per 10% senza fisse = 2512 ...
rocket k64 VCPL 1232 (confronto-verilator-oggi): lettura = 957.5 Vcycle; corsa 24000: 4 letture fisse = 16.0%; ... N per stare al 10% con le fisse = inf; costo con N = 9575 e fisse = 23.9%
awk rocket k64: 957.5, 4 fisse su 24000: 16.0%
awk rocket k32: 385.3, 4 fisse 6.4%, N minimo 10764
```

Effetto: non cambia la correttezza. La corsa di Rocket dura il 16-24% in più invece del 10%, e la stima scritta di
N è sbagliata.

Correzione proposta: rifare il conto con k e VCPL misurati, come il piano chiede già per P2 e P5. Poi scegliere una
di queste due vie:
- contare anche le letture fisse nel 10%;
- dire che sulle corse corte (Rocket 24.000 Vcycle, programmi a caso di 4 Vcycle) il 10% non vale, e che le letture
  si fanno solo ai Vcycle 0 e all'ultimo.

### B1 (BASSO): la descrizione del collegamento y nel §4 non comprende due casi

Il piano, §4, dice: "il collegamento x prende il messaggio nuovo o quello che arriva da x − 1 e deve ancora andare in
x; il collegamento y quello che ha finito x".

Mancano due casi:
- il messaggio che arriva da y − 1 e deve ancora andare in y;
- il messaggio nuovo con dx = 0.

Controesempio: toro 1 × 4 (NX = 1, NY = 4), `SEND` dal core 0 al core 2, emesso a t, con h = 2 tutto in y. Al ciclo
t + L + 1 il messaggio è nel core 1. Ci è arrivato dal collegamento y del core 0 e deve usare il collegamento y del
core 1. Non è "quello che ha finito x", perché non è mai passato da un collegamento x.

Se il core si scrive come dice la frase, questo invio si perde. Il generatore di P4, che ha nella soglia
"collegamenti x e y e giro del toro", lo prenderebbe. Per questo il voto è BASSO.

Correzione: scrivere nel §4 i tre candidati del collegamento y e i tre dell'arrivo:
- messaggio nuovo;
- messaggio dal collegamento x;
- messaggio dal collegamento y.
