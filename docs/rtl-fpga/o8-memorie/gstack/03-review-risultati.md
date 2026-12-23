# gstack `review` completa dei risultati di O8, giro 2 (22/12/2026)

Bersaglio: `git diff 22c34241 -- docs/rtl-fpga/o8-memorie lab/rtl-fpga/o8-memorie` (commit 4bfede04). Nessun file toccato oltre a questo.

## Come è stata eseguita la skill
- **Fatto:** SKILL.md, preambolo, `full-workflow`, `plan-completion`, `review-army`, `edge-case-audit`, `shared-code-reuse`, `checklist`;
  `gstack-skill-start`, `gstack-gate-diff` (7 righe segnalate, 7 lette, 0 rilievi: sono `# noqa` e un `except` che stampa e fa uscire con errore).
- **`--all-specialists`:** `gstack-review-precision` ne sceglie 10. Lo strumento per lanciare agenti non c'è: li ho fatti io, uno per uno,
  con la loro checklist (nessuna indipendenza fra loro). Testing: B4; maintainability: M5, B1, B6; simplification, performance e security: 0;
  api-contract, data-migration, design, state-machines: niente da guardare in questo diff; cross-cutting e casi limite: A1, M1-M4, M6.
- **Non disponibile o saltato:** Codex (non installato) e revisore esterno (ce n'è uno separato); domande (vietate); PR, bot, versione (non c'è
  una PR); aggiornamento di gstack; registro di gstack (la base non è quella del ramo); ricerca web (non serve). I passi 5 (correzioni)
  non si fanno: sola lettura. Le prove al §4.7 sono mie, senza il registro delle prove della skill.

## Verdetto: NON PULITO. 0 CRITICO, 1 ALTO, 6 MEDIO, 7 BASSO

Le misure reggono: il codice misura quello che dice. Il rilievo alto e i medi sono nel testo di RISULTATI-O8.md e in `esegui.sh`, non nei VCPL.

## Corretti da fare

**A1, ALTO. Il documento tace un tetto che i suoi conti danno: con il core v4 non si arriva a 420 / 504, ma a 373 / 448 al più.**
§3 e "In breve" 3 si appoggiano al core v4 ("lo ha già") e dicono 420 / 504 "solo snellendo anche la logica". Il v4 ha una cassetta in più
(`PROGETTO-core-v4.md` punto 4: 2 · Cp parole da 16 bit, Cp 256: mezza BRAM). `conti.txt`, riga "più cassetta v4 da mezza BRAM": BRAM **373 / 448**.
Quella riga nel documento non c'è. Rifatto con la logica snella (545 LUT): 4,5 BRAM → N 2, 4 e 8 **tutti 373 / 448**; con anche la coda XF in
mezza BRAM, come la conta il progetto v4 (punto 5), 336 / 403. Conta per la decisione di Mirco: con il v4 N 4 non dà più core di N 2 in nessuna riga.
Correzione: aggiungere alla tabella la riga "buffer 512, logica snella, cassetta v4 (4,5 BRAM): 266 / 320, 373 / 448, 373 / 448, 373 / 448, BRAM";
in "In breve" 3 scrivere "420 / 504 solo con la logica snella e 4 BRAM per core; con la cassetta del v4 in BRAM 373 / 448"; in "In breve" 4
scrivere che con il v4 N 2 e N 4 danno gli stessi core. Aggiungere il caso anche in `conti.py` e `conti.sh`.

**M1, MEDIO. "N 2: stessa velocità entro il rumore" non è vero nel caso tetto, e su lr10 N 2 non è mai stato provato.** Tabella del §2: N 2 a 480 core 1,18,
N 4 a 504 core 1,41 (VCPL 4.823 contro 4.037, +19%; variazione fra i semi 15% a k 96, 7,6% a k 151). Con la regola scritta prima è una differenza
vera. In `risultati/lr10/` nessun file N2, quindi è falso anche "con N 2, 4 e 8, su tutti e tre i chip" ("In breve" 1).
Correzione (r. "In breve" 1 e 4, §6): "N 2 provato su Gemmini e sul 64 core, non su lr10; uguale a N 4 nel caso prudente (1,22 contro 1,19), più lento
nel tetto (1,18 contro 1,41; 1,12 contro 1,14 se si toglie la FPGA 3)".

**M2, MEDIO. Il motivo "N 4 lascia più spazio ai registri di rete" vale solo per Gemmini e lr10.** Sul 64 core a k 126 è il contrario (195 con N 4, 152 con
N 8), e l'unico caso oltre 256 (289) è proprio **N 4**, a k 100, cioè la forma da 331 core che il documento dà come raggiungibile. Il §4 lo dice, la
raccomandazione no. Correzione: in "In breve" 4 "in Gemmini e lr10; sul 64 core a 331 core N 4 supera 256 in un seme su 3 (289): serve il
riparto anche sulla rete (§4)".

**M3, MEDIO. "Con il core di oggi finiscono prima le LUT" è falso: finiscono prima le BRAM.** `stima-yosys.txt`: il core di oggi usa **20 BRAM36**: 1.680 / 20 = 84 e
2.016 / 20 = 100 core, sotto i 164 / 197 della riga "di oggi", che è fatta con 4 BRAM. Il passaggio di programma e dati nelle URAM (punto 2 della soluzione, +1 g) serve quindi
**anche** per 331 / 398, e in "In breve" 3 manca. Correzione: riga "di oggi, 20 BRAM: 84 / 100, BRAM"; la seconda riga si chiami "programma e dati in URAM (4 BRAM)"; in
"In breve" 3 "riducendo il buffer **e** mettendo programma e dati nelle URAM"; titolo del §3 corretto.

**M4, MEDIO. "Oggi è la FPGA 0, 31.918" era già superato quando il documento è stato scritto (22:39).** Commit `feb4fcfe` delle 22:01 su `origin/claude/agenti`
(lo stesso ramo, non ancora unito qui), `compila-10x10-senza-morti-k266.txt` e `-k320.txt`: tolto lo stato morto, le 8 FPGA stanno tutte, FPGA 0
2.796 / 2.535, macchina **3.074 / 2.607** (la più lenta è la 6, poi la 5). Quindi "i core in più non danno velocità su lr10 intero" vale solo per il chip con i contatori di
debug: senza, da 266 a 320 core la macchina intera fa già 3.074 / 2.607 = 1,18 (t_x 0). Correzione: §2 e §6 con questi numeri (RIPORTATO), e dire che
O8 è misurato sui pezzi di lr10 **intero**, non su quelli senza stato morto. Punto che resta: O8 sulle FPGA 5 e 6 senza stato morto.

**M5, MEDIO. `esegui.sh` non rifà la riga "7 (3 semi)".** Espanse le sue righe e confrontate con `risultati/lr10/`: 30 corse contro 34; mancano
`7:266:0:2`, `7:266:0:3`, `7:420:4:2`, `7:420:4:3` (fatte da `/tmp/o8/coda-f.sh`). Chi lo segue ottiene 3.238 / 2.364 = **1,37** invece di 1,24.
Gemmini e 64 core corrispondono (69 e 46). Correzione: `7:266:0` e `7:420:4` dentro il ciclo dei 3 semi.

**M6, MEDIO. "Al più il 2%" e "la regola scritta prima dà la stessa risposta" non discendono dai dati.** (a) +1,8% è la **mediana** più alta; fra i semi si arriva a
+8,5% (Gemmini) e +4,5% (64 core), con la differenza fra mediane a +2,5% (`conti.txt`). (b) Su lr10 FPGA 4 il caso senza O8 varia di 8 cicli (2.585-2.593); N 4 è a +17, N 8 a +13: con la regola scritta
prima è **distinguibile** (+0,7% e +0,5%). `conti.py` non lo calcola per lr10. (c) A 420 core non c'è una corsa senza O8: il costo lì è dedotto.
Correzione: "in mediana al più il 2% (un seme su 8 arriva a +8,5%); a 420 core non misurato"; "la regola dà «non distinguibile» su Gemmini e 64 core; su lr10 si distingue, +0,5-0,7%".

**BASSO**
- **B1.** Tre celle arrotondate due volte (`conti.txt` ha 3 cifre): FPGA 7 266 → 420, t_x 2: 3.423 / 2.864 = **1,20**, non 1,19; 331 (k 100), t_x 2: 6.584 / 6.181
  = **1,07**, non 1,06; 398 (k 120), t_x 10: 8.189 / 7.412 = **1,10**, non 1,11.
- **B2.** "Con 331 core lr10 va 1,12 volte più veloce": è la sola FPGA 4 con un seme. Scrivere "una FPGA di lr10 (un seme)".
- **B3.** "Nei programmi provati un core fa al più 254 `XSEND`": `usati.tsv` ha solo 64 core e Gemmini; su lr10 non è contato. Scrivere "nel 64 core".
- **B4.** Le prove del §5 su Gemmini e il guasto non hanno un file in `risultati/`; `esegui.sh` non salva nemmeno `prove.txt`, `modello-c64.txt` e
  la testata di `usati.tsv`. Le ho rifatte e tornano (sotto). Aggiungere `> risultati/...` nei passi 2 e 5.
- **B5.** "Per LUT e BRAM la shell è presa in proporzione" vale per il prudente. Nel tetto è zero: 398 × 3.273 = 1.302.654 LUT su 1.303.680, il
  **99,9%** del chip (P10 r. 27-28: la parte della shell non è contata). Scriverlo accanto a 398 / 504.
- **B6.** `PIANO-v4.md` r. 36-38 non è la riga citata: è la r. 40. "Durata vera: vedi §7", ma il §7 non la dice. "24% di core in più di oggi": è
  rispetto a 266, non ai 164 della riga "di oggi".
- **B7.** "Conti in due modi": `conti.sh` non rifà la seconda FPGA più lenta né i registri del §4. Le 8 mediane con O8 della seconda FPGA le ho rifatte con jq: uguali. Dirlo o aggiungerle.

## Confermati (rifatti da me)
- **Numeri:** 149 JSON (69 + 46 + 34), nessun errore; `conti.py` e `conti.sh` ridanno i due file byte per byte; `confronta.sh`: 104 righe e 20 tetti.
  Tabelle dei §1, §2 e §4 uguali ai JSON, tranne B1. 1.106 memorie su 1.106 nello stesso core di N4 (161 + 945).
- **Corsa rifatta:** Gemmini `80:4:3` dà lo stesso JSON (tranne i secondi) e lo stesso posto di ogni memoria. `420:8:1` non finita in 60 s.
- **Programmi giusti:** Gemmini k 80, N 0, 2, 4, 8: 400 cicli uguali (38 s). Guasto preso al ciclo 90. Il 64 core è finito:
  5 programmi, 300 cicli uguali (`/tmp/o8/modello-c64.txt`, uscita 0; letto, non rifatto): il §5 si può completare.
- **`prove.py`:** stessa uscita di `prove.txt`. sha256 dei due FNX-IR e di `dt.fnx` di lr10 giusti.
- **Fonti:** D5 a r. 829, 31.918, 2.255 e 2.198 (−2,5%), 1.153 e 2.298 operazioni, 1-1,5 g di N4, +1 g di P10: giusti.
- **Rilievi del giro 1 corretti:** `vicini` e `libero` tolti; semi e regola scritti prima (commit 5a1f1b32); processo ucciso: provato, esce con 1 e nomina la configurazione; N 2 a k 120 e
  144; prova con 4 memorie grandi e 4 guasti; `km1_kahypar`; `80:oggi:2` rifiutato; t_x 0 per Gemmini.

## Aperti
- `XSEND` per core su lr10: serve ricompilare una FPGA (circa 5 GB, oltre il mio limite). Lo chiude un contatore in `misura.numeri`.
- Core per FPGA veri: solo Vivado. O8 su lr10 senza stato morto: vedi M4.
Scelte "decise da Claude, da rivedere": A1 è ALTO perché cambia un dato su cui Mirco sceglie N; gli altri non cambiano la raccomandazione N = 4.

**NON PULITO** (CRITICO 0, ALTO 1, MEDIO 6, BASSO 7)
