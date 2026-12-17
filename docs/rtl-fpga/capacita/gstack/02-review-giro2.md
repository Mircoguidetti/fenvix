# Revisione gstack `review` (full, `--all-specialists`), giro 2: correzioni di CAPACITA.md e calcoli/ (17/12/2026)

Cosa ho rivisto: `git diff 8e5a640 addf79b` nella cartella `docs/rtl-fpga/capacita/` e il documento intero nel suo
stato finale (HEAD `274e927`: dopo `addf79b` la cartella non cambia). Non ho cambiato nessun file del repository e non
ho fatto commit né push. Ho scritto solo questo rapporto. I miei conti di controllo sono in `/tmp/rev2/verifica2.py`
(fuori dal repo).

## Verdetto

**PULITO**: 0 CRITICO e 0 ALTO provati.

Restano **2 rilievi provati: 1 MEDIO e 1 BASSO**. Il MEDIO c'era già prima di `addf79b` e il giro 1 non l'aveva visto.
Tutti i 14 rilievi del giro 1 (8 del gstack e 6 del revisore esterno) sono **corretti davvero**: lo dimostrano i numeri qui sotto.

Nel formato della skill: `Pre-Landing Review: 2 issues (0 critical, 2 informational)`. Per le regole della skill il
registro è INCOMPLETO (`completed: false`), perché gli specialisti non sono partiti come sotto-agenti e Codex non c'è.
Il controllo è stato fatto tutto, in linea (vedi "Passi della skill").
`Gate edits: none detected (0 listed, 0 read; patterns: RH-1,RH-3,RH-4,RH-12,RH-13,RH-14,RH-15,RH-16; unlisted idioms: none)`.

## Controlli fatti (con il risultato)

1. **Programmi rilanciati.** In `calcoli/`:
   `python3 -I capacita.py dati.txt` (uscita 0, Python 3.13.18) e `awk -f capacita.awk dati.txt` (uscita 0, mawk
   1.3.4). `diff` con `risultato_capacita.txt` e `risultato_capacita_awk.txt` dà **nessuna differenza** in tutti e due i casi.
2. **dati.txt contro le fonti citate.** Tutti uguali:
   - `gem_serie 123145 1 80 si 2951 217064`: `compilatore-corsa.txt` riga 27 dice `serie 80 {"sta": true, ... "parole_max": 2951 ... "istruzioni": 217064`, e la riga 41 dice `"k_minimo": "80"`.
   - La corsa 2 prova 72 (si ferma: "core 19: 2110 registri") e poi 88: non prova 80, come scritto.
   - `gem_serie_no` k 72 e `gem_piccolo` k 44 (3019 / 120187): da `compilatore-corsa-2.txt`.
   - `gem_piccolo_no` k 40 (2193 registri): da `compilatore-corsa.txt`.
   - Somma delle 8 FPGA 1.583.657: ho sommato le 8 FPGA di `sposta-64core-cpp.txt` riga 2, e dà 1.583.657 = 1.504.983 + 78.674. FPGA più carica 203.541.
   - 35.293 / 1.517.711: `RISULTATI-fase1.md` righe 33-34. 32.565 / 1.470.854 / 40.511: `fase2/numeri/dati.txt` righe 9-17.
   - `ISA.md` righe 34-37. `PROGETTO-fase2.md` righe 22-23 e 63-66.
   - `catene-mux.txt` righe 19 e 29 (Rocket grande: k 8 scartato, "in media più di 4096"; k 16 compilato).
   - `t8-64core-k80.txt`: si ferma sui registri.
   - `FONTI-GREZZE.md` riga 17 (p150 con 120 tile) e riga 58 (SoC1 e SoC2). `ANALISI.md` riga 153 ("Sono SoC Samsung, non chip IA").
   - Il limite di 4.096 riguarda le parole di programma per core, non il VCPL: `compila.py` riga 120,
     `len(p) > P_MAX`. Quindi il tetto calcolato da `parole_max` è giusto.
3. **CAPACITA.md contro le uscite.** Ho controllato ogni numero dei §1-§7 contro le uscite: tutti coincidono.
   - §1: 3,0-6,5 M; 11-32 M porte; 129-284 / 59-154 core; 0,41-0,90 M; 1,5-4,4 M; 18-39; 2.141-2.542 e 1.780-2.113; 2.873 e 2.137; 31-181; 118-345; 24-32 copie; 319/354/375 e +20/+33/+41%.
   - §2, §3 e §4: tabelle intere.
   - §5: 4,09-4,86, 3,73-4,42, 9,8, 2,2.
   - §6: 31,9%, 46,9%, 66,5/200 e 80/240 MiB, 9.735, 99,3% e 99,2%, la tabella G con +48% e +5%.
   - §7: 0,46-0,60 M, 2,52.

   Rilievo 2: dieci numeri escono solo da Python.
4. **Rilievi del giro 1: prova che sono corretti.**

   | Rilievo giro 1 | Stato | Prova |
   | --- | --- | --- |
   | gstack 1 / est. R3: lr10 senza il costo 1,107 | corretto | uscita Python §5b e awk riga 39: "2141-2542 (con costo)"; CAPACITA.md riga 47 |
   | gstack 2 / est. R1: Gemmini 16×16 k 80 | corretto | dati.txt riga 28; uscite: carico 1539, tetto 2137, copie 3/4, rapporti 31-181 e 118-345. `grep` di 1.399, 1.982, 31-200, 379, "24 nelle" in tutta la cartella: nessun risultato |
   | gstack 3 / est. R2: "SoC IA" | corretto | righe 53-56, 199, 222; dati.txt `soc_porte_*`. Fonte riletta: "a pair of intricate SoCs (An Automotive chipset and an Exynos Premium Mobile SoC)"; non dice mai AI, NPU o neural |
   | gstack 4: guadagno per chip senza copie | corretto | righe 60-64 e 162-164: "per un chip con un solo core G = 1 e il guadagno è zero"; Gemmini "non misurata" |
   | gstack 5 / est. R4: FPU e memoria virtuale | corretto | riga 131-132 |
   | gstack 6: sette numeri fatti a mano | corretto | 29-35, 1,5-4,4, 18-39, +20/+33/+41/+5%, 9.735, 2,52: ora sono in tutte e due le uscite (py righe 54-55, 69-78, 31, 82; awk righe 36-37, 43-53, 57) |
   | gstack 7: awk non legato ai dati | corretto | ho rifatto la prova del giro 1 su una copia con k 88 e `bram36_tutte` 1500. Python e awk ora danno gli stessi numeri: BRAM 312/375, copie 3/3, livello B 10,0-31,7 M, SoC 31-200 |
   | gstack 8 / est. R6: 97 core e 140 tile | corretto | dati.txt riga 45 è STIMATO. Parendi (riletto): "lrN is similar to srN, but we use large cores with an FPU and VM". Tenstorrent: arXiv 2611.04740 (riletto) dice "Hardware results are measured on a Blackhole accelerator which reports 120 Tensix tiles"; il massimo dell'architettura è 140 |
   | est. R5: awk rifà solo una parte | **corretto in parte** | vedi rilievo 2 |

5. **Fonti pubbliche rilette oggi con WebFetch.** Parendi (arXiv 2403.04714v2): "sr15 and lr10 have about 20 million
   gates (excluding SRAMs)", "sr2 and lr2 to have about 200 and 320 thousand gates". Samsung DVCon India 2024: frase
   sopra, "SoC1 (1Billion Gates) SoC2 (2Billion Gates)". arXiv 2611.04740: frase sopra. Le altre fonti (Manticore, Gemmini, ZeBu,
   FoldSim, NVDLA) le avevano già controllate tutti e due i revisori del giro 1, e le loro frasi nel documento non
   sono cambiate. Solo "CPU (Rocket, 1 core)" ora è citata con le parole della fig. 6a, come aveva riportato il giro 1.

## Rilievi (ognuno con la prova)

### 1. MEDIO: la conclusione del §7 "un sottosistema fino a circa 20-30 milioni di porte ci sta" va oltre i numeri del documento

- Dove: `CAPACITA.md` righe 204-206. La frase c'era già in `8e5a640`; `addf79b` ha cambiato solo la fine
  ("un chip da miliardi di porte no"). Il giro 1 non l'ha vista.
- Il documento si contraddice. Il §1 punto 5 (riga 59) dice "lr10 (20 milioni) è il pezzo più grande che ci
  sta, **con il lavoro del punto 3**" (il salvataggio dei registri, "non ancora scritto"). La tabella del §7 (riga
  198) dice che lr10 è "**Al bordo**". Il §7 invece dice che 20-30 milioni "ci sta", senza condizioni.
- Prova con i numeri del documento (`/tmp/rev2/verifica2.py`):
  - un chip da 30 M porte è 30 M / 4,86 - 30 M / 3,73 = **6,17-8,05 M operazioni**;
  - la capacità più alta del documento è 6,53 M (oggi, Rocket, 320 core) e 6,64 M (tetto del programma, con 960 URAM
    e dopo il salvataggio dei registri);
  - quindi 30 M ci sta solo nel caso più favorevole su tutto (4,86 porte per operazione, chip come Rocket, 960 URAM,
    lavoro del punto 3 fatto). Con 3,73 porte per operazione lo stesso tetto dà 24,8 M porte;
  - per un chip come Gemmini 16×16 il massimo è 17,3 M porte oggi e 24,0 M al tetto (uscita Python §5, righe B1 e C1 a 320).
- Correzione: scrivere come al §1. Oggi ci stanno con certezza 5,5-7,1 M porte (provato). Fino a circa 11-32 M
  porte (STIMATO) a seconda del chip, solo se il carico misurato a 1 FPGA regge a 8 FPGA. lr10 (20 M) ci sta solo dopo il
  salvataggio dei registri. Nessuna conclusione del §1 cambia.

### 2. BASSO: "Ogni numero di questo documento esce da tutti e due" non è vero per dieci numeri

- Dove: `CAPACITA.md` righe 11-12 (frase nuova in `addf79b`) e `capacita.py` riga 3 ("Ogni numero di CAPACITA.md esce
  da qui (e da capacita.awk)").
- Prova (`grep` nelle due uscite salvate): questi numeri ci sono in `risultato_capacita.txt` e **mancano** in
  `risultato_capacita_awk.txt`:
  - 1,0767 e 1,0282 (§3 riga 108-109: "1,077 ... 1,028");
  - 22.830 e 23.530 (§4 riga 129);
  - 1,384, 1,030, 1,763 e 1,088 (§3 righe 105-106);
  - 4,1-4,9 M operazioni di lr10 (§4 riga 129, §7 riga 198; awk calcola il valore ma non lo stampa);
  - 4,25 KiB (§6 riga 155).

  awk dà 1,1071 con un'altra formula, ma non le due parti.
- I numeri sono giusti: li ho rifatti a parte (`/tmp/rev2/verifica2.py`: 1,07669; 1,02821; 22.830,0; 23.530,4;
  1,3838; 1,0304; 1,7627; 1,0876; 4.115.756-4.885.496; 4,25). Quindi è un difetto di metodo, non di numeri. È quello
  che resta del rilievo R5 del revisore esterno, corretto solo in parte. Ora però il documento lo dichiara come fatto.
- Correzione: aggiungere queste stampe a `capacita.awk` (sono 3-4 righe) e rigenerare l'uscita, oppure togliere la frase.

## Punti divisi

**Confermati (con il controllo sopra):**
- tutti i numeri di `dati.txt`; uscite identiche ai programmi;
- tutte le tabelle e i numeri dei §1-§7, salvo la frase del rilievo 1;
- k 80 di Gemmini 16×16 MISURATO con la fonte giusta (riga 27, `k_minimo` riga 41);
- il carico che serve a lr10 con il costo 1,107;
- lr10 "al bordo" con i due tetti (2.873 sopra 2.542; 2.137 sopra 2.113 a 320 e sotto 2.141 a 266);
- SoC Samsung non IA, con la fonte riletta;
- guadagno della condivisione solo per chip di copie;
- 97 core STIMATO; 120 tile Tensix con la fonte riletta;
- secondo modo legato ai dati (la prova con i dati cambiati dà gli stessi numeri nei due modi);
- `gstack-review-read`: nessun rilievo "skipped" nei giri prima, quindi nessuno è stato soppresso.

**Corretti (con la prova):**
- rilievo 1: "20-30 milioni ci sta" diventa "5,5-7,1 M provato; 11-32 M STIMATO se il carico regge a 8 FPGA; lr10 dopo il salvataggio dei registri";
- rilievo 2: "ogni numero da tutti e due" diventa "dieci numeri solo da Python" (da aggiungere ad awk).

**Aperti (si chiudono con una misura, non con la lettura):**
- Una nota, non un errore. Le righe "Oggi" del §4 (carico 2.825 di Rocket) usano carichi misurati a 1 FPGA. A 8 FPGA
  l'unica corsa sopra 718 (2.298 sul 64 core) oggi si ferma sui registri. Il documento lo dice (righe 48-49 e
  126-127), ma alla riga 126 scrive "non ancora provato" quando in realtà è "provato a 2.298, non riesce". Lo chiude O2,
  cioè le corse k 80 e k 96 dopo il salvataggio dei registri.
- Restano gli aperti O1-O6 del documento.
- Se k 80 di Gemmini 16×16 è ripetibile: la si può rifare con il compilatore di oggi, ma è una compilazione nuova e chiede il sì di Mirco.
- Nessuna fonte dice se le "porte" di Parendi e quelle di ZeBu sono la stessa unità.

## Passi della skill: come sono stati fatti

| Passo | Come |
| --- | --- |
| Preambolo, `gstack-skill-start` | eseguito (`SKILL_START_PROTO: 1`). Domanda sulla telemetria: non fatta, nessuna domanda all'utente; la telemetria resta `off` e non ho cambiato la configurazione. Consiglio "first loop" solo letto. *Deciso da Claude, da rivedere* |
| Step 0-1: base, contributore, `gstack-review-log --start` (review e edge-case-audit) | script eseguiti. La base è data a mano (`8e5a640`, da incarico), non da `origin`; `CONTRIBUTOR_MODE: off` (nessuna PR) |
| `gstack-review-precision select --all-specialists` | eseguito: ACTIVE_CHECKLIST, `multi-agent`, 10 specialisti. Ha contato `8e5a640..HEAD` (1.307 righe, compresa `ordine-uvm`); a mano ho ristretto l'esame alla cartella `capacita/` e a `addf79b` |
| Step 1.5: piano | nessun piano legato al ramo; lo scopo è la domanda di Mirco. Nessuna deriva |
| Step 2: checklist | ACTIVE_CHECKLIST dello script (state-data, boundaries, sideways, concurrency, gate, approval, python) applicata a mano |
| Step 2.5: commenti dei bot | nessuna PR: saltato |
| Step 3.4 `gstack-next-version` | non eseguito: il repository non ha versioni |
| Step 3.5: `gstack-gate-diff`, `gstack-banned-terms` | eseguiti: 0 voci di gate; nessuna lista di parole vietate. Slop scan: non c'è, saltato |
| Step 3.6: learnings, Aside | `gstack-learnings-search`: nessun risultato. `cross_project_learnings` non impostato: nessuna domanda, restano del solo progetto (*deciso da Claude, da rivedere*). Aside assente (`NEEDS_ASIDE`): usato WebFetch (3 fonti rilette) |
| Step 4: passata principale | a mano: programmi rilanciati, fonti del repo e conti rifatti in `/tmp/rev2/verifica2.py` |
| Step 4.7: QA esplorativa | a mano, senza `gstack-qa-*`: prova con dati cambiati (k 88, BRAM 1500) su una copia in `/tmp/rev2/pert`, con Python e awk confrontati. Le sezioni QA (`exploratory.md`, `scope.md`) non le ho lette: non c'è un'app da provare |
| Step 4.5: 10 specialisti + cross-cutting | **in linea, senza sotto-agenti** (lo strumento Agent non c'è in questa sessione). Ho letto le liste di testing, maintainability, cross-cutting e simplification e le ho applicate io (da qui il rilievo 2: commento/docstring non vero). Security, data-migration, api-contract, design, performance, state-machines: nessuna superficie (documenti e due script che leggono un file locale) |
| Step 4.8: audit dei casi limite | in linea; nessun rilievo nuovo oltre ai due. `CODEX_MODE: not_installed`: nessuna seconda voce esterna |
| `gstack-approval-classes` | non ha letto niente: `origin/8e5a640` non esiste in locale |
| `gstack-review-precision gate` | non serve: 0 CRITICAL |
| Step 5: Fix-First | non fatto: revisione in sola lettura per incarico. I rilievi restano `open` (*deciso da Claude, da rivedere*) |
| Step 5.0: `gstack-review-read` | eseguito: nessun "skipped" da applicare |
| Step 5.8: registro, `gstack-skill-end` | `gstack-review-log --finish` scritto (review: `issues_found`, 2 informativi, `completed:false`; edge-case-audit: in-host, `clean`, completato); `gstack-skill-end` eseguito |
