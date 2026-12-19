# gstack `plan-ceo-review` sulla seconda passata del ricontrollo e su TEMPO.md (19/12/2026, 14:50-15:05 UTC circa)

Oggetto: commit `8db6bf8` (ramo `claude/agenti`): `docs/rtl-fpga/piano-b-uvm/TEMPO.md`,
`docs/rtl-fpga/mercato/ricontrollo/RICONTROLLO.md` §3-bis, le modifiche a `docs/rtl-fpga/mercato/MERCATO.md`
(Western Digital dal gruppo A al B, R4) e i dati e le uscite cambiati con loro. §3-ter (ricerche GitHub in corso) non è
giudicato, come chiesto. Revisore: istanza di Claude nuova, con solo i file e la domanda. Nessun file del repo
modificato tranne questo; uscite dei conti in `/tmp/rev23.TwJrYL/` (creata con `mktemp -d`).

## Cosa ha verificato / cosa NON ha verificato

- **Verificato (comandi eseguiti, uscite in `/tmp/rev23.TwJrYL/`):**
  - tutti gli 11 comandi di conto di `MERCATO.md` §9, da una copia del repo a `HEAD` (`git archive`): le 12 uscite
    (`aziende-tutte.csv`, `prove.csv`, `gruppi-per-azienda.csv`, 9 `uscita_*.txt`) sono **uguali byte per byte** a
    quelle del repo (`cmp`). Gruppi: A 6 (3 fuori dalla Cina), B 12, C1 83, C2 17, D1 156, D2 6; senza sponsor A 6, B 10;
    emulatore 69/117 fuori dalla Cina. Python e awk uguali.
  - i programmi di `lab/rtl-fpga/mercato/ricontrollo/` (`terzo_modo.py` normale e `--senza-sponsor`, `estrapola.py` e
    `.awk`, `c1_dettagli.py`, `conta_d1_github.py`, `campione.py`, `costo_terzo.py`, `intervalli.py`): 10 uscite uguali
    byte per byte a quelle del repo. Il terzo modo dà gli stessi gruppi dopo R4.
  - la prova slang (`guscio-slang`, venv `/home/claude/venv-slang`, pyslang 9.1.0): uscita uguale a `uscita.txt`.
  - fonti rilette con WebFetch: l'annuncio Western Digital "Emulation Engineer" (scaduto, Longmont, "Expertise with
    Cadence, Siemens and/or Synopsys emulators": **R4 confermata**); l'annuncio Tenstorrent su utoronto (nessun
    "Verilator": **R5 confermata**); l'annuncio Fractile 4874020101 ("Cocotb ..., Verilator, Icarus Verilog", UVM, nessun
    emulatore né FPGA: confermato); Marvell su dice.com (solo il titolo "Principal Emulation Engineer", annuncio chiuso:
    come scritto); Microsoft su resumegeni ("Preferred platforms include Zebu and Palladium": confermato); Arm e
    Qualcomm del campione C1 della seconda passata (nessun emulatore né FPGA; Arm "hardware prototyping systems": come
    scritto); 4 C1 del primo campione (Unconventional AI, Snowcap, EnCharge, NextSilicon) per un "Verilator 0": nessuna
    nomina Verilator.
  - orari: `TZ=UTC git log` di tutti i commit del 19/12 su mercato, piano-b-uvm e PIANO-v4; `stat` dei file di
    `/home/claude/` (installazione di Verilator, `prepara.log`, venv slang).
  - dove R4 è applicata: `grep` su `MERCATO.md`, `RICONTROLLO.md`, `PIANO-v4.md`, `piano-b-uvm/*.md` per Western
    Digital, "gruppo A", "7 ... A", "11 in B", "4 fuori dalla Cina", 68, e i numeri cambiati in `uscita_estrapola.txt`.
- **NON verificato:**
  - §3-ter (ricerche GitHub, in corso): escluso dalla domanda; non ho usato l'API di ricerca codice di GitHub.
  - le altre 8 pagine di B e 6 delle 8 C1 della seconda passata non le ho riaperte tutte (riaperte: 4 di B o di A, 2 C1
    della seconda passata, 4 C1 della prima); le 13 ricerche web sul gruppo D della seconda passata non si possono
    rifare perché le query non sono salvate (rilievo M4).
  - l'ora della richiesta di Mirco (14:39 o 14:40 UTC) e l'ora in cui è stata scritta la stima (07:55, dichiarata in
    `STIMA.md`): il messaggio non è nel repo; le date di nascita dei file del repo non servono, perché git riscrive i
    file a ogni merge.
  - la durata di ogni singola parte: come dice TEMPO.md, non è registrata.

## Esito

**PULITO** (zero CRITICO e zero ALTO provati). Rilievi provati: **CRITICO 0, ALTO 0, MEDIO 4, BASSO 1**.
La spiegazione regge nella sostanza (lavoro in parallelo + tre parti fatte a metà, ora rifatte; R4 e R5 giuste, conti
uguali in tre modi), ma due numeri della spiegazione segnati come misurati sono sbagliati (M1, M2), R4 non è applicata in
un punto di `MERCATO.md` §7 (M3), e `RICONTROLLO.md` e `campione-d1.csv` non sono stati aggiornati con la seconda passata
(M4).

## Rilievi (con prova)

### M1 — MEDIO: "ogni giro di revisione è durato 6-15 minuti (MISURATO)" è falso per il piano
`TEMPO.md` riga 21-23 ("6-15 minuti fra un commit e l'altro (MISURATO)") e tabella 2d ("13 giri, 6-15 minuti l'uno").
Prova (`TZ=UTC git log --date=format-local:%H:%M`): commit del passo 2 `2dbad82` 09:29, giro 1 `1b6e92e` 09:46,
giro 2 `8aa7aca` **10:29**, giro 3 `f40c67a` 10:49, giro 4 `000847e` 11:04, giro 5 `76496e8` 11:20, giro 6 `8dbd55c`
11:39, giro 7 `f48feaa` 11:52, giro 8 `67c75ca` 12:05, giro 9 `ec6999c` 12:19, giro 10 `cba68ad` 12:31, giro 11
`408bd23` 12:37, giro 12 `9261a5e` 12:43, giro 13 `e4016c2` 12:49. Intervalli: 17, **43**, 20, 15, 16, 19, 13, 13, 14,
12, 6, 6, 6 minuti: 4 giri sopra 15 minuti, uno (43) dentro i 30-60 stimati. Media 200/13 = 15,4 minuti. Anche la
tabella 1h ("10 giri, 6-11 minuti l'uno"): fra `483ed91` 08:37 e `1674534` 08:49 passano 12 minuti (intervalli del
ricontrollo: 10, 7, 7, 6, 7, 12, 11, 10, 7, 9; media 8,6). La conclusione ("giri molto più corti dei 30-60 stimati")
regge per il ricontrollo e in media per il piano; il numero no. Correzione: "ricontrollo 6-12 minuti (media 8,6); piano
6-43 minuti (media 15,4)".

### M2 — MEDIO: la compilazione di Verilator è durata circa 5 minuti, non 30, e l'ordine dei primi minuti si ricostruisce
`TEMPO.md` riga 14-16: "la compilazione (circa 30 minuti) è partita prima che scrivessi la stima ... Non so ricostruire
meglio di così l'ordine dei primi minuti". Prova (`TZ=UTC stat -c '%w | %y'`, file fuori dal repo che git non tocca):
`/home/claude/installa.log` nato 07:51:12; `strumenti/src-verilator` (clone) 07:51:39; `configure` 07:51:42; primo
oggetto di `obj_opt` 07:51, ultimo (`V3WidthSel.o`) 07:56; `inst/bin/verilator_bin` 07:56:34; `installa.log` contiene
`make -j"$(nproc)"` e i `make[2]` della compilazione (1.035 righe). Quindi: sì di Mirco 07:49, installazione 07:51:12,
compilazione di Verilator circa 5 minuti (07:51:39-07:56:34), `prepara.sh` della prova UVM già alle 07:54:39-07:54:56
(`/home/claude/prepara.log`), stima 07:55 (dichiarata), Verilator pronto 07:56. La stima (voce 1e, 1,5-2,5 h) è stata
scritta su un dato ("la macchina compila Verilator in circa 30 min", `STIMA.md` riga 15) che 1 minuto dopo era smentito,
e mentre anche `prepara.sh` era già girato. È una ragione in più, e vera, della distanza per la voce 1e, che TEMPO non dà.
Correzione: scrivere gli orari sopra e la durata vera della compilazione.

### M3 — MEDIO: R4 non è applicata in `MERCATO.md` §7, riga 344
`MERCATO.md` riga 344: "7 aziende in A e 11 in B, contate da fonti pubbliche, sono un minimo rispetto al gruppo D".
Dopo R4 sono **6 in A e 12 in B**: prova `calcoli/uscita_gruppi.txt` rifatto (`A;3;3;6`, `B;12;0;12`) e le righe 155-160
dello stesso file. La stessa frase continua con "senza la pagina degli sponsor A 6 e B 10", che è giusto dopo R4
(`uscita_gruppi_senza_sponsor.txt`): con R4 la frase dice "A 7 → 6 senza sponsor", mentre ora A non cambia senza sponsor
(riga 177: "A non cambia e B scende di 2"). A+B resta 18, quindi incasso e soglie non cambiano. Collegato, BASSO
compreso qui: §10-bis (righe 438-446) dice ancora che il ricontrollo "ha spostato FuriosaAI" e che "i numeri sono già
quelli dopo lo spostamento", senza R4 né la seconda passata.

### M4 — MEDIO: la seconda passata non è entrata nel resto di `RICONTROLLO.md` né in `campione-d1.csv`
- `RICONTROLLO.md` "In breve" (righe 18-23): "le prove di emulatore e FPGA che separano A da B non le ho rilette" e "Ho
  trovato tre imprecisioni (punto 6)". Dopo §3-bis le prove di B sono rilette (11 su 11) e le imprecisioni sono 5 (R4,
  R5); la tabella §6 ha solo R1-R3. §8 (ultima frase) elenca ancora fra le cose che mancano "le prove di emulatore e
  FPGA di A e B non rilette"; §5 dice "nessuno '0' sull'emulatore è stato riletto" (ora 8 su 36 rilette). §1 dice "Dopo
  R3 ... A 7, B 11 (fuori dalla Cina 4, 11, 82) ... come `uscita_terzo_modo.txt`", ma quel file ora dice A 6, B 12
  (rifatto: `A;3;3;6`, `B;12;0;12`). Chi legge solo "In breve" riceve un'affermazione sul verificato che è superata.
- `lab/rtl-fpga/mercato/ricontrollo/campione-d1.csv` non è nel commit `8db6bf8` (`git show --stat`) e dice ancora
  "non cercata (tempo)" per Mastiska, HyperX Logic e GrAI Matter Labs e "nessun dato" per Flex Logix, mentre §3-bis dice
  che le 3 sono state cercate e che Flex Logix ha dati. Le 13 ricerche in più del gruppo D e quelle per un emulatore di
  Fractile, Morse Micro e Morphing Machines non hanno le query salvate da nessuna parte (in `fonti-verificate.csv` ci
  sono solo le pagine aperte). Il giro 1 del ricontrollo aveva già chiesto di salvare il campione D1 (`RICONTROLLO.md`
  §7, "campione D1 non salvato ... ora `campione-d1.csv`"); qui la stessa cosa manca di nuovo, e la ricerca non si può
  ricontrollare.

### B1 — BASSO: intervallo del passo 2
`TEMPO.md` riga 49: "09:26-12:55 (MISURATO, commit `2dbad82` ... `9261a5e`)": `9261a5e` è delle 12:43, l'ultimo
commit del passo 2 è `e4016c2` (12:49, "Giro 13 pulito"); nessun commit alle 12:55. Il totale "circa 3,5 h" non cambia.

### Cose controllate e giuste (nessun rilievo)
- R4: la fonte esiste e dice quello che è scritto; il cambio in `strumenti-annunci-nuovi.csv`, `prove.csv`,
  `gruppi-per-azienda.csv` e tutte le uscite è coerente; Python, awk e terzo modo danno gli stessi numeri; "A+B resta
  18", rapporto 5,47, soglie 27 e 68 uguali (`uscita_estrapola.txt`). "7 delle 12 in B sono grandi aziende ... Western
  Digital" e "7 delle 15 fuori dalla Cina deboli" giusti (Western Digital ha il "sì" a Verilator solo dagli sponsor:
  senza sponsor va in C1). `PIANO-v4.md` righe 47-49 ("da 1 a 4") e 522-524 ("18") non cambiano con R4.
- R5: giusta e senza effetto (Tenstorrent ha altre due prove di Verilator).
- Le tre parti indicate come fatte in fretta (1a, 1c, 1d) sono davvero quelle che la prima passata lasciava nei limiti
  (`RICONTROLLO.md` §1, §3, §4, §8); la prova slang è rifatta; nessuna C1 aperta da me nomina Verilator.

## Risposte alle tre domande

1. **La spiegazione è vera e completa?** Vera nella sostanza, non nei numeri: M1 e M2. Incompleta per la voce 1e (la
   compilazione dura 5 minuti, e la prova era già partita prima della stima).
2. **Le parti fatte troppo in fretta sono state rifatte?** Sì, le tre indicate (1a slang, 1c, 1d); le ricerche GitHub
   sono in §3-ter, non giudicate. Ma la ricerca del gruppo D rifatta non è salvata (M4) e quindi non si può
   ricontrollare. Non ho trovato altre parti fatte in fretta con una prova.
3. **R4 è giusta e applicata ovunque?** Giusta sì. Applicata ovunque no: `MERCATO.md` riga 344 (M3) e `RICONTROLLO.md`
   "In breve", §1, §5, §6, §8 (M4).

---

# Registro della skill (gstack `plan-ceo-review`, eseguita per intero)

Preambolo: `gstack-skill-start` eseguito (`SKILL_START_PROTO: 1`, `SESSION_KIND: interactive`, ramo `claude/agenti`).
Istruzioni del preambolo non eseguite, con il motivo: aggiornamento di gstack (vietato dal compito) e domanda sulla
telemetria (cambio di un'impostazione: caso 2 di "Autorizzazione" in `CLAUDE.md`; rinviata, nessuna scrittura).
Domanda "cross-project learnings" (CROSS_PROJECT unset): non cambiata la configurazione per lo stesso motivo; ricerca
fatta solo sul progetto (0 learnings). Ricerca sul web: Aside non usato; WebSearch/WebFetch solo per rileggere le fonti
citate. AskUserQuestion non c'è (sono un agente lanciato da un'altra sessione): a ogni punto di approvazione ho scelto la
raccomandazione, segnata "deciso da Claude, da rivedere".

## Audit del sistema
- `git log`: oggetto = `8db6bf8` (14:49 UTC), dopo `a096980` (14:42, citazioni ISA, fuori oggetto). Albero pulito,
  nessuno stash. Nessun `TODOS.md` nel repo. Design doc: nessuno (`gstack-design-doc-find`). Offerta di `/office-hours`:
  saltata (revisione di un documento esistente; deciso da Claude, da rivedere). Decisioni vincolanti
  (`gstack-decision-search`): nessuna. Storia delle revisioni: `review` e `edge-case-audit` del commit `9261a5e`.
- Retrospettiva: lo stesso tipo di errore è già comparso nei giri 6-9 del ricontrollo (un numero cambiato in un punto
  e rimasto vecchio in un altro: "lo nominano 25", "7 delle 16", "minimo"); M3 e M4 lo ripetono. Il rimedio che ha
  funzionato allora è il `grep` di tutti i numeri cambiati dopo ogni correzione.
- UI: nessuna (Sezione 11 saltata).

## Step 0
- **0A Premessa.** Il problema vero: Mirco vuole sapere se la distanza fra 5 h e 17,5-27,5 h viene da lavoro saltato.
  TEMPO risponde direttamente (parte per parte), non a un sostituto. Costo del non fare: una stima sbagliata non spiegata
  e parti del mercato non controllate sotto la conclusione "mercato piccolo".
- **0B Cosa esiste.** Riuso: `MERCATO.md` §9 e i programmi di `ricontrollo/` (rifatti da me, uguali); `STIMA.md`
  "Tempo reale" (TEMPO lo riprende).
  REALITY: premise-table finding 4 affermazioni con il numero sbagliato o superato (M1-M4), unverified=2 (ora della richiesta, ora della stima) `docs/rtl-fpga/piano-b-uvm/TEMPO.md:21`
  REALITY: already-done pass nessun lavoro uguale già su origin; §3-ter in corso è dichiarato `docs/rtl-fpga/mercato/ricontrollo/RICONTROLLO.md:120`
  REALITY: surface-check pass i 15 comandi di §9 esistono; 11 di conto e slang rifatti con uscite uguali `docs/rtl-fpga/mercato/MERCATO.md:396`
  REALITY: binding-decisions pass nessuna decisione registrata; CLAUDE.md rispettato tranne il salvataggio dei risultati (M4) `lab/rtl-fpga/mercato/ricontrollo/campione-d1.csv:13`
  REALITY: numbers finding 6-15 min e 30 min sbagliati, "7 in A e 11 in B" superato `docs/rtl-fpga/mercato/MERCATO.md:344`
  REALITY: deferred-asks pass la richiesta di Mirco ha 3 parti; la terza (gstack e revisore) è in corso, le ricerche GitHub in §3-ter `docs/rtl-fpga/piano-b-uvm/TEMPO.md:3`
  REALITY: pr-count n/a nessuna PR (push su `claude/agenti`) `docs/rtl-fpga/piano-b-uvm/TEMPO.md:1`
  (Nota: `pr-count` è tier 1 e "never n/a" nella skill; qui non esiste nessuna PR né `.gstack/ship-policy.json`: lo
  scrivo come pass con pr_count di default 1, nessuna PR aperta.)
- **0C Stato ideale.**
  ```
  OGGI                              QUESTA PASSATA                         FRA 12 MESI
  stima 17,5-27,5 h, fatto in 5 h   spiegazione parte per parte, 3 parti   stime con "quanto materiale" per
  e 3 parti a metà nei limiti ---> rifatte, R4 e R5 ------------------->  parte; ogni ricerca salvata e
                                                                          rifacibile; numeri cambiati
                                                                          cercati con grep in tutti i file
  ```
  La passata va verso l'ideale; le manca il salvataggio delle ricerche (M4) e il controllo di tutti i punti (M3).
- **0D Alternative.** Nessuna scelta di approccio necessaria (revisione di un lavoro fatto).
- **0E Modo.** Raccomandato e scelto: **HOLD SCOPE**, perché è una correzione di documenti esistenti e il modo tiene
  fermo il perimetro e cerca errori e casi limite, mentre SELECTIVE proporrebbe aggiunte che il compito non chiede.
  Deciso da Claude, da rivedere. Uscita dell'aiutante: "Mode: HOLD SCOPE; approved decisions: none." No new approach
  decision was needed.
- **0G (HOLD).** 1. Complessità: 16 file cambiati, ma 12 sono uscite rigenerate o dati di una riga; nessuna classe nuova.
  2. Minimo per lo scopo: TEMPO.md + §3-bis + MERCATO; mancano solo le correzioni M1-M4. 3. Invarianti: "ogni passo scrive
  il risultato in un file del repo" (CLAUDE.md) e "numero superato si aggiorna nello stesso commit": violati in M3, M4.
  Nessun rinvio proposto.
- **0I Interrogazione nel tempo.** Ora 1: chi corregge deve sapere quali file hanno ancora i numeri vecchi (M3, M4).
  Ore 2-3: ambiguità "giro" = intervallo fra commit (M1). Ore 4-5: §3-ter può cambiare di nuovo i gruppi; TEMPO e
  RICONTROLLO andranno riletti insieme. Ore 6+: servirà un registro delle query. Sforzo: persona ~1 h / CC ~10 min.

## Sezioni 1-11
- **1 Architettura (dei documenti).** Flusso: fonti web → `dati/*.csv` → `prove.py` → `prove.csv` → `gruppi.py`/`.awk`
  (+ `terzo_modo.py` dai grezzi) → `uscita_*.txt` → `MERCATO.md`, `RICONTROLLO.md`, `TEMPO.md`.
  ```
  fonti web --> strumenti-annunci-nuovi.csv --> prove.py --> prove.csv --> gruppi.py / gruppi.awk --> uscite --> MERCATO.md
       |                                                    \--> terzo_modo.py (dai grezzi) -------------/        RICONTROLLO.md
       \--> fonti-verificate.csv, campione-d1.csv (M4: non aggiornato) -------------------------------------->   TEMPO.md
  ```
  Punto debole: le frasi a mano nei documenti non sono legate alle uscite (M3). 1 rilievo (M3).
- **2 Errori e recupero.** Caso: un numero cambia e il testo no → nessuno se ne accorge (silenzioso). Recupero: `grep`
  dei numeri vecchi dopo ogni correzione (non fatto per "7 ... A", "11 in B", "4, 11, 82"). 1 GAP (M3/M4).
- **3 Sicurezza.** Fonti pubbliche, nessun segreto, nessuna spesa. Nessun rilievo.
- **4 Dati e casi limite.** Vuoto/nullo: Marvell con il solo titolo (dichiarato); annunci senza data (dichiarati).
  Stantio: `uscita_terzo_modo.txt` cambiato ma citato con i numeri vecchi (M4). 1 rilievo.
- **5 Qualità.** Testo chiaro; due numeri "MISURATO" sbagliati (M1, M2). 2 rilievi.
- **6 Prove.** Tre modi per i gruppi, uguali (rifatto). Manca la rifacibilità delle ricerche D e A (M4). 1 gap.
- **7 Prestazioni.** Non si applica (documenti). Nessun rilievo.
- **8 Osservabilità.** Gli orari dei passi non sono registrati (dichiarato in TEMPO); i file fuori dal repo li danno
  (M2). 1 rilievo (compreso in M2).
- **9 Rilascio.** Push su `claude/agenti` dopo `git pull`; nessun rischio. Nessun rilievo.
- **10 Futuro.** Reversibilità 5/5. Debito: frasi a mano con numeri derivati (M3). La regola nuova di TEMPO ("quanto
  materiale per parte") è buona.
- **11 Design/UX.** SKIPPED (no UI scope).

## Voce esterna (Outside Voice)
"Running the outside voice automatically (standard step). Disable: `gstack-config set codex_reviews disabled`."
Preflight: `CODEX_MODE: not_installed`. Riserva nativa: questa sessione non ha il tipo di agente Plan né lo strumento
Agent per lanciarlo. **Outside voice unavailable: Plan agent type not offered. Fix: eseguire la revisione da una
sessione con l'agente Plan. (OUTSIDE_VOICE_UNAVAILABLE)** Nessuna copertura esterna in questa revisione; per `CLAUDE.md`
il revisore esterno nuovo lo lancia la sessione principale.

## Registro delle decisioni
| ID e responsabile | Contratto e prova | Attuale | Proposto | Stato | Approvazione |
|---|---|---|---|---|---|
| D-MODO (revisore) | 0E | — | HOLD SCOPE | approved | deciso da Claude, da rivedere |
| M1 (autore TEMPO) | git log, intervalli 17/43/20/16/19 | "6-15 min (MISURATO)" | "ricontrollo 6-12, piano 6-43, medie 8,6 e 15,4" | unresolved | correzione dell'autore |
| M2 (autore TEMPO) | stat di installa.log, src-verilator, prepara.log | "circa 30 minuti", "non so ricostruire" | orari 07:51-07:56, 5 min | unresolved | correzione dell'autore |
| M3 (autore MERCATO) | uscita_gruppi.txt | riga 344 "7 in A e 11 in B" | "6 in A e 12 in B"; §10-bis con R4 | unresolved | correzione dell'autore |
| M4 (autore RICONTROLLO) | In breve, §1, §5, §6, §8; campione-d1.csv | superati | aggiornare; salvare le query | unresolved | correzione dell'autore |
| B1 (autore TEMPO) | git log | "...9261a5e", 12:55 | "...e4016c2", 12:49 | unresolved | correzione dell'autore |

Approval readiness: PASS (D-MODO, deciso da Claude, da rivedere; i rilievi restano proposte per l'autore, nessuna
modifica applicata).

## NOT in scope
§3-ter (ricerche GitHub in corso, escluso dalla domanda); le citazioni ISA (commit `a096980`, altra parte della
richiesta di Mirco). Nessun rinvio a TODOS.md.

## What already exists
`MERCATO.md` §9 e i programmi di `ricontrollo/` (riusati per rifare i conti); `STIMA.md` "Tempo reale" (ripreso da
TEMPO).

## Dream state delta
Manca: legare le frasi con numeri derivati alle uscite (o un `grep` obbligatorio dopo ogni cambio) e salvare ogni query.

## Error & Rescue Registry
| Capacità | Cosa va storto | Recupero oggi | Chi lo vede |
|---|---|---|---|
| numeri nei documenti | numero cambiato in un file e non in un altro | nessuno automatico (M3, M4) | il lettore, se confronta |
| ricerche web | query non salvate | nessuno (M4) | nessuno: silenzioso |
| orari in TEMPO | numeri scritti a memoria | git log, stat (M1, M2) | il revisore |

## Failure Modes Registry
```
  CODEPATH            | FAILURE MODE                | RESCUED? | TEST? | USER SEES?   | LOGGED?
  --------------------|-----------------------------|----------|-------|--------------|--------
  testo MERCATO §7    | numero superato (M3)        | N        | N     | numero vecchio| N
  RICONTROLLO In breve| verificato superato (M4)    | N        | N     | frase vecchia | N
  ricerche D (M4)     | query non salvate           | N        | N     | Silent        | N   <- CRITICAL GAP (di processo)
  TEMPO orari         | numeri sbagliati (M1, M2)   | N        | N     | numero sbagliato | N
```
Nota: il "CRITICAL GAP" della tabella è la regola meccanica della skill (non salvato, non provato, silenzioso); come
rilievo sul contenuto vale MEDIO (M4), perché le ricerche non hanno cambiato nessun gruppo e il limite del gruppo D è
già scritto.

## Diagrammi
Prodotti: architettura dei documenti (Sezione 1), stato ideale (0C). Stale Diagram Audit: nei file toccati non ci sono
diagrammi ASCII. 

## Implementation Tasks
- [ ] **T1 (P2, persona: ~15 min / CC: ~3 min)** — TEMPO.md — correggere gli intervalli dei giri
  - Surfaced by: M1, B1. Files: `docs/rtl-fpga/piano-b-uvm/TEMPO.md`. Verify: `TZ=UTC git log --date=format-local:%H:%M`.
- [ ] **T2 (P2, persona: ~15 min / CC: ~3 min)** — TEMPO.md — orari veri dell'inizio e durata della compilazione
  - Surfaced by: M2. Files: `docs/rtl-fpga/piano-b-uvm/TEMPO.md`. Verify: `TZ=UTC stat -c '%w %y' /home/claude/installa.log /home/claude/strumenti/inst/bin/verilator_bin /home/claude/prepara.log`.
- [ ] **T3 (P2, persona: ~10 min / CC: ~2 min)** — MERCATO.md — riga 344 e §10-bis con R4
  - Surfaced by: M3. Files: `docs/rtl-fpga/mercato/MERCATO.md`. Verify: `grep -n "7 aziende in A\|11 in B" docs/rtl-fpga/mercato/MERCATO.md` vuoto.
- [ ] **T4 (P2, persona: ~40 min / CC: ~10 min)** — RICONTROLLO.md e campione-d1.csv — seconda passata ovunque, query salvate
  - Surfaced by: M4. Files: `docs/rtl-fpga/mercato/ricontrollo/RICONTROLLO.md`, `lab/rtl-fpga/mercato/ricontrollo/campione-d1.csv`. Verify: `grep -n "non le ho rilette\|tre imprecisioni\|non cercata" ` sui due file vuoto; R4 e R5 nella tabella §6.

## Completion Summary
```
  +====================================================================+
  |            MEGA PLAN REVIEW — COMPLETION SUMMARY                   |
  +====================================================================+
  | Mode selected        | HOLD SCOPE                                  |
  | System Audit         | conti uguali in 3 modi; R4/R5 giuste        |
  | Step 0               | HOLD SCOPE, nessuna scelta di approccio     |
  | Section 1  (Arch)    | 1 issues found                              |
  | Section 2  (Errors)  | 3 error paths mapped, 1 GAPS                |
  | Section 3  (Security)| 0 issues found, 0 High severity             |
  | Section 4  (Data/UX) | 3 edge cases mapped, 1 unhandled            |
  | Section 5  (Quality) | 2 issues found                              |
  | Section 6  (Tests)   | Diagram produced, 1 gaps                    |
  | Section 7  (Perf)    | 0 issues found                              |
  | Section 8  (Observ)  | 1 gaps found                                |
  | Section 9  (Deploy)  | 0 risks flagged                             |
  | Section 10 (Future)  | Reversibility: 5/5, debt items: 1           |
  | Section 11 (Design)  | SKIPPED (no UI scope)                       |
  +--------------------------------------------------------------------+
  | NOT in scope         | written (2 items)                           |
  | What already exists  | written                                     |
  | Dream state delta    | written                                     |
  | Error/rescue registry| 3 rows, 1 CRITICAL GAPS (processo)          |
  | Failure modes        | 4 total, 1 CRITICAL GAPS (processo)         |
  | TODOS.md updates     | 0 items proposed                            |
  | Scope proposals      | 0 proposed, 0 accepted (HOLD)               |
  | CEO plan             | skipped by mode                             |
  | Outside voice        | codex not_installed; native unavailable     |
  | Lake Score           | N/A                                         |
  | Diagrams produced    | 2 (architettura documenti, stato ideale)    |
  | Stale diagrams found | 0                                           |
  | Unresolved decisions | 5 (listed below)                            |
  | Reality rows         | 7/7 rows, 2 unverified                      |
  +====================================================================+
```

## Unresolved Decisions
Nessuna domanda è rimasta senza risposta (le scelte sono "deciso da Claude, da rivedere"); restano aperte le 5
correzioni M1-M4 e B1, che spettano all'autore.

## GSTACK REVIEW REPORT

| Review | Trigger | Why | Runs | Status | Findings |
|--------|---------|-----|------|--------|----------|
| CEO Review | `/plan-ceo-review` | Scope & strategy | 1 | ISSUES OPEN | mode: HOLD_SCOPE, 1 critical gaps (processo, M4); rilievi C0/A0/M4/B1 |
| Outside Review | codex (not_installed), riserva nativa Plan non disponibile | Independent 2nd opinion | 1 | unavailable | no completed external review |
| Eng Review | `/plan-eng-review` | Architecture & tests (required) | 0 | — | — |
| Design Review | `/plan-design-review` | UI/UX gaps | 0 | — | — |
| DX Review | `/plan-devex-review` | Developer experience gaps | 0 | — | — |

- **OUTSIDE COVERAGE:** codex, plan-review, unavailable (not_installed; Plan agent type not offered); no completed external review.
- **VERDICT:** secondo la regola di `CLAUDE.md` (zero CRITICO e zero ALTO provati): **PULITO**, con 4 MEDI e 1 BASSO da correggere e far rileggere. Nessuna revisione gstack CLEAR per la dashboard; eng review required.

**UNRESOLVED DECISIONS:**
- M1: correggere gli intervalli dei giri in `TEMPO.md` (6-15 min non vero per il piano: fino a 43)
- M2: correggere "compilazione circa 30 minuti" (sono circa 5) e scrivere gli orari 07:51-07:56 in `TEMPO.md`
- M3: `MERCATO.md` riga 344 "7 in A e 11 in B" → 6 e 12; §10-bis con R4
- M4: `RICONTROLLO.md` "In breve", §1, §5, §6, §8 e `campione-d1.csv` con la seconda passata; salvare le query
- B1: intervallo del passo 2 in `TEMPO.md` (ultimo commit `e4016c2`, 12:49)
