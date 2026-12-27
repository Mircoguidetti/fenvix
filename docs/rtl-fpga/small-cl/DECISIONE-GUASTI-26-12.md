# Quando si fanno le prove lunghe dei guasti di `small-cl` (26/12/2026, notte)

Domande del coordinatore: 1) le 102 parti dei 305 guasti si fanno una volta sola, dopo i pezzi più veloci di `clock-250` (parte B)? 2) ha senso finire i bit bloccati, se anche quelli vanno rifatti?

**Proposta.** 1) Sì, una volta sola, quando il circuito è quello nuovo. 2) No, i bit bloccati non si finiscono adesso. Quindi si annulla la corsa GitHub 51953681777. **Annullare vuole il sì di Mirco:** fino ad allora la corsa continua.

## Cosa ha verificato / cosa NON ha verificato
- **MISURATO** (comandi eseguiti il 26/12 fra le 23:30 e le 24 UTC): stato e tempi della corsa; i 6 log finiti; il confronto con l'elenco dello scambio; quanti guasti toccano file che cambiano.
- **LETTO:** `clock-250` sul ramo dell'altro account, il foglio `CONTROLLO-26-12-scambio-host.md`.
- **STIMATO:** le ore che mancano.
- **NON verificato:** quando l'altro account salva la parte B su `claude/agenti` (sul suo ramo è già dentro il circuito, ma il foglio ha ancora un segnaposto, `@COMUNE@`); quanto dura una parte dei 305 guasti sulle macchine di GitHub, perché nessuna è cominciata; se le differenze della corsia, spenta, cambiano qualcosa nelle nostre prove.

## Aggiornamento del 27/12
**Corsa annullata il 27/12 alle 08:53 circa (ora italiana), con il sì di Mirco.** Finite 12 parti di bit bloccati su 24; i log sono nella cartella comune del progetto, `small-cl/github-51953681777/`. In tutto 4 parti sono state fermate dal limite di 350 minuti (1, 5, 9 e 11). Nelle 12 finite 3.297 bit non visti: 3.292 sono anche nell'elenco dello scambio, **5 solo qui**: bit 2 e 3 di `vcpl`, bit 2 di `maschera` (`fnx4_macchina`), bit 2 di `cf[]` (`fnx4_consegna`), bit 86 di `passo[]` (`fnx4_raccolta`). Il passo 4 qui sotto vale per tutti e cinque. I fatti che seguono sono quelli del 26/12 notte.

## I fatti
1. **La corsa prova un circuito superato.** È ferma al commit 202f3e6e. Su `claude/agenti` c'è già la corsia (cambiano `fnx4_core`, `fnx4_macchina`, `fnx4_raccolta`). Sul ramo `claude/project-thread-2mzare` sono già innestati anche nodo, raccolta, consegna, porta dell'host e il core diviso. `small-cl` fa la sintesi con quegli stessi file: l'FPGA vera avrà il circuito nuovo.
2. **I guasti cambiano con il circuito.** Dei 305, 129 stanno in file diversi sul ramo `2mzare` (88 in file già diversi su `claude/agenti`), e per 22 la riga da rompere non c'è più: quel ramo li riscrive.
3. **Cambiano anche i programmi di prova.** `exchange-hidden-faults` prepara prove nuove per i 106 guasti che oggi nessun programma vede. Il suo foglio dice che entrano in `f2-exchange-prep` dopo `clock-250` e dopo questa corsa.
4. **I bit bloccati finora.** 6 parti su 24 finite, 2 fermate dal limite di 350 minuti, 4 in corso, 12 mai partite. Nelle 6 finite: 5.052 bit provati, 1.661 non visti; 1.658 sono anche nell'elenco dello scambio e **3 solo qui**: bit 2 e 3 di `vcpl` (periodo) in `fnx4_macchina`, bit 86 di `passo[]` in `fnx4_raccolta`.
5. **Quanto manca (STIMATO).** Bit bloccati: 14 parti da 2,5 a quasi 6 ore, 4 alla volta, cioè circa 9-20 ore, più le 4 in corso. Poi le 102 parti dei guasti: più di un giorno.
6. **La stessa prova gira già sul circuito nuovo.** Corsa 52000612727 dell'altro account, ramo `2mzare`: `stuck.py` in 12 parti con i file nuovi, e il suo foglio (§5) dice che seguono 20 parti di `circuit_faults.py`. Le forme sono quelle dello scambio, non la nostra, ma sul circuito vecchio i due elenchi differivano di almeno 14 bit su 5.052 provati (3 non visti solo qui, almeno 11 non visti solo dallo scambio). Da lì arrivano anche `not_seen.txt` e `not_shown.txt` nuovi: il nostro `not_shown.txt` è una copia di quello vecchio.
7. **La corsa usa anche un codice di prova vecchio:** le mancano due correzioni di `shaped.py` fatte dopo la partenza. Una parte che si ferma con "it does not say the shape" andrebbe rifatta comunque.
8. **Qualcuno aspetta le macchine:** `uvm-lr10` è primo in fila per 4 (o 2) macchine, circa 6 ore (fila tenuta dal coordinatore, 26/12 alle 21:17 ora italiana).

## Le strade
| | Macchine occupate adesso | Che cosa resta valido dopo |
| --- | --- | --- |
| A. Tutto adesso | circa 2 giorni | poco: vedi sotto |
| B. Finire i bit, guasti dopo | circa 10-25 ore | l'elenco dei bit di un circuito che non si costruirà |
| **C. Fermarsi, tutto dopo (scelta)** | zero | i 3 bit già trovati, i tempi misurati, il codice delle prove |

**Perché non tenere solo le parti ancora valide.** 176 guasti su 305, e 1.440 dei 1.661 bit non visti, stanno in file che la parte B non cambia. Ma ogni esito viene dalla corsa di tutto il circuito, dove cambiano core, raccolta e consegna, e cambiano anche i programmi di prova. Quindi l'esito vecchio aiuta a leggere quello nuovo, non lo sostituisce.

**Che cosa si perde con C.** Un buco nelle prove si scopre più tardi. Il rischio è basso: niente di `small-cl` va su una FPGA vera prima di un sì di Mirco alla spesa, e le prove lunghe restano obbligatorie prima di quel sì. Si perdono le 4 parti in corso, che andrebbero rifatte comunque, e forse una decina di bit come i 3 trovati (STIMATO: 3 in 6 parti, ne restano 18): li troverà la corsa nuova.

**Se la parte B tarda.** Se il 02/01/2027 non è su `claude/agenti`, si ridecide. Le prove si possono rilanciare in ogni momento con una riga in `tests/run_on_github.txt`.

## Che cosa si fa dopo, in ordine
1. La parte B è su `claude/agenti`, con gli elenchi `not_seen.txt` e `not_shown.txt` rifatti dall'altro account.
2. **Le prove nuove di `exchange-hidden-faults` non aspettano più questa corsa.** `CONTROLLO-26-12-scambio-host.md` le mette dopo `clock-250` e dopo `small-cl`, e quel thread conta di leggere le nostre righe `STALE`: se la corsa si annulla, la seconda condizione cade e il coordinatore glielo dice. Entrano dopo la parte B e prima della nostra corsa nuova. Se tardano, si parte senza.
3. Si uniscono i rami e si rifanno registrazioni, archivi e prove brevi di `small-cl` sul circuito nuovo, a 14 stadi e senza corsia. Si decide se allineare le copie del programma host.
4. Si aggiunge un programma con un periodo che usa i bit 2 e 3, e si guarda il bit 86 della raccolta.
5. Si sistema la durata delle parti dei bit bloccati, perché 2 su 8 non sono state nei 350 minuti. Dividerle in 48 basta (STIMATO), ma costa fino al 67% di ore macchina in più, perché l'inizio e i passi piccoli non si accorciano. Prima si prova a chiedere una volta sola, in gruppi grandi, e non a ogni ripetizione, i bit che l'elenco nuovo dello scambio dà già per non visti: sono quelli che durano di più. Saltarli del tutto no: almeno 11 di quelli dello scambio qui si vedono.
6. Si lanciano bit bloccati e guasti, una volta, con macchine date dal coordinatore.

## Si possono fermare le parti in coda senza annullare?
Non ho trovato un modo. La corsa è fissata al suo commit e le 114 parti sono già in coda: cambiare i file sul ramo non le tocca. GitHub dà solo l'annullamento della corsa intera. Non ho provato a spegnere il workflow: impedisce i lanci nuovi, e niente nella documentazione dice che fermi una corsa già in coda.

## Revisione
gstack `plan-eng-review` e revisore esterno: `gstack/05-decisione-guasti.md`.
