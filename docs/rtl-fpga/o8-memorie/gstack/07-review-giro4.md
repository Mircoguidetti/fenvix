# gstack `review` completa di O8, giro 4 (23/12/2026)

Bersaglio: `docs/rtl-fpga/o8-memorie/` e `lab/rtl-fpga/o8-memorie/` al commit 64865fb2 (`git diff 1dee1a2e HEAD`: 15 file, +474 −19). Scritto solo questo file.

## Come è stata eseguita la skill
- **Letto ed eseguito:** SKILL.md, preambolo, `plan-completion`, `full-workflow`, `review-army`, `edge-case-audit`, `shared-code-reuse`, `checklist`,
  `gate-integrity`; `gstack-skill-start`, `gstack-gate-diff` (0 righe da leggere), `gstack-banned-terms` (nessuna lista), `gstack-learnings-search` (0).
- **`--all-specialists`:** `gstack-review-precision` ne sceglie 10. Non ho lo strumento per lanciare agenti: li ho fatti **io, uno per uno, con la loro
  checklist**, quindi non sono indipendenti fra loro. Testing e cross-cutting (casi limite): B1; maintainability: B2, B4; lettura principale: B3; security, performance,
  simplification: 0; api-contract, data-migration, design, state-machines: niente da guardare in questo diff.
- **Piano:** le correzioni di `05` e `06` sono tutte nel diff, più 7 corse dichiarate. Scope Check: CLEAN.
- **Saltato o non disponibile:** Codex (non installato); revisore esterno (separato, non lanciato come chiesto); PR, bot, versione (nessuna PR); passo 5, correzioni
  (sola lettura); registro e aggiornamento di gstack; classi di approvazione (il programma vuole un ramo remoto come base); ricerca web (nessuna dipendenza nuova).
- **Deciso da Claude, da rivedere:** continuare senza domande; i voti; nessun MEDIO, perché nessun rilievo cambia un numero, un tetto di core o la raccomandazione.

## Verdetto: PULITO. 0 CRITICO, 0 ALTO, 0 MEDIO, 4 BASSO

## Confermati (rifatti da me)
- **`esegui.sh` rifà tutte le 217 corse:** righe 30-59 espanse con un `PY` finto: 217 configurazioni, 0 doppie (69 Gemmini, 46 del 64 core, 34 + 68 di lr10), stessi
  nomi dei 217 JSON, nessuno in più o in meno. `bash -n` passa. Non l'ho eseguito da zero (ore, oltre 8 GB).
- **Corsa rifatta:** `6:331:0:1` = 2.568, JSON uguale tranne secondi e memoria usata. Gli altri 6 nuovi sono uguali a quelli del revisore esterno (`/tmp/revD3`).
- **Conti:** `conti.py` e `conti.sh` ridanno i due file byte per byte; `confronta.sh`: 203 righe e 32 tetti. Un margine e una velocità cambiati apposta: presi 2 su 2.
- **Rilievi di `05`:** B1 (1,1548 → 1,15, tre posti), B2 (217, 102, 61), B3 (la 5 manda 965 parole, la 2 846), B4 (541.484 / 1.260 = 430; 1.289 per core), B5 (1.592 / 4,5 = 353,
  1.928 / 4,5 = 428, 1.592 / 5 = 318, 1.928 / 5 = 385), B6 (margini nei due programmi, registri di lr10 nel §5): corretti. B7 aspetta la durata. La nota sui JSON con `errore` è corretta a metà (B1 qui sotto).
- **Rilievi di `06`:** M1 corretto nei quattro punti: `W` è 16.384 in tutte le 31 corse di lr10 senza O8 (al più 16.384 parole per core) e 32.768 in Gemmini e nel 64 core; con 1 + 1 URAM
  il tetto è min(400, 420, 622, 331) = 331, e 398. Riga "331, 1 URAM": 2.570 / 2.602 / 2.570, velocità 1,140-1,196, 1,110-1,155, 1,086-1,121: giuste. B1 corretto.
- **Sei semi della FPGA 5:** dai JSON, mediane 2.606, 2.680,5 e 2.630: giuste.
- **Coerenza del documento:** "In breve", §1, §2, §3, §4, §5, §6 e conteggi riletti contro `conti.txt`, `minimo-lr10sm.txt` e i JSON: nessun numero in contrasto. Margini 2,9-3,2, 2,7-3,1 e 2,4-2,7 = righe
  `margine seme1`. Le 7 corse nuove danno il costo di O8 a 331 core su tutte le FPGA: da −0,5% a +0,7% con il seme 1, dentro quello che dice "In breve" 1.

## Da correggere (tutti BASSO)
- **B1. Un JSON di lr10 senza stato morto con `errore` ferma ancora `conti.py`, e `conti.sh` dà un margine sbagliato senza dirlo.** Oggi non succede (0 `errore` su 68). Prova, in una copia: `p0-k331-N4-s1.json`
  con `errore` → `conti.py` r. 117 `TypeError: '>' not supported between instances of 'int' and 'NoneType'`; `conti.sh` esce con 0 e scrive `margine seme1 331 4 3.23 2.88` su 7 FPGA.
  Con `p5-k331-N4-s1` si ferma già alla r. 112. E la r. 89 salta il JSON senza stampare "NON STA", come fanno invece `leggi()` e `lr10()`. Correzione, provata (senza errori i due file restano identici; con
  l'errore i due programmi vanno d'accordo):
  - `conti.py`, prima della r. 89: `for x in d:` / `if 'errore' in x:` / `print(f"# NON STA: lr10 senza stato morto {x['nome']}: {x['errore']}")`;
  - r. 111: `if [len(y) for y in x] == [8, 8] and None not in x[0] + x[1]:`;
  - r. 117: `x = [scegli(v.get((k, N, p), {1: None})) for p in range(8)]`, poi `if None in x: continue`, poi `b = max(x)`;
  - `conti.sh` r. 78-80: `A = B = na = nb = 0`; nel ciclo, dopo `x = …;`, `na += (x in uno); nb += (x in best);`; la `printf` divisa in due, `if (na == 8)` per `seme1` e `if (nb == 8)` per `migliore`.
- **B2. Le 9 corse dei semi 4-6 non sono nel repo.** Il §2 ne usa le mediane (2.606, 2.680, 2.630), ma `ls risultati/lr10sm/*-s[456].json` non trova niente ed `esegui.sh` non le fa, mentre in cima c'è
  "`esegui.sh` rifà tutto". Correzione nel §2, dopo "2.630 a 420 (N 4)": "(valori in `gstack/06-esterno-giro3.md`; non sono in `risultati/` né in `esegui.sh`)". Non copiarle in `lr10sm/`: `conti.py` usa tutti i semi che
  trova e le mediane delle tabelle cambierebbero.
- **B3. "Altri semi (2 e 3) solo sulle FPGA 5 e 6 … a 266, 331, 400 (la 5) e 420" non vale per la riga nuova.** A 331 senza O8 i semi 2 e 3 ci sono solo per la FPGA 5 (`ls p6-k331-N0-*` → solo `s1`), quindi la
  mediana 2.602 e il migliore 2.570 cambiano seme solo lì. Correzione: "a 266, 331 (senza O8 solo la 5), 400 (la 5) e 420 core".
- **B4. Due commenti dicono ancora che senza O8 è tutto già misurato altrove.** `esegui.sh` r. 51 e `conti.py` r. 83-84: vale per 266 e 320 core, ma a 331 lo misura la riga aggiunta qui (r. 59).
  Correzione: "senza O8 a 266 e 320 core è già misurato lì (noti-lr10.tsv)" in tutti e due.

## Aperti (nessun voto, già dichiarati nel documento)
- Core per FPGA veri (Vivado); quanto del VCPL viene dalla fila e quanto dai viaggi (lo chiude la corsia su lr10); programmi di lr10 intero mai eseguiti.
- Non rifatti da me in questo giro: modello C++, `prove.py`, `minimo.py`, corse di Gemmini e del 64 core (file non cambiati dal giro 3).

Pre-Landing Review: 4 issues (0 critical, 4 informational). Gate edits: none detected (0 listed, 0 read).

**PULITO** (CRITICO 0, ALTO 0, MEDIO 0, BASSO 4)
