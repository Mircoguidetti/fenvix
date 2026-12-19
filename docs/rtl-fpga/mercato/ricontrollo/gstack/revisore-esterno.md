# Revisore esterno del ricontrollo (un'istanza nuova di Claude a ogni giro, solo file e domanda)

## Giro 1 (19/12/2026)

Esito: **PULITO** (0 CRITICO, 0 ALTO, 1 MEDIO, 4 BASSO). Ha rifatto gli 11 comandi di MERCATO.md §9 (uguali), i programmi
del ricontrollo (uguali; 280 aziende su 280 nello stesso gruppo), due numeri del costo a mano, la prova UVM (29/26/3
errori, Antmicro uscita 0) e riletto fonti (sponsor, 15 file GitHub, Samsung, Efficient Computer).
- M1 MEDIO: §4-§5 generalizzavano ("i banchi UVM scritti per VCS non girano", C1 "raggiungibile solo con il Piano B");
  PlanV tab. II: 1 banco su 3, scritto per QuestaSim, passa su Verilator; Antmicro elabora UVM 2017 senza patch.
  Corretto: §5 divide quello che i dati reggono da quello che non reggono; C1 è un massimo.
- B1 16 → 15 file GitHub (corretto); 2 prove del 17/12 non rilette (scritto). B2 36 sotto MISURATO ma per 29 il
  simulatore è STIMATO da "UVM" (corretto). B3 "Tempo reale" mancante (aggiunto). B4 costo a mano senza programma
  (ora `costo_terzo.py`; 9 → 7 numeri, 2,203 è in `uscita_piccoli.txt`).

## Giro 2 (19/12/2026, revisore nuovo)

Esito: **PULITO** (0 CRITICO, 0 ALTO, 1 MEDIO, 4 BASSO). Ha rifatto gli 11 comandi di §9, tutti i programmi del
ricontrollo (uguali; 280 su 280), la prova UVM (29/26/3, errore interno, Antmicro 0), 7 file GitHub, la pagina degli
sponsor e PlanV tab. II.
- M1 MEDIO: il "massimo 28,5%" sulle D1 contava 10 "nessun dato" come "Verilator no". Corretto: il campione non dà limiti.
- B1 etichetta "95%, una coda" (è il 2,5% per coda); B2 la condizione "nessuna D1 è C1" non è necessaria (ora 2x − y > 49);
  B3 Quadric ed EdgeCortix hanno più di un annuncio (34 su 36); B4 delle 70 D1 cercate su GitHub, 7 avevano risultati
  scartati a mano (ora `conta_d1_github.py`). Tutti corretti.
- Non rifatto: la prova per mutazione (con la sua mutazione C1 scende a 55: l'errore si vede comunque); la prova slang
  (`/home/claude/venv-slang` non c'è su questa macchina: il ricontrollo non la cita).

## Giro 3 (19/12/2026, revisore nuovo)

Esito: **PULITO** (0 CRITICO, 0 ALTO, 1 MEDIO, 3 BASSO). Ha rifatto gli 11 comandi di §9, tutti i programmi del
ricontrollo, 280 su 280, i conti del costo a mano, la prova UVM (29/26/3) e i 15 file GitHub; letto sponsor, Efficient,
PlanV, Neuchips, Morse Micro, Velaura, Rebellions, Arm (Palladium Z2).
- M1 MEDIO: "In breve" diceva rilette le fonti dei gruppi A e B, ma sono rilette solo le prove di Verilator, non quelle di
  emulatore e FPGA che separano A da B. Corretto.
- B1 13,5 → 13,4; B2 7/29, 34/36 e 70 senza secondo modo (ora `c1_dettagli.py`/`.awk`, `conta_d1_github.awk`);
  B3 riga "cosa vendiamo e a chi" mancante (aggiunta). Tutti corretti.
- Nota senza rilievo: ESWIN scartata come "no (dubbio)" in `dati/github-controllo.md` pur con un pragma Verilator nel suo
  RTL: è una scelta di MERCATO.md (con ESWIN in Cina, A Cina passerebbe da 3 a 4; nessun effetto fuori dalla Cina).

## Giro 4 (19/12/2026, revisore nuovo)

Esito: **PULITO** (0 CRITICO, 0 ALTO, 1 MEDIO, 1 BASSO). Ha rifatto gli 11 comandi di §9 e tutti i programmi del
ricontrollo (uguali), 280 su 280, i conti del documento, i riassunti UVM; letto 5 file GitHub, PlanV, Efficient, Morse
Micro, Neuchips.
- M1 MEDIO: `MERCATO.md` §10-bis diceva ancora "fonti di A, B ... rilette". Corretto.
- B1 "4 pagine che potevano cambiare un gruppo" (3; Velaura ha anche un'altra prova UVM del 17/12). Corretto.

## Giro 5 (19/12/2026, revisore nuovo)

Esito: **PULITO** (0 CRITICO, 0 ALTO, 1 MEDIO, 1 BASSO). Ha rifatto tutto (anche la prova per mutazione: C1 58 come
scritto) e riletto sponsor, 15 file GitHub, PlanV, Efficient.
- M1 MEDIO: per FuriosaAI il file GitHub è il README di una libreria cocotb con esempi su Verilator: per la regola di
  §2 è un esempio, non il RTL del chip. Cercata un'altra prova (annunci di furiosa.ai): nominano UVM e cocotb, non
  Verilator. Corretto: FuriosaAI fra le prove deboli (8 su 16); senza di lei B 11 e C1 82 fuori dalla Cina.
- B1 testo su Velaura in §3 diverso da §7: allineato.
- Nota: il ricontrollo è durato circa un'ora contro 11-17 h stimate: scritto in RICONTROLLO.md §8.

## Giro 6 (19/12/2026, revisore nuovo)

Esito: **PULITO** (0 CRITICO, 0 ALTO, 1 MEDIO, 4 BASSO). Ha rifatto tutto (anche la mutazione: C1 58), i 15 file
GitHub, sponsor, PlanV, annuncio di FuriosaAI, comunicato EdgeCortix.
- M1 MEDIO: FuriosaAI tolta dalla regola ma tenuta nei conti. Applicata la regola: R3, FuriosaAI in C1, conti rifatti,
  MERCATO.md aggiornato (18 con Verilator, B 11, C1 83, soglie 27 e 68).
- B1 righe nuove di fonti-verificate.csv nel file sbagliato (spostate); B2 §8 diceva che ogni giro aveva rifatto la prova
  UVM (corretto); B3 totale di STIMA.md (17,5-27,5 h); B4 "7 delle 16" in MERCATO.md (7 delle 15).

## Giro 7 (19/12/2026, revisore nuovo)

Esito: **NON PULITO** (0 CRITICO, 1 ALTO, 0 MEDIO, 3 BASSO). Ha rifatto gli 11 comandi di §9 e i programmi del
ricontrollo (uguali byte per byte), i numeri dei documenti, i riassunti UVM; letto in rete GEM tab. II, pagina degli
sponsor, BSG PR 797, PlanV, Antmicro, PIANO-v4 riga 498: tutto confermato.
- A1 ALTO: "il mercato è troppo piccolo" (MERCATO.md "In breve" punto 4 e §7, RICONTROLLO "In breve") dice più dei
  dati: A e B sono un minimo, il campione D1 non dà limiti e le 217 aziende sono un campione; l'incasso 0,80-2,4 M$
  tratta il minimo come tutto il mercato. Difesa cercata: lo stesso documento scrive "minimo" e "nessun limite", quindi
  il rilievo è provato. Corretto: "il mercato che si vede è piccolo, almeno 18 aziende e almeno 0,80-2,4 M$; un
  massimo non lo abbiamo". La parte operativa (C1 molto più grande di A+B, quindi Piano B) resta.
- B1 "lo nominano 25" in MERCATO §7 (24). Corretto.
- B2 "11 comandi di §9" (§9 ne ha 15; detto quali sono esclusi). Corretto.
- B3 GEM "la più recente e la meno favorevole" (BSG PR 797 è più recente e meno favorevole). Corretto.

## Giro 8 (19/12/2026, revisore nuovo)

Esito: **PULITO** (0 CRITICO, 0 ALTO, 1 MEDIO, 1 BASSO). Ha rifatto gli 11 comandi di §9, i programmi del ricontrollo,
la prova UVM (29/26/3) e la prova slang (uguale); letto GEM, BSG, Altair, PlanV, Antmicro, Snyder, sponsor, AWS Builder
Center, FuriosaAI, Tachyum, Enfabrica, Microsoft, Axelera: confermati.
- M1 MEDIO: "almeno 0,80-2,4 M$" non è un minimo (suppone 2.000 ore al prezzo medio; §6 dà prezzi più bassi; 7 prove
  deboli). Corretto: "ordine di grandezza, non un minimo né un massimo".
- B1 Loongson nella Entity List (Federal Register 2023-04558) e AWS Customer Agreement §11.6: non può essere cliente su
  AWS. Verificati tutti e due; scritto in MERCATO §7 (17 aziende, 0,76-2,28 M$).

## Giro 9 (19/12/2026, revisore nuovo)

Esito: **PULITO** (0 CRITICO, 0 ALTO, 0 MEDIO, 4 BASSO). Rifatti gli 11 comandi di §9 e i 12 programmi del ricontrollo
(uguali); letti Federal Register 2023-04558, AWS Customer Agreement §11.6, GEM, BSG, Altair: confermati.
- B1 "con la S di fase 2 il prezzo è sotto quello medio" vale solo sotto S 2,2. Corretto.
- B2 §10-bis diceva ancora "ma è un minimo". Corretto.
- B3 "solo se almeno 27" vale con le classi di oggi. Corretto.
- B4 Entity List dal 2/3/2023 (in vigore), non dal 6/3 (pubblicazione). Corretto.

## Giro 10 (19/12/2026, revisore nuovo)

Esito: **PULITO** (0 CRITICO, 0 ALTO, 1 MEDIO, 1 BASSO). Rifatti gli 11 comandi di §9 e tutti i programmi del
ricontrollo (uguali); lette GEM, sponsor, PlanV, Snyder, BSG, Altair, Federal Register, AWS §11.6, FuriosaAI, file GitHub.
- M1 "senza emulatore nominato" usato per il gruppo A (né emulatore né FPGA): Tachyum e NVIDIA hanno solo FPGA. Corretto.
- B1 §8 non contava la prova UVM rifatta al giro 8. Corretto.
