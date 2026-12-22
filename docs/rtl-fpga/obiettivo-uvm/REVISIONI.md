# Obiettivo 2 nel piano: revisioni (22/12/2026)

Richiesta: il coordinatore ha chiesto a Mirco un sì o un no all'obiettivo "con un banco UVM vero, battere sia Verilator
sia VCS su più core, in tempo e in costo", con i pacchetti UVM e i clienti con chip grandi e test di ore o giorni; Mirco:
"va bene fai quello che devi fare" (22/12, 14:43 UTC). Il testo è in `../PIANO-v4.md`: §1, §2 (obiettivo 2), §3 (riga
"Pacchetti UVM"), §6 fase 5 ("Pacchetti UVM", P3), §7, §9 voci 8 e 11, Fonti. Base: `OBIETTIVO.md`. Conti:
`lab/rtl-fpga/obiettivo-uvm/`.

Cosa ha verificato / cosa NON ha verificato: in cima a `OBIETTIVO.md`.

## Deciso da Claude, da rivedere

- "In costo" vuol dire macchine, compilazione, un quarto dell'attesa dell'ingegnere (w = 0,25, solo in orario di lavoro per i
  test di giorni) e prezzo medio di 23 $/h.
- Verilator si misura anche con gli stessi pacchetti, e bisogna battere il più veloce dei due modi.
- I pacchetti vengono prima di G5, U5c parte 2, P2 e cocotb.
- Il test di riferimento: 8 ore, lr10 o un chip della stessa taglia, 3 corse per compilazione, lancio alle 9.
- Il cliente della sezione 2 resta per l'obiettivo 1; l'obiettivo 2 ha il suo.

## Giri

Skill: gstack `plan-ceo-review`, HOLD SCOPE, versione 1.113.1.0 (commit `7a96b7f` di github.com/garrytan/gstack, non
modificato), fatta da un'altra istanza di Claude; niente telemetria. Revisore esterno: un'istanza nuova con solo i file e la
domanda (Codex non è installato). Voti: critici / alti / medi / bassi.

| Giro | gstack | Revisore esterno | Rilievi principali e correzioni |
| --- | --- | --- | --- |
| 1 | NON PULITO 0/3/4/3 (`gstack/01-plan-ceo-review-giro1.md`) | NON PULITO 0/1/3/5 | "Il conto delle sole macchine non si raggiunge mai" era falso con un banco sopra il 46% e per le regressioni la soglia è 16,86×, non 5,55×; due risposte opposte su quando l'obiettivo è raggiunto; prima misura dei pacchetti confrontata con numeri di altre CPU; mancavano viaggio, compilazione, N5, spesa della prova su FPGA; test lunghi citati che non risultano UVM. Corretti tutti; dettagli e conti spostati in `OBIETTIVO.md` |
| 2 | NON PULITO 0/1/5/4 (`gstack/02-plan-ceo-review-giro2.md`) | PULITO 0/0/4/2 | La soglia di 2,20× non vale per i test che durano giorni: di notte nessuno aspetta e servono 4,0-4,9×; "il 3× resta necessario" era troppo forte (il limite è 2,32×); mancavano il viaggio a ogni ciclo, la stima "un quarto dei passaggi", quale VCS battere e l'avvertenza sulla compilazione. Corretti tutti |
| 3 | PULITO 0/0/2/1 (`gstack/03-plan-ceo-review-giro3.md`) | PULITO 0/0/2/1 | 2,20× non conta la compilazione (tutto compreso 2,35-2,40× per 8 ore); le soglie per i test di giorni non dicevano l'ora di lancio e nel piano mancava "banco compreso". Conto rifatto con l'orario di lavoro nei due programmi; §3 e §4 di `OBIETTIVO.md` riscritti su quel conto. Corretti tutti |
| 4 | NON PULITO 0/1/1/4 (`gstack/04-plan-ceo-review-giro4.md`) | PULITO 0/0/3/3 | La soglia di costo usava la velocità di lr10 con la compilazione del Rocket a 64 core, 3,2 volte più piccolo; il piano dava il caso a 3× banco compreso, che è un limite, non quello atteso; "al mattino" vale solo per le 9; mancavano 22 agenti e la soglia per i test di giorni. Aggiunti lr10 e corse per compilazione nei due programmi. Corretti tutti |
| 5 | PULITO 0/0/0/3 (`gstack/05-plan-ceo-review-giro5.md`) | PULITO 0/0/3/1 | La soglia per 8 ore valeva solo con il lancio alle 9: in media sui lanci serve 3,8-4,1×; "vinciamo in tempo" non diceva contro chi; i 22 agenti valgono su una CPU che non c'è più; mancava la fascia fra 10 e 24 ore; 60 ore di compilazione nel piano contro 1,3-2,4 qui. Corretti tutti; tutte le soglie ora usano lo stesso conto con l'orario |
| 6 | PULITO 0/0/1/2 (`gstack/06-plan-ceo-review-giro6.md`) | PULITO 0/0/1/3 | Due soglie di costo e nessun test di riferimento: ora è fissato; la fascia di durate nel piano veniva dal chip a 64 core: ora è quella di lr10, con la condizione sulle corse per compilazione; prezzo dei test di giorni dato solo per il caso migliore. Corretti tutti |
| 7 | PULITO 0/0/1/0 (`gstack/07-plan-ceo-review-giro7.md`) | PULITO 0/0/1/5 | P3, fatta su un blocco, non poteva dire "battuto VCS": aggiunta la misura sul test di riferimento; "il 3× dà il margine" non valeva con i pacchetti attesi: servono 2,69-2,87×; fasce dei test di giorni rifatte ogni mezz'ora; "vinciamo in tempo" ora dice che la compilazione è esclusa; nota in `STIMA.md`. Corretti tutti. Un punto del revisore è stato cambiato con la prova: la stima di lr10 che proponeva (2,74-3,26×, `PREZZI.md` §5) è superata da quella del 22/12 in `fase3a/a2/RISULTATI-A2.md` §3, e nel testo c'è quella |
| 8 | PULITO 0/0/0/2 (`gstack/08-plan-ceo-review-giro8.md`) | PULITO 0/0/0/1 | Prezzo massimo per 4 e 8 ore dato solo con la compilazione più corta; "da 7 a 52 ore" di VCS era una media, non un massimo; il ripiego sul chip grande non diceva che il test di riferimento vuole lr10. Corretti tutti, programmi rifatti e uguali. Chiuso qui: restavano solo rilievi bassi (regola di Mirco del 22/12) |
