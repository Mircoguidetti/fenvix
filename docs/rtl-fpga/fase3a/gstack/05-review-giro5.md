# Fase 3a, giro 5: revisione del codice con la skill gstack `review` (21/12/2026)

- **Skill:** gstack `review` (`/root/.claude/skills/gstack/review/SKILL.md`, gstack 1.111.7.0, commit `c2a5f2ad63c3`),
  modalità "full review" con `--all-specialists`. Letti tutti: `SKILL.md`, `sections/` (preamble, plan-completion,
  full-workflow, review-army, edge-case-audit, shared-code-reuse), `checklist.md`, `references/` (blocker-gate,
  secondary-flows, specialist-dispatch), `specialists/` (tutti), `design-checklist.md`, `gate-integrity.md`.
- **Commit rivisto:** `9c9541d3` (ramo `claude/agenti`): tutti i file di `lab/rtl-fpga/fase3a/` e
  `docs/rtl-fpga/fase3a/PIANO-3a.md`, giudicati insieme; ultime correzioni = `git diff 0bb2d7f4 9c9541d3`.
  `docs/rtl-fpga/fase3a/gstack/` non letto.
- **Specialisti eseguiti:** `gstack-review-precision select --all-specialists` ha scelto 10 specialisti: security,
  data-migration, api-contract, design, performance, state-machines, testing, maintainability, simplification,
  cross-cutting. **Come:** questa sessione non ha lo strumento Agent (sotto-agenti), quindi **ognuno è stato eseguito
  in linea da me, uno dopo l'altro, leggendo la sua lista** (deviazione dalla skill, che li vuole in parallelo in
  contesti nuovi). Anche l'audit dei casi limite (passo 4.8) è in linea. Revisore esterno: non lanciato (lo chiedeva
  il compito); Codex: `CODEX_MODE: not_installed`, quindi nessuna copertura esterna in questo rapporto.
- **Conteggio per voto:** **CRITICO 0, ALTO 0, MEDIO 0, BASSO 4.** Aperti (senza prova piena, da chiudere con un
  test o con la corsa): 3.

## Punti di approvazione della skill (deciso da Claude, da rivedere)

- Aggiornamento di gstack (`UPGRADE_AVAILABLE 1.111.7.0 → 1.113.1.0`) e domanda sulla telemetria: **non fatti**
  (cambiano impostazioni fuori dal progetto; la telemetria manderebbe dati fuori). Rinviati.
- Apprendimenti fra progetti (`cross_project_learnings` non impostato): non impostato, ricerca fatta solo sul
  progetto (0 apprendimenti).
- Domanda HIGH-impact del piano (passo 1.5): nessuna discrepanza HIGH, nessuna domanda.
- Fix-First (passo 5): rapporto di sola lettura, **nessuna modifica** ai file rivisti. Le correzioni proposte sono
  qui sotto.

## Strumenti di gstack eseguiti e file creati

- `gstack-skill-start` (SESSION_ID 521-1797863021-5813c14d), `gstack-contributor-mode detect` (off),
  `gstack-review-log --start review` e `--start edge-case-audit`, `gstack-review-precision select`,
  `gstack-gate-diff 0bb2d7f4`, `gstack-banned-terms` (nessuna lista), `gstack-approval-classes` (non controllato:
  la base non è `origin/<ramo>`), `gstack-codex-probe preflight` (Codex non installato), `gstack-diff-scope`
  (FRONTEND=false, BACKEND=true), `gstack-design-detect probe` (`IMPECCABLE_NOT_AVAILABLE`: design saltato),
  `gstack-specialist-stats`, `gstack-state-matrix outfile` + `check` (`STATE_MATRIX_CHECK: ok machines=0`).
- **File creati nel repository da gstack e tolti:** `gstack-state-matrix outfile` ha creato
  `/home/claude/fenvix/.gstack/tmp/state-machines.52b2b97da7d5.md`; ho cancellato la cartella `.gstack/` intera
  (`git status --ignored` non la mostra più). Nel repository resta `lab/rtl-fpga/fase2/numeri/__pycache__/`
  (ignorata da git, ore 13:29, prima di questa sessione: non è mia, non l'ho toccata). La riga `/.gstack/tmp/` in
  `.git/info/exclude` è delle 12:17, prima di questa sessione.
- Base usata per gli strumenti: `0bb2d7f4` (quella del compito). Il diff da lì tocca anche file di altri lavori
  (fase3, verilator-veloce): ignorati, come chiesto.

## Prove eseguite (tutte in `/tmp/giro5-review/`, copia dei file al commit con `git archive`)

| Prova | Comando | Esito |
| --- | --- | --- |
| G1-G4 | `bash banco/prove.sh` (copia in `/tmp/giro5-review/repo/...`) | 22 su 22; `taratura.txt` e `prove.txt` rifatti identici a quelli del commit |
| AWS finto | `bash aws/test_aws_finto.sh` | `TEST AWS FINTO: OK` |
| macchina | `bash aws/test_macchina.sh` | `TEST MACCHINA: OK` (nessun processo `poweroff -f` rimasto dopo) |
| conto | `bash conto/prova_otto.sh` | `PROVA OTTO: OK` |
| costo | `python3 costo.py`, `awk -F= -f costo.awk aws/tetto.sh` | 2,27 € tipico, 5,10 € tetto, uguali |
| `curl \| bash` | copia di `test_aws_finto.sh` con `bash < lancia.sh` e `bash < raccogli.sh` (29 chiamate) | `OK`: nessun comando degli script si mangia lo script da stdin (con l'`aws` finto) |
| SDK sulla macchina | clone sparso `sdk shared developer_resources/runtime_ami_builder` al commit c0671419 (da `file://` della copia locale, git 2.43) + `./mkall_fpga_mgmt_tools.sh` | codice 0; `release_version.txt` (in radice) c'è con il cono; strumenti e `lib/so` costruiti |
| driver XDMA, ambiente | nel clone sparso: `set -ex; . shared/bin/set_common_functions.sh; . shared/bin/set_common_env_vars.sh` | arriva in fondo (`realpath` di `hdk/` assente non ferma lo script) |
| piattaforma vera | `gcc -Werror ... misura.c piattaforma_vera.c -lfpga_mgmt` e `./misura_vera --solo M8` qui | compila; senza FPGA: `attach BAR0 (OCL) fallito`, `FNX|ERRORE|piattaforma non aperta`, codice 1 |

Codice di AWS controllato (commit c0671419): nomi dei contatori `pcim-*-count` (`fpga_local_cmd.c` r. 218-224, F2),
formato di `AFI`/`AFIDEVICE` (r. 71-91, 279-284: `$4` = DeviceId, `$5` = DBDF), DeviceId 0xF001 / 0xF002
(`cl_id_defines.vh` r. 27 dei due esempi), HBM a 0x10_0000_0000 e stato a OCL 0x300 (`cl_dram_hbm_dma/README.md`
r. 73, 90), `fpga_dma_mem_map_huge` (`MAP_HUGETLB`, pagemap da root), modo a un giro senza bit 5
(`cl_tst.sv` r. 689-691, 914-916). Fonte pubblica: la guida CloudWatch "Stop, terminate, reboot, or recover an EC2
instance" chiede il ruolo `AWSServiceRoleForCloudWatchEvents` e non mette limiti per credenziali temporanee
(CloudShell). Dati della fase 2: `a2-contatori-k96.txt` r. 4 dà 2539-2545 parole per coppia da FPGA 3, somma 17.788,
coppia più carica 2.545 (come scritto in `otto.py`). Formula del margine uguale a `soglia.py` r. 43.

## Pre-Landing Review: 4 issues (0 critical, 4 informational)

PR type: mixed (script shell, C/C++, Python/awk, Markdown).

### Confermati (rilievi provati)

**B1. BASSO — `lab/rtl-fpga/fase3a/conto/otto.awk` r. 22 (e commento r. 5-6).** Il commento dice "se due chiamate
buone danno la stessa misura, vale l'ultima (stessa regola di otto.py)", ma per M4 l'awk prende il **minimo fra tutte
le chiamate buone**, mentre `otto.py` (r. 49, `m.update(blocco)`) prende l'ultima chiamata.
Prova (eseguita): `/tmp/giro5-review/due.txt` con due chiamate buone, M4 2,00 GB/s nella prima e 8,96/10,00 nella
seconda: `otto.py` → `PCIM diretto: t_x(8) fra 7.87 e 17.78 µs`; `otto.awk` → `fra 21.79 e 38.66 µs`.
Perché solo BASSO: con il flusso vero di `sulla_macchina.sh` una sola chiamata buona contiene M4 (la chiamata PCIM
fa `break` al primo successo; C1 parte solo se PCIM non è riuscita; la chiamata `_ALTRO` rinomina le righe), quindi
oggi i due modi non possono divergere sulla console della macchina. Correzione: in `otto.awk` azzerare `bw` (e gli
altri valori) all'inizio di ogni blocco buono prima di `conta`, oppure salvare i valori del blocco e copiarli solo a
`FINE_MISURA|errori=0`; aggiungere a `prova_otto.sh` il caso "due chiamate buone con M4 diversi".

**B2. BASSO — `docs/rtl-fpga/fase3a/PIANO-3a.md` r. 73 e r. 108: il piano (versione 4, "allineata a quello che è
stato scritto") dice cose che il codice non fa.**
- r. 73, M2: "1 giro per campione (0xc0 = 0xc8 = 1)". Il codice scrive 0xc0 = 0xc8 = 0 e non accende il bit 5
  (`misura.c` r. 209 `prepara(ATG_MODO_CONFRONTO | ATG_MODO_SYNC, 1, 0, 0)`, r. 84-85). Il risultato è lo stesso
  (senza bit 5 e senza modo continuo il generatore fa un solo giro: `cl_tst.sv` r. 689-691, 914-916; e
  `misura.c` r. 188 controlla `0xa0 = 1` a ogni campione di M1, con le prove di `prove.sh` che passano), ma il testo descrive un'altra impostazione dei registri.
- r. 108: "M1, M2, M5, M6 danno ... su 10.000 campioni (M6: 2.000 e 200 per i 4 KB)". M5 ne fa al più 2.000
  (`misura.c` r. 258 `long n = CAMPIONI < 2000 ? CAMPIONI : 2000`).
Correzione: r. 73 "un giro per campione (modo a un giro: bit 5 spento, 0xc0 = 0xc8 = 0)"; r. 108 "M1, M2 su
10.000; M5 e M6 su 2.000 (M6 a 4 KB su 200)".

**B3. BASSO — `lab/rtl-fpga/fase3a/misura/misura.c` r. 400-403.** Il commento dice "ordine del piano (PIANO-3a.md
sez. 2): M8, M5, M6, M1, M2, M3, M4 ..., M7 in una seconda chiamata". Dopo il giro 4 il piano (r. 66-68) e
`sulla_macchina.sh` (r. 97-98, `--solo M8,M6` poi `--solo M5,M1,M2,M3,M4`) usano un altro ordine e tre
chiamate. L'ordine predefinito senza `--solo` lo usano solo le prove (`prove.sh` r. 19). Correzione: "ordine
predefinito, usato solo dalle prove; sulla F2 l'ordine lo dà `sulla_macchina.sh` con `--solo` (PIANO-3a.md sez. 2)".

**B4. BASSO — `lab/rtl-fpga/fase3a/aws/raccogli.sh` r. 50-51.** Se lo stato non si legge (`sconosciuto`) lo script
fa `continue` prima di r. 59-61, quindi l'allarme `fnx-fase3a-<id>` non si cancella mai in quel caso. Una macchina
terminata da più di un'ora non si vede più in `describe-instances` (RIPORTATO, guida EC2: le macchine terminate
restano visibili per circa un'ora) e allora `stato` dà `sconosciuto` a ogni nuovo lancio: il messaggio dice
"rilancia raccogli.sh", ma rilanciarlo non cancella mai l'allarme. Traccia: r. 24 `stato()` → `echo sconosciuto` →
r. 50 `continue`; il controllo finale (r. 74) lo mostra ("allarmi della prova rimasti: 1"), quindi non è
nascosto. Danno: un allarme che non scatta più (macchina inesistente), gratis nei primi 10. Correzione: nel ramo
`sconosciuto`, se `describe-instances` risponde `InvalidInstanceID.NotFound` (non un errore generico), cancellare
l'allarme e dirlo; oppure nel messaggio dire come cancellarlo da CloudWatch > Allarmi.

### Corretti dal giro 4 (verificati con la prova)

- `raccogli.sh` cerca `FNX|FINE|` (r. 30, 46) e non più `FNX|FINE`: caso 9c di `test_aws_finto.sh` (solo
  `FINE_MISURA`, macchina accesa da 25 min) → "NON ANCORA FINITA", nessuna terminazione. Passa.
- Allarme tolto solo con `terminated` letto da AWS: `lancia.sh` r. 128-133 e `raccogli.sh` r. 53-62; casi 9 e 9b
  (terminazione fallita → allarme lasciato, "allarmi della prova rimasti: 1"). Passano.
- M8 e M6 in una chiamata a parte: caso C1 di `test_macchina.sh` dà la console a `otto.py`, che stampa sia
  "PCIM diretto" sia "con l'host (BAR4". Passa. Argomenti delle tre chiamate controllati nel caso normale.
- Ruolo IAM già presente senza permesso di lettura ("has been taken"): caso 6d. Passa.
- Le modifiche alle prove (Gate Integrity): `guasto_una` ora tocca la chiamata con M1 e la finta fa `cl_sde` con
  `--base 0x1100`; sono la conseguenza della chiamata divisa e rendono la prova più severa (il caso C1 ora controlla
  anche `riletto=0x8`, `M1 beat=64` e il conto). Nessun rilassamento.

### Aperti (senza prova piena: da chiudere con un test o con la corsa)

- A1. `raccogli.sh` r. 29: `[ -n "$C" ] && printf ... > console-$ID.txt` sovrascrive la console salvata con
  qualunque uscita non vuota. Se `get-console-output --output text --query Output` stampa `None` quando la console
  non c'è (macchina appena accesa o cancellata da tempo), un secondo lancio cancella le righe salvate dal primo. Non
  verificato: l'AWS CLI non è installata qui e non l'ho installata; il comportamento "None" dell'uscita `text` va
  provato in CloudShell (gratis) o con `aws` finto che stampa `None`. Correzione proposta: scrivere il file solo se
  `C` contiene `FNX|`.
- A2. `sulla_macchina.sh` passo 6: `misura --solo M7` apre BAR0 e BAR4 con `fpga_pci_attach` (mmap da sysfs) dopo
  che il driver XDMA ha preso la scheda. Se il kernel di Rocky 8 ha `CONFIG_IO_STRICT_DEVMEM` e il driver fa
  `pci_request_regions`, l'mmap può essere rifiutato e M7 non esce. Non verificato (serve la macchina); se succede
  perde solo M7 (catena C3), non PCIM.
- A3. Restano aperti quelli già scritti nel piano (r. 353-355): ora vera dell'allarme, durata della console dopo la
  cancellazione, `awready` basso della shell vera, R6.

### Specialisti (in linea) e audit dei casi limite

| Specialista | Esito |
| --- | --- |
| security | NO FINDINGS: nessun segreto nei file; file di misura controllati con sha256, SDK a commit fisso; il driver XDMA da `master` è già R7 |
| data-migration | NO FINDINGS (niente schemi o dati) |
| api-contract | NO FINDINGS: codici d'uscita di `misura` (0/1/2) e di `otto.py` (2) come documentati; `--campioni abc` → 2 |
| design | saltato: `SCOPE_FRONTEND=false`, rivelatore `IMPECCABLE_NOT_AVAILABLE` |
| performance | NO FINDINGS (tempi di M1/M2 stimati qualche secondo contro un tetto di 20 min per chiamata) |
| state-machines | NO FINDINGS (`STATE_MATRIX_CHECK: ok machines=0`) |
| testing | B1 (caso mancante in `prova_otto.sh`); lacune verificate a mano qui sopra e trovate a posto: `curl \| bash`, clone sparso + `mkall`, ambiente dello script XDMA |
| maintainability (consiglio) | B3 |
| simplification (consiglio) | niente da togliere |
| cross-cutting | B2, B4, A1 |

EDGE-CASE AUDIT (inline): stdin di `curl | bash` (provato, OK); finestra di 64 KB di `--latest` (dopo
`FNX|INIZIO` escono solo righe FNX, circa 25 KB al più: INIZIO resta dentro; se no la riga di controllo lo dice);
`shutdown -h +15` dopo `FNX|FINE` sostituisce quello del tetto e può cadere dopo 120 min, ma `poweroff -f` resta a
120 min dall'avvio e c'è l'allarme (nessun difetto); `timeout` di una chiamata con il generatore acceso: la chiamata
dopo è sempre preceduta da `carica` (immagine ricaricata), tranne `_ALTRO`, che segue una chiamata finita bene;
volo_prima=32 in un processo nuovo: al più una lettura da buttare in più, mai una in meno; avanzi del freno nelle
prove: `ferma_freno` dopo ogni caso, `poweroff` resta quello finto. Rilievi: B4, A1.

Gate edits: none detected nei file rivisti (`gstack-gate-diff`: listed=4, read=3, tutti fuori da `fase3a`; i due
file di prova di `fase3a` letti a mano: nessun rilassamento).

Scope Check: CLEAN. Intent: preparare la corsa f2.6xlarge e il conto a 8 FPGA (PIANO-3a.md). Plan: PIANO-3a.md.
Delivered: le correzioni del giro 4 (sez. 10). Diff read: full per i file del bersaglio (6 file, 0bb2d7f4..9c9541d3)
e lettura completa di tutti i 21 file di `fase3a`. Undeclared behavior changes: none.

Plan completion (dalla sez. 3 e 10 del piano): G1-G6 DONE (prove sopra); corsa su F2 UNVERIFIABLE (a pagamento,
aspetta il sì di Mirco).

## Esito

Nessun rilievo CRITICO o ALTO provato. Quattro BASSI (B1-B4) con prova e correzione; tre aperti (A1-A3) che si
chiudono con una prova in CloudShell o con la corsa.
