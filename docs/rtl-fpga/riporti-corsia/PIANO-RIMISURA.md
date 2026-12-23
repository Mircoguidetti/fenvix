# Piano: rifare i tre Rocket con le catene di riporto intere (23/12/2026)

**Cosa vendiamo e a chi:** ore di simulazione RTL più veloci di Verilator, dentro la CI, a startup di chip. Qui non ci sono numeri di mercato.
Deciso dal coordinatore (lavoro gratis, seguito di `RISULTATI.md` §4). Costo 0 €.

## Cosa ha verificato / cosa NON ha verificato
- **Verificato:** il programma, sul PicoRV32 k 16 (0 riporti spezzati già prima), ridà tutti i numeri pubblicati, anche in Verilator (160 cicli, 2.774 letture, 0 diverse). Senza la correzione, sul PicoRV32 k 4, si ferma e dice "riporto".
- **NON verificato:** i nuovi numeri dei Rocket: sono lo scopo.

## Non è una misura doppia
Cercato in `corsia-calendario/`, `corsia-lr10/`, `riporti-corsia/` e nel log di git: con `con_catene` un VCPL c'è solo per lr10 (chip diverso) e PicoRV32 k 4; `risultati/primo.txt` ha per i Rocket solo il conto dei legami. I numeri di oggi: Rocket piccolo 674 (colpito), Rocket grande 789 e 6 core 1.851 (dubbi).

## Cosa si fa
1. `rimisura.py` (nuovo, in `lab/rtl-fpga/riporti-corsia/`) usa da fuori `registri/vincolo.py` con le stesse opzioni pubblicate e cambia solo la divisione, con `con_catene`. Tre corse: `sr1_k64_Lf4_s4`, `br1_k128_Lf4_s4`, `br6_k256_Lf4_s4`; un gruppo, 8 posti,
   invio `isa`, 4 copie, Lf 4.
2. **Controlli su ogni calendario** (a lista, B 1, B 2), e si ferma al primo errore: legami spezzati = 0; `verifica`; `verifica_banchi`; `corsia-lr10/ricontrolla.py`, che rifà tutto dalle istruzioni del chip. Secondo conto dei legami in awk.
   Sul Rocket piccolo anche la prova in Verilator, perché quella pubblicata (10.427 letture) è colpita.
3. **Uscita:** VCPL vecchi e nuovi affiancati; confronto con la regola pubblicata (Lf 4 conviene sotto 1,057 volte Lf 2), detto che i numeri di Lf 2 e dei due gruppi restano colpiti o dubbi; elenco delle righe da correggere nei file di altri, senza toccarli.

Come si legge: se una corsa ridà tutti i numeri pubblicati, era a posto. Se cambia di pochi cicli in più o in meno, è il rumore della ricerca (circa 4% fra corsa corta e lunga del 6 core) e si usa il numero nuovo.

**La scelta di Lf 4.** È stata fatta per il margine di frequenza: a 250 MHz la corsia da 8 posti regge con Lf 4 (0,399 ns), non con Lf 2 (−0,229 ns, circa 236 MHz); regge di poco anche un gruppo da 4 con Lf 2 (0,087 ns), cioè il piano C. La frequenza non dipende
da questi numeri. Il VCPL conta solo se Lf 4 peggiora oltre l'incertezza della ricerca (circa 4%). Si confronta con i numeri di oggi, che sono colpiti o dubbi anche loro:

| Contro | Regola | Rocket piccolo | Rocket grande | Rocket a 6 core |
| --- | --- | --- | --- | --- |
| Lf 4 oggi | | 674 | 789 | 1.851 |
| Lf 2 a 8 posti, 236,5 MHz (666, 747, 1.831 corsa lunga) | in perdita oltre 1,057 × | 704 | 790 | 1.935 |
| | in perdita oltre l'incertezza, 1,057 × 1,04 × | 732 | 821 | 2.013 |
| Due gruppi da 4, stessa frequenza (693, 779, 1.840 corsa lunga) | in perdita oltre 1 × | 693 | 779 | 1.840 |
| | in perdita oltre l'incertezza, 1,04 × | 721 | 810 | 1.914 |

Il Rocket grande è alla pari già oggi (789 contro 789,6 e 779). **La regola che vale è quella con l'incertezza:** sotto 721, 810 e 1.914 la scelta resta. Sopra, anche su un chip solo, prima il piano B qui sotto; se non basta, si propone di rifare Lf 2 e i due
gruppi (per i quali va prima scritta l'assegnazione per catene), prima di toccare la scelta.

**Piano B.** Se una corsa si ferma con un errore, il calendario è salvato (`NOME-errore.pkl`) e si guarda la voce. Se un VCPL supera la soglia che vale (721, 810 o 1.914), si cerca più a lungo con `--giri`; se rientra solo così, si scrive "alla pari, non deciso dal VCPL", perché gli altri numeri hanno avuto meno ricerca (la corsa lunga ha tolto il 3,7% al 6 core con Lf 2): 6 core con le opzioni della corsa lunga
pubblicata (`--migliora 30 --affina 30 --pazienza 8 --migliora-affina 10`), Rocket piccolo e grande, che hanno già 30 giri, con `--migliora 60 --affina 150 --pazienza 15 --migliora-affina 10`.
**Fuori:** Lf 2, 16 posti, core separati, due gruppi, 16 PicoRV32, Rocket a 64 core, altri semi, ogni modifica a `corsia-calendario/`, compilatore, motore, `PIANO-v4.md`.
**Tempo:** circa 25 minuti di calcolo con 3 processi e 4 GB (STIMATO dai 6, 9 e 21 minuti pubblicati). Poi nota e revisione.

## Revisione
| Giro | gstack `plan-eng-review` | Revisore esterno | Esito |
| --- | --- | --- | --- |
| 1 | 0 / 0 / 2 / 4 | 0 / 0 / 1 / 4 | corretti tutti (`gstack/13` e `14`) |
| 2 | 0 / 0 / 0 / 2 | 0 / 0 / 0 / 3 | **pulito per tutti e due** (`gstack/15` e `16`); bassi corretti, prove rifatte |
