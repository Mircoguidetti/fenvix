# Revisione gstack `review` (full, --all-specialists), giro 3: uvm-attach, 73f5424d → 042ba108

**Esito: PULITO.** CRITICI 0, ALTI 0, MEDI 1, BASSI 2.
Le correzioni reggono. Una (`--twin`) copre quasi tutto, ma non tutto. I tre conti sono giusti.

## Rilievi

**1. MEDIO. `attach_engine.cpp:271`: `--twin` non controlla le costanti che valgono zero.**
L'elenco nasce da `p.init`, che non contiene gli zeri. Restano fuori 288 registri sul 3x3 (uno per core) e 800 sul 5x5: letti, mai scritti, senza nome, e non sono ingressi (contati sul programma).
- Prova: copia del motore, un bit cambiato in uno solo di questi al ciclo 3010, `--twin 3000:100`. Cinque registri provati: cinque volte `TWIN cycles 100 | exit 0, engine 0`. Con `--shadow`, 4 su 5 danno `engine 3` (cicli 3011-3033). In un caso i byte in salita passano da 56.172 a 31.412: il chip è cambiato e `--twin` dice bene.
- Resta medio perché `--shadow` lo vede.
- Correzione provata: aggiungere, con valore 0, i registri letti, mai scritti, senza nome, fuori da `init` e che non sono ingressi. Costanti da 8.190 a 8.478; lo stesso guasto dà `twin: a constant without a name`, uscita 3; senza guasto uscita 0.

**2. BASSO. `attach_engine.cpp:380-384`: uno scambio fra due parole uguali conta come guasto messo.**
- Prova: ho stampato i due posti prima dello scambio. In 3 casi di `swapped` su 6 le parole sono identiche: `t0/d_data` alle domande 25 e 60, `u_mem/b0/words` alla 4. Non cambia niente, ma esce `FAULT struck 1` e la riga dice UNCOVERED. `compare.py` sulle operazioni: SAME in tutti e tre.
- Quindi il commento di `link_faults.sh:6` («the operations of the run are then different, and check.sh sees it») lì non è provato. Negli altri 3 lo scambio è vero e le operazioni sono DIFFER. Nessun falso SEEN.
- Correzione: scegliere due posti diversi, oppure contare `struck` solo se le parole cambiano (vale anche per `double`).

**3. BASSO. `table4.py:20` e `table4.sh`: 3,4 è arrotondato in su, e nelle righe a 9,27 kHz 2,8 e 3,4 non sono «le stime di oggi».**
- Il foglio dice 2,71-2,83 e 3,22-**3,37**. Prova su `fake.csv`, 22 agenti, 19,96 kHz, (d): con 3,4 `2.72-4.00: open`; con 3,37 `2.70-3.97: no`. Sulle misure vere fatte finora (una ripetizione) nessun esito cambia.
- Le stime sono contro 19,96. Lo stesso motore contro 9,27 farebbe 2,8 × 19,96 / 9,27 = 6,0 volte: la riga «9.27 kHz, engine 2.8x: no» parla di un motore da 26 kHz, non di quello stimato (56).
- Correzione: usare 3,37 (o anche 3,22) e scrivere che a 9,27 sono solo rapporti di prova.

## Rilievi del giro prima
**gstack (06)**
- 1 ALTO, `frozen`: **sì**. Nell'uscita vera: `SEEN, exit 137, engine 4`. Rifatto con tempi corti: finisce da solo, nessun processo rimasto.
- 2 MEDIO, `quit`: **sì**. Programmi finti: 90 operazioni contro 100 → BAD, uscita 1; zero operazioni → BAD; uguali → OK.
- 3 MEDIO, `flip`: **sì**. Differenza al ciclo 96 → BAD; altro registro al 4000 → BAD; corsa vera: stesso registro, ciclo 4000.
- 4 BASSO, `nobody came`: **sì**. `killed` a 0,02 s → NOT SEEN, uscita 1; a 3 s → SEEN.
- 5 BASSO, `early_reads`: **sì**. File sbagliato → uscita 1; giusto → 153 letture, uscita 0; `bad1` → uscita 1.
- 6 BASSO, `taps_test`: **sì**. Con 0 e 1 prove → `NOT ENOUGH TRIALS`, uscita 1.

**Esterno (07)**
- MEDIO 1, scambio fra core: **sì**, con la strada «provare e scrivere scoperto». Uscita vera: 8 righe, 2 viste e 6 scoperte. `crossed d_head` alla domanda 4: le operazioni sono DIFFER, quindi `check.sh` lo vede.
- MEDIO 2, `--twin`: **in parte**. Costanti diverse da zero: 2 guasti su 2 visti. Restano gli zeri (rilievo 1). Nessun altro stato scoperto: 0 registri senza nome e 0 riporti passano da un ciclo all'altro.
- BASSO 1, `flip`: **sì**. `--flip` senza `--shadow` → uscita 2.
- BASSO 2, viaggio per `ack`: **sì**, uno in più per fermata nei due conti.

## Il conto
- 19,96 kHz è il riferimento scritto nel foglio della misura (la mediana più alta).
- `compare4.sh`: uguali su `fake.csv` (rapporti 1 e 1,3: 24 casi, 4 limiti), su 4 tabelle a caso (60 casi, 10 limiti ciascuna, una con «never 4x») e sulle misure vere fatte finora (48 casi, 8 limiti).
- Dice no quando deve: tolto il viaggio in più da `table4.sh` → uscita 1; rimesso 19,9 → uscita 1.

## Limiti
- Corse corte sul 3x3, 1 thread (le più lunghe 40.000 cicli). `link_faults.sh` intero letto dall'uscita vera, non rilanciato. `other_checks.sh` con programmi finti; `flip` e `twin` anche con quelli veri, corti. `measure.sh` era in corso: non toccato. 5x5 non eseguito, solo contati i registri.
- Il piano (riga 65) dice ancora che tutti i guasti devono dare `[LINK]`: va allineato ai casi scoperti.
- Skill: diff letto tutto, `cross-cutting.md` a mano, nessun altro lettore (per incarico). Avvio e registro non lanciati. Gate edits: nessuna prova allentata senza motivo; UNCOVERED per `crossed` è motivato e contato.
