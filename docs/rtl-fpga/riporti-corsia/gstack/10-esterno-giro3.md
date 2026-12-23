# Revisore esterno, giro 3 sui risultati (23/12/2026)

Ho ricevuto solo i file e la domanda. Non ho letto gli altri rapporti di questa cartella. Prove mie in `/tmp/rip-rev5e`.

## Rilievi

**1. MEDIO: numeri colpiti messi fra i "dubbi" (`RISULTATI.md` §2, "Rocket grande e Rocket a 6 core con Lf 2").**
Il testo dice che 1.831 e 1.902 "non sono contate: da trattare come dubbie". Invece sono **colpiti**, e i dati per dirlo ci sono già: il loro B 2 è il calendario del B 1.
- Codice: `affina` (`calendario_corsia.py`) cambia il migliore solo con `v < migliore[0]`; se nessun passo migliora, rende la partenza, cioè il B 1.
- `registri/risultati/vincolo.py_br6_k256_Lf2_s2*.log`, B 1 / B 2 e istruzioni nella corsia: 1902 / 1902, 1831 / 1831, 1924 / 1924, 1840 / 1840, sempre 7.693 / 7.693.
- `risultati/primo.txt`: quella divisione (7.693 istruzioni) ha 4 legami spezzati su 2.118, tutti fra corsia e core normali. Quindi restano anche con due gruppi.
- È anche contro la regola scritta sopra nello stesso §2 ("un VCPL a lista o B 1 ... del Rocket a 6 core con Lf 2"): 1.831 **è** un VCPL B 1.
- Vale per tutte le caselle con B 2 = B 1 nei `.json` di `corsia-calendario/risultati/` (stesso VCPL e stesse istruzioni):
  6 core Lf 2: 1.885, 2.009, 1.919; Rocket grande: k 128 988, 975, 1.085, 1.053; k 64 1.298 (Lf 2, fuso), 1.168 (Lf 4, fuso).
  Con loro sono colpiti 2,06×, 1,94×, 2,03×, 1,65×, 1,59×, 1,50×, 1,47×, 1,44×, 1,60×; in "Migliore di oggi" 1,87× (6 core separati), 1,65× e 1,53× (Rocket grande separati);
  in `registri/RISULTATI.md` 2,12×, +8,6%, +3,9%, +4,6%, −0,6%.

*Correzione:* spostare questi numeri fra i colpiti, con la frase "dove il B 2 è uguale al B 1 il calendario è quello del B 1". Restano dubbi solo i B 2 diversi dal B 1 (737, 723, 747, 779, 760, 750, 789, 1.051, 1.787 con 2,18×...).
Scrivere che il 1.831 citato in O8 r. 228 e LR10 r. 199 è colpito. In "In breve" 7 aggiungere a 674 e 693 anche 1.902, 1.831, 1.924 e 1.840.

**2. BASSO: la nota in `corsia-lr10/RISULTATI.md` (il `git diff`) salta il Rocket a 6 core.** Elenca "Rocket piccolo, Rocket grande e PicoRV32 k 4 sì, PicoRV32 k 16 no"; `primo.txt` dà 4 legami spezzati anche al 6 core con Lf 2.
*Correzione:* aggiungere "Rocket a 6 core con Lf 2 sì, con Lf 4 no (primo calendario)".

**3. BASSO: "PicoRV32 k 4 a gruppo resta 226 (MISURATO, `con_catene`)" non ha un'uscita salvata nel repo.** In `lab/rtl-fpga/riporti-corsia/` non c'è né il programma né il risultato: stanno solo in `/tmp/rip/k4b.py` e `k4.json`.
*Correzione:* salvare programma e uscita, oppure togliere la frase.

## Controllato, giusto

- Conto rifatto con un programma mio sui 110 `.tsv` (88 + 22): legami e legami spezzati uguali a tutte le tabelle; nessun riporto viene da una `SET`. ISA r. 94-102 e 132: solo `ADDC`, `SUBB`, `GETC` leggono C, un `SEND` lo azzera.
- Tabella del §1 contro i 14 `.json`: VCPL, catene, direzioni, `con_catene` (3, 7, 1, 1), 88 calendari, 6 senza numero pubblicato. Seconda tabella contro `primo.txt`.
- Cicli sbagliati rifatti sul Rocket piccolo: 26, 30 e 37 su 200. Impronte dei 5 chip uguali.
- Elenco del Rocket piccolo e di PicoRV32 k 4: 14 + 4 righe, 3 confronti "fuso" su 5, 11,4%, 637 su 997, 5.564: giusto.
- **La rimisura funziona:** provata da fuori con banchi e `con_catene` insieme. PicoRV32 k 4: 1 → 0 spezzati, VCPL 235 → 236. PicoRV32 k 16: resta 200 / 200 / 160 con 0 spezzati. 0 errori di `verifica` e `verifica_banchi`.
  Tempi giusti (378, 556 e 1.247 s pubblicati). Non provata sui Rocket: corse intere, fuori dal mio incarico.

CRITICO 0, ALTO 0, MEDIO 1, BASSO 2: **NON PULITO**
