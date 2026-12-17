# Revisione gstack `review` (full, `--all-specialists`) di CAPACITA.md e calcoli/ (17/12/2026)

Diff rivisto: commit `8e5a640` contro `DIFF_BASE=9f8a84a` (6 file, 612 righe, solo `docs/rtl-fpga/capacita/`).
Nessun file del repository è stato cambiato; nessun commit. Scritto solo questo rapporto.

## Verdetto

**PULITO** (0 CRITICO, 0 ALTO provati). Ci sono però **4 rilievi MEDIO e 4 BASSO, tutti provati**, da correggere
prima di usare il documento. Nessuno cambia le risposte di fondo: quanto ci sta oggi (1,47 M operazioni, 5,5-7,1 M
porte), l'ordine della capacità (circa 10-32 M porte su 8 FPGA), "un chip intero da miliardi di porte no", "Gemmini
16×16 ci sta molte volte", "lr10 al bordo".

Nel formato della skill: `Pre-Landing Review: 8 issues (0 critical, 8 informational)`. Per la regola della skill il
registro è INCOMPLETO (`completed: false`): gli specialisti non sono partiti come sotto-agenti e Codex manca (vedi
"Passi fatti a mano"). Il controllo in sé è stato fatto tutto.
`Gate edits: none detected (0 listed, 0 read; patterns: RH-1,RH-3,RH-4,RH-12,RH-13,RH-14,RH-15,RH-16; unlisted idioms: none)`.

## Controlli fatti (con il risultato)

1. **I programmi rifatti girare danno gli stessi file.** In `calcoli/`:
   `python3 -I capacita.py dati.txt > /tmp/rp.txt` (uscita 0) e `awk -f capacita.awk dati.txt > /tmp/ra.txt` (uscita 0,
   mawk 1.3.4); `diff` con `risultato_capacita.txt` e `risultato_capacita_awk.txt`: **identici** (Python 3.13.18).
2. **Ogni numero di dati.txt contro il file citato:** tutti uguali, tranne la scelta della corsa di Gemmini 16×16
   (rilievo 2). Controllati: corse `rocket128` (33.898, k 12, parole 4.028, istruzioni 46.908), `gem_piccolo` (83.694,
   k 44, 3.019, 120.187; k 40 fermo sui registri), `gem_serie` (123.145, k 88, 2.892, 217.620; k 72 fermo sui registri),
   `85.485` operazioni di Gemmini (file `compilatore-corsa*.txt`); `grande` k 16 e `piccolo` k 8 (`catene-mux.txt`
   righe 19 e 29); 64 core F 8 k 256, FPGA più carica 203.541, somma delle 8 FPGA 1.583.657 (rifatta: somma dei
   numeri per FPGA = 1.583.657 = 1.504.983 + 78.674 copie, `sposta-64core-cpp.txt` riga 2); k 80 fermo sui registri
   (`t8-64core-k80.txt`); 35.293 e 1.517.711 (`RISULTATI-fase1.md` righe 33-34, numeri di riga giusti); 32.565 e
   1.470.854 (`numeri/dati.txt`); 1,048 = 1.541.605 / 1.470.854 e 1,244 = 40.511 / 32.565 (`NUMERI.md` righe 30, 57-58);
   `ISA.md` righe 34-37 (2.048 registri, 16.384 parole = 32 KiB, 4.096 istruzioni da 64 bit); `PROGETTO-fase2.md`
   righe 22-23 e 63-66 (960 URAM stimate, 70,9 Mb BRAM, 9.024 DSP, 1.304 K LUT, 800 libere, 398); `HANDOFF.md` §3
   (8 FPGA, riga 42); `FONTI-GREZZE.md` riga 58 (SoC1 1 mld, SoC2 2 mld).
3. **Ogni numero di CAPACITA.md contro le uscite:** tutte le tabelle dei §2, §3, §4, §6, §7 e i rapporti 31-200 e
   118-379 coincidono con `risultato_capacita.txt`. Sette numeri non escono da nessun programma (rilievo 6); li ho
   rifatti con `/tmp/rev-check/verifica.py` e sono giusti.
4. **Fonti pubbliche lette (17/12):**
   - Parendi arXiv 2403.04714: "sr15 and lr10 have about 20 million gates (excluding SRAMs)"; "sr2 and lr2 to have
     about 200 and 320 thousand gates"; tab. 3 #I = 5,12 (lr10) e 0,09 (lr2) milioni di istruzioni x64 per ciclo;
     Verilator v5.006. **Confermato.** Il paper dà "N × N − 3" solo per srN; per lrN dice "similar to srN" (rilievo 8).
   - Manticore arXiv 2301.09413 tab. 7: LUT 545, BRAM 4, URAM 2, DSP 1; "The quantity of URAMs limits the number of
     cores to 398"; nota 4 "Out of 800 available URAMs"; istruzioni in "a 4096×64 URAM". **Confermato.**
   - Gemmini arXiv 1911.09925 fig. 6a: Spatial Array 16x16 116K µm², Scratchpad 256 KB 544K µm², CPU (Rocket, 1 core)
     171K µm², Intel 22FFL. **Confermato.** Il paper non dice se i 171K comprendono le cache (il documento scrive "con le
     sue memorie": non verificabile, punto aperto).
   - Synopsys ZeBu Server 5 spec (03/21/23): "Up to 3.8 billion gates, single rack". **Confermato.**
   - FoldSim arXiv 2611.26472: UCLA; "4,096 logical Rocket tiles sharing just two physical copies"; "865 k versus 174 M
     (200× reduction)"; "AMD Alveo V80"; "The state store maintains independent state for every instance".
     **Confermato.**
   - WikiChip NVDLA: configurazione grande, 1024 MAC INT8, 2,4 mm², TSMC 16 nm; nessun numero di porte. **Confermato.**
   - Samsung DVCon India 2024: SoC1 "(1Billion Gates)", SoC2 "(2Billion Gates)"; i chip sono "An Automotive chipset and
     an Exynos Premium Mobile SoC", **non chip IA** (rilievo 3).

## Rilievi (ognuno con la prova)

### 1. MEDIO — Il carico per core che serve a lr10 (§1 punto 3) non conta il costo delle 8 FPGA (1,107)

- Dove: `calcoli/capacita.py` riga 171 (`lr10_ops[1] / (8 * 266)`, senza `f8`); `CAPACITA.md` righe 46-49 e §7 riga 186.
- Il documento confronta il carico richiesto (1.934-2.296 a 266 core, 1.608-1.908 a 320) con carichi misurati **a 1
  FPGA** (2.825 di Rocket, tetto 1.982-2.873). Ma la sua stessa tabella §4 per passare da 1 a 8 FPGA divide per 1,107
  (riga 105: "8 × core per FPGA × carico / 1,107"). Con lo stesso conto il carico a 1 FPGA che serve per lr10 è
  **2.141-2.542 a 266 core e 1.780-2.113 a 320** (programma `/tmp/rev-check/verifica.py`:
  `266 ... con f8 [2141, 2542]`, `320 ... con f8 [1780, 2113]`).
- Controesempio con i numeri del documento: §1 punto 3 fa pensare che con il tetto tipo Gemmini (1.982) lr10 ci stia a
  320 core (1.982 > 1.908) e, al minimo, anche a 266 (1.982 > 1.934). La tabella §4 dice il contrario: tetto Gemmini
  16×16 = 3,81 M operazioni a 266 e 4,58 M a 320, meno di lr10 (4,12-4,89 M).
- Cosa resta vero: lr10 resta "al bordo". Con il tetto tipo Rocket (2.873, il tipo di chip di lr10) ci sta anche con
  il conto giusto (2.873 > 2.542). Il §1 punto 3 va riscritto con 2.141-2.542 / 1.780-2.113. Va aggiunta una riga anche
  al secondo modo (oggi `capacita.awk` non ricalcola questo numero).

### 2. MEDIO — Per Gemmini 16×16 la corsa più carica che riesce è k 80, non k 88

- Dove: `dati.txt` righe 24-25; `CAPACITA.md` righe 52-53, 89, 110, 113, 184; uscite §5 e §7.
- Prova: `lab/rtl-fpga/gemmini/risultati/compilatore-corsa.txt`, riga `serie 80 {"sta": true, "vcpl": 3969,
  "parole_max": 2951, ... "istruzioni": 217064 ...}` e nel riassunto dello stesso file `"serie": {"k_minimo": "80"}`.
  Il documento prende solo `compilatore-corsa-2.txt` (che non prova k 80) e scrive "si compila oggi su 88 core". La
  sua regola (§3 riga 81) è "alla corsa più carica che riesce", e §0 dice "al carico più alto provato".
- I due file sono dello stesso commit (`67d68f8`) e dello stesso programma (`misura_compilatore.py`). Il codice del
  compilatore (file non di prova) è lo stesso fra `8fec37c` (11:39) e `67d68f8` (14:44): `git diff --stat` mostra solo
  file `test/`. Non c'è nessun segno che la corsa 1 sia vecchia.
- Effetto (conto in `/tmp/rev-check/verifica.py`): carico 1.539 (non 1.399); tetto del programma 2.137 (non 1.982);
  copie per FPGA 3 a 266 core e **4 a 320**, cioè **24-32 copie** nelle 8 FPGA (non "24"); livello B1 11,0-17,3 M porte
  (non 10,0-15,7); il minimo del livello B passa da 10,0 a 11,0 M porte; il rapporto SoC 2 miliardi passa da 200 a 181
  e ZeBu da 379 a 345. L'errore va nella direzione prudente; le conclusioni restano.
- Correzione: usare k 80 (oppure scrivere perché k 80 non vale; oggi i file non danno un motivo).

### 3. MEDIO — Il SoC di Samsung da 1-2 miliardi di porte non è un chip IA

- Dove: `CAPACITA.md` righe 50-51 ("Un chip IA intero non ci sta ... Un SoC da 1-2 miliardi di porte") e riga 187
  ("SoC IA intero"); `capacita.py` riga 172 ("SoC IA").
- Prova 1, la fonte (DVCon India 2024): i due SoC sono "An Automotive chipset and an Exynos Premium Mobile SoC"; le
  parole AI, NPU e ML non compaiono.
- Prova 2, il repository stesso: `docs/rtl-fpga/aziende-ai/ANALISI.md` riga 153: "Sono SoC Samsung, non chip IA".
- I numeri (1-2 miliardi, 31-200 volte) sono giusti; l'etichetta "IA" è sbagliata. Così "punto C3 confermato" si
  appoggia su un chip che non è IA. Correzione: scrivere "SoC grande (auto e telefono, Samsung)"; per un chip IA intero
  scrivere che manca un numero pubblico di porte (come già fa il §7 per la tile).

### 4. MEDIO — Il guadagno della memoria di programma condivisa è applicato a chip che non hanno copie (o non misurate)

- Dove: `CAPACITA.md` riga 164: "Con 2 URAM di dati (Rocket grande, Gemmini 16×16, probabilmente lr10) il guadagno è
  +20% a G 2, +33% a G 4, +41% a G 8, e la capacità del §4 sale nella stessa misura".
- Prova: la quota s = 99,3% è misurata sul Rocket **a 64 core** (64 copie del core). Il Rocket grande delle righe B3 e
  C2 è **a 1 core**: non ci sono G copie uguali, quindi G = 1 e il guadagno è 0. Per Gemmini 16×16 il documento stesso
  dice che la quota non è misurata (§0 riga 32, §6 riga 152, §8 O4). Quindi "la capacità del §4 sale nella stessa
  misura" non vale per le righe Rocket (1 core) e non è provata per le righe Gemmini.
- Correzione: dire che il guadagno vale per chip fatti di copie (Rocket a 64 core; lr10 con 97 core, da misurare); per
  Gemmini dipende da O4.

### 5. BASSO — La spiegazione "il core di lr10 pesa il doppio perché ha l'FPU con memoria virtuale" è sbagliata in metà

- Dove: `CAPACITA.md` righe 122-123.
- Prova: anche il nostro Rocket grande ha l'FPU e la TLB. `docs/rtl-fpga/idee-fable/RISULTATI-TEST3.md` riga 9
  ("Rocket grande ... B con la FPU"), righe 32-34 (istanze `dfma`, `sfma`, `divSqrt`, `fpiu`, `ifpu`), riga 63
  (`dcache/tlb_pmp`); `lab/rtl-fpga/fase1/rocket/FnxRocket.scala` righe 37-38 e 46-50 (`DefaultConfig`,
  `WithNBigCores`). La differenza misurabile resta la rete a maglia (e il resto non noto), non l'FPU. I numeri non
  cambiano.

### 6. BASSO — Sette numeri del documento sono fatti a mano, non da un programma salvato (regola di CLAUDE.md)

- Numeri: 29-35 core lr10 della riga "Provato" (riga 109); 1,4-4,4 M porte e 16-39 core per una FPGA (righe 42, 117);
  +20%, +33%, +41% e "5%" (righe 58, 164-165); uncore 9.735 (riga 149; `capacita.awk` calcola s ma non questo); "2,5
  volte" (riga 195).
- `grep` di "29-35", "16-39", "1,4-4,4" nelle due uscite: assenti. Rifatti con `/tmp/rev-check/verifica.py`: 29,2-34,7;
  1,39-4,39 M; 16,2-39,3; +19,9% +33,1% +41,0%; 1,05; 9.735,0; 2,52. **Tutti giusti**, ma CLAUDE.md chiede "fatto da
  un programma salvato con i dati, rifatto in un secondo modo indipendente". Correzione: aggiungerli a `capacita.py`
  e a `capacita.awk`.

### 7. BASSO — Il secondo modo (`capacita.awk`) non rilegge dai dati alcuni valori: se i dati cambiano, non se ne accorge

- Dove: `capacita.awk` riga 12 (`int(800/3), int(960/3) ...` e `/4` scritti a mano), riga 45 (tetti BRAM `420` e `504`
  scritti a mano), riga 51 (`int(266/88)`); anche `capacita.py` righe 48 e 140 (266, 320, 398 scritti a mano; il
  dizionario `tetti` della riga 38 non è usato).
- Prova (prova fatta su una copia in `/tmp/rev-check`): con `gem_serie` a k 80 e `bram36_tutte` 1500, Python dà "BRAM:
  375 core ... 312", "con il tetto BRAM 312 / 375", "copie ... con 320 4"; awk dà ancora "BRAM 375 / 312" nella riga 2
  ma "dati 1 G 2: 420 / 504 core" e "gemmini16 copie 266: 3". I due modi non sono più d'accordo e nessuno lo segnala.
  Oggi i valori sono giusti, quindi il rilievo è BASSO; però il secondo modo non controlla davvero questi numeri. Il
  commento della riga 5 di awk non dice la formula usata alla riga 24.

### 8. BASSO — Due etichette o fonti non precise

- `dati.txt` riga 41: `lr10_core 97 RIPORTATO Parendi sez. 6 (N x N - 3 con N = 10)`. Parendi dà "N × N − 3" solo per
  srN; per lrN scrive "similar to srN, but we use large cores with an FPU and VM". Quindi 97 è dedotto: etichetta
  STIMATO, oppure "RIPORTATO per srN, dedotto per lr10".
- `CAPACITA.md` riga 151: "Tenstorrent: 140 tile Tensix, RIPORTATO in un articolo divulgativo": la fonte non ha nome. Nel
  repository c'è solo `FONTI-GREZZE.md` riga 17 (Wolfpine: p150 "con 120 tile funzionanti"). Va citata la fonte del 140
  (oppure usare 120 con la fonte del repo).

## Punti del documento divisi

**Confermati (con il controllo sopra):** tutti i numeri di `dati.txt` tranne la scelta di k per Gemmini 16×16;
programmi rifatti girare, uscite identiche; core per FPGA 266/320/400/480, BRAM 420/504, LUT 2.392, DSP 9.024; carichi
di tutte le corse; tetto del programma (formula giusta: vale carico × 4.096 / parole_max, con lo stesso numero in
Python e in awk); costo delle 8 FPGA 1,0767 × 1,0282 = 1,1071; porte per operazione 3,73-4,86 (e il conto "ingenuo"
9,83 con lr2 2,22 volte più grande); 22.982 e 22.830 / 23.530 operazioni per core; tabella §4 (righe a 266 e 320); riga
"Provato" 1,47 M operazioni e 5,5-7,1 M porte; programma = 1/3 delle URAM con 2 URAM di dati (1/2 con 1); 66,5 MiB su 200
e 80 su 240; quota ripetuta del 64 core 99,3% / 99,2% (modello lineare, STIMATO come scritto); tabella dei core con G
copie; rapporti 31-200 e 118-379 (aritmetica); tutte le frasi citate di Parendi, Manticore, Gemmini, ZeBu, FoldSim,
NVDLA; `SEND #core` con indirizzo assoluto (`ISA.md` riga 99).

**Corretti (con la prova, rilievi 1-8):** carico richiesto per lr10 → 2.141-2.542 (266) e 1.780-2.113 (320);
Gemmini 16×16 → k 80, carico 1.539, tetto 2.137, 24-32 copie, minimo del livello B 11,0 M porte, rapporti 31-181 e
118-345; "SoC IA" → SoC grande non IA; guadagno della condivisione solo per chip fatti di copie; FPU/VM non spiegano la
differenza con lr10; sette numeri da mettere nei programmi; secondo modo da legare ai dati; etichetta di "97 core" e fonte
dei "140 tile".

**Aperti (si decidono con un test o una misura):**
- Core per FPGA veri (O1): sintesi del core nella fase 3.
- Carico a 8 FPGA oltre 718 (O2): corse k 80 e k 96 del 64 core dopo il salvataggio dei registri.
- Porte per operazione (O3): conteggio Yosys sul Verilog già generato (lavoro nuovo: chiede il sì di Mirco).
- Quota ripetuta di Gemmini (O4).
- Perché la corsa 2 non ha provato k 80 per Gemmini 16×16: si chiude rifacendo k 80 con il compilatore di oggi (è una
  compilazione nuova: chiede il sì di Mirco), oppure accettando la corsa 1 com'è.
- Se i 171K µm² del Rocket nel paper di Gemmini comprendono le cache: va letto il testo del paper intorno alla fig. 6a.
- Numero di core di lr10 (97): va letto nel codice o nella configurazione di Parendi.

## Passi della skill: come sono stati fatti

| Passo | Come |
| --- | --- |
| Preambolo, `gstack-skill-start` | script presente, eseguito (`SKILL_START_PROTO: 1`). I tre blocchi di prima volta (overlay, "Boil the Ocean", consiglio) sono stati segnati come visti; nessuna domanda all'utente |
| Step 1: base, contributore, `gstack-review-log --start` | script presenti ed eseguiti; base data a mano (`DIFF_BASE=9f8a84a`, non da `origin`) |
| Step 1.5: piano | nessun piano legato al ramo; lo scopo è la domanda di Mirco. Nessuna deriva: il diff tocca solo `docs/rtl-fpga/capacita/` |
| Step 2: checklist | `gstack-review-precision select --all-specialists`: eseguito (ACTIVE_CHECKLIST, modo multi-agent, 10 specialisti) |
| Step 2.5: commenti dei bot | nessuna PR: saltato |
| Step 3.4: `gstack-next-version` | non eseguito: il repository non ha una versione da mettere in coda |
| Step 3.5: `gstack-gate-diff`, `gstack-banned-terms` | eseguiti: 0 voci di gate; nessuna lista di parole vietate |
| Slop scan (`bun run slop:diff`) | non c'è nel repository: saltato (è solo un consiglio) |
| Step 3.6: learnings | `gstack-learnings-search`: nessun risultato. Aside assente: usati WebFetch e WebSearch. `curl` verso arxiv.org è bloccato dal proxy (403): i paper sono stati letti con WebFetch. La pagina GitHub di rocket-chip non si è potuta leggere (limite del servizio di lettura); per l'FPU è bastato il repository |
| Step 4: passata principale + QA esplorativa (4.7) | a mano: prove fatte di persona (programmi rifatti girare, prova con dati cambiati); `gstack-qa-evidence` e `gstack-qa-deadline` non usati |
| Step 4.5: 10 specialisti + cross-cutting | **a mano, senza sotto-agenti**: lo strumento Agent non c'è in questa sessione. Liste applicate da me: security, data-migration, api-contract, design, performance, state-machines (nessuna superficie: documenti e due script che leggono un file locale); testing, maintainability, simplification, cross-cutting (da qui vengono i rilievi 6 e 7) |
| Step 4.8: audit dei casi limite | fatto in linea (non come sotto-agente); `CODEX_MODE: not_installed`: nessuna seconda voce esterna |
| `gstack-approval-classes` | non ha letto niente: `origin/9f8a84a` non esiste in locale |
| `gstack-review-precision gate` | non serve: 0 CRITICAL |
| Step 5: Fix-First | non fatto: revisione in sola lettura per incarico |
| Step 5.8: registro | `gstack-review-log --finish` scritto (review: `issues_found`, `completed:false`; edge-case-audit: in-host, completato) |

Decisioni ai punti di approvazione della skill (nessuna domanda all'utente): niente piano da legare; nessuna
correzione applicata (sola lettura); le voci restano `open`. *Deciso da Claude, da rivedere.*
