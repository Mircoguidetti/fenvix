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
