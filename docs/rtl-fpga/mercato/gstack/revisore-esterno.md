# Revisore esterno (un'istanza nuova di Claude a ogni giro, solo file e domanda)

Codex non è installato. A ogni giro: un'istanza nuova riceve solo i file e la domanda, non le mie conclusioni; riporta
solo errori seri e provati, con voto. Le skill gstack (`plan-ceo-review`, `review` full con tutti gli specialisti)
girano in istanze a parte e scrivono i file 01-04 (e seguenti) di questa cartella.

## Giro 1 (18/12/2026)

Esito: **NON PULITO** (0 CRITICO, 2 ALTO, 2 MEDIO, 4 BASSO).
- A1 ALTO: S (contro Verilator multithread di lr10) e q (commerciale contro Verilator a 1 o 8 thread) non erano sulla
  stessa base. Corretto: G = 20,6 da Parendi tab. 3, sensibilità con G 2,296 di GEM.
- A2 ALTO: il piano fa girare il banco UVM del cliente su Verilator così com'è, e la prova dice che OpenTitan non
  compila. Corretto in §5, §7 e N2.
- M1 "le uniche 19" → "almeno 19, fra le 124 con fonte"; M2 incasso 0,85 → 0,85-2,5 M$.
- B1 61 → 67 righe del 17/12; B2 MPS esclusa scritto; B3 citazione GEM esatta; B4 superato dalla correzione A1.

Skill gstack del giro 1: `plan-ceo-review` NON PULITO (0/1/4/4, `01-plan-ceo-review.md`); `review` PULITO (0/0/3/6,
`02-review.md`). Tutti i rilievi corretti.

## Giro 2 (18/12/2026)

Esito: **NON PULITO** (0 CRITICO, 1 ALTO, 1 MEDIO, 1 BASSO). Ha rifatto tutti i conti (12 uscite identiche) e la prova
UVM su una copia (stessi errori 29, 26, 3, 33); fonti lette a campione: corrispondono.
- R1 ALTO: il documento presentava come "strada nuova" il guscio nel simulatore a pagamento, che è già il Piano B (UVM)
  di `PIANO-v4.md` riga 498. Verificato (`sed -n 495,505p`): vero. Corretto: In breve 3-4, §5, §6, N2, §7 e
  `uvm/RISULTATI-UVM.md` citano il Piano B; la decisione per Mirco diventa "anticipare il Piano B".
- R2 MEDIO: S_c = S × G / q1 moltiplicava per G anche il banco UVM. Corretto: `costo.py` e `costo.awk` usano il
  modello di STIMA.md con il banco a tempo fisso (S_c GEM media 5,22-11,46 invece di 9,01-13,52); sensibilità con il
  banco veloce come il chip scritta.
- R3 BASSO: "i riferimenti pubblici stanno sotto L*" era falso a prezzo 0. Corretto: limitato al prezzo medio.

Skill gstack del giro 2: `plan-ceo-review` NON PULITO (0/1/1/4, `03-plan-ceo-review-giro2.md`: stessi R1 e R2, più §4
al posto di §5 per il calendario, "S misurata", resto di R8 in `fonti/velocita-fonti.txt`); `review` PULITO (0/0/2/4,
`04-review-giro2.md`: R2 e R3 come sopra, nuovi fra le 94 solo 3 fabless e 1 sponsor, indirizzo del forum Altair,
45,6% non stampato da un programma, `prove.py` diceva 92 aziende, origine di `obj_ex.txt` e `diag1_req.txt`). Tutti
corretti.

## Giro 3 (18/12/2026)

Esito: **PULITO** (0 CRITICO, 0 ALTO, 2 MEDIO, 0 BASSO). Ha rifatto tutti i conti (uscite identiche), la prova UVM e
letto a campione 12 fonti: corrispondono.
- MEDIO 1: "a nostro favore se il chip scala come lr10" vale solo con q1 vicino alla media di GEM; sui design grandi
  (OpenPiton8, q1 12,05) S_c 1,90-3,36. Corretto: q1 di OpenPiton8 calcolato da `velocita.py`/`.awk` e aggiunto a
  `costo.py`/`.awk`, In breve 3, §6 e N3 riscritti con le due condizioni.
- MEDIO 2: la riga "cosa vendiamo e a chi" allargava in silenzio quella di `PIANO-v4.md` §2. Corretto: scostamento
  dichiarato, con il conto sulla riga del piano (7 aziende, 4 fuori dalla Cina).

Skill gstack del giro 3: `plan-ceo-review` PULITO (0/0/2/2, `05-plan-ceo-review-giro3.md`): S_c solo al traguardo →
aggiunto il motore della stima di fase 2; la "prova a 0 € subito" del guscio non poteva vedere costrutti propri di
Verilator e il guscio non esiste ancora → sostituita con il controllo con slang dopo G0, misurato su un esempio
(`lab/rtl-fpga/mercato/guscio-slang/`); licenza accesa nel Piano B → modello corretto; "82 aziende restano fuori"
generalizzava da un banco → riscritto. `review` PULITO (0/0/1/3, `06-review-giro3.md`): licenza nel Piano B (come
sopra); "i meno favorevoli" → corretto; prototipi FPGA contati per difetto → regola HAPS/Protium in `prove.py` e
Mobileye corretta (27/116, gruppi invariati); avvisi di `obj_ex.txt` → corretto.

## Giro 4 (18/12/2026)

Esito: **PULITO** (0 CRITICO, 0 ALTO, 1 MEDIO, 4 BASSO). Conti rifatti (uscite identiche), prova UVM rifatta, slang
rifatto, fonti a campione corrispondono.
- MEDIO: "con la riga del piano restano 7 aziende, 4 fuori dalla Cina" era falso: la riga dice "startup". Corretto: da
  1 a 3, tutte fuori dalla Cina (Fractile; più Morphing Machines e Morse Micro), anche in In breve 4 e §7.
- BASSO: fine della fase 6 citata dal §4 non aggiornato → scritto lo spostamento di 3-5,5 giorni (§11 del piano).
- BASSO: terzo riferimento di licenza (Vendr, 28.000 $/anno per tutti i prodotti) → aggiunto con il limite che porta.
- BASSO: slang dà `$c` come avviso, non errore → `prova.py` conta l'avviso ed esce con 1.
- BASSO: Cadence e Synopsys in D1 → scritto, con l'effetto (48,4% → 47,9%).

Skill gstack del giro 4: `plan-ceo-review` PULITO (0/0/2/2, `07-plan-ceo-review-giro4.md`): stessa riga del piano;
`prova.py` di slang stampava "errori 0" e tagliava → riscritto, con il caso `misto.sv` che deve fallire; OpenPiton8
con il G che GEM misura su quel design (3,37) dà S_c 0,90-0,91 → aggiunto da programma; "solo se due condizioni"
contraddetto dalle righe di ESSENT/Snyder → limitato ai numeri di GEM. `review` PULITO (0/0/0/2,
`08-review-giro4.md`): regola FPGA ancora incoerente ("FPGA prototyping" senza HAPS) → la regola conta anche "FPGA"
(34/116, gruppi invariati); avviso di slang → come sopra.

## Giro 5 (18/12/2026)

Esito: **PULITO** (0 CRITICO, 0 ALTO, 0 MEDIO, 2 BASSO). Conti, prova UVM e slang rifatti (identici); fonti a campione
confermate.
- BASSO: la data della fase 6 contava solo le aggiunte del 18/12 → aggiunte quelle del 17/12 (fino a 2,25-4,1 giorni).
- BASSO: §10 non allineato (file 09-10, riga del giro 5) → completato.
- Nota accolta: i 3 errori `automatic` non sono standard (slang) → scritto in §5 e in `RISULTATI-UVM.md`, con prova in
  `lab/rtl-fpga/mercato/guscio-slang/automatic_prototipo.sv`.

Skill gstack del giro 5: `plan-ceo-review` PULITO (0/0/0/5, `09-plan-ceo-review-giro5.md`): Tachyum sulla riga del
piano → da 1 a 4; data della fase 6 → come sopra; 47,9% e Vendr fatti a mano → stampati da `piccoli.py`/`.awk` (con
S ≥ 2,203); registri locali di gstack → scritto in §10; orari di §11 scritti prima della fine → riscritti. `review`
PULITO (0/0/0/3, `10-review-giro5.md`): conti a mano → come sopra; orari → come sopra; `prova.py` senza file usciva
con 0 → ora esce con 2.

## Rilettura delle correzioni del giro 5 (18/12/2026)

Istanza nuova, solo file e domanda. Esito: **PULITO** (0 CRITICO, 0 ALTO, 0 MEDIO, 2 BASSO). Verificati: date della
fase 6 contro il piano, 1-4 aziende con Tachyum, `piccoli.py`/`.awk` (uscite identiche), `prova.py` di slang (uscita 2
senza file, 1 sui tre esempi), frase sugli errori `automatic`, tabella di §10, nessun segreto.
- BASSO: l'ora di fine era scritta come misurata prima del commit → scritta l'ora vera di `date -u` prima del commit.
- BASSO: nella riga di riferimento giorni del piano e giorni di lavoro mescolati → separati, con le 18-33 ore e i
  9-17 giorni al ritmo della fase 2.
- Nota: su `automatic_prototipo.sv` slang dà l'`automatic` come avviso; gli errori di quel file vengono da altri difetti
  dell'esempio. Il documento cita solo l'avviso: non cambiato.
- Seconda rilettura (istanza nuova, solo quelle due frasi): **PULITO**, 1 BASSO ("fino a" mancante davanti a
  2,25-4,1 giorni, come nel piano) → aggiunto. Conti dell'ora (147 minuti) e delle unità confermati.
