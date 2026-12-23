# Revisione esterna del piano e del programma (23/12/2026)

Letti: `PIANO.md`, `corsia_lr10.py`, le fonti citate. Nessun altro file del repo cambiato. **Esito: PULITO. 0 CRITICO, 0 ALTO, 2 MEDIO, 3 BASSO.**

**Risposta alla domanda.** Sì: il piano misura le 8 FPGA con la corsia a 315 e a 420 core, e isola il merito del calendario con `--senza` a 331. Il
programma misura quello che il piano dice. Vanno però corretti la regola di decisione (M1) e il tetto atteso (M2) prima di guardare i numeri.

## Confermati (rifatti)
- **2.570 a 331 core, N 4, seme 1:** massimo degli 8 `p*-k331-N4-s1.json` (2.517 2.514 2.550 2.540 2.510 2.570 2.556 2.534). 420: 2.710.
- **Core con la corsia:** (1.086.400 − 53.384) / 3.273 = 315,6. Con i core che mandano e ricevono davvero sulla FPGA 5 (206 e 221, corsa di prova):
  59.080 LUT, 313,9 core. Il 315 regge.
- **420 core con la corsia:** la riga 3a di O8 è legata dalle BRAM, la corsia ne usa 0: restano 420.
- **Opzioni:** `GRANDE` = 10 / 30 / 8 / 2, uguali ai valori di serie del programma; Lf 4 e salto 4 come `vincolo-br6_k256_Lf4_s4-gruppo-n4.json`.
- **Altri numeri:** 1.260-1.386, 1.739, 1.304, 1,39 (2.570 / 1.850) tornano come aritmetica.
- **Il calendario salvato è giusto** (prova p5-k315-N4-s1, opzioni ridotte 1/1/8/1, finita alle 01:14). Ricontrollo mio dal `.pkl` e da W, senza gli archi:
  ogni istruzione una volta sola; al più 1 posto per ciclo nei core normali e 8 nella corsia; 0 `LLD`/`LST` nella corsia o fuori dal core della loro memoria;
  78 core con memoria su 78; 0 letture prima dell'arrivo; 0 letture di stato vecchio dopo la scrittura o la copia; VCPL 2.211 = 2.211.
  Non rifatti da me: collegamenti del toro, arrivi per ciclo, banchi, ordine delle memorie.
- Prima indicazione, non un risultato: con quelle opzioni ridotte la FPGA 5 a 315 core passa da 2.687 (2.669 con la priorità corretta) a 2.211.

## Da correggere
**M1. MEDIO. La smentita della domanda 2 (5%) è più piccola del rumore fra i semi, e il piano non dice quale numero si usa.**
Prova: la stessa regola (5% di velocità, t_x 2,74) sui JSON di O8, FPGA 6, da 331 a 420 core, N 4: seme 1 2.556 → 2.691 = 0,96; seme 2 2.546 → 2.320 = 1,075;
seme 3 2.538 → 2.480 = 1,02. Con il seme 1 i core "non servono", con il 2 "servono". Sulla FPGA 5 a 331 i semi danno 2.570, 2.843, 2.568 (11%).
Il piano corre i semi 2 e 3 solo "per dire quanto conta il caso" e sulla FPGA che comanda "in ogni forma", che può essere diversa a 315 e a 420.
*Correzione, in "Smentita":* "Si decide sulla mediana dei semi 1, 2, 3, fatti sulle stesse FPGA nelle due forme (5, 6 e quella che comanda, se è un'altra);
per le altre FPGA vale il seme 1. Se la differenza è più piccola della variazione fra i semi si scrive 'non distinguibile', non sì o no. Vale anche per la soglia
2.450 della domanda 1; i semi 2 e 3 a 331 core per le FPGA 5 e 6 ci sono già in O8." Aggiornare anche il numero di corse e il tempo.

**M2. MEDIO. "Circa 1.800-1.900 nel più carico", "sotto circa 1.850" e "al massimo 1,39" sono smentiti dalla fonte stessa.**
Prova: `parole_programma_max` della FPGA 6 è già 1.873 / 1.905 / 1.899 (semi 1-3) a **331** core; a 315 fa circa 1.873 × 331 / 315 = 1.968. (Sono parole di programma,
`NOP` compresi: in media 11 per core, 3.788 su 547.730.) La corsia non alleggerisce: sulla FPGA 5 i core normali tengono 402.307 nodi su 405.131, perché
circa tre quarti di quello che va nella corsia (10.950 nodi) torna come nodi in più, soprattutto `SEND`.
Tetto: 2.570 / 1.968 = **1,31** nel VCPL, cioè 1,23 in velocità con t_x 2,74, non 1,39 e 1,28.
*Correzione:* "a 331 core il più carico della FPGA 6 ha già 1.873 parole; a 315 circa 1.970 (STIMATO): al massimo circa 1,3 volte nel VCPL", e abbassare
l'attesa "1,2-1,3", che oggi arriva fino al tetto. Togliere "non può": è una stima, il carico vero a 315 lo dà la corsa (`carico_max_normale`).

**B1. BASSO. "Senza corsia comanda la fila" non vale a 331 core.** Prova: istruzioni / 331 = 1.279-1.655 su 7 FPGA, sopra la loro fila di 1.260; solo la FPGA 5 ha
1.242 contro 1.386. O8 §2 dice lo stesso: la fila pesa di più "da circa 390 core in su".
*Correzione:* "Senza corsia, a 331 core la fila pesa più del lavoro solo nella FPGA 5; nelle altre pesa di più il lavoro; a 420 comanda la fila quasi ovunque."

**B2. BASSO. La memoria è provata sulla FPGA più piccola, il tempo conta su due corse insieme.** Prova: picco della prova FPGA 5 4.086 MiB, quasi uguale a O8 sulla stessa
FPGA (3.985 a 320 core). In O8 la FPGA 6 chiede 5.577 MiB a 331 e 6.928 a 420; le FPGA 0, 1, 3, 4, 7 circa 6.800 a 420. Due insieme a 420: circa 13,4 GiB su 15,7.
*Correzione:* scrivere "FPGA 5: 4,0 GiB; le altre attese 5,5 GiB a 315 e 6,9 a 420 (da O8)" e fare a 420 una corsa alla volta, oppure una a 420 con la FPGA 5.

**B3. BASSO. Il controllo del §Come 1 non è nel programma.** Prova: `grep -c lr10sm corsia_lr10.py` = 0; `vcpl_oggi` si scrive e basta.
*Correzione:* in `una`, se esiste `o8-memorie/risultati/lr10sm/<nome>.json`, fermarsi se il suo `vcpl` è diverso da `vcpl_oggi`; aggiungere al piano che vale anche per
le 8 corse `--senza` a 331 core, N 4.

## Aperti (non provati, senza voto)
- Il carico esatto della FPGA 6 a 315 core: KaHyPar da solo supera i 2 GB concessi a questa revisione; lo dà la prima corsa.
- `ricontrolla.py` non esiste ancora: va rivisto quando c'è.

**PULITO: 0 CRITICO, 0 ALTO, 2 MEDIO, 3 BASSO.**
