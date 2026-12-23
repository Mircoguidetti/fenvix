# gstack `review` completa di O8, giro 3 (23/12/2026)

Bersaglio: `docs/rtl-fpga/o8-memorie/` e `lab/rtl-fpga/o8-memorie/` al commit 1dee1a2e (`git diff 22c34241 HEAD`; correzioni `4bfede04..e1256e06`).
Scritto solo questo file.

## Come è stata eseguita la skill
- **Letto ed eseguito:** SKILL.md, preambolo, `plan-completion`, `full-workflow`, `review-army`, `edge-case-audit`, `shared-code-reuse`,
  `checklist`, `gate-integrity`; `gstack-skill-start`, `gstack-gate-diff` (8 righe di questi file, lette tutte: `# noqa` e un `except` che stampa e
  fa uscire con errore, 0 rilievi), `gstack-banned-terms` (nessuna lista), `gstack-learnings-search` (0).
- **`--all-specialists`:** `gstack-review-precision` ne sceglie 10. Non ho lo strumento per lanciare agenti: li ho fatti **io, uno per uno**, con
  la loro checklist, quindi non sono indipendenti fra loro. Testing: B6; maintainability: B2, B7; cross-cutting e casi limite: B1, B3, B4, B5 e la nota; security,
  performance, simplification: 0; api-contract, data-migration, design, state-machines: niente da guardare in questo diff.
- **Piano (`PIANO-O8.md`):** punti 1-7 fatti; lr10 è in più ed è dichiarato. Scope Check: CLEAN.
- **Saltato o non disponibile:** Codex (non installato); revisore esterno (ce n'è uno separato, non lanciato come chiesto); PR, bot e versione (non c'è una PR);
  passo 5, correzioni (sola lettura); registro di gstack; aggiornamento di gstack; ricerca web (nessuna dipendenza nuova).
- **Deciso da Claude, da rivedere:** continuare senza domande; i voti; nessun MEDIO, perché nessun rilievo cambia un core per FPGA, la scelta di N o la raccomandazione.

## Verdetto: PULITO. 0 CRITICO, 0 ALTO, 0 MEDIO, 7 BASSO

## Confermati (rifatti da me)
- **`esegui.sh` rifà tutte le corse:** espanse le sue righe e confrontate con i JSON: 210 attese, 210 presenti, stessi nomi, 0 doppie (B2 sul numero 209).
- **Corse rifatte:** lr10 senza stato morto `5:331:4:1` = 2.570 e Gemmini `80:4:1` = 3.963: JSON uguali tranne secondi e memoria usata (il JSON di Gemmini oggi
  ha in più `xsend_max` e `core_usati`, aggiunti dopo), posto di ogni memoria uguale. `minimo.py` rifatto: stesso file, byte per byte.
- **Conti:** `conti.py` e `conti.sh` ridanno i due file byte per byte; `confronta.sh`: 187 righe e 32 tetti. Quattro guasti messi apposta in
  `conti-awk.txt` (una velocità, un massimo, un costo, un tetto): presi 4 su 4.
- **`macchina()`:** la FPGA più lenta nei tre modi (seme 1, mediana, migliore) è giusta; le 16 righe di `noti-lr10.tsv` sono quelle di
  `compila-10x10-senza-morti-k266/k320.txt`; la divisione usata qui è la stessa di `lr10-fnxir` (cambiano solo tempi e memoria).
- **`minimo.py`:** stessa strada del compilatore (`bilancia`, poi `LUT.fondi`, poi `cammino`), senza le `SET`.
- **Rilievi del giro 2:** A1, M1-M6 e B1-B6 di `03`, ALTO 1-2, MEDIO 1-2 e BASSO 1-5 di `04` corretti davvero. Resta in parte B7 di `03` (qui B6) e una frase di
  MEDIO 3 di `04` (qui B5). La durata aggiunta per B6 di `03` è un'ora futura (qui B7).
- **Numeri del documento:** tabelle dei §1, §2, §3 e §4, "In breve" e §5 ricontrollati contro `conti.txt`, `usati.tsv` e i JSON: giusti, tranne i punti sotto.
- **Conclusioni:** "331 core va come 420 o meglio" vale nei tre modi (VCPL 2.570 / 2.570 / 2.568 contro 2.710 / 2.676 / 2.584); N 4 non dà mai meno core di N 2 o N 8 nelle 6 righe del §3;
  la raccomandazione (N 4, non spendere giorni per 420 core) discende dai dati.

## Da correggere (tutti BASSO)
- **B1. "1,16" è arrotondato due volte: è 1,15.** 331 core, t_x 2,74 µs: (3.074 + 685) / (2.570 + 685) = 3.759 / 3.255 = **1,1548**; `conti.txt` scrive 1.155.
  Correzione: "1,09-1,15" in "In breve" 2 e "**1,11-1,15**" nella tabella di lr10 intero, riga 331.
- **B2. Le compilazioni sono 210, non 209.** `ls risultati/*/*.json`: 69 + 46 + 34 + **61**. Correzione: "210 compilazioni" in cima; "lr10 vero (95 corse)" in Durata;
  "aggiunte 61 corse" nel §7, riga 2.
- **B3. La FPGA 5 non è "quella che riceve più parole dalle altre".** `divisione-10x10-senza-morti-s1.txt`, somma delle colonne `coppie_da_*`: la FPGA 2 ne riceve **938**, la 5 ne riceve
  928, la 6 solo 240. E la FPGA 2 è la **più veloce** (2.188 a 420 core): ricevere tante parole non spiega la lentezza. La 5 è quella che ne **manda** di più (965) e
  che ha la fila più lunga (99). (I 2.112 byte di `RISULTATI-LR10.md` sono in pacchetti arrotondati, non parole.)
  Correzione (§2): "a 420 core è la 5 (o, con il seme 1, quasi uguale la 6); la 5 ha la fila più lunga (99) e manda più parole di tutte (965). Il motivo non è stato misurato."
- **B4. "Da circa 390 core" e "1.161 a 420" contano il programma prima della divisione.** Nel programma finito ci sono anche `SEND` e copie: nelle FPGA 0, 1, 3, 4 e 7 a 420 core
  `istruzioni` / k = **1.287-1.289** per core, ancora sopra i 1.260 della fila; l'incrocio è a circa **425-430**. (FPGA 5 a 331 core, contata da me: 411.061 parole,
  5.988 `NOP`, contro 360.539.) La conclusione non cambia, perché a 420 i due sono quasi pari. Correzione: "da circa 390 core (430 contando `SEND` e copie del
  programma finito, 1.289 per core a 420)" nel §2, e "da circa 390-430 core" in "In breve" 3.
- **B5. Il §3 non conta le 88 BRAM della macchina v4.** `PROGETTO-core-v4.md` punto 5: 88 BRAM36 una volta per FPGA. Riga 3c: (1.680 − 88) / 5 = **318**, (2.016 − 88) / 5 = **385**, non
  336 / 403, cioè un po' sotto i 331 / 398 raccomandati; riga 3b: 353 / 428, non 373 / 448. Il v4 com'è progettato ha proprio la coda in BRAM. Con la cassetta in BRAM e la coda nelle LUT 331 / 398 regge.
  Correzione: sotto la tabella "Le righe 3b e 3c non contano le 88 BRAM comuni della macchina v4: con quelle 353 / 428 e 318 / 385. Per avere 331 / 398 con il v4 la coda `XSEND` va nelle LUT".
- **B6. L'elenco di quello che non è rifatto in due modi non è completo.** `conti-awk.txt` non ha i registri di lr10 (riga "lr10 intero, FPGA 4" del §4: 618 / 612 / 632, 78 / 85 / 123); il margine del §2
  (2,9-3,2 e 2,7-3,1) non esce da nessun programma (`grep 35.96` in `o8-memorie`: niente). Rifatti da me, i margini tornano: 2,88-3,23 a 331, 2,73-3,10 a 420 (seme 1 e mediana), 2,41-2,70 a 266.
  Correzione: aggiungere il margine a `macchina()` e a `conti.sh`, e nel §5 scrivere fra le cose non rifatte "i registri di lr10".
- **B7. "Vera circa 7 h" non è ancora successo.** Dalle 19:28 ora italiana al commit e1256e06 (00:15 UTC, 01:15 in Italia) sono **5 h 47 min**. Correzione: scrivere l'ora vera quando si chiude il
  giro 3, per esempio "5 h 47 min fino alle correzioni del giro 2, più il giro 3".

**Nota senza voto (oggi non succede):** `macchina()` si ferma con `KeyError: 'vcpl'` se un JSON di `lr10sm` contiene `errore` (provato con un file finto), mentre `leggi()` e `lr10()` scrivono "NON STA".
Fra i 61 file nessuno ha errori. Se si aggiungono corse: saltare e stampare anche lì i JSON con `errore`.

## Aperti (nessun voto)
- Quanto del VCPL viene dalla fila e quanto dai viaggi fra core: il documento lo dichiara STIMATO; lo chiude la corsia provata su lr10 (§6).
- Core per FPGA veri: solo Vivado.
- Non rifatti da me: il modello C++ (rifatto al giro 2 per Gemmini, letto per il 64 core), `prove.py`, le corse del 64 core, `esegui.sh` da zero (converte e divide lr10: ore e oltre 8 GB).

Pre-Landing Review: 7 issues (0 critical, 7 informational). Gate edits: 8 lette, 0 rilievi.

**PULITO** (CRITICO 0, ALTO 0, MEDIO 0, BASSO 7)
