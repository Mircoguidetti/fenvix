# Revisore esterno del piano `PIANO-KO-FINE.md`, giro 5 (21/12/2026)

Domanda: il piano (170 righe) è corretto e completo per misurare in modo onesto ed equo se il knock-out più fine
porta il guadagno da 1,095 a 1,15 con 266 core?

Cosa ho fatto: ho letto il piano, `RISULTATI-RISVEGLIO.md`, il rapporto del giro 4 (`08-...`), `knockout.py`,
`due_rocket.py` (r. 15-25) e gli import di `base_stesso_compilatore.py` e `risveglio.py`. Ho letto
`risultati/risveglio.json` e `test3-knockout.json` con piccoli script. Ho letto i programmi dei carichi
(`casi/risveglio/main.c`, `start.S`), quello di A e B (`fase1/rocket/prova/start.S`), il FIRRTL di Rocket grande
già presente in `/home/claude/strumenti/src-rocket/gen-default-prova2/FnxRocketTop.fir` e i sorgenti Scala di
Rocket (`CSR.scala`, `CLINT.scala`). Nessuna misura sul chip: i `.fnx` non ci sono. Nessun file del repo
modificato, tranne questo rapporto.

Ricontrollati e giusti: `knockout.py` r. 211 (costante o ingresso, la visita si ferma) e r. 258 (costanti escluse
dalle uscite per l'host); `ingressi_di` r. 173-195; `knockout.py` r. 21-22 e `due_rocket.py` r. 20 caricano il
compilatore dalla propria cartella. In `risveglio.json` 5 istanze di W sono svegliate da un solo carico (C5, C2, C7,
C1, C3) e le altre 11 da almeno 2. Per questo il lascia-uno-fuori a istanza ha zero rotture per costruzione nelle 11
istanze di F-provato. Il conto delle varianti torna: 12 varianti × 49 k = 588 compilazioni, 132 confronti.

## Rilievi

### 1. MEDIO: B1-provato ha rotture sicure nel lascia-uno-fuori, quindi può dare solo un tetto. La correzione del giro 4 non basta

Il piano toglie da B1-provato solo le costanti delle 5 istanze di W svegliate da un solo carico (r. 130-131). La
ragione scritta è che quelle istanze "rompono per forza nel lascia-uno-fuori". B1 però mette costanti "su tutto il
chip fuori da S'" (r. 125-126). Anche fuori da W ci sono valori che cambiano in un solo carico. Il verdetto di B1
resta "VIVA solo con zero rotture nel lascia-uno-fuori nelle istanze dove mette costanti, se no tetto" (r. 133).

Prove:

- **`satp` (istanza `core/csr`).** Solo C3 scrive `satp`. Lo scrive con il modo Sv39: `casi/risveglio/start.S`
  r. 104-108 (`li t0, 8; slli t0, t0, 60; ...; csrw satp, t0`), poi `csrw satp, zero` a r. 48. Il programma di A e B
  (`fase1/rocket/prova/start.S`) non scrive `satp`: `grep -rn satp` sui `.S` e `.c` di `lab/rtl-fpga` trova solo i
  casi C3. Nel FIRRTL il registro c'è: `FnxRocketTop.fir` r. 103928 `reg reg_satp : { mode : UInt<4>, ...}` nel
  modulo `CSRFile`, che è l'istanza `inst csr of CSRFile` (r. 120002) dentro `core`. Al reset `reg_satp.mode := 0`
  (`CSR.scala` r. 1570-1571). Quindi negli altri 10 carichi `reg_satp_mode` resta 0 da K_S alla fine. Nel
  lascia-uno-fuori senza C3 si impara come costante, e C3 la rompe.
- **`timecmp_0` (istanza `clint_domain/clint`).** Solo C2 scrive `CLINT_MTIMECMP` (`main.c` r. 38 e 72, sotto
  `#ifdef C2`). Il registro è `reg timecmp_0` in `CLINT` (`FnxRocketTop.fir` r. 123430). Senza reset ha lo stesso
  valore iniziale in tutti i carichi, perché il `.fnx` di partenza è uno solo. C2 lo rompe.
- **Tutte e due le istanze sono fuori da S.** In `test3-knockout.json` (`AB.spente_alte`, 101 istanze) l'unica
  istanza sotto `clint_domain` è `intsource`, e non c'è nessuna istanza `core/csr`. Quindi B1-provato mette costanti
  in `csr` e in `clint`. Basta un registro mai scritto da nessun carico: in `csr` per esempio `reg_dscratch0`
  (r. 103790), che si scrive solo in modo debug; in `clint` il registro `ipi` (`RegInit(0)`, `CLINT.scala` r. 76),
  perché nessun carico scrive `msip`. In tutte e due le istanze il lascia-uno-fuori trova quindi almeno una
  rottura.

Conseguenza: con la regola scritta B1-provato non può mai uscire VIVA. È lo stesso problema del rilievo 1 del giro
4: è stato spostato dalle 5 istanze di W alle istanze del core e del CLINT, ma non è stato risolto. Il piano stesso
scrive che F-provato "probabilmente non arriva a 1,15" (r. 102-105). Allora la corsa può dare al massimo dei tetti,
e alla domanda "arriva a 1,15 in modo robusto?" non può rispondere sì. Il risultato non è disonesto, perché la
regola è prudente, ma la misura non decide.

Correzione possibile: scegliere prima della misura le istanze di B1-provato con la stessa regola di F-provato.
Cioè niente costanti nei valori che, sulle tracce del passo 2, cambiano in un solo carico (o nelle istanze dove
questo succede). Oppure scrivere apertamente che B1 dà solo un tetto e togliere B1-provato dal verdetto.

### 2. BASSO: nessun verdetto se F-provato arriva a 1,15 ma ha rotture

Le regole (r. 94-101) dicono "≥ 1,15 VIVA solo se ... zero rotture nelle 11 istanze di F-provato". Per F-tutto
c'è solo il caso "F-tutto supera 1,15 e F-provato no". Il caso "F-provato ≥ 1,15 con rotture" non ha esito scritto.
Per B1 invece c'è ("se no tetto", r. 133). Le rotture sono possibili anche in F-provato. Lo zero per costruzione
vale per il metodo a istanza, non per le costanti a grana di segnale del passo 5b: un valore dentro un'istanza
svegliata da 2 carichi può cambiare in uno solo dei due. Oggi non si può dire se succede, perché le tracce dei
segnali non ci sono (`risveglio.json` salva solo le istanze). Correzione: aggiungere "se no tetto" anche per
F-provato.

## Esito

0 CRITICI, 0 ALTI, 1 MEDIO, 1 BASSO provati. **PULITO.**
