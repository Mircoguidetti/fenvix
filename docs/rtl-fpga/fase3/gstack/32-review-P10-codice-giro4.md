# P10, codice: gstack `review`, giro 4 (22/12/2026)

Oggetto: commit `4dc1c3cf` (diff da `0654ed3b`), solo la parte P10: `lab/rtl-fpga/fase3/aws/` e
`docs/rtl-fpga/fase3/P10-kit-sintesi-piano.md`. Il kit AWS letto è in `/home/claude/ext/aws-fpga-hdk` (commit `c0671419`,
controllato con `git log -1`). Non ho lanciato niente su AWS, non ho fatto commit e non ho cambiato file del repo, tranne
questo rapporto. Le prove fatte a mano sono in `/tmp/r4`.

| Voto | Quanti | Rilievi |
| --- | --- | --- |
| CRITICO | 0 | — |
| ALTO | 0 | — |
| MEDIO | 0 | — |
| BASSO | 2 | B1: `raccogli.sh` r. 38-39 (nuovo nel giro 3): la console senza `--latest` viene buttata quando ha meno righe FNX di quella salvata, anche se ha `FNX\|FINE`; allora `raccogli.sh` dice "righe perse" mentre AWS le dava. Serve una console oltre i 64 KB. B2: il piano (r. 125-126) dice "fino al tetto (accensione + 1.260 min)", `lancia.sh` r. 155 stampa accensione + 1.275 min. |

## Come è stata fatta

- Skill: `gstack` (instradamento) → `review`. L'ho letta da `~/.claude/skills/gstack/review/SKILL.md`, perché `review` non
  è fra le skill che questa istanza può chiamare con lo strumento Skill. Modalità "full review --all-specialists".
  Ho letto ed eseguito:
  - `sections/full-workflow.md`, `sections/review-army.md` e `sections/edge-case-audit.md`;
  - `gstack-skill-start --skill review`;
  - `gstack-review-log --start review` e `--start edge-case-audit`;
  - `gstack-review-precision select --all-specialists --markers` (elenco attivo: state-data-preservation,
    boundaries-contracts, enum-callers-sideways, concurrency-safety, gate-integrity, approval-classes, python,
    ci-scripts, tests, state-machines, calibration);
  - `gstack-gate-diff`, `gstack-banned-terms`, `gstack-approval-classes`, `gstack-specialist-stats`,
    `gstack-review-read`.
- Specialisti: questa istanza non ha lo strumento per lanciare sotto-agenti, quindi li ho fatti io, uno per uno
  (sezione "Specialisti"). `--all-specialists` li forza tutti, anche performance, che `gstack-specialist-stats` segna
  `GATE_CANDIDATE`. Deciso da Claude, da rivedere.
- Verifica dei casi limite: fatta qui, nella stessa istanza (`EDGE-CASE AUDIT (inline)`), perché non posso lanciare
  sotto-agenti.
- Voce esterna della skill: `gstack-codex-probe preflight` dà `CODEX_MODE: not_installed`, quindi non c'è. Il revisore
  esterno (un'altra istanza di Claude) lo lancia chi mi ha chiamato, come vuole CLAUDE.md.
- Punti di approvazione della skill: nessuna correzione (mi è stato chiesto solo il rapporto). Deciso da Claude, da
  rivedere.
- Prove eseguite qui (gratis; nessun file del repo toccato; una sola copia di `test_macchina.sh`):
  - `bash test_aws_finto.sh` → `TEST AWS FINTO: OK` (17 s);
  - `bash test_macchina.sh` → i 18 casi, da `passa` a `file` (compreso il nuovo `file_tempo`), sono tutti `ok`.
    Esito `TEST MACCHINA: OK` (4 min 12 s, kit vero in `/tmp/p10/af-p10`);
  - `bash kit/test_kit.sh`:
    - la traccia rifatta è uguale a quella del repo;
    - le firme passano: 15 funzioni e 6 segnali, 0 errori;
    - il lint non dà avvisi;
    - il test passa con i semi 0, 7 e 12345 (5.945.200 / 5.947.036 / 5.947.096 ns);
    - le 9 alterazioni danno tutte "giusto";
    - esito `test_kit: PASSATO` (3 min 30 s);
  - `python3 -I costo.py` e `awk -F= -f costo.awk tetto.sh` danno gli stessi numeri: 5,62 / 9,37 / 19,90 €, cioè il
    26,5% dei 75 €;
  - un controesempio per B1 in `/tmp/r4/m1`, con l'`aws` finto copiato da `test_aws_finto.sh` r. 12-55;
  - l'unità `cloud-final.service` di cloud-init 23.4 (scaricata da GitHub, pubblica), per la nota sui freni qui sotto.
- Gate scan: `GATE_SUMMARY: listed=6 eligible=4 inspected=4 unread=0 tagged={RH-13:3,RH-16:1}`. Nella parte P10 c'è un
  solo pezzo: RH-13 in `kit/fai_traccia.py` r. 40-42 (`# noqa: E402`). Non nasconde un errore: gli `import` vengono dopo
  il cambio di `sys.path`, che è l'ordine voluto. Gli altri pezzi sono di `core-v4`, non di P10.
- Termini vietati: `BANNED_TERMS: none`. Classi di approvazione: non controllate (`APPROVAL_SOURCE_UNAVAILABLE`:
  `origin/0654ed3b` non si risolve).

## Rilievi

### B1 (BASSO): una console finale con `FNX|FINE` viene buttata se ha meno righe FNX di quella salvata

Codice (`raccogli.sh`, scritto nel giro 3 per il rilievo M1):
- r. 32-33: `--latest` vuoto o fallito, quindi si legge la console senza `--latest`;
- r. 38-39: se il file salvato esiste e la console nuova ha meno righe `FNX|`, si fa `c=""`. Il confronto guarda solo
  il numero delle righe, non se la console nuova ha `FNX|FINE|`;
- r. 89-90 e r. 98: con `LETTA=no` e il file salvato senza `FNX|FINE`, il riassunto dice "AWS non dà più la console
  ... le righe della corsa dopo quell'ora sono perse" e "console vecchia e parziale".

Prova (controesempio in `/tmp/r4/m1`, con l'`aws` finto di `test_aws_finto.sh`):
1. Primo `raccogli.sh` a 840 min, corsa viva. Salva 5 righe FNX (`INIZIO`, `kit`, `sim`, `build_inizio`,
   `build_avanzamento`).
2. Poi la macchina è `terminated`, `--latest` fallisce, e la console senza `--latest` ha 3 righe FNX, fra cui
   `FNX|FINE|1100min|sim=PASS|build=codice_0|righe=60|errori=0`.
3. Uscita del secondo `raccogli.sh`:

```
== RIASSUNTO i-0finto (da incollare in chat)
ATTENZIONE: AWS non dà più la console: sotto ci sono solo le righe salvate da un raccogli.sh di prima (...), quando la corsa era a metà; le righe della corsa dopo quell'ora sono perse
FNX|INIZIO|x
...
FNX|build_avanzamento|500min|post_place
CONTROLLO: console vecchia e parziale: non si sa come è finita la corsa (righe perse, non un errore della corsa)
```

`grep -c 'FNX|FINE' console-i-0finto.txt` dà 0: la console con i risultati non viene salvata. Prima del giro 3, la r. 35
di allora la scriveva sempre, quindi questo caso è nuovo.

Quando succede davvero: servono due cose che qui non si possono provare.
- Le righe dopo `FNX|INIZIO` devono superare i 64 KB della console. Solo così la finestra finale ha meno righe FNX di
  una presa prima. Le stime dei giri 2 e 3 dicono al più circa 51-54 KB, e i messaggi dello spegnimento sulla seriale
  non sono misurati.
- `--latest` non deve dare la console su una macchina terminata (non documentato).

Per questo il voto è BASSO. Se succede, Mirco legge "righe perse" e rifà una corsa (fino a circa 20 €), mentre i
risultati erano ancora in AWS.

Correzione proposta (non fatta): alla r. 38-39 non buttare la console nuova se contiene `FNX|FINE|`. Aggiungere a
`test_aws_finto.sh` il caso qui sopra.

### B2 (BASSO): l'ora fino a cui rilanciare `raccogli.sh` è diversa fra piano e codice

- Piano, r. 124-126: "lo si rilancia ... subito di nuovo ogni volta che finisce ... fino al tetto (accensione +
  1.260 min)".
- `lancia.sh` r. 155 stampa invece `fino a $(ora $((TETTO_MIN + AVVIO_MIN)))`, cioè accensione + 1.275 min.
  `test_aws_finto.sh` caso 14 lo controlla così: accensione 23/12 08:00, quindi "fino a 24/12 05:15 UTC" = + 21 h 15.
- `raccogli.sh` r. 71 usa lo stesso 1.275 (`OLTRE`).

Il codice è il più largo dei due, e un `raccogli.sh` lanciato dopo la cancellazione non fa danni (prova la console e
dice cosa trova). Quindi sulla corsa non cambia niente: è solo il testo del piano che non dice quello che `lancia.sh`
stampa. Correzione proposta: nel piano scrivere "fino ad accensione + 1.275 min (tetto + avvio), l'ora che `lancia.sh`
stampa".

## Confermati (controllati e giusti, con la prova)

| Punto | Prova |
| --- | --- |
| correzione M1 del giro 3: una console dell'accensione non sostituisce una salvata e non fa terminare una corsa viva | `raccogli.sh` r. 33-43 e 64 (`ATTUALE`, `partita-<id>`); `test_aws_finto.sh` casi 24 e 25 passano |
| correzione B2 del giro 3: tempo massimo esterno agli scaricamenti | `sulla_macchina.sh` r. 42 `timeout -k 5 $(resto1) curl ... -m 60`, con `resto1` > 5 garantito dalla r. 39; `lancia.sh` r. 53 `timeout -k 5 300`; `test_macchina.sh` caso `file_tempo` ok (sotto 60 s con un massimo di 20 s) |
| esito della simulazione | PASS solo con `FINE\|errori=0\|` nel file del test **e** `*** TEST PASSED ***` in `sim.log` (`sulla_macchina.sh` r. 140); il filtro del kit `grep -v "\*\*\*Meta" \| sed '/^$/d'` non toglie quella riga; `report_pass_fail_status` (`common_base_test.svh` r. 44-47) usa lo stesso `error_count` che il test alza in `sbaglio` |
| `chk_prot_err_stat` dà 0 o 1, mai X | `sh_bfm.sv` r. 1284-1298 |
| firme usate dal test | `sh_dpi_tasks.svh` r. 88, 106, 298, 410, 454, 509, 527, 575, 583, 661 (riletti) e `prova_test.py firme`: 0 errori |
| `peek_pcis` della BR finale non viene preso dal motore C2H | il motore prende un dato di lettura solo con `c2h_dma_started[chan]` (`sh_bfm.sv` r. 1941); `started` torna a 0 all'ultima battuta del DMA (r. 1955), e nella traccia la BR viene dopo l'ultima DR |
| OCL non usa la coda B della PCIS | `sh_bfm.sv` r. 1544-1546: `poke` su `PORT_OCL` va a `ocl_axil_bfm` |
| script Python del kit con il Python scelto | solo librerie standard in `generate_sim_file_list.py`, `compile_cl_ips.py`, `aws_build_dcp_from_cl.py` (`grep` degli `import`); il `#!/usr/bin/env python3` della build prende il collegamento in `$D/bin` |
| file della CL per sintesi e simulazione | `synth_CL_TEMPLATE.tcl`: `read_verilog -sv [glob ${src_post_enc_dir}/*.{s,}v]`, `-top ${CL}`; il modello ha in `design/` solo `CL_TEMPLATE.sv`, `CL_TEMPLATE_defines.vh` e `cl_id_defines.vh`; il nostro `fnx_cl_f2_defines.vh` definisce `CL_NAME fnx_cl_f2` come quello del modello |
| nomi del log e dei rapporti della build | `aws_build_dcp_from_cl.py` r. 367: `-log {build_tag}.vivado.log` nella cartella corrente (`build/scripts`); `build_all.tcl` r. 249-250: `reports` e `checkpoints` sotto `build` |
| `hdk_setup.sh -s` esporta le variabili delle IP anche senza scaricare | `hdk_setup.sh`: il controllo di `VIVADO_VERSION` e gli `export HDK_IP_SRC_DIR`/`HDK_BD_*` stanno fuori dai blocchi `skip_downloads`; `AWS HDK setup PASSED.` è l'ultima riga |
| il secondo freno (`nohup ... poweroff -f`) sopravvive alla fine dello script | cloud-init 23.4, `systemd/cloud-final.service.tmpl` r. 16-20: `Type=oneshot`, `TimeoutSec=0`, `KillMode=process`. Che la Rocky 8.10 dell'immagine abbia la stessa unità non l'ho verificato; il primo freno (`shutdown -h`) e l'allarme non dipendono da questo |
| tempi | 5 + 30 + 2 + 180 + 960 + 35 = 1.212; + 9 di `timeout -k` = 1.221; + 5 dello user-data = 1.226 < 1.260; 252 × 300 = 75.600 s ≤ 86.400 s |
| costo | `costo.py` e `costo.awk` uguali: 19,90 € al tetto, il 26,5% dei 75 € |

## Aperti (solo la corsa vera li decide; nessun rilievo)

- Righe FNX oltre i 64 KB della console. Restano aperte dai giri 1-3; B1 ne è una conseguenza nuova.
- Se `get-console-output --latest` dà la console su una macchina terminata: non documentato, non provabile qui.
- Il commit delle IP: `hdk_setup.sh` fa `pull` della punta del ramo, non del sottomodulo. La riga `FNX|kit` lo dice.
- Velocità di XSIM, durata di `compile_cl_ips.py` e di Vivado, `git-lfs` e Python sull'immagine: li dicono le righe
  `FNX|`.
- Le X nei dati delle letture via PCIS: il controllore AXI del kit può segnarle (`prot_x_count`) e allora il test dà
  FAIL con "controllore del protocollo AXI del kit: violazioni". È proprio quello che la corsa deve scoprire, non un
  difetto del test.

## Specialisti (fatti in linea da me, uno per uno)

| Specialista | Esito |
| --- | --- |
| testing | i tre test passano; le alterazioni coprono R, P, BR, DR, BW, DW riletto, la E e DW dopo BW; i casi 24 e 25 di `test_aws_finto.sh` coprono il giro 3. Manca il caso "console finale con FINE ma con meno righe": è B1 |
| maintainability (solo consigli) | come nel giro 3: la riga `bash -lc "source '$S' ...; source hdk_setup.sh -s"` è ripetuta più volte in `sulla_macchina.sh`. Consiglio, nessun voto |
| security | niente segreti nello user-data né nei log; file controllati con sha256 a un commit fisso; nessuna porta aperta né chiave. `FNX_EMAIL` entra nel JSON del budget senza escape, ma un errore lì dà solo "budget NON creato". NO FINDINGS |
| performance | 11 milioni di chiamate `hm_put_byte`/`hm_get_byte`: è un costo del modello di AWS, già misurato dalle righe di avanzamento. NO FINDINGS |
| data-migration | nessuno schema né dato persistente. NO FINDINGS |
| api-contract | contratti con il kit riletti (tabella sopra); codici di uscita di `lancia.sh` (1 a ogni errore) giusti. NO FINDINGS |
| design | nessuna interfaccia grafica. NO FINDINGS |
| simplification (solo consigli) | nessuna struttura in più di quella che il piano chiede. NO FINDINGS |
| state-machines | stati di `raccogli.sh`: `ATTUALE`, `LETTA`, `partita-<id>`, `FORZA`, `VECCHIA`, `FINITA`. Il passaggio "console salvata → console nuova" sceglie col solo numero delle righe e può buttare quella con la fine: B1. Nessun altro passaggio saltato; l'allarme si cancella solo con la macchina terminata davvero |
| cross-cutting | tetto, allarme, costo e ore stampate vengono tutti da `tetto.sh`; il conto `righe=` torna fra `fine()`, `copia`, la r. 172 e `raccogli.sh`. Il testo del piano sull'ora finale non torna con il codice: B2 |

## EDGE-CASE AUDIT (inline)

Fatta nella stessa istanza, perché non ci sono sotto-agenti. Casi ripercorsi sul codice:
- `--latest` fallito con una macchina viva e la console salvata: tenuta, nessuna terminazione (caso 24). Con la macchina
  terminata e la console finale con meno righe: B1;
- `--latest` fallito al primo `raccogli.sh`, senza console salvata: si salva quella dell'accensione, `ATTUALE=no`,
  nessuna terminazione forzata. Al giro dopo `--latest` la sostituisce;
- stato `pending`, `stopping` o `stopped` senza `FNX|FINE`: si termina. `pending` non capita, perché `lancia.sh`
  aspetta `FNX|INIZIO`; una macchina fermata non ha più la corsa;
- `sorveglia` fermato con `kill`: il suo `sleep` resta orfano al più 300 s, senza scrivere niente; `tee` finisce la sua
  riga, perché è un processo a parte;
- `timeout` sui passi messi in background: senza `--foreground` manda TERM e poi KILL a tutto il suo gruppo, quindi
  anche a Vivado, che la build lancia con `subprocess.run(shell=True)`;
- `set -u` con `"${COPPIE[@]}"` vuoto: con bash 4.4 di Rocky 8 non dà errore; e `FNX_IMPRONTE` non è mai vuota.

Nessun rilievo oltre a B1 e B2.

## Pre-Landing Review: 2 issues (0 critical, 2 informational)

- [INFORMATIONAL] (confidence: 8/10) lab/rtl-fpga/fase3/aws/raccogli.sh:38: la console senza `--latest` con
  `FNX|FINE|` viene buttata se ha meno righe FNX della salvata; il riassunto dice "righe perse" (B1, controesempio in
  `/tmp/r4/m1`).
- [INFORMATIONAL] (confidence: 9/10) docs/rtl-fpga/fase3/P10-kit-sintesi-piano.md:126: "accensione + 1.260 min" contro
  le + 1.275 stampate da `lancia.sh` r. 155 (B2).

Gate edits: 6 listed, 4 read, 1 nella parte P10 (RH-13, `kit/fai_traccia.py` r. 40-42, `# noqa: E402`): tenuto, perché
gli `import` vengono dopo il cambio di `sys.path`, ordine voluto; 0 restored, 0 open.

## Esito

| Giro | C | A | M | B |
| --- | --- | --- | --- | --- |
| 4 (questo) | 0 | 0 | 0 | 2 |

**Esito: pulito** (zero CRITICO e zero ALTO provati). Per le regole del progetto i due BASSI vanno corretti o motivati,
e la correzione ripassa da un revisore nuovo. Il revisore esterno di questo giro va lanciato a parte, perché la voce
esterna della skill non c'è (Codex non è installato).
