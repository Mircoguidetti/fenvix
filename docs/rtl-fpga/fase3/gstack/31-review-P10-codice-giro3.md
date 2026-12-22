# P10, codice: gstack `review`, giro 3 (22/12/2026)

Oggetto: commit `352d2d48` (diff da `0654ed3b`), solo la parte P10: `lab/rtl-fpga/fase3/aws/` e
`docs/rtl-fpga/fase3/P10-kit-sintesi-piano.md`. Il kit AWS letto è in `/home/claude/ext/aws-fpga-hdk` (commit `c0671419`,
controllato con `git log -1`). Non ho lanciato niente su AWS, non ho fatto commit e non ho cambiato file del repo, tranne
questo rapporto.

| Voto | Quanti | Rilievi |
| --- | --- | --- |
| CRITICO | 0 | — |
| ALTO | 0 | — |
| MEDIO | 0 | — |
| BASSO | 3 | B1: nel modello della shell di AWS i dati dei DMA dalla CL passano da `byte` (due stati), quindi una X diventa 0 e il test non la vede (piano §5 r. 145). B2: `curl` al passo 1 può durare il doppio dei 5 min del passo (`sulla_macchina.sh` r. 40, piano r. 100). B3: la riga del giro 2 del codice è nella tabella sbagliata (piano r. 294 e r. 344). |

## Come è stata fatta

- Skill: `gstack` (instradamento) → `review`, letta da `~/.claude/skills/gstack/review/SKILL.md`, in modalità
  "full review --all-specialists". Ho eseguito:
  - `sections/full-workflow.md` e `sections/review-army.md`;
  - `gstack-review-precision select --all-specialists`, che ha scelto 10 specialisti e `REVIEW_MODE: multi-agent`;
  - `gstack-gate-diff`;
  - i controlli dei termini vietati e delle classi di approvazione;
  - il registro della review (`gstack-review-log` con `--start` e `--finish`).
- Specialisti: questa istanza non ha lo strumento per lanciare sotto-agenti, quindi li ho fatti io, uno per uno
  (sezione "Specialisti"). Deciso da Claude, da rivedere.
- Verifica dei casi limite: fatta qui, nella stessa istanza (`EDGE-CASE AUDIT (inline)`), perché non posso lanciare
  sotto-agenti.
- Voce esterna della skill: `gstack-codex-probe preflight` dà `CODEX_MODE: not_installed`, quindi non c'è. Il
  revisore esterno (un'altra istanza di Claude) lo lancia chi mi ha chiamato, come vuole CLAUDE.md.
- Punti di approvazione della skill: nessuna correzione (mi è stato chiesto solo il rapporto). Deciso da Claude, da
  rivedere.
- Prove eseguite qui (gratis, file del repo non toccati):
  - `bash test_aws_finto.sh` → `TEST AWS FINTO: OK`, rc 0;
  - `bash test_macchina.sh` → 18 casi (da `passa` a `file`) tutti `ok`, `TEST MACCHINA: OK`, rc 0 (kit vero in
    `/tmp/p10/af-p10`);
  - `bash kit/test_kit.sh`:
    - la traccia rifatta è uguale a quella del repo;
    - le firme passano: 15 funzioni e 6 segnali, 0 errori;
    - il lint non dà avvisi;
    - il test passa con i semi 0, 7 e 12345 (tempi 5.945.200 / 5.947.036 / 5.947.096 ns);
    - le 9 alterazioni danno tutte "giusto";
    - esito `test_kit: PASSATO`, rc 0;
  - in più, su copie in `/tmp/rev31`:
    - Verilator `--lint-only -Wall` sul test e sul banco finto. Ci sono solo avvisi di larghezza e BLKSEQ senza
      effetto: `len` a 28 bit con al più 8.192 byte; contatori `n_aw`/`n_b` letti dopo `#10ns`;
    - un'analisi della traccia (allineamento dei DMA, vedi sotto);
    - una prova di `curl` con un server locale (B2).
- Gate scan: `GATE_SUMMARY: listed=6 eligible=4 inspected=4 unread=0 tagged={RH-13:3,RH-16:1}`. Nella parte P10 c'è un
  solo pezzo: RH-13 in `kit/fai_traccia.py` r. 40-42 (`# noqa: E402` sugli `import` dopo il cambio di `sys.path`).
  Non nasconde un errore: è l'ordine voluto degli `import`. Gli altri pezzi (`core-v4`) non sono di P10.
- Termini vietati: nessun elenco nel repo. Classi di approvazione: non controllate, perché
  `gstack-approval-classes` vuole `origin/<base>`, che qui non si risolve (`APPROVAL_SOURCE_UNAVAILABLE`).

## Rilievi

### B1 (BASSO): le X nei dati dei DMA dalla CL diventano 0, quindi il test non le vede

Il piano, §5 r. 145, dice che uno degli scopi è "XSIM al posto di Verilator, compresi i valori X all'accensione, che
Verilator mette a 0". Per i 379 DMA dalla CL (la lettura finale di tutto lo stato) il modello della shell di AWS non
può portare una X fino al confronto:
- `sh_bfm.sv` r. 1946: ogni byte letto dalla CL va in memoria host con
  ``TB_TOP.hm_put_byte(.addr(...), .d(cl_sh_rd_data[0].data[(i*8)+:8]))``;
- `sh_dpi_tasks.svh` r. 88: `function void hm_put_byte(input longint unsigned addr, byte d);`. In SystemVerilog
  `byte` ha due stati (IEEE 1800-2017 §6.11, tabella 6-8): quando si assegna un valore a 4 stati, X e Z diventano 0.
  Dentro la funzione (r. 92) c'è anche `int unsigned t;`, sempre a due stati;
- `sh_dpi_tasks.svh` r. 106: `function byte hm_get_byte(...)`. Il test, r. 136-137 di
  `fnx_cl_f2_base_test.sv`, legge con `hm_get_byte` e confronta `x !== w[i]`.

Quindi una X nei dati di un DMA dalla CL arriva come 0 e coincide con lo 0 della registrazione di Verilator: il test
dà PASS. Le letture OCL e BAR4 restano a 4 stati (`AXI_Data.data` è `logic [511:0]`, `axi_bfm_defines.svh` r. 29; il
test confronta con `!==`), quindi lì le X si vedono.

Perché è solo BASSO: su FPGA flip-flop e memorie hanno il valore iniziale della configurazione (0 se non è scritto
altro), che è proprio quello che dà Verilator. Il caso nascosto è quindi quello in cui l'hardware vero dà 0 anche lui.
È sbagliata la promessa del piano, non il chip.
Come si sistema: scrivere nel piano §5 che le X si vedono solo nelle letture OCL e BAR4. Oppure, se si vogliono anche
nei DMA, aggiungere al test un controllo `$isunknown` sui segnali `cl_sh_dma_pcis_rdata` quando `rvalid && rready`.
I segnali ci sono già nel `tb` finto e in `sh_bfm.sv`.
Questa prova non l'ho eseguita: qui non c'è un simulatore a 4 stati (Verilator è a 2 stati e `iverilog` manca). La
prova è il codice citato del kit più la regola dello standard.

### B2 (BASSO): `curl` del passo 1 può durare il doppio dei 5 min del passo

`sulla_macchina.sh` r. 40: `curl -fsSL --retry 3 --retry-max-time $(resto1) -m $(resto1) "$URL/$f" -o $b`. Con curl
`-m` vale per ogni tentativo, e `--retry-max-time` decide solo se un nuovo tentativo può partire. Il manuale (`curl
--manual`, curl 8.5.0) dice: "if the timer has not reached the limit, the request is made and while performing, it
may take longer than this given time period. To limit a single request's maximum time, use -m".

Prova, con un server locale che alla prima richiesta risponde 503 dopo 3,5 s e alla seconda non risponde:
```
curl --noproxy '*' -fsSL --retry 3 --retry-max-time 5 -m 5 http://127.0.0.1:18931/f -o out
curl: (22) The requested URL returned error: 503
curl: (28) Operation timed out after 5002 milliseconds with 0 bytes received
rc=28 durata=9.583278572 s, limite 5 s
```

Sulla macchina il controllo `[ $(resto1) -gt 5 ]` (r. 38) ferma il file seguente, quindi il passo 1 dura al più circa
300 + 300 s, cioè circa 10 min, non 5. Il piano r. 100 dice "il passo 1 dentro i suoi 5".
Effetto: il margine del caso più lento scende da 24 a circa 19 min. `FNX|FINE` arriva comunque prima dello spegnimento
(1.226 < 1.260 min) e prima dell'allarme (al più presto 1.245 min da `FNX_T0`, con 15 min di avvio). Nessun danno
provato; è il conto del piano che non torna.
Come si sistema: correggere il conto nel piano. Oppure mettere il `curl` sotto `timeout $(resto1)`, come gli altri
comandi del passo 2.

### B3 (BASSO): la riga del giro 2 sul codice è nella tabella dei giri sul piano

`P10-kit-sintesi-piano.md`:
- r. 294 (dentro la tabella del §9 sul piano, fra il giro 3 e il giro 4 del piano): `| 2 (commit 0c9d0253) | 0/0/1/1
  (gstack/30-review-P10-codice-giro2.md ...`;
- r. 344 (la tabella "Giri sul codice"): c'è solo il giro 1.

Chi legge la tabella dei giri sul codice non trova il giro 2, e la tabella del piano ha due righe "2".
Come si sistema: spostare la riga sotto la r. 344.

## Confermati (controllati e giusti, con la prova)

| Punto | Prova |
| --- | --- |
| `FILTER_OUT_HBM_META_INJECTIONS`, usato in `Makefile.xsim.inc` r. 57-62, esiste | definito in `Makefile.common.inc` r. 147: `grep -v "\*\*\*Meta" \| sed '/^$$/d'` |
| la lista dei file di XSIM contiene i nostri file, anche se `top.xsim.f` del modello ha solo `CL_TEMPLATE.sv` | `make` chiama `generate_sim_file_list.py` (`Makefile.xsim.inc` r. 48, `Makefile.common.inc` r. 236-238), che prende ogni file di `design/` tranne `*h` e `*md`; `test_macchina.sh` caso `passa` lo controlla sulla lista vera |
| la sintesi legge tutti i nostri file | `synth_CL_TEMPLATE.tcl`: `read_verilog -sv [glob ${src_post_enc_dir}/*.{s,}v]`; `encrypt.tcl` copia `design/*.{v,sv,vh,svh,inc}` anche con `ENCRYPT=0` |
| `+timeout=1ms` del kit (`Makefile.common.inc` r. 86) non ferma una simulazione di 5,95 ms | in XSIM diventa `--define timeout=1ms` (`Makefile.xsim.inc` r. 34-35); lo legge solo `anp_base_macros.svh` (UVM), che il test non usa |
| i DMA della traccia vanno bene per il modello della shell, che vuole `cl_addr` allineato a 64 byte e fa `$fatal` altrimenti (`sh_bfm.sv` r. 1848-1849 e r. 2006-2007) | analisi della traccia: 1.280 DW e 379 DR, 0 non allineati; 121 DW e 174 DR finiscono a metà battuta e 1.344 attraversano i 4 KB, casi che il motore di `sh_bfm.sv` r. 1853-1919 tratta (riletto passo per passo con 33, 1.024 e 1.024 parole a metà pagina) |
| il DMA verso la CL è dato per finito solo quando tutti i comandi sono usciti | `sh_bfm.sv` r. 1882-1884: tutti i comandi del DMA vanno in coda nello stesso fronte (`h2c_dma_wr_cmd_cnt++`), quindi il contatore non torna a 0 fra due pezzi da 4 KB |
| la build è sincrona: `rapporti.tcl` non parte con un Vivado ancora acceso | `aws_build_dcp_from_cl.py` r. 372: `subprocess.run(cmd, shell=True, check=True)`; `timeout` (senza `--foreground`) manda il segnale a tutto il gruppo |
| nomi dei DCP e dei rapporti | `build_level_1_cl.tcl` r. 30-154: `${CL}.${TAG}.<passo>.dcp` in `checkpoints`, `*_timing.rpt` in `reports` (anche `post_phy_opt_timing.rpt`, preso dal `glob` della r. 178); log `fnx.vivado.log` in `build/scripts` (r. 367 dello script) |
| `clk_main_a0` esiste con 4 ns nelle ricette predefinite | `aws_gen_clk_constraints.tcl` r. 24-46 |
| `poke_pcis_wc` toglie da sé una risposta B: con `svuota_b` prima e dopo il conto resta giusto | `sh_bfm.sv` r. 1663-1667; il test usa contatori `n_aw`/`n_b` presi alle stesse condizioni con cui il modello aggiunge e toglie (r. 666 e r. 724) |
| la ricetta A0 è 250 MHz per `clk_main_a0` e `clk_core` | `sh_bfm.sv` r. 1227-1231 |
| tempi del tetto | 5 + 30 + 2 + 180 + 960 + 35 = 1.212; + 9 di `timeout -k` = 1.221; + 15 = 1.236; 252 × 300 = 75.600 s ≤ 86.400; 1.435 − 1.221 = 214 |
| costo | `python3 costo.py` → 5,62 / 9,37 / 19,90 €; `awk -F= -f costo.awk tetto.sh` dà lo stesso (il conto in `awk` vuole `-F=`, come dice il suo commento) |

## Corretti dal giro 2 (controllati)

- `stato()` di `raccogli.sh` r. 28-30: lo stderr va in un file a parte e vale solo uno stato EC2 noto. Il caso 21 di
  `test_aws_finto.sh` passa.
- Nome della macchina in `lancia.sh` r. 113-114: lo stderr va a parte e il nome deve avere la forma `^i-[0-9a-zA-Z]+$`.
  Il caso 22 passa.
- Console vecchia in `raccogli.sh` r. 79-88. Il caso 23 passa.
- `test_macchina.sh` uccide solo i pid dei processi finti (`pid_finti`); la riga dell'allarme è controllata tutta; la
  build parte con `xdma_shell`, `ENCRYPT=0`, `CL=fnx_cl_f2` (controllato in `vivado.log` del caso `passa`).

## Aperti (solo la corsa vera li decide; nessun rilievo)

- Velocità di XSIM, durata di `compile_cl_ips.py` (dentro i 180 min della simulazione) e di Vivado: li dicono le righe
  `FNX|`.
- 64 KB di console: dopo `FNX|INIZIO` arrivano al più circa 54 KB di righe FNX (stima del giro 2, che ho riletto).
  Le righe del boot vengono prima di `INIZIO` e non contano. Non ho trovato altre fonti di righe sulla seriale
  durante la corsa che si possano provare qui.
- Il commit delle IP: `hdk_setup.sh` r. 234 fa `pull` della punta del ramo, non del sottomodulo fissato. La riga
  `FNX|kit` lo dice (`DIVERSO da 6d32be97`).

## Specialisti (fatti in linea da me, uno per uno)

| Specialista | Esito |
| --- | --- |
| security | niente segreti nello user-data né nei log; `FNX_EMAIL` entra nel JSON del budget senza escape, ma un errore lì dà solo "budget NON creato" (r. 93); file della macchina controllati con sha256 e kit fissato al commit. NO FINDINGS |
| data-migration | nessuno schema né dato persistente. NO FINDINGS |
| api-contract | contratti con il kit (firme di `sh_dpi_tasks.svh`, gerarchia `tb.card.fpga.sh`, opzioni di `aws_build_dcp_from_cl.py`) riletti sul codice di AWS; codici di uscita di `lancia.sh` (1 su ogni errore) giusti. Per i dati dei DMA dalla CL vedi B1 |
| design | nessuna interfaccia grafica. NO FINDINGS |
| performance | XSIM: `hm_put_byte` e `hm_get_byte` per byte su 10,6 MiB sono circa 11 milioni di chiamate. È un costo del modello di AWS, ed è già fra le cose che la corsa misura (righe di avanzamento). NO FINDINGS |
| state-machines | stati di `raccogli.sh` (`running`/`pending`/terminata/sconosciuto, `FORZA`, `VECCHIA`, `FINITA`) e freni (`shutdown`, `poweroff -f`, allarme): un allarme si cancella solo con la macchina terminata davvero; nessun passaggio saltato. NO FINDINGS |
| testing | i tre test passano; le alterazioni coprono R, P, BR, DR, BW, DW riletto, la E e DW dopo BW. Il lint di `test_kit.sh` gira con `-Wno-lint -Wno-style`; con `-Wall` escono solo avvisi senza effetto (vedi sopra). Le X dei DMA non si possono provare con Verilator: B1 |
| maintainability (solo consigli) | `sulla_macchina.sh` ripete 4 volte la stessa riga `bash -lc "source '$S' ...; source hdk_setup.sh -s"`; si potrebbe farne una funzione. Consiglio, nessun voto |
| simplification (solo consigli) | nessuna struttura in più rispetto a quello che il piano chiede. NO FINDINGS |
| cross-cutting | tetto, allarme e costo letti tutti da `tetto.sh`; il conto delle righe (`righe=`) torna fra `fine()`, `copia`, la r. 170 e `raccogli.sh`. Il tempo del passo 1: B2 |

## EDGE-CASE AUDIT (inline)

Fatta nella stessa istanza, perché non ci sono sotto-agenti. Casi provati sul codice:
- traccia non aperta o con l'intestazione sbagliata: `FINE|errori=1` prima di `$fatal`, quindi `SIM=FAIL`;
- XSIM fermato dal tempo massimo: rc 124 o 137, quindi `TEMPO_SCADUTO`, e l'ultima riga di avanzamento va sulla
  console;
- OCL che non risponde (`axil_bfm.sv` r. 246-247, attesa senza fine): la ferma il `timeout` della simulazione a
  180 min, poi la build parte. Costo noto (circa 2,8 €), già nel §7 del piano;
- `n_ops < 20`: `prossimo` = 0, quindi una riga per operazione; nessuna divisione per zero (r. 230);
- `resto2` a 1 s: `amb` dà versioni vuote, senza blocco;
- `git-lfs` assente: ogni `source hdk_setup.sh -s` riprova `dnf`, sempre dentro un `timeout`.

Nessun rilievo in più oltre a B1-B3.

## Pre-Landing Review: 3 issues (0 critical, 3 informational)

- [INFORMATIONAL] (confidence: 8/10) docs/rtl-fpga/fase3/P10-kit-sintesi-piano.md:145: le X nei DMA dalla CL
  diventano 0 nel modello della shell (`sh_dpi_tasks.svh` r. 88), quindi il test non le vede (B1).
- [INFORMATIONAL] (confidence: 9/10) lab/rtl-fpga/fase3/aws/sulla_macchina.sh:40: `curl -m` vale per ogni tentativo;
  il passo 1 può durare circa 10 min, non 5. Provato con un server locale (B2).
- [INFORMATIONAL] (confidence: 10/10) docs/rtl-fpga/fase3/P10-kit-sintesi-piano.md:294: la riga del giro 2 sul codice
  è nella tabella del piano (B3).

Gate edits: 6 listed, 4 read, 1 nella parte P10 (RH-13, `kit/fai_traccia.py` r. 40-42, `# noqa: E402`): tenuto, perché
gli `import` vengono dopo il cambio di `sys.path`, ordine voluto; 0 restored, 0 open.

## Esito

| Giro | C | A | M | B |
| --- | --- | --- | --- | --- |
| 3 (questo) | 0 | 0 | 0 | 3 |

**Esito: pulito** (zero CRITICO e zero ALTO provati). Per le regole del progetto i tre BASSI vanno corretti o
motivati, e la correzione ripassa da un revisore nuovo. Il revisore esterno di questo giro va lanciato a parte (la
voce esterna della skill non c'è: Codex non è installato).
