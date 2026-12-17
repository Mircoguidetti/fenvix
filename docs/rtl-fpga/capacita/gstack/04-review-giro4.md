# Revisione gstack `review` (full, `--all-specialists`), giro 4: correzioni di CAPACITA.md e calcoli/ (17/12/2026)

Cosa ho rivisto: le correzioni `git diff 78516b8 10dee94 -- docs/rtl-fpga/capacita/` e il documento intero nel suo
stato finale (`CAPACITA.md`, `calcoli/dati.txt`, `capacita.py`, `capacita.awk`, `risultato_capacita.txt`,
`risultato_capacita_awk.txt`). Non ho cambiato nessun file del repository e non ho fatto commit né push. Ho scritto
solo questo rapporto. Le mie prove con dati cambiati sono in `/tmp/rev4/` (fuori dal repo).

## Verdetto

**PULITO**: 0 CRITICO e 0 ALTO provati.

- Tutti i rilievi del giro 3 (gstack: 2 MEDI e 2 BASSI; revisore esterno: 3 MEDI e 1 BASSO, più le note) sono
  **corretti davvero**. Ne resta solo un pezzo piccolo di uno: B3 qui sotto.
- Ho trovato **3 rilievi provati, tutti BASSI**. Nessuno cambia un numero stampato nel §1 o una conclusione.

Nel formato della skill: `Pre-Landing Review: 3 issues (0 critical, 3 informational)`. Per le regole della skill il
registro è INCOMPLETO (`completed: false`): gli specialisti non sono partiti come sotto-agenti e Codex non c'è. Ho fatto
tutti i controlli io, in linea (vedi "Passi della skill").
`Gate edits: none detected (0 listed, 0 read; patterns: RH-1,RH-3,RH-4,RH-12,RH-13,RH-14,RH-15,RH-16; unlisted idioms: none)`.

## Controlli fatti (con il risultato)

1. **Programmi rilanciati**, in `calcoli/`:
   - `python3 -I capacita.py dati.txt` (uscita 0): `diff` con `risultato_capacita.txt` non trova **nessuna differenza**.
   - `awk -f capacita.awk dati.txt` (uscita 0): `diff` con `risultato_capacita_awk.txt` non trova **nessuna differenza**.
2. **Dati nuovi di `dati.txt` contro le fonti.**
   - `numeri_ist_min 4290`, `numeri_ist_max 5112`, `numeri_parole_min 3934`, `numeri_parole_max 4070`:
     `fase2/NUMERI.md` righe 99-100 dicono "4.290-5.112 istruzioni sul core più carico a 256-266 core per FPGA;
     3.934-4.070 parole a 2.296 operazioni per core". I quattro numeri sono giusti. Il carico 2.296 vale per le parole;
     per le istruzioni la fonte non lo dice (rilievo B2).
   - Le due stime vengono dal commit `62607ec` ("stima di un revisore", "un revisore stima ... prima del salvataggio"):
     sono STIMATE da altri, non misurate. CAPACITA.md lo dice ("stime più vecchie dei revisori", "lo decide la corsa O2").
   - `bram36_tutte 2016`: 70,9 Mb × 1.024 / 36 Kb = 2.016,7, quindi 2.016 blocchi interi. Il conto delle BRAM non cambia:
     2.016 / 4 = 504 e 2.016 × 800 / 960 / 4 = 420, come nelle uscite e nel §2.
   - Le altre righe non sono cambiate dal giro 3, dove sono state controllate sui file. `r64_parole_core_max 1292`:
     l'ho ricontrollato, `fase2/risultati/catene-mux.txt` riga 75: "FPGA 1 [...] per core max 1292"; il massimo
     delle righe 74-81 è 1.292.
3. **Numeri nuovi di CAPACITA.md contro le due uscite.** Tutti uguali:
   - tetto da NUMERI: 1.840-2.391 (Python riga 22, awk riga 18);
   - §1 punto 4: 3,0-6,5 M operazioni e 11-32 M porte (livello B: 2,96-6,53 M e 11,0-31,7 M);
   - §1 punto 6 e §7: 35-181 volte e 134-345 volte, con la capacità 11,0-28,3 M porte (Python righe 94-97, awk riga 62);
   - §5: 9,83 porte per operazione, 2,02-2,64 volte l'intervallo, lr10 2.035.312 operazioni (Python riga 31, awk riga 7);
   - §3: "Gemmini 8×8 si ferma a 2.092, Gemmini 16×16 a 1.710, il 64 core a 2.298" (righe del §2 delle uscite).
4. **Numeri presi dai file del repo, non calcolati:**
   - "4.177 parole su 4.096": `catene-mux.txt` riga 17, "programmi oltre 4096 parole: {(0, 1): 4177, ...}";
   - "Verilator 5.054": `istruzioni-verilator.txt` riga 2;
   - `W_MAX`: `compila.py` riga 26 (`W_MAX` 32768 parole, cioè 64 KiB) e riga 79;
   - "una memoria non si divide fra core": `PROGETTO-fase2.md` riga 60;
   - "la memoria di lr10 non è nota": `NUMERI.md` righe 83-84.
5. **§9, orari e registro.**
   - Commit alle 16:01 (prima versione), 16:14, 16:25 e 16:35 (giro 3).
   - `~/.claude/skills/gstack` creata alle 15:52:06, versione 1.112.1.0, `git status` pulito (non modificato).
   - I verdetti dei giri 1-3 nella tabella sono quelli dei rapporti in `gstack/` (li ho riletti tutti e sei).
6. **Numeri vecchi altrove.** Ho cercato con `grep` in `docs/` (fuori da `gstack/`) queste stringhe: "31-181",
   "118-345", "62-181", "31-91", "3,0-6,6", "2.017", "è sbagliato per", "STIMATO solo il numero", "Oggi il limite
   sono". Non resta niente. Nessun altro documento cita i numeri di CAPACITA.md.
7. **Prove con dati cambiati** (passo QA, su copie in `/tmp/rev4`):
   - `numeri_ist_max` 6000 e `numeri_carico` 2386: Python e awk danno tutti e due "1629-2484". Il tetto nuovo si
     calcola davvero dai dati, nei due modi.
   - `casi_core` scritto "320 266 398": i due programmi non danno più lo stesso risultato (rilievo B1).
   - `fpga 4`: Python tiene 8 FPGA nel §5b e per le copie di Gemmini, awk no (nota N1; il difetto c'era già prima).

## Rilievi del giro 3: corretti davvero?

| Rilievo del giro 3 | Stato | Prova |
| --- | --- | --- |
| gstack M1 MEDIO: rapporti con il massimo C2 (32,3 M) | corretto | `capacita.py` riga 218 usa `c3[1][3] * g_max` (C3 a 320 core, 28,3 M); awk riga 88 usa `Fn * cg * t8 * gmax`. CAPACITA.md righe 70-71 e 231-232: 35-181 e 134-345; il §1 punto 4 ora dice 3,0-6,5 (riga 59) |
| gstack M2 MEDIO: "oggi a 1 FPGA, STIMATO solo il numero di core" | corretto | riga 50: "STIMATO: carichi misurati su chip fino a 123.145 operazioni e fino a 80 core, portati a 266-320 core per FPGA" |
| gstack B1 BASSO: §0 senza il dato 1.292 | corretto | righe 21-23 |
| gstack B2 BASSO: 718 scritto a mano | corretto | `capacita.py` riga 174: `{car['r64']:.0f}` |
| esterno M1 MEDIO: "limite misurato" a 8 FPGA | corretto | riga 45: "(MISURATO sul 64 core, STIMATO il passaggio a 266-320 core per FPGA)" |
| esterno M2 MEDIO: "il conto diretto è sbagliato" | corretto | §5 righe 177-183 ("non si può ancora escludere", 9,8, O3); §0 righe 37-38 |
| esterno M3 MEDIO: condizione sulla memoria di lr10 | corretto (resta un pezzo, B3) | §0 riga 36, §1 punto 5 righe 60-62, tabella §7 riga 230, O7 riga 256 |
| esterno B1 BASSO: limite dei registri anche per i Rocket a 1 FPGA | corretto | §3 righe 118-121 |
| esterno, note: BRAM 2.017; §9 vuoto; A4 (stime di NUMERI) | corretto | `dati.txt` riga 6 (2016); §9 righe 258-277; §3 righe 129-131 e §1 punti 4-5 |

## Rilievi (ognuno con la prova)

### B1. BASSO: in `capacita.py` il massimo per i rapporti dipende dall'ordine di `casi_core` (nuovo in questo commit)

- **Dove:** `capacita.py` riga 218: `pmax = ..., c3[1][3] * g_max`. `c3[1]` è il secondo valore di `casi_core` tolto 398.
  awk (riga 87) prende invece il più grande: `if (cc[j] != 398 && cc[j] > cg) cg = cc[j]`.
- **Prova:** con `casi_core 320 266 398` in una copia di `dati.txt`:
  - Python stampa "capacita in porte usata per i rapporti: 11.0 M (minimo livello B) - 23.5 M", e "SoC 1 miliardo:
    42-91 volte", "ZeBu: 161-345";
  - awk stampa "SoC 1 mld: 35-91 volte; 2 mld: 71-181; ZeBu5: 134-345".

  I due modi non sono più d'accordo. Anche le righe "limite di oggi" e "C3" di Python escono rovesciate
  ("sotto 5.88-4.89 M").
- **Effetto oggi:** nessuno. `dati.txt` riga 18 ha "266 320 398", in ordine crescente.
- **Correzione:** usare `max(c3, key=lambda t: t[1])`, oppure ordinare `C2`.

### B2. BASSO: il carico 2.296 è dato come RIPORTATO anche per la stima delle istruzioni, ma la fonte non lo dice

- **Dove:**
  - `dati.txt` riga 37: `numeri_carico 2296 RIPORTATO fase2/NUMERI.md righe 98-100`;
  - CAPACITA.md righe 129-130: "4.290-5.112 istruzioni sul core più carico e 3.934-4.070 parole, a 2.296 operazioni
    per core".
- **Fonte:** `NUMERI.md` riga 99 dice "4.290-5.112 istruzioni sul core più carico **a 256-266 core per FPGA**". Solo
  la riga 100 dice "3.934-4.070 parole **a 2.296 operazioni per core**". Anche il commit `62607ec` dà le istruzioni
  solo "a 256-266 core per FPGA".
- **Un indizio sul carico vero:** lr10 a 266 core chiede 1.934-2.296 operazioni per core. Facendo 4.290 / 1.934 si
  ottiene 2,218; facendo 5.112 / 2.296 si ottiene 2,227: quasi lo stesso numero di istruzioni per operazione. È
  probabile che la stima vada da 1.934 a 2.296 operazioni per core, e non stia tutta a 2.296.
  - Con questa lettura il tetto dalle istruzioni è 4.096 × 1.934 / 4.290 = 1.847 e 4.096 × 2.296 / 5.112 = 1.840.
  - Il programma invece calcola 2.192 con 4.290 (non stampato).
- **Effetto:** nessuno sui numeri stampati. L'intervallo 1.840-2.391 resta lo stesso: il minimo viene da 5.112 a
  2.296, il massimo dalle parole (3.934 a 2.296, che è la frase della fonte).
- **Correzione:** in `dati.txt` scrivere STIMATO per il carico della stima delle istruzioni. Nel §3 citare la fonte
  così com'è ("a 256-266 core per FPGA").

### B3. BASSO: la conclusione del §7 dice "lr10 a 320 core per FPGA" senza la condizione sulla memoria (resto di M3 esterno)

- **Dove:** CAPACITA.md righe 237-239: "dopo il salvataggio dei registri si arriva a circa 18-28 milioni (tetto dal
  64 core), cioè lr10 a 320 core per FPGA; un chip da miliardi di porte no."
- **La prova:** la stessa cosa, nel §1 punto 5 (riga 61) e nella tabella del §7 (riga 230), ha la condizione "se la
  sua memoria più grande sta in 64 KiB". Qui manca. Se la memoria più grande di lr10 supera 64 KiB, lr10 non si
  compila affatto (`compila.py` riga 79: la memoria è al più `W_MAX` = 32.768 parole).
- **Correzione:** aggiungere "se la sua memoria più grande sta in 64 KiB" anche in questa frase.

## Punti divisi

**Confermati (con il controllo sopra):**
- le due uscite salvate sono identiche ai programmi rilanciati;
- i numeri nuovi del commit (tetti di NUMERI, 3,0-6,5, 35-181, 134-345, 9,8 e lr10 2,0 M, BRAM 2.016) escono da tutti
  e due i programmi;
- il §5 ("non si può ancora escludere") è giusto. Con 9,8 porte per operazione la capacità in porte sale di 2,0-2,6
  volte: il chip da miliardi di porte resta fuori (circa 17-90 volte invece di 35-181), e lr10 scende a 2,0 M
  operazioni. Quindi "le conclusioni del §1 non cambiano verso" regge;
- §1 punto 5: con il tetto 1.840 di NUMERI, a 320 core il 77% del bisogno (1.608-1.908) sta sotto il tetto:
  (1.840 − 1.608) / (1.908 − 1.608) = 0,77. A 266 core il bisogno (1.934-2.296) sta tutto sopra. "Quasi tutto" è un
  po' forte, ma il documento lo segna come STIMATO e lo manda a O2;
- §9: orari, versione di gstack e verdetti dei giri 1-3;
- nessun numero vecchio rimasto;
- `gstack-review-read`: nei giri prima nessun rilievo è "skipped", quindi non ho soppresso niente.

**Corretti (con la prova):** tutti i rilievi del giro 3 (tabella sopra). M3 esterno è corretto in quattro punti su
cinque; il quinto è B3.

**Aperti (si decidono con una misura, non sono errori):**
- **A1.** Porte per operazione: 3,7-4,9 o fino a 9,8. Si decide con O3 (Yosys sul Rocket grande).
- **A2.** Tetto del programma a 8 FPGA: 2.277 (lineare). Le stime di NUMERI danno 1.840-2.391. Si decide con O2.
- **A3.** Memoria più grande di lr10 (O7).
- **A4.** Core veri per FPGA, 266-320 (O1). Programma condiviso nel core (O5).

**Note senza voto:**
- **N1.** In `capacita.py`, la riga 171 (`lr10_ops[0] / (8 * C)`) e la riga 214 (`8 * copie[...]`) usano 8 scritto a
  mano, invece di `v["fpga"]`. Con `fpga 4` Python stampa ancora "1934-2296", mentre awk stampa "3868-4592". Le
  righe c'erano già in `78516b8`. Oggi l'effetto è zero, perché le FPGA sono 8.
- **N2.** Nel §1 punto 6 "11-28 milioni di porte, dal livello più basso" vuol dire il minimo del livello B (così è
  scritto nell'uscita Python). Il livello più basso del §4 è "Provato", 5,5 M. La capacità di oggi non è nota: sta
  fra 5,5 M (provato) e meno di 28,6 M (limite). Con 5,5 M i rapporti salgono a 182-364 (SoC) e 692 (ZeBu). La
  conclusione "non ci sta" non cambia.

## Passi della skill: come sono stati fatti

| Passo | Come |
| --- | --- |
| Preambolo, `gstack-skill-load preamble`, `gstack-skill-start` | eseguiti (`SKILL_START_PROTO: 1`, `SESSION_KIND: interactive`). La domanda sulla telemetria non l'ho fatta: niente domande all'utente, e la risposta consigliata manderebbe dati fuori. La telemetria resta `off` e non ho cambiato la configurazione. *Deciso da Claude, da rivedere* |
| Step 0: base | data a mano (`78516b8`, dall'incarico), non da `origin`/PR. HEAD = `10dee94` |
| Step 1: `gstack-contributor-mode`, `gstack-review-log --start` (review ed edge-case-audit), `gstack-review-precision select --all-specialists`, `gstack-gate-diff` | script eseguiti. `CONTRIBUTOR_MODE: off` (nessuna PR). `select`: `multi-agent`, 10 specialisti, 476 righe (solo `capacita/`) |
| Step 1.5: piano e deriva | nessun piano legato al ramo. L'intento è nel messaggio del commit 10dee94 e nei rilievi del giro 3. Ogni voce del messaggio si ritrova nel diff. Nessuna deriva: sono cambiati solo file di `capacita/` |
| Step 2: checklist | ACTIVE_CHECKLIST dello script, applicata a mano: state-data, boundaries (da qui B1 e N1), sideways sweep (N1, dello stesso tipo del B2 del giro 3), gate, python. Niente concorrenza né sicurezza: due script che leggono un file locale |
| Step 2.5: commenti dei bot | nessuna PR: saltato |
| Step 3.4: `gstack-next-version` | non eseguito: il repository non ha versioni |
| Step 3.5: `gstack-gate-diff`, `gstack-banned-terms` | eseguiti: 0 voci di gate; nessuna lista di parole vietate. Slop scan: non c'è, saltato |
| Step 3.6: learnings, Aside | `gstack-learnings-search`: nessun risultato. `cross_project_learnings` non è impostato: non ho fatto la domanda, i learnings restano del solo progetto (*deciso da Claude, da rivedere*). Aside non c'è (`NEEDS_ASIDE`). Nessuna ricerca web: questo giro usa solo file del repo |
| Step 4: passata principale | a mano: programmi rilanciati; fonti del repo rilette (`NUMERI.md`, commit `62607ec`, `catene-mux.txt`, `compila.py`, `PROGETTO-fase2.md`, `istruzioni-verilator.txt`); orari da `git log` |
| Step 4.7: QA esplorativa | a mano, senza `gstack-qa-evidence` e `gstack-qa-deadline`. Tre prove con dati cambiati su copie in `/tmp/rev4`, confrontando Python e awk. Non c'è un'app da provare |
| Step 4.5: 10 specialisti + cross-cutting | **in linea, senza sotto-agenti** (in questa sessione lo strumento Agent non c'è). Lenti usate: testing (prove con dati cambiati), maintainability e simplification (N1), cross-cutting (coerenza fra §1, §3, §4, §5, §7, §8 e §9: da qui B2, B3 e N2). Security, data-migration, api-contract, design, performance, state-machines: nessuna superficie (`SCOPE_STATE_MACHINE=false`) |
| Step 4.8: audit dei casi limite | in linea: ordine di `casi_core` (B1), numero di FPGA (N1). `CODEX_MODE: not_installed`: nessuna seconda voce esterna |
| `gstack-approval-classes` | non ha letto niente: `origin/78516b8` non esiste in locale |
| `gstack-review-precision gate` | non serve: 0 CRITICAL |
| Step 5: Fix-First | non fatto: per incarico la revisione è in sola lettura. I rilievi restano `open` (*deciso da Claude, da rivedere*) |
| Step 5.0: `gstack-review-read` | eseguito: nessun "skipped" da applicare |
| Step 5.8: registro, `gstack-skill-end` | `gstack-review-log --finish` (review: `issues_found`, 3 informativi, `completed:false`; edge-case-audit: in-host) e `gstack-skill-end`, eseguiti dopo questo file |
