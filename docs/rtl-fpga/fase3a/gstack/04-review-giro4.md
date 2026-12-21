# Fase 3a, giro 4: revisione del codice con la skill gstack `review` (full review, `--all-specialists`)

- **Skill:** gstack `review` v1.0.0, `~/.claude/skills/gstack/review/SKILL.md`, gstack al commit `c2a5f2ad63c3`
  (15/12/2026), installato 1.111.7.0. Preambolo condiviso `e9d45b034bd7`. Letti per intero: `SKILL.md`, `sections/`
  (preamble, plan-completion, full-workflow, review-army, edge-case-audit, shared-code-reuse), `checklist.md`,
  `references/` (blocker-gate, secondary-flows, specialist-dispatch), tutti gli `specialists/`, e da `qa/sections/`
  exploratory, scope, system-functional (la skill li chiede al passo 4).
- **Commit rivisto:** `0bb2d7f4` (diff `38bc4197..0bb2d7f4` su `lab/rtl-fpga/fase3a/` e `docs/rtl-fpga/fase3a/PIANO-3a.md`,
  583 righe di diff, 14 file), giudicato nell'insieme: tutti i file di `lab/rtl-fpga/fase3a/` e il piano a quel commit.
  I rapporti in `docs/rtl-fpga/fase3a/gstack/` non sono stati letti.
- **Specialisti (`--all-specialists`):** testing, maintainability, security, performance, data-migration, api-contract,
  design, simplification, state-machines, cross-cutting (più le liste reliability e targeted, lette perché in
  `specialists/`). **Come:** in questa sessione non c'è lo strumento Agent, quindi nessun sottoagente: ogni lista è
  stata applicata da me, una per una, nello stesso filo, dopo il passo critico. Non è la "fresh context" che la skill
  vorrebbe: lo scrivo apertamente. Nessun altro revisore lanciato (come chiesto). Revisore esterno della skill (Codex):
  `CODEX_MODE: not_installed`, non eseguito.
- **Conteggio per voto (rilievi provati):** CRITICO 0, ALTO 1, MEDIO 1, BASSO 3. Nelle etichette della skill:
  2 CRITICAL (l'ALTO e il MEDIO, tutti e due passati da `gstack-review-precision gate`), 3 INFORMATIONAL.
- **Esito:** NON PULITO (1 ALTO).

Punti di approvazione della skill, presi con la raccomandazione: aggiornamento di gstack disponibile (1.113.1.0) non
fatto, perché cambierebbe la macchina; domanda sulla telemetria non fatta, telemetria lasciata spenta; nessun piano
legato al ramo, quindi controllo del piano fatto a mano su `PIANO-3a.md`; correzioni non applicate (revisione in sola
lettura). Tutti: **deciso da Claude, da rivedere**.

## Come ho provato (tutto in `/tmp/giro4-review/`, a 0 €)

- Copia del repository al commit (`git archive 0bb2d7f4`) e copia di `aws-fpga`; nelle copie ho solo cambiato i
  percorsi `/home/claude/ext/aws-fpga` e `/tmp/fnx-3a*` verso `/tmp/giro4-review/`. `TMPDIR=/tmp/giro4-review/tmp`.
- `banco/prove.sh`: **22 su 22 PASSA** (29 s). `aws/test_macchina.sh`: **OK** (38 s). `aws/test_aws_finto.sh`:
  **OK**. `conto/prova_otto.sh`: **OK**. Nessun processo "poweroff -f" rimasto acceso dopo le prove.
- Sonda dello scaricamento sulla macchina: lo stesso `git init / sparse-checkout set sdk shared
  developer_resources/runtime_ami_builder / fetch --depth 1 <commit> / checkout` di `sulla_macchina.sh` r. 40-42, con
  un remoto locale: codice 0, HEAD `c0671419`, `release_version.txt` presente (git 2.43, modo "cone"); poi
  `mkall_fpga_mgmt_tools.sh` in quella copia: codice 0, `fpga-local-cmd` e `lib/so/libfpga_mgmt.so.1` costruiti; lo
  script di installazione XDMA c'è e accetta `-d 0xf001` (r. 60-71).
- Sonde nuove: `sonda_freno.sh` (allarme cancellato dopo una terminazione fallita), `c1-console.txt` (conto nel caso
  C1, costruito con il vero `misura.c` sulla piattaforma finta), `tronca.txt` (chiamata interrotta senza
  `FINE_MISURA`), `candidati.jsonl` (ingresso di `gstack-review-precision gate`).
- Fonti esterne: guida CloudWatch "Stop, terminate, reboot, or recover an EC2 instance"
  (https://docs.aws.amazon.com/AmazonCloudWatch/latest/monitoring/UsingAlarmActions.html) e guida EC2
  (https://docs.aws.amazon.com/AWSEC2/latest/UserGuide/UsingAlarmActions.html): ruolo
  `AWSServiceRoleForCloudWatchEvents` obbligatorio, creato con
  `aws iam create-service-linked-role --aws-service-name events.amazonaws.com`, permesso `iam:CreateServiceLinkedRole`;
  le azioni valgono anche con le metriche "basic monitoring"; "24 consecutive periods" è l'esempio della guida stessa.

## Rilievi provati

### ALTO 1. Il freno esterno (allarme CloudWatch) viene cancellato anche quando la terminazione è fallita

- **File e riga:** `lab/rtl-fpga/fase3a/aws/lancia.sh:128`
  `aws cloudwatch delete-alarms --alarm-names fnx-fase3a-$ID || echo "ATTENZIONE: ..."`; stessa cosa in
  `lab/rtl-fpga/fase3a/aws/raccogli.sh:57` `aws cloudwatch delete-alarms --alarm-names fnx-fase3a-$ID && echo ...`.
- **Quando succede:** la prova non parte in 15 min (r. 124: nessun `FNX|INIZIO`, quindi lo user-data non gira e sulla
  macchina **non c'è** né `shutdown -h +120` né `poweroff -f`) e `terminate-instances` dà errore (r. 125-126: lo
  script stesso prevede il caso e scrive "terminazione NON riuscita"). La r. 128 cancella lo stesso l'allarme, cioè
  l'unico freno rimasto. In `raccogli.sh`: caso "prova mai partita" (r. 42) o "oltre il tetto" (r. 43), `terminate`
  che fallisce (r. 54), `wait` che fallisce (r. 55), e la r. 57 cancella l'allarme senza guardare l'esito.
- **Prova (comando eseguito):** `bash /tmp/giro4-review/sonda_freno.sh` (l'`aws` finto di `test_aws_finto.sh` con
  `termina_fallisce`):
  - lancia.sh: "ERRORE: terminazione NON riuscita ...", poi `stato macchina finta: running`,
    `allarme esiste ancora: NO`; in `chiamate.log` r. 43 `ec2 terminate-instances`, r. 45 `cloudwatch delete-alarms`;
  - raccogli.sh (con `wait` che fallisce come farebbe quello vero): "TERMINO COMUNQUE: prova mai partita dopo 30 min",
    "allarme fnx-fase3a-i-0finto cancellato", "macchine della prova non terminate: 1", "allarmi della prova rimasti: 0".
  - `gstack-review-precision gate`: `[CRITICAL] (confidence: 9/10, blocking: yes)`.
- **Perché è serio:** è proprio il caso per cui il piano (sez. 4, punto 2) ha messo l'allarme: una macchina senza i
  freni interni. Dopo la r. 128 resta una f2.6xlarge accesa senza nessun freno automatico, finché Mirco non legge
  l'errore e lancia `raccogli.sh` o la console. Per la skill è "uncapped spend" (CRITICAL d'ufficio); come voto del
  progetto lo metto ALTO e non CRITICO perché serve un errore dell'API di terminazione e il messaggio avvisa Mirco.
- **Test che manca:** `test_aws_finto.sh` caso 9 (r. 115-116) prova la terminazione fallita ma non guarda l'allarme.
- **Correzione proposta:** cancellare l'allarme solo a macchina terminata, per esempio in `lancia.sh`
  `if aws ec2 terminate-instances ... && aws ec2 wait instance-terminated --instance-ids $ID; then aws cloudwatch
  delete-alarms ...; else echo "allarme lasciato: termina la macchina a circa $TETTO_MIN min"; fi`, e in `raccogli.sh`
  r. 57 lo stesso controllo (stato `terminated` riletto con `stato $ID`). Nel caso 9 di `test_aws_finto.sh` aggiungere:
  `[ -f $T/allarme ] || { echo "ERRATO: allarme cancellato con la macchina accesa"; ok=0; }`, e un caso uguale per
  `raccogli.sh` con `wait` che fallisce.

### MEDIO 1. Nel piano C1 il conto "con l'host" non si fa più: M8 e M6 stanno solo nelle chiamate buttate

- **File e riga:** `lab/rtl-fpga/fase3a/conto/otto.py:49` `m.update(blocco)` (solo i blocchi `errori=0`) e
  `lab/rtl-fpga/fase3a/conto/otto.awk:13`; la causa nel flusso: `lab/rtl-fpga/fase3a/aws/sulla_macchina.sh:95`
  (M8, M6 e le misure PCIM nella stessa chiamata) e `:117` (la chiamata C1 ha solo `M5,M1,M2,M3,M4`).
- **Quando succede:** i due tentativi PCIM su `agfi-09d63a981b83fa3ea` falliscono (`PCIM=no`) e il piano C1 riesce.
  Le righe di M8 (barriera, solo host) e M6 (BAR4) sono state misurate bene, ma nella chiamata con errori, che la
  regola nuova di questo diff butta intera. Il conto trova M5 (da C1) e M7 (chiamata buona), ma non M8.
- **Prova (comando eseguito):** console costruita come la produrrebbe `sulla_macchina.sh` (due chiamate con
  `FNX_GUASTO=slverr`, una `--solo M7`, una C1 con `FNX_FINTA_SDE=1 --base 0x1100 --ocl 0x2000=0x8`), file
  `/tmp/giro4-review/c1-console.txt`. `python3 -I conto/otto.py c1-console.txt risultati/taratura.txt` stampa
  "Chiamate di misura buttate perché con errori: 2", "PCIM diretto: t_x(8) fra 5.27 e 12.11 µs" e
  **"con l'host: manca M5 o M8, non calcolato"**; `otto.awk` stampa solo la riga PCIM. Prima di questo diff la riga di
  M8 della chiamata fallita veniva usata. `gstack-review-precision gate`: `[CRITICAL] (confidence: 9/10)`.
- **Stessa causa, secondo modo di arrivarci (dal codice):** un errore solo di M6 (`misura.c:297`, `:299`, `:313`,
  `:315`, BAR4) fa uscire `misura` con 1, quindi `sulla_macchina.sh:95` riprova, poi passa a C1, e il conto butta
  anche le misure PCIM buone dell'immagine principale. Non l'ho fatto girare (la finta non ha un guasto BAR4).
- **Perché MEDIO:** solo nel caso di riserva; nessun numero sbagliato (il conto dice cosa manca); si perde uno dei due
  modi di sez. 5 del piano.
- **Correzione proposta:** misurare M8 e M6 in una chiamata a parte, prima delle misure PCIM (per esempio
  `misura --solo M8,M6` e poi `misura --solo M5,M1,M2,M3,M4` nel ciclo dei tentativi), oppure almeno aggiungere M8 alla
  chiamata di M7 (`--solo M8,M7`). Prova da aggiungere in `prova_otto.sh`: la console del caso C1 qui sopra deve dare
  la riga "con l'host (XDMA, ...)" in python e in awk.

### BASSO 1. Piano: formula di L_w scritta in due modi diversi

- `docs/rtl-fpga/fase3a/PIANO-3a.md:72` (tabella, M2): "L_w = M2 − M1 − n (taratura G3)"; r. 170: "L_w = M2 − M1 −
  b(1) con n = 1 ... b(1) = 3 cicli". La taratura (`risultati/taratura.txt`) dà b(n) = 3, 4, 6, 10, 18, 34, 66 per
  n = 1, 2, 4, ..., 64, cioè n + 2, non n. Il codice (`otto.py:110`, `otto.awk:31`) usa b(1) dalla taratura: giusto.
- **Correzione:** r. 72 "L_w = M2 − M1 − b(n) (taratura G3)".

### BASSO 2. Piano: numero di prove vecchio nell'elenco dei file

- `docs/rtl-fpga/fase3a/PIANO-3a.md:286` "`prove.sh` (19 prove)"; `risultati/prove.txt` dice "prove passate: 22", e
  la mia corsa ne dà 22. La sezione "Giro 3" (r. 324) dice 22.
- **Correzione:** "`prove.sh` (22 prove)" o rimandare a `risultati/prove.txt` (regola di CLAUDE.md: lo stato delle
  prove si legge nel file dei risultati).

### BASSO 3. Piano: il sì chiesto a Mirco non nomina le due cose che la corsa crea nel suo account

- `docs/rtl-fpga/fase3a/PIANO-3a.md:256-259` (sez. 8) chiede solo "un sì alla corsa su f2.6xlarge (2,27 € tipici,
  tetto 5,10 €)". La corsa crea anche il ruolo IAM `AWSServiceRoleForCloudWatchEvents` se manca (`lancia.sh:62-65`,
  resta nell'account) e l'allarme (`lancia.sh:103-107`). Sono scritti in sez. 4 (r. 149-152), ma CLAUDE.md
  (Autorizzazione, punto 2) chiede il sì "al passo preciso" per "cambiare impostazioni dei suoi account".
- **Correzione:** in sez. 8 aggiungere una riga: "la corsa crea, se manca, il ruolo di servizio
  AWSServiceRoleForCloudWatchEvents (gratis, resta nell'account) e un allarme che `raccogli.sh` cancella".

## Confermati (correzioni del giro 3 che reggono, con la prova)

1. **Strumenti dell'SDK usabili senza installazione:** `sulla_macchina.sh:54` mette `$STR` nel PATH e `lib/so` in
   `LD_LIBRARY_PATH`; gli strumenti sono script che chiamano `fpga-local-cmd` per nome (letto in
   `fpga-describe-local-image`, ultima riga). Caso 7c di `test_macchina.sh` con gli strumenti veri: OK; la mia
   sonda dello scaricamento sparse + `mkall` sulla copia: codice 0.
2. **Prova dell'indirizzo fisico che ferma M1-M5:** `misura.c:407-425`; prova "indirizzo fisico sbagliato (non 0)"
   PASSA. In più: la prova prima **legge** (r. 413-415) e scrive solo se la lettura torna giusta, quindi con un
   indirizzo sbagliato la scheda non scrive in memoria altrui.
3. **Conto solo con le chiamate `errori=0`, python e awk uguali:** `prova_otto.sh` OK nei due ordini; mia sonda
   `tronca.txt` (chiamata senza `FINE_MISURA`, come dopo `timeout`): python e awk si fermano tutti e due con codice 2.
4. **Allarme esterno:** parametri coerenti con la guida AWS (ruolo, comando, metrica `AWS/EC2` per macchina,
   azione `arn:aws:automate:us-east-1:ec2:terminate`); se l'allarme non si crea la macchina si termina (caso 6e OK);
   se il ruolo non si crea non si accende niente (caso 6d OK).
5. **Piano C1 nella finta:** `atg_acceso()` in `piattaforma_finta.cpp:32,51-52` segue `cl_sde.sv` r. 1094, 1101,
   1117 (i `ready` passano solo con `cfg_atg_en` = 0x2000 bit 3, r. 955); le due prove C1 PASSANO.
6. **Formato dei contatori e di `AFIDEVICE`:** `fpga_local_cmd.c` r. 85-87 (`AFIDEVICE  slot  vendor  device  DBDF`,
   quindi `$4` e `$5` in `sulla_macchina.sh:73` sono giusti) e r. 217-224 (`pcim-...-count=`, letti da
   `piattaforma_vera.c:97-100`).
7. `raccogli.sh` non lascia file in /tmp (caso del test OK); `sfence` in `piattaforma_vera.c:56,61` compila (caso
   "normale" di `test_macchina.sh` costruisce `misura` contro l'SDK).

## Corretti (rilievi possibili che ho scartato, con la prova)

1. "Con credenziali temporanee (CloudShell) l'allarme non può terminare": le due guide AWS attuali non hanno questa
   limitazione (lette, vedi fonti sopra); scartato.
2. "Lo scaricamento sparse perde `release_version.txt` e `mkall` fallisce": falso, il modo "cone" tiene i file della
   radice (sonda: file presente, `mkall` codice 0).
3. "La lettura da buttare dentro `prepara()` prima della prova dell'indirizzo scrive in memoria": è una lettura
   (`istruzione(1, ...)`, `corsa(2, 0)`), non una scrittura; scartato.
4. "python e awk divergono su B_w (awk prende il minimo su tutte le chiamate buone, python sull'ultima)": vero sulla
   carta, ma M4 compare in una sola chiamata buona per corsa (`sulla_macchina.sh:93-97` esce al primo tentativo
   buono; C1 solo se `PCIM=no`); nessun caso reale; scartato.

## Aperti, da chiudere con un test

1. Che l'allarme termini davvero la macchina a circa 120-130 min dall'accensione: solo su AWS (costa); oggi c'è solo la
   guida. Si può guardare nella corsa vera: `aws cloudwatch describe-alarms --alarm-names fnx-fase3a-<id>` in stato
   `INSUFFICIENT_DATA`/`OK` subito dopo `lancia.sh`.
2. `lancia.sh:62`: se l'utente di CloudShell non ha `iam:GetRole` ma il ruolo esiste, `create-service-linked-role`
   fallisce e `lancia.sh` si ferma senza spendere (falso blocco, non spesa). Non provato su AWS.
3. Finestra di pochi secondi fra `run-instances` (`lancia.sh:93`) e `put-metric-alarm` (r. 103): se CloudShell si
   chiude lì, la macchina resta con i soli freni interni. Non provato.
4. `test_macchina.sh:60` (`ferma_freno` con `pgrep -f` su tutta la macchina): due prove in parallelo si spengono i
   freni a vicenda. Solo le prove, non la corsa; non provato.

## Parti della skill: cosa è stato fatto

- **Passo 1.5, piano:** nessun piano legato al ramo (nessuna PR aperta: `gh api .../pulls?head=...` vuoto);
  controllo a mano su `PIANO-3a.md`. G1 FATTO (sha256 in `prendi_aws.sh`, 22/22); G2 FATTO; G3 FATTO
  (`risultati/taratura.txt` rifatta uguale); G4 FATTO (tutti i guasti della r. 119 hanno una prova); G5 PARZIALE
  (ALTO 1); G6 PARZIALE (MEDIO 1); sez. 4, quattro protezioni: presenti (la seconda con l'ALTO 1).
  **Scope Check: REQUIREMENTS MISSING** (ALTO 1, MEDIO 1). Diff letto: intero (14 file). Cambi di comportamento non
  dichiarati: il riscaldamento ora non gira nelle chiamate senza M1-M5 (`misura.c:404-407`, innocuo); il conto non
  usa più M8 e M6 delle chiamate fallite (MEDIO 1).
- **Passo 2.5, commenti di bot:** nessuna PR, niente da leggere.
- **Passo 3.5:** `gstack-gate-diff 38bc4197`: `GATE_SUMMARY: listed=2 eligible=0 inspected=0 unread=0`, i 2 elencati
  sono di `lab/rtl-fpga/fase3/` (fuori bersaglio); lo strumento non riconosce le prove in shell di questa cartella
  (`languages_unlisted=c,cpp`), quindi le ho lette a mano: nessun allentamento. L'unica riga tolta,
  `c c1 'FNX|ERRORE|altre '` in `test_macchina.sh`, è sostituita dal caso 3b, più stretto (6 righe per chiamata).
  Termini vietati: nessuna lista. Slop scan: non disponibile. Classi di approvazione: non lette (manca `origin/<base>`).
- **Passo 3.6:** nessun "learning" salvato; nessuna revisione passata con rilievi "saltati" (`gstack-review-read`).
- **Passo 4 e checklist:** tipo di PR: mixed (shell, C, C++, python, awk, Markdown). Passo 1: SQL, race, LLM, shell
  injection (solo i valori di Mirco, `FNX_EMAIL`, entrano nel JSON del budget: non è un confine di fiducia), enum
  (nuovi valori di `fine`: `strumenti`, `solo_strumenti`; nuova chiave `FNX_PA_SPOSTA`, `FNX_FINTA_SDE`: tutti
  seguiti fino in fondo), Gate Integrity (sopra). Passo 2: completezza (ALTO 1, MEDIO 1), CI/script (gli script della
  corsa hanno `set -euo pipefail` o `set -uo pipefail` voluto), convenzioni del repo (stessi strumenti dei giri prima).
  Le quattro classi prima di "clean": controllate (valori vuoti di `LaunchTime`, ambiente passato a `misura`,
  ordine prova dell'indirizzo prima delle misure, guardie non allargate).
- **Specialisti (fatti da me, uno per uno):** testing: i due test mancanti dell'ALTO 1 e del MEDIO 1; security: nessun
  segreto, file scaricati controllati con sha256, `aws-fpga` a commit fisso, driver XDMA da `master` già nel piano
  (R7); performance, data-migration, api-contract, design: niente nel loro campo (nessun DB, API o pagina);
  maintainability: solo i BASSI del piano; simplification: niente da togliere; state-machines: la tabella qui sotto;
  cross-cutting e reliability: hanno dato l'ALTO 1 (freno) e il MEDIO 1 (chiamate che mescolano misure indipendenti);
  targeted (money/gate): ALTO 1.
- **Tabella stati dell'allarme (state-machines):** creato → (lancia: allarme rifiutato) termina: test 6e OK;
  (lancia: prova mai partita, terminazione riuscita) cancellato: test 8 OK; (lancia: mai partita, terminazione
  fallita) **cancellato, sbagliato**: ALTO 1, nessun test; (raccogli: finita, terminazione riuscita) cancellato: test
  4 OK; (raccogli: terminazione fallita) **cancellato, sbagliato**: ALTO 1, nessun test; (raccogli: non finita)
  tenuto: test 3 OK. Chiamata di misura: `errori=0` usata, `errori>0` buttata, senza `FINE_MISURA` buttata (sonda),
  buona-poi-cattiva e cattiva-poi-buona (test). Lo strumento `gstack-state-matrix outfile` scrive in
  `.gstack/tmp/` del repository: l'ho lanciato una volta, ha creato un file vuoto, l'ho tolto subito (con la sua
  cartella) e non l'ho usato.
- **Passo 4.7, prove di funzionamento:** le quattro prove del progetto e le quattro sonde qui sopra, tutte sulle copie.
- **Passo 4.8, edge-case audit (in linea):** rilievi: ALTO 1 e MEDIO 1, più gli aperti 2-4. Codex: non installato.
- **Passo 5:** sola lettura: niente applicato. Raccomandazione per tutti: correggere (deciso da Claude, da rivedere).
- **Passo 5.8, registro di gstack** (`~/.gstack`, fuori dal repository): `review` con `status: issues_found`,
  `completed: false` (specialisti senza sottoagenti e revisore esterno Codex assente: per la skill la copertura non è
  completa), `edge-case-audit` in linea con `completed: true`, `outside_status: unavailable`.

```
Pre-Landing Review: 5 issues (2 critical, 3 informational)
[CRITICAL] (confidence: 9/10) lab/rtl-fpga/fase3a/aws/lancia.sh:128 (also: raccogli.sh:57) — allarme cancellato dopo una terminazione fallita
[CRITICAL] (confidence: 9/10) lab/rtl-fpga/fase3a/conto/otto.py:49 (also: sulla_macchina.sh:95,117, otto.awk:13) — piano C1 senza conto "con l'host"
[INFORMATIONAL] (confidence: 9/10) docs/rtl-fpga/fase3a/PIANO-3a.md:72 — L_w con "− n" invece di "− b(n)"
[INFORMATIONAL] (confidence: 9/10) docs/rtl-fpga/fase3a/PIANO-3a.md:286 — "19 prove" invece di 22
[INFORMATIONAL] (confidence: 8/10) docs/rtl-fpga/fase3a/PIANO-3a.md:256-259 — sì di Mirco senza ruolo IAM e allarme
Gate edits: none detected in scope (2 listed fuori bersaglio, 0 read; patterns: RH-1,RH-3,RH-4,RH-12,RH-13,RH-14,RH-15,RH-16; unlisted idioms: c,cpp); prove in shell lette a mano: nessun allentamento
```
