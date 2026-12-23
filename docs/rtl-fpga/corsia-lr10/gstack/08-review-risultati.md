# 08 — `review` completa (`--all-specialists`), giro 5, sui risultati (23/12/2026)

**Come è stata eseguita:** letti `SKILL.md`, `checklist.md` e, solo in parte (titoli e regole principali, per il tempo massimo di 15 minuti), Review Army, edge-case e liste degli specialisti. Non si possono lanciare agenti: **gli specialisti li ho fatti io in fila**
(prove, manutenzione, sicurezza, prestazioni, contratti, semplificazione, incrociato, edge-case); grafica, migrazioni e macchine a stati non si applicano. Base e9cbbb31 più i file non in commit. Non fatti: aggiornamento, telemetria, registro di gstack, Codex (non installato);
il revisore esterno è a parte. Gate: 2 righe `noqa` in elenco, già lette al giro 4. Prove in `/tmp/rev8`.

## Confermati (MISURATO oggi)
1. **I numeri tornano con i JSON.** Tabella di §1: 12 righe su 12 uguali ai 96 JSON; i 96 `.cal` in `/tmp/cl/bin` hanno lo stesso VCPL e lo stesso numero di nodi. `conti.py` e `conti.sh` rifatti: uguali ai file salvati, byte per byte, e fra loro. §2, margini, registri, LUT, "19 su 24", "1 su 24", 965.142 nodi, 2.194 → 2.197: giusti.
2. **La regola di `PIANO.md` è applicata bene.** Domanda 1: 1,123 / 1,213 / 1,122, mediana 1,123. Domanda 2: 1,100 / 1,095 / 1,104, mediana 1,100. Tutte e due sopra il 5% con tre semi su tre sopra 1: **serve** e **servono**. I semi 4-6 non occorrono.
3. **Il confronto della risposta 1 regge.** Senza corsia il `limite` dipende solo dalla divisione: 1,074-1,086 è davvero il caso peggiore per quelle tre divisioni.
4. **Ricontrollo rifatto su 4 calendari** (FPGA 6 a 315 seme 3, FPGA 0 a 420 seme 2, FPGA 5 a 420 seme 1, FPGA 5 a 331 seme 2 senza corsia): 0 errori, VCPL uguali ai JSON. Il binario in uso è uguale al sorgente (ricompilato, `cmp`).
5. **Le 7 correzioni del giro 4 ci sono tutte.** La 4 è provata: `--guasti` su `p5-k420-N4-s1.cal`, che prima si rompeva, prende 15 guasti su 15.
6. **Stessa ricerca ovunque:** nei 48 JSON con la corsia C 16, 3 giri, pazienza 40, Lf 4, 8 posti; al più 178 passi su 400. Partenza uguale a O8 in tutte le 36 corse che c'erano già.
7. **Interprete dei comandi:** `banchi512.sh` provato con programmi finti: con percorsi assoluti lancia le 8 FPGA con le opzioni di `tutte.py` più `--registri 512`; se una ricerca fallisce esce con 123 e non scrive risultati. `esegui.sh`: sintassi, `pipefail` con `tee` e scelta del calendario del passo 3 letti, giusti; non rieseguito.
8. **Fonti:** 2.570, 0,96-1,05, 3.273, 2.468 e −28% (O8), 26.716 LUT e Lf 4 a 250 MHz (registri), t_x e 35,96 µs (LR10) sono come citati. Etichette MISURATO / STIMATO / NON verificato giuste, salvo i punti sotto. Nessun segreto nei file.

## Da correggere
1. **MEDIO (10/10) — `RISULTATI.md` §3: "Con la corsia la fila va quasi tutta a 4 cicli per istruzione" è falso.** La fila è definita una riga sopra: 90-99 istruzioni da 14 cicli.
   *Prova* (`/tmp/rev8/fila2.py`, dai calendari finali a 315 core, seme 1): nelle FPGA 0, 1, 2, 3, 4, 6 e 7 **nessuna** istruzione delle file da 90 è nella corsia: restano 90 × 14 = 1.260 cicli. Lo stesso nella FPGA 6 a 420 core. Solo nella FPGA 5 ci va (fino a 88 su 99), ma ne resta un'altra da 94 × 14 = 1.316 cicli.
   Quello che si accorcia è la **catena critica**, cioè quella che finisce per ultima. FPGA 6: a 331 senza corsia 56 istruzioni in core normali (784 cicli); a 315 con la corsia 35 nella corsia (140 cicli) e 10 fuori (140); a 420, 57 nella corsia (228) e 1 fuori.
   Neanche "quello che resta è lavoro da dividere" basta: a 420 core, FPGA 6, negli ultimi tre decimi del calendario lavora il 21%, 15% e 6% dei core. La coda c'è ancora. E in O8 la fila era "il motivo più probabile", non una cosa misurata.
   *Correzione*, i primi due punti di §3 diventano:
   > - **Senza corsia** la coda del calendario tiene fermo il VCPL: poche istruzioni si aspettano una con l'altra e quasi tutti i core sono fermi (FPGA 5, 331 core: negli ultimi quattro decimi lavora l'8%, 4%, 1% e 0% dei core). Core in più non la accorciano.
   > - **Con la corsia** si accorcia la catena che finisce per ultima: nella FPGA 6 prima ha 56 istruzioni da 14 cicli, dopo ne ha 35 da 4 cicli e 10 da 14. La fila più lunga (90 istruzioni, 1.260 cicli) resta quasi sempre nei core normali: non è lei che comanda. Il lavoro per core pesa di più: FPGA 6, seme 1, il core più carico passa da 1.915 a 1.404 nodi e il VCPL da 2.194 a 1.933. A 420 core una coda c'è ancora.
2. **MEDIO (10/10) — `RISULTATI.md` §2 e §3: con la corsia il `limite` non vale "qualunque sia il calendario".** `limite()` in `corsia.cpp` r. 363 si calcola sull'insieme di istruzioni messo nella corsia: un altro insieme, sulla stessa divisione, ha un altro limite.
   *Prova:* stessa divisione `p5-k315-N4-s1`: in `prove.txt` limite **1.725**, nel risultato finale VCPL **1.578**, cioè sotto quel "limite". E FPGA 0, seme 1: limite 2.099 nel JSON, 2.059 in `banchi512-s1.jsonl` (il numero di registri non entra nel conto).
   Quindi 1,061-1,068 non è il caso peggiore della risposta 2. Prendendo per ogni FPGA del seme 1 il limite più basso già visto, la macchina a 315 ha 2.059 e il guadagno dei 420 è **1,048** (1,036 con t_x 6,38), sotto il 5%. La regola usa i VCPL trovati, quindi il verdetto non cambia. La risposta 1 non è toccata.
   *Correzione:* definizione: "Il `limite` è il VCPL sotto il quale non si scende con quella divisione **e, con la corsia, con quell'insieme di istruzioni nella corsia**: un insieme diverso può andare più in basso."
   Risposta 2: "se i 315 core arrivassero al limite dell'insieme trovato (2.099-2.111) e i 420 restassero come sono, 1,061-1,068; con il limite più basso visto nel seme 1 (2.059) 1,048. **Non è una garanzia:** una ricerca migliore solo a 315 core potrebbe portare il guadagno sotto il 5%."
   §3, "Quanto manca al meglio": "sta dallo 0,1% all'8,6% sopra il limite del suo insieme; con un altro insieme può scendere di più". Nei titoli di `conti.py` r. 55 aggiungere "(limite dell'insieme trovato)".
3. **BASSO (10/10) — "In breve" 1: 1,12 / 1,09 / 1,16 non sono i numeri di 2.570 → 2.200.** *Prova:* `conti.txt`, `da2570 315 2200 1.168 1.128 1.097`. Quelli scritti sono la mediana contro il 331 con la priorità corretta. *Correzione:* "In velocità è **1,13 volte** (t_x 2,74; 1,10 con 6,38; 1,17 senza scambio). Contro lo stesso 331 core con la priorità corretta: 1,123, 1,213 e 1,122, mediana **1,12**."
4. **BASSO (9/10) — §4: "Togliere 6 core costa meno di 20 cicli, meno dell'1%" usa la pendenza media fra 315 e 420.** Vicino a 315 la curva è più ripida. *Prova:* con VCPL = a + b / k sugli stessi due punti (2.200 e 1.933) 6 core costano 20,7 cicli; se il VCPL seguisse tutto il lavoro per core, 43. *Correzione:* "costa circa 20-45 cicli, l'1-2% (STIMATO)". Il verdetto regge.
5. **BASSO (10/10) — riga 4: "`esegui.sh` rifà tutto" non è vero.** *Prova:* `grep -c banchi512 esegui.sh` dà 0, e §3 cita quei numeri. *Correzione:* in `esegui.sh`, dopo il passo 2: `bash banchi512.sh "$T/corsia" "$PEZZI" "$T/bin" 1`. Se le corse erano già in `risultati/`, `$T/bin` è vuota: prima serve `$PY prepara.py "$PEZZI" --o "$T/bin" --proc 1 {0..7}:315:4:1`, che salta quelle già fatte.
6. **BASSO (10/10) — `banchi512.sh` r. 5-9: con una cartella relativa si perde tutta la corsa.** *Prova* (programmi finti, `bash banchi512.sh ./finta /pz b 1`): le 8 ricerche girano, il `.jsonl` viene riscritto, poi il ricontrollo non trova i `.div.pkl` (collegamenti rotti) ed esce con 5.
   *Correzione:* prima del `cd`: `CORSIA=$(realpath "$1") PEZZI=$(realpath "$2") B=$(realpath "$3") S=$4`, e togliere la riga 6.

## Aperti (non sono errori provati, non contano)
- `@@REV@@` e `@@FINE@@` in §7 sono ancora da riempire prima del commit.
- La prova con 512 registri è su un seme solo: basta per dire che il seme 1 non migliora, non per gli altri due.
- Quanto può scendere davvero il 315 con un insieme migliore non è misurato: 1,048 è un conto sui limiti, non un calendario trovato.
- Il programma vero e la frequenza con tutto insieme: il documento li dichiara già non verificati.

**PULITO: 0 CRITICO, 0 ALTO, 2 MEDIO, 4 BASSO.**
