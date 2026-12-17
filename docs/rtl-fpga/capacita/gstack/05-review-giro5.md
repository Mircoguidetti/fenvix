# Revisione gstack `review` (full, `--all-specialists`), giro 5: correzioni di CAPACITA.md e calcoli/ (17/12/2026)

Cosa ho rivisto:
- le correzioni `git diff 10dee94 cbed6fc -- docs/rtl-fpga/capacita/`;
- il documento intero nel suo stato finale: `CAPACITA.md`, `calcoli/dati.txt`, `capacita.py`, `capacita.awk`,
  `risultato_capacita.txt`, `risultato_capacita_awk.txt`.

Non ho cambiato nessun file del repository e non ho fatto commit né push. Ho scritto solo questo rapporto. Le prove
con dati cambiati sono in `/tmp/rev5/`, fuori dal repo.

## Verdetto

**PULITO**: 0 CRITICO e 0 ALTO provati.

- Rilievi trovati: **1 MEDIO** e **2 BASSI**, tutti provati. Nessuno cambia una conclusione del §1.
- Il MEDIO è nella parte nuova, la memoria davvero usata. Tre numeri MISURATI sono più alti del vero del 5-8%:
  il programma è stato contato in istruzioni FNX-W prima delle LUT, non in parole di programma.
  - Per questo **"almeno il 72-73%" non regge**: il valore vero è 70-71%.
  - La "leva sui dati" (420/504 core, +58%/+57%) è giusta e non cambia.
- Rilievi del giro 4: corretti tutti. Due solo in parte:
  - M1 del revisore esterno: la parte aggiunta contiene il MEDIO qui sotto;
  - B1 di gstack: ne resta un pezzo, B2 qui sotto.

**Formato della skill** (scala di gstack, diversa da quella del progetto):
`Pre-Landing Review: 3 issues (1 critical, 2 informational)`.
- Per la skill, un'uscita sbagliata di un programma è sempre `[CRITICAL]`. Per questo ho lanciato
  `gstack-review-precision gate`, che lo tiene: "1 critical, blocking: yes".
- Nella scala del progetto lo voto MEDIO: tocca tre numeri del §6 e del §1 punto 8, ma nessuna conclusione e nessun
  numero di capacità.

`Gate edits: none detected (0 listed, 0 read; patterns: RH-1,RH-3,RH-4,RH-12,RH-13,RH-14,RH-15,RH-16; unlisted idioms: none)`.

Registro: `completed: false`. Gli specialisti non sono partiti come sotto-agenti (in questa sessione non c'è lo
strumento Agent) e Codex non c'è. Ho fatto io tutti i controlli, in linea.

## Controlli fatti (con il risultato)

1. **Programmi rilanciati**, in `calcoli/`:
   - `python3 -I capacita.py dati.txt`: uscita 0, `diff` con `risultato_capacita.txt` **senza differenze**;
   - `awk -f capacita.awk dati.txt`: uscita 0, `diff` con `risultato_capacita_awk.txt` **senza differenze**.
2. **Righe `usata` di `dati.txt` contro `lab/rtl-fpga/fase2/risultati/catene-mux.txt` righe 74-81.** Gli 8 × 4 valori
   sono tutti uguali alla fonte ("istruzioni del programma", "registri max", "memorie", "bit"). Esempio, FPGA 0:
   312307, 1246, 116, 2505546.
   - `r64_k 256`: la riga 71 dice "Rocket a 64 core, F = 8, k 256 per FPGA". Giusto.
   - Copiati bene, ma la prima colonna non è quella giusta per contare la memoria di programma: vedi M1.
3. **Corse `gem_serie_mem44/56`.** In `gemmini/risultati/compilatore-corsa.txt` le righe 23-25 dicono
   "serie 44/48/56 ... ErroreDividi: le memorie (219680 parole) non stanno in 44 core da 32768 parole". I carichi sono
   giusti: 123.145 / 44 = 2.799 e 123.145 / 56 = 2.199 (Python riga 18-19, awk riga 15-16, §3 riga 123).
   - Le corse fermate sulle memorie sono tre (44, 48, 56). Il §0 conta "2 sulle memorie" perché in `dati.txt` ci sono
     solo i due estremi. È una nota (N2), non un errore: la tabella dice "44-56" e "righe 23-25".
4. **Numeri nuovi di CAPACITA.md contro le due uscite.**
   - §1 punto 3: 0,57-0,92 M operazioni, 2,1-4,5 M porte, 25-40 core (Python riga 69, awk riga 62); 123.145
     operazioni su 80 core (Python riga 70, awk riga 63).
   - §1 punto 8 e §6:
     - 72-73%, 27,5-29,8% e 1,66-1,87% (Python riga 85, awk riga 60);
     - 10-326 URAM, 420/504 core, +58%/+57% (Python righe 86-87, awk riga 61).
   - §6 riga 206: 18,4-20,0 Mbit, 2,23-2,51 Mbit e 4,8-5,4 Mbit sono **solo** in Python, riga 84 (B1).
   - Tutti i numeri sono uguali alle uscite. Ma tre sono calcolati sulla grandezza sbagliata (M1).
5. **Leva sui dati, rifatta a mano.**
   - Dati più piccoli: ceil(2.505.780 / 262.144) = 10 URAM. Dati più grandi: 2 × 163 memorie = 326 URAM.
   - Con 800 URAM: 800 − 326 = 474 core, ma le BRAM fermano a 420. Con 960 URAM: 960 − 326 = 634, fermato a 504.
   - Guadagno: 420 / 266 = 1,579 (+58%); 504 / 320 = 1,575 (+57%).
   - In tutti e due i casi (10 o 326 URAM) il limite sono le BRAM, quindi il numero non dipende dalla stima delle URAM
     di dati.
   - "Oggi la memoria locale è un parametro uguale per tutti i core": confermato da `PROGETTO-fase2.md` riga 57
     ("memoria locale per core: parametro, la stessa per tutti i core") e da `contratti/ISA.md` riga 35.
   - Le 2 URAM di dati di oggi per il 64 core sono giuste: `mem/srams/mem` ha 524.288 bit, cioè 32.768 parole
     (`catene-mux.txt` riga 77).
6. **Prove con dati cambiati** (passo QA, su copie in `/tmp/rev5`):
   - `casi_core 320 266 398`: SoC 35-91 / 71-181 e ZeBu 134-345 ora sono uguali in Python e in awk. Il massimo è
     corretto. Restano rovesciate due righe di Python (B2).
   - `fpga 4`: Python e awk danno tutti e due "3868-4592" nel §5b e 12-16 copie di Gemmini. N1 del giro 4 è corretto.
   - senza righe `usata`: Python si ferma (`KeyError: 'usata'`); awk stampa valori senza senso ("100000000000-0%") con
     uscita 0 (nota N1).
7. **Numeri vecchi altrove.** Ho cercato con `grep` "72-73%", "27,5-29,8" e "1,66-1,87" in tutti i `.md`: si
   trovano solo in CAPACITA.md. Nessun altro documento li cita.

## Rilievi del giro 4: corretti davvero?

| Rilievo del giro 4 | Stato | Prova |
| --- | --- | --- |
| gstack B1: massimo dipendente dall'ordine di `casi_core` | **corretto in parte** | `capacita.py` riga 250 usa `max(t[3] for t in c3)`: con l'ordine 320 266 398 i rapporti sono uguali ad awk. Le righe 153 e 156 usano ancora `lim[0]`/`lim[1]` e `c3[0]`/`c3[1]` (B2) |
| gstack B2: carico 2.296 per le istruzioni | corretto | `dati.txt` riga 39: "STIMATO per le istruzioni (riga 99 dice solo 'a 256-266 core per FPGA')"; CAPACITA.md righe 139-140 citano la fonte così com'è |
| gstack B3: §7 senza la condizione dei 64 KiB | corretto | CAPACITA.md righe 259-260: "se la sua memoria più grande sta in 64 KiB" |
| gstack N1: 8 scritto a mano | corretto | righe 179 e 245 usano `v["fpga"]`; prova `fpga 4` al punto 6 |
| gstack N2 / esterno B1: "dal livello più basso" | corretto | righe 72-74: "dal livello più basso dopo il salvataggio dei registri [...] rispetto al chip provato oggi, 5,5-7,1 milioni, ancora di più" |
| esterno M1: manca la memoria davvero usata (C7) | **aggiunta, ma con un errore** | §6 righe 205-214 e §1 punto 8. Il programma è contato con la colonna sbagliata (M1) |
| esterno B2: riga 17 invece di 19 | corretto | `grep -n 4177 catene-mux.txt` dà la riga 19: "programmi oltre 4096 parole: {(0, 1): 4177, ...}" |
| esterno B3: "excluding SRAMs" solo per lr10 | corretto | righe 185-187, con la frase "generic gate library" |
| esterno B4: 1 FPGA senza tetto e senza riga provata | corretto | righe 52-54; numeri uguali alle uscite (punto 4) |
| esterno B5: Gemmini 16×16 si ferma anche sulle memorie | corretto | riga 123 della tabella del §3 |
| esterno A1: memoria dati diversa per core | messo nei punti aperti | O8, riga 277 |

## Rilievi (ognuno con la prova)

### M1. MEDIO: il programma "usato" è contato in istruzioni FNX-W prima delle LUT, non in parole di programma. Tre numeri MISURATI sono troppo alti e "almeno il 72-73%" è falso

- **Dove:**
  - `capacita.py` riga 211: `bp, br = ist * v["bit_istruzione"], kc * rmax * 17`;
  - `capacita.awk` riga 89: `pcore = uist[i] / kc * v["bit_istruzione"]`;
  - CAPACITA.md righe 87 e 206-208: "programma 18,4-20,0 Mbit", "almeno il 72-73%", "riempie il 27,5-29,8% delle
    URAM di programma".
- **Cosa conta davvero la colonna.**
  - `ist` è il numero dopo "istruzioni del programma" in `catene-mux.txt`. `fase2/analisi/fpga_lenta.py` righe
    91-92 lo stampano come `len(W.istr)`.
  - Quel `W` è l'FNX-W che entra in `compila.compila`, cioè prima della fusione in LUT (`compila.py` righe 176-178:
    `W, info_lut = LUT.fondi(W)` dentro la funzione).
  - Le parole che stanno davvero nella URAM di programma sono `info['istruzioni'] = {c: len(p)}` (`compila.py` riga
    160, NOP compresi). Lo stesso file le stampa come "per core max ... media ... (256 core)".
- **Prova con i numeri della fonte** (`catene-mux.txt` riga 74, FPGA 0):
  - "istruzioni del programma 312307", "media 1129 (256 core)";
  - 1.129 × 256 = 289.024, non 312.307 (8,1% in più);
  - 312.307 / 256 = 1.220, più del "media 1129" scritto nella stessa riga.
- **Valori giusti**, rifatti in due modi (`/tmp/rev5/usata.py` con i valori copiati, e un `awk` che legge
  direttamente le righe 74-81; danno lo stesso risultato):

  | | Documento | Vero (parole = media × 256) |
  | --- | --- | --- |
  | programma per FPGA | 18,4-20,0 Mbit | **17,5-18,5 Mbit** |
  | programma / memoria usata (al minimo) | almeno 72-73% | **almeno 70-71%** (0,700-0,714) |
  | programma / URAM di programma | 27,5-29,8% | **26,0-27,6%** |
  | dati / URAM di dati | 1,66-1,87% | 1,66-1,87% (giusto) |

  Sono gli stessi valori del revisore esterno del giro 4 (17,5-18,5 Mbit, 0,70-0,71, "media 1.067-1.129 parole").
- **Effetto:**
  - tre numeri etichettati MISURATO sono sbagliati del 5-8%;
  - "almeno il 72-73%" è un limite basso che il dato vero (70,0%) smentisce;
  - le conclusioni non cambiano: il programma resta la parte più grande della memoria usata, i dati restano quasi
    vuoti, e la leva sui dati (420/504) non dipende da questi numeri;
  - Python e awk leggono la stessa colonna, quindi il secondo modo non poteva trovare l'errore.
- **Correzione:** nelle righe `usata` mettere "media per core" (o la somma delle parole) al posto di "istruzioni del
  programma", e scrivere 17,5-18,5 Mbit, almeno 70-71%, 26,0-27,6%.

### B1. BASSO: tre numeri nuovi del §6 escono solo da Python

- **Dove:** CAPACITA.md riga 12: "Ogni numero di questo documento esce da tutti e due". Riga 206: "programma
  18,4-20,0 Mbit, memorie del chip 2,23-2,51 Mbit, registri al più 4,8-5,4 Mbit".
- **Prova:**
  - `grep -n "Mbit" risultato_capacita.txt` trova la riga 84;
  - `grep -c "Mbit" risultato_capacita_awk.txt` dà 0;
  - awk calcola solo le percentuali per core (riga 60 dell'uscita).
- **Effetto:** nessun numero cambia. È lo stesso tipo di rilievo del giro 2 ("dieci numeri solo in Python").
- **Correzione:** stampare i Mbit anche in awk (somma per FPGA), dopo aver corretto M1.

### B2. BASSO: resto del B1 del giro 4. Le righe "limite di oggi" e "C3" di Python dipendono ancora dall'ordine di `casi_core`

- **Dove:** `capacita.py` riga 153 (`lim[0][3] ... lim[1][3]`) e riga 156 (`c3[0][3] ... c3[1][3]`).
- **Prova:** con `casi_core 320 266 398` in una copia di `dati.txt`, Python stampa:
  - "limite di oggi a 8 FPGA a [320, 266] core: sotto 5.88-4.89 M operazioni, sotto 21.9-23.8 M porte";
  - "tetto programma a 8 FPGA (C3) a [320, 266] core: 5.83-4.85 M operazioni, 21.7-23.5 M porte".

  Con l'ordine giusto le porte sono 18,2-28,6 M e 18,1-28,3 M. Il giro 4 aveva già scritto: "Anche le righe 'limite
  di oggi' e 'C3' di Python escono rovesciate". È stato corretto solo il massimo per i rapporti.
- **Effetto oggi:** nessuno. `dati.txt` riga 18 ha "266 320 398", in ordine crescente.
- **Correzione:** ordinare `C2` (`C2 = sorted(...)`) alla riga 41.

## Punti divisi

**Confermati (con il controllo sopra):**
- le due uscite salvate sono identiche ai programmi rilanciati;
- le righe `usata` sono copiate giuste dalla fonte, e `r64_k 256` è giusto;
- le corse fermate sulle memorie (44-56) e i loro carichi, 2.199-2.799;
- la memoria dati usata (1,66-1,87%) e i registri al più (4,8-5,4 Mbit);
- la leva sui dati: 10-326 URAM, 420/504 core, +58%/+57%. Il risultato non dipende dalla stima delle URAM di dati,
  perché in tutti e due i casi il limite sono le BRAM;
- "la leva più grande non è il programma ma i dati": il programma condiviso dà al più 395/474 core (G 64, §6); i dati
  danno 420/504;
- il tetto e la riga provata a 1 FPGA: 0,57-0,92 M operazioni, 2,1-4,5 M porte, 25-40 core; 123.145 operazioni su
  80 core;
- la memoria uguale per tutti i core è un parametro dell'ISA (`PROGETTO-fase2.md` riga 57);
- la tabella del §9 per il giro 4 riporta giusti i due verdetti (ho riletto `04-review-giro4.md` e
  `revisore-esterno-giro4.md`);
- `gstack-review-read`: nei giri prima nessun rilievo è "skipped", quindi non ho soppresso niente.

**Corretti (con la prova):** tutti i rilievi del giro 4 (tabella sopra). Due solo in parte: M1 esterno (aggiunto, ma
con l'errore M1) e B1 gstack (ne resta B2).

**Aperti (si decidono con una misura, non sono errori provati):**
- **A1.** Il tetto C1 di Gemmini 16×16 (2.137 operazioni per core, cioè k ≈ 123.145 / 2.137 = 57,6) cade fra due
  corse:
  - k 56 si ferma sulle memorie (`compilatore-corsa.txt` riga 25);
  - k 64 passa la divisione delle memorie e si ferma dopo, sui registri (riga 26: `ErroreCalendario`; in
    `compila_k` la divisione viene prima del calendario).

  Non si sa se a k 58-63 le memorie stanno. Se non stanno, il tetto di Gemmini 16×16 scende fra 1.924 (k 64) e
  2.137, e il minimo a 1 FPGA (0,57 M) scende fino a circa 266 × 1.924 = 0,51 M. Si decide con una corsa a k 58-63
  dopo il salvataggio dei registri (O2), oppure guardando il caso nel codice di `dividi.py` (righe 124-146, scelta
  avida).
- **A2.** La memoria dati è contata in bit (`bit` = somma di P × w). Nella URAM una memoria occupa P × ceil(w / 16)
  parole (`legalizza.py` riga 449, `dividi.py` riga 126), cioè almeno i bit / 16. Quindi 1,66-1,87% e "10 URAM" sono
  valori al minimo. L'effetto sulla leva è zero (limite BRAM in tutti e due i casi), ma l'etichetta giusta è "almeno".
- **A3.** Quante URAM di dati servono davvero mettendo le memorie solo in alcuni core: oggi il compilatore non lo fa,
  e Gemmini 16×16 mostra che la scelta avida fallisce già a k 44 con 6,5 volte la capacità necessaria
  (44 × 32.768 = 1.441.792 parole contro 219.680). È O8 del documento.
- Restano aperti O1-O7 del §8 (porte per operazione, tetto a 8 FPGA, memoria di lr10, core veri per FPGA).

**Note senza voto:**
- **N1.** Senza righe `usata`, Python si ferma con `KeyError` e awk stampa valori senza senso con uscita 0
  ("programma/usata 100000000000-0%"). Oggi l'effetto è zero: le righe ci sono.
- **N2.** Il §0 dice "11 corse (... 2 sulle memorie)". Nel file le corse fermate sulle memorie sono 3 (44, 48, 56);
  `dati.txt` tiene solo i due estremi.
- **N3.** `dati.txt` righe 30-31 citano "compilatore-corsa.txt" senza il percorso `lab/rtl-fpga/gemmini/risultati/`,
  che invece le altre righe scrivono.

## Passi della skill: come sono stati fatti

| Passo | Come |
| --- | --- |
| Preambolo, `gstack-skill-load preamble`, `gstack-skill-start` | eseguiti (`SKILL_START_PROTO: 1`, `SESSION_KIND: interactive`). La domanda sulla telemetria non l'ho fatta: niente domande all'utente, e il consenso a mandare dati fuori lo può dare solo Mirco. La telemetria resta `off` e non ho cambiato la configurazione. *Deciso da Claude, da rivedere* |
| Step 0: base | data a mano: `10dee94`, dall'incarico, non da `origin`/PR. HEAD = `cbed6fc`, albero pulito |
| Step 1: `gstack-contributor-mode`, `gstack-review-log --start` (review ed edge-case-audit), `gstack-review-precision select --all-specialists`, `gstack-gate-diff` | script eseguiti. `CONTRIBUTOR_MODE: off` (nessuna PR). `select`: `multi-agent`, 10 specialisti, `DIFF_LINES: 497` (contando anche i due rapporti del giro 4 in `gstack/`) |
| Step 1.5: piano e deriva | nessun piano legato al ramo. L'intento è nel messaggio del commit `cbed6fc` e nei rilievi del giro 4. Ogni voce del messaggio si ritrova nel diff. Nessuna deriva: sono cambiati solo file di `capacita/` |
| Step 2: checklist | ACTIVE_CHECKLIST dello script, applicata a mano: boundaries (da qui B2 e N1), sideways sweep (B1: stesso tipo di un rilievo del giro 2), state-data, gate, python. Niente concorrenza né sicurezza: due script che leggono un file locale |
| Step 2.5: commenti dei bot | nessuna PR: saltato |
| Step 3.4: `gstack-next-version` | non eseguito: il repository non ha versioni |
| Step 3.5: `gstack-gate-diff`, `gstack-banned-terms` | eseguiti: 0 voci di gate; nessuna lista di parole vietate. Slop scan: non c'è, saltato |
| Step 3.6: learnings, Aside | `gstack-learnings-search`: nessun risultato. `cross_project_learnings` non è impostato: non ho fatto la domanda e i learnings restano del solo progetto (*deciso da Claude, da rivedere*). Aside non c'è. Nessuna ricerca web: questo giro usa solo file del repo |
| Step 4: passata principale | a mano: programmi rilanciati; fonti del repo rilette (`catene-mux.txt` righe 71-81, `fpga_lenta.py`, `compila.py`, `legalizza.py`, `dividi.py`, `compilatore-corsa.txt`, `PROGETTO-fase2.md`, `ISA.md`). Il MEDIO M1 viene dalla lettura di `fpga_lenta.py` e `compila.py` |
| Step 4.7: QA esplorativa | letti `qa/sections/scope.md` ed `exploratory.md`; superficie "funzionale" (due programmi da riga di comando). A mano, senza `gstack-qa-evidence` e `gstack-qa-deadline`: tre prove con dati cambiati su copie in `/tmp/rev5`, più un ricalcolo indipendente da `catene-mux.txt` |
| Step 4.5: 10 specialisti + cross-cutting | **in linea, senza sotto-agenti** (in questa sessione lo strumento Agent non c'è). Lenti usate: testing (prove con dati cambiati, N1), maintainability e simplification (B1, B2), cross-cutting (coerenza fra §0, §1, §3, §6, §8 e §9: da qui A1, A2, N2). Security, data-migration, api-contract, design, performance, state-machines: nessuna superficie (`SCOPE_STATE_MACHINE=false`). `gstack-specialist-stats`: 4 revisioni analizzate, nessuno specialista escluso |
| Step 4.8: audit dei casi limite | `EDGE-CASE AUDIT (inline):` ordine di `casi_core` (B2), numero di FPGA (N1 del giro 4, corretto), righe `usata` mancanti (N1). `CODEX_MODE: not_installed`: nessuna seconda voce esterna |
| `gstack-approval-classes` | non ha letto niente: `origin/10dee94` non esiste in locale (`APPROVAL_SOURCE_UNAVAILABLE`) |
| `gstack-review-precision gate` | eseguito, perché per la skill M1 è `[CRITICAL]`: "1 issues (1 critical, 0 informational)", confidenza 9/10, tenuto |
| Step 5: Fix-First | non fatto: per incarico la revisione è in sola lettura. I rilievi restano aperti (*deciso da Claude, da rivedere*) |
| Step 5.0: `gstack-review-read` | eseguito: nessun "skipped" da applicare |
| Step 5.8: registro, `gstack-skill-end` | `gstack-review-log --finish` (review: `issues_found`, `completed:false`; edge-case-audit: in-host) e `gstack-skill-end`, eseguiti dopo questo file |
