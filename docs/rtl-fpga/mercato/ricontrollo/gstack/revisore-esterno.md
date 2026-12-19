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
