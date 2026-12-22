# P10, codice: gstack `review` (full review, tutti gli specialisti), giro 1 (vale anche come giro 5 del piano)

Bersaglio: ramo `claude/agenti`, commit `04e69c98`, diff `git diff 0654ed3b 04e69c98 -- lab/rtl-fpga/fase3/aws docs/rtl-fpga/fase3/P10-kit-sintesi-piano.md`
(15 file, 2.122 righe aggiunte). Copia di lavoro: `/tmp/gstack-p10-giro1/` (archivio del commit e clone locale per gli
strumenti di gstack). Kit AWS letto al commit `c0671419` (`/tmp/p10/af-p10`, non modificato; le prove lo copiano).
Esecutore: un'istanza di Claude per la skill. Data: 22/12/2026.

## Cosa ha verificato / cosa NON ha verificato

Verificato (con comando eseguito o riga citata):
- Le tre prove gratis passano sul commit, eseguite qui: `test_aws_finto.sh` → `TEST AWS FINTO: OK`;
  `kit/test_kit.sh` → `test_kit: PASSATO` (traccia rifatta uguale, 15 funzioni e 6 segnali controllati, PASS con semi
  0, 7, 12345, FAIL giusto in tutte e 7 le alterazioni); `test_macchina.sh` → 15 casi `ok`, `TEST MACCHINA: OK`.
- Kit: nomi dei DCP `${CL}.${TAG}.<passo>.dcp` (`build_level_1_cl.tcl` r. 40-143, `synth_cl_footer.tcl` r. 25), log
  `${build_tag}.vivado.log` nella cartella corrente (`aws_build_dcp_from_cl.py`), Vivado lanciato in primo piano
  (`subprocess.run(... check=True)`), controllo `CL_DIR` dentro la cartella corrente, `-t` = etichetta; rapporti
  `build/reports/<cl>.<tag>.post_*_timing.rpt`; `create_new_cl.py` (radice git, copia di `CL_TEMPLATE`);
  `generate_sim_file_list.py` (esclude `*.h`/`*h`, quindi i `.vh`); `Makefile.header.inc` (`TEST_NAME`, controllo di
  `$(PWD)`), `Makefile.common.inc` (`AXI_MEMORY_MODEL=1` → `_sv_fast`), `Makefile.xsim.inc` (xelab del modulo `$(TEST)`,
  xsim in pipe); `encrypt.tcl` con `ENCRYPT=0` copia `design/*.{v,sv,vh,svh,inc}`; la sintesi legge `*.{s,}v`.
- Test SV contro il modello della shell (`sh_bfm.sv`, `sh_dpi_tasks.svh`): firme di `poke_ocl`, `peek_ocl`,
  `que_buffer_to_cl`, `que_cl_to_buffer`, `start_que_*`, `is_dma_*_done`, `hm_put_byte`/`hm_get_byte`,
  `poke_pcis_wc` (che toglie da sé una risposta B, r. 1663-1667), `peek_pcis` (arsize fisso 6, r. 744), `power_up`;
  DMA H2C "finito" all'ultima battuta W (r. 702-705), coda B non svuotata dal DMA (r. 721-730), DMA allineati a 64 byte
  obbligatori (r. 1849, 2001: tutti i 1.659 DMA della traccia lo sono, contato).
- Lo spezzamento dei DMA del modello AWS rifatto in Python su tutta la traccia: 1.659 DMA → 3.128 burst, tutti
  contigui, nessuno attraversa 4 KB, `len` sempre in 0..255.
- Costi e tempi: `costo.py` e `costo.awk -F= ... tetto.sh` danno 5,62 / 9,37 / 19,90 €, rifatti a mano uguali;
  allarme 252 × 300 s = 75.600 s ≤ 86.400.
- Freni: `shutdown -h +TETTO` e `poweroff -f` prima di scaricare `sulla_macchina.sh`; allarme creato prima
  dell'attesa; macchina terminata se l'allarme non si crea o se la corsa non parte; `raccogli.sh` toglie l'allarme
  solo a terminazione confermata; `DeleteOnTermination`; `timeout` di GNU manda il segnale al gruppo di processi, quindi
  ferma anche Vivado/XSIM figli.
- `hdk_setup.sh -s` senza le IP: provato qui (rilievo 3).
- Comandi di Vivado in `rapporti.tcl`: `-pblocks` di `report_utilization` documentato (UG906 "Show Utilization for
  Specific Pblocks", https://docs.amd.com/r/2025.2-English/ug906-vivado-design-analysis/Show-Utilization-for-Specific-Pblocks;
  UG835 https://docs.amd.com/r/en-US/ug835-vivado-tcl-commands/report_utilization); gli altri sono quelli di
  `vivado-licenza/prova.tcl` (corsa il 19/12) più proprietà standard dei percorsi.
- Memoria: la guida AWS chiede almeno 4 vCPU e 32 GiB (`User_Guide_AWS_EC2_FPGA_Development_Kit.md` r. 228): la
  m7i.4xlarge ne ha 64.
- Diff senza chiavi o token (ricerca di `AKIA`, `secret`, `password`, `token`, chiavi private: niente).

NON verificato (non si può qui):
- che XSIM compili RTL e test (in particolare `foreach`/`.delete()` sulla coda gerarchica
  `tb.card.fpga.sh.cl_sh_b_resps`), quanto dura `compile_cl_ips.py` e quanto va veloce XSIM su 64 core;
- che Vivado sintetizzi, la durata e la memoria della build, i 250 MHz, la presenza di `pblock_CL` in post_opt;
- il comportamento vero di AWS (console da 64 KB, allarme con dati mancanti).
Sono i punti aperti, ognuno con la misura che lo decide.

## Come è stata eseguita la skill (e cosa non si è potuto fare)

- Preambolo `gstack-skill-start` eseguito (`SESSION_KIND: interactive`, 3 lezioni passate sul kit F2 lette e usate:
  Python 3.6 nel pacchetto finale, tempi da post_phys_opt, build da `build/scripts`).
- Passo 1: `gstack-review-precision select --all-specialists`: `REVIEW_MODE: multi-agent`, 10 specialisti
  (security, data-migration, api-contract, design, performance, state-machines, testing, maintainability,
  simplification, cross-cutting). **Non lanciati come agenti separati: in questa istanza lo strumento Agent non
  c'è.** Le liste di controllo sono state applicate da me, in linea, una dopo l'altra (copertura ridotta, scritta qui).
  Pertinenti: testing, security (shell, segreti), cross-cutting (tempi massimi, errori inghiottiti), state-machines
  (passi della corsa e freni). Data-migration, api-contract, design, performance: niente di pertinente in script bash/
  Tcl/SV.
- Passo 1.5 (piano): piano letto per intero e confrontato con il codice (sotto).
- Passo 3.5: `gstack-gate-diff` sul diff dal merge base: 2 pezzi RH-13, entrambi in `core-v4/chip/chip4.py`, fuori dal
  bersaglio. Nel bersaglio: `Gate edits: none detected` (file di prova tutti nuovi; `tetto.sh` aggiunge solo costanti).
- Passo 3.6: ricerca web con WebSearch (Aside non c'è), senza nomi del progetto.
- Passo 4.7 (QA): superficie funzionale (script); prove = le tre suite del repo più due prove mie (hdk_setup senza IP,
  spezzamento dei DMA), tutte in `/tmp/gstack-p10-giro1`.
- Passo 4.8: audit dei casi limite fatto in linea (non come agente: stesso motivo). **Voce esterna (Codex): non
  installato, `outside_status: unavailable`.** Il revisore esterno lo lancia chi ha chiesto questo giro.
- Passo 5: nessuna correzione (il compito chiede solo il rapporto). Punti di approvazione: nessuno raggiunto; la scelta
  di non correggere è "deciso da Claude, da rivedere".
- Passo 5.8: registro scritto con `completed:false` (specialisti non lanciati come agenti, voce esterna assente).

## Piano contro codice (giro 5 del piano)

Fatti come scritto: tutti i file della §3; passi 0-7 della §4 con i tempi di `tetto.sh` (tranne il passo 1, rilievo 1);
`--no-encrypt -t fnx`; `make` da `verif/scripts` senza `-C`; build da `build/scripts`; `waves.tcl` con solo
`run -all; quit`; esito dal file del test; traccia con percorso assoluto; Python ≥ 3.10 con i tre casi; `wget`; LFS
controllato; `df` e versioni in `FNX|kit`; sintesi anche se la simulazione fallisce; macchina accesa fino al tetto dopo
`FNX|FINE`; le prove della §6 (15 casi, 7 alterazioni, firme). Differenze: rilievi 1, 2, 3.

## Rilievi (provati)

### 1. BASSO: i tempi massimi dei passi 1 e 2 non sono quelli del piano; il caso più lento supera il tetto

- `tetto.sh` r. 9 `FILE_MAX_MIN=5` non è usato da nessun file. Prova: `grep -rn FILE_MAX_MIN lab/rtl-fpga/fase3/aws`
  → solo `tetto.sh:9`. Il passo 1 è limitato solo da `curl -fsSL --retry 3 -m 120` per file (`sulla_macchina.sh` r. 37):
  11 file × 4 tentativi × 120 s = 88 min al massimo, non 5.
- Il passo 2 ha `KIT_MAX_MIN=30` solo su `hdk_setup.sh` (r. 82); prima ci sono `timeout 10m dnf ... python3.11` (r. 68),
  `timeout 10m dnf ... wget` (r. 73), `timeout 10m git fetch` (r. 77): fino a circa 30 + 32 = 62 min.
- Conto: 88 + 62 + 3 + 182 + 962 + 37 = 1.334 min dall'inizio dello script, oltre `TETTO_MIN=1260`: in quel caso
  `shutdown` arriva durante i rapporti e `FNX|FINE` non esce. Il piano §4 dice invece "Nel caso più lento (tutti i
  passi al massimo, più i 2 min di `timeout -k`) `FNX|FINE` arriva verso 1.227 min".
- Perché basso: serve una rete lenta in tre punti insieme a una build che arriva ai 960 min; la macchina si spegne e si
  cancella comunque.
- Correzione proposta: un `timeout ${FILE_MAX_MIN}m` attorno al ciclo dei download (o togliere la costante e scrivere
  88 min nel piano), e mettere i tre `timeout 10m` dentro il budget del passo 2 (o contarli nel piano).

### 2. BASSO: piano e `tetto.sh` danno tempi diversi per il passo 6

- Piano §4, riga del passo 6: "40 min"; r. 99: "La somma dei massimi dei passi 1-6 è 1.217 min".
- `tetto.sh` r. 14: `RAPPORTI_MAX_MIN=35`, usato da `sulla_macchina.sh` r. 157. Somma vera 5 + 30 + 2 + 180 + 960 + 35 =
  1.212 (con `-k`: 1.221).
- Effetto: nessuno sul tetto (margine più grande); il piano dice un numero che il codice non usa.
- Correzione: scrivere 35 min e 1.212 nel piano (o portare `tetto.sh` a 40).

### 3. BASSO: con le IP mancanti la build non "va avanti", come dicono lo script e il piano

- `sulla_macchina.sh` r. 90-91: se `VIVADO_VERSION` delle IP non è 2025.2 scrive "simulazione saltata, la build va avanti
  (non usa le IP)"; il piano §4 passo 2: "un errore di LFS fa saltare solo la simulazione, perché la build non usa le IP".
- `hdk_setup.sh` (kit, r. 238-249) controlla `VIVADO_VERSION` e fa `return 1` **prima** di esportare `HDK_IP_SRC_DIR`,
  `HDK_BD_SRC_DIR`, `HDK_BD_GEN_DIR` (r. 252-254); `build_all.tcl` r. 192-210 senza quelle variabili stampa `ERROR` ed
  esce. Prova eseguita (Vivado finto, copia del kit in `/tmp/gstack-p10-giro1/prova-ip`):
  `ip_ok: rc=0 ... HDK_IP_SRC_DIR=.../cl_ip.srcs/sources_1/ip` e, tolto `VIVADO_VERSION`,
  `ip_mancanti: rc=1 ... HDK_IP_SRC_DIR=NON_IMPOSTATA`.
- Il caso dei puntatori LFS (quello che `test_macchina.sh` prova, caso `lfs`) invece è giusto: `VIVADO_VERSION` non è un
  file LFS (`git lfs ls-files` non lo elenca) e c'è, quindi le variabili si esportano.
- Effetto: se il sottomodulo delle IP non arriva (errore di rete), la corsa è persa ma la console dice che la build va
  avanti; la causa si legge solo nelle 15 righe di `build_uscita`. Basso perché raro e la macchina si spegne comunque.
- Correzione: distinguere i due casi; con `VIVADO_VERSION` diverso dire "build impossibile" e chiudere con `fine kit`.

Conteggio: **CRITICO 0, ALTO 0, MEDIO 0, BASSO 3.**

**Esito: pulito** (zero CRITICO e zero ALTO provati), con 3 bassi da correggere o scrivere con il motivo.

## Osservazioni senza voto (non sono errori del commit)

- **Contatore del modello AWS.** `poke_pcis_wc` usa l'id 0 e il canale W del modello toglie 1 a
  `h2c_dma_wr_cmd_cnt[0]` a ogni `wlast` (`sh_bfm.sv` r. 702-705): dopo una scrittura BAR4, un DMA verso la CL sul canale
  0 non sarebbe mai "finito". Con questa traccia non succede: le due BW sono le operazioni 8070-8071 e dopo c'è solo un
  DR e il BR (contato). Il banco finto non lo imita: se una traccia futura mettesse una DW dopo una BW, `test_kit.sh`
  non se ne accorgerebbe. `fai_traccia.py` mette la BAR4 sempre alla fine.
- **Tempi diversi nel banco finto: poco diversi.** Con le pause la fine passa da 5.945.200 a 5.947.036 ns (+0,03%): la
  CL accetta una battuta ogni parecchi cicli e le pause si assorbono. La forma vera dei burst AWS è diversa (l'ultima
  battuta parziale va in un burst a sé: 3.128 burst sui 1.659 DMA): lo dice solo XSIM.
- **Allarme CloudWatch** (dal modello 3a): 252 punti su 252 con `notBreaching`; un punto mancante sposta lo scatto.
  È il freno di riserva; i freni sulla macchina restano.

## Punti aperti (si decidono con una misura)

| Dubbio | Misura che lo decide |
| --- | --- |
| XSIM compila il test (coda gerarchica, `$fscanf` in `string`) e la CL F2 | righe `FNX\|sim` e `sim_errore` della corsa |
| `compile_cl_ips.py` + 1,49 milioni di cicli stanno in 180 min | righe `sim_avanzamento` (ops/minuto) |
| la build sta in 960 min e in 64 GiB | `FNX\|build` e `dcp:`; `rapporti_non_aperto` |
| `pblock_CL` c'è in post_opt | `FNX\|util_cl` o `rapporti_errore\|util_cl\|pblock_CL assente` |
| la console da 64 KB tiene tutte le righe | riga `CONTROLLO` di `raccogli.sh` (`righe=`) |

## Pre-Landing Review

`Pre-Landing Review: 3 issues (0 critical, 3 informational)` — INCOMPLETE per la skill (`completed:false`): specialisti
non lanciati come agenti (strumento Agent assente), voce esterna Codex non installata.
- [INFORMATIONAL] (9/10) lab/rtl-fpga/fase3/aws/sulla_macchina.sh:37 — tempi massimi dei passi 1-2 non limitati come
  nel piano (`FILE_MAX_MIN` non usato); caso peggiore 1.334 min > 1.260.
- [INFORMATIONAL] (10/10) docs/rtl-fpga/fase3/P10-kit-sintesi-piano.md:95 — passo 6 a 40 min nel piano, 35 in `tetto.sh`.
- [INFORMATIONAL] (9/10) lab/rtl-fpga/fase3/aws/sulla_macchina.sh:90 — con `VIVADO_VERSION` diverso la build non va
  avanti (HDK_IP_SRC_DIR non esportata).

Gate edits: none detected nel bersaglio (4 listed, 2 read nel diff dal merge base, entrambi fuori dal bersaglio;
patterns: RH-1,RH-3,RH-4,RH-12,RH-13,RH-14,RH-15,RH-16; unlisted idioms: cpp).
EDGE-CASE AUDIT (inline): i rilievi 1 e 3 vengono da qui; nessun altro.
Codex: non installato; outside coverage unavailable.
