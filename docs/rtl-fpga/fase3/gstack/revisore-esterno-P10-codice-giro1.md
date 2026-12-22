# Revisore esterno, P10 codice, giro 1 (commit `04e69c98`)

Domanda: i comandi e gli script di `lab/rtl-fpga/fase3/aws/` (con `kit/`) e il piano
`docs/rtl-fpga/fase3/P10-kit-sintesi-piano.md` fanno davvero quello che promettono, senza errori seri?

Revisore indipendente: ho ricevuto solo i file e la domanda. Non ho letto i file di `docs/rtl-fpga/fase3/gstack/` su P10.
Ho lavorato su una copia in `/tmp/revisore-p10-giro1/repo` (`git archive 04e69c98`). Niente AWS, niente commit.

## Cosa ha verificato / cosa NON ha verificato

Verificato (con comandi eseguiti qui):
- Le tre prove del repo passano: `bash test_aws_finto.sh` → `TEST AWS FINTO: OK`; `bash test_macchina.sh` → 16 casi
  ok, `TEST MACCHINA: OK`; `bash kit/test_kit.sh` → `test_kit: PASSATO` (traccia rifatta uguale, 15 funzioni e 6
  segnali controllati, PASS con i semi 0/7/12345, FAIL giusto in tutte e 8 le alterazioni).
- Il clone sparso dello script (`git init`, `sparse-checkout set --cone hdk shared sdk`, `fetch --depth 1` del commit,
  `checkout FETCH_HEAD`), rifatto qui con git 2.43: rc=0, HEAD = `c0671419…`, 14 MB, ci sono `hdk_setup.sh` e
  `supported_vivado_versions.txt`.
- Lo user-data generato (`FNX_SOLO_USERDATA=1`): 2.228 byte, `bash -n` passa, i due freni vengono prima di tutto, lo
  sha256 di `sulla_macchina.sh` è fisso.
- Il taglio dei DMA del modello della shell: ho rifatto in Python l'algoritmo di `sh_bfm.sv` (r. 1817-1925 verso la
  CL, r. 1985-2050 dalla CL) su tutti i 1.659 DMA della traccia: 0 DMA con battute o byte sbagliati, 0 burst oltre
  4 KB, 0 indirizzi CL non allineati a 64 byte (il modello farebbe `$fatal`), lunghezza massima 8 KB (`len` da 28 bit e
  `axi_cmd.len` ≤ 127).
- Costo: `costo.py` e `costo.awk` danno gli stessi numeri (5,62 / 9,37 / 19,90 €); 0,8064 $/h, gp3, IPv4 e AMI
  gratuita ("free-to-use FPGA developer AMI", `User_Guide_AWS_EC2_FPGA_Development_Kit.md` r. 217; l'ID
  `ami-00a9175da40155cbe` = 1.19.5, Vivado 2025.2, r. 221).
- Prodotti a mano (lettura del codice del kit al commit `c0671419`) — vedi "Confermati".

NON verificato (qui non ci sono Vivado, XSIM, AWS):
- che XSIM compili il test e la CL e quanto vada veloce; quanto duri `compile_cl_ips.py`;
- che la sintesi e l'implementazione di Vivado passino e in quanto tempo; memoria su 64 GiB;
- il comportamento vero di CloudWatch (l'allarme che termina dopo 252 punti), di `get-console-output` dopo la
  cancellazione, di `growpart` sul disco da 200 GB, di Python/`git-lfs`/`perl` sull'immagine;
- il formato vero di `report_utilization -pblocks` (quante righe esce la `grep` dei rapporti).

## Confermati (verificati giusti)

1. Cartella della CL: `create_new_cl.py` copia `CL_TEMPLATE`; in `design/` restano solo i nostri file più
   `cl_id_defines.vh` (`find CL_TEMPLATE -type f`); la lista dei file di XSIM la rifà `generate_sim_file_list.py` da
   tutto `design/` (quindi anche `fnx_core.sv`, `rf_diviso_rete256_lutram.v`); la sintesi legge `*.sv` e `*.v` da
   `src_post_encryption` (`synth_CL_TEMPLATE.tcl`, `encrypt.tcl` copia `*.{v,sv,vh,svh,inc}`). Il file `.v` letto come
   SystemVerilog non usa parole riservate di SV (controllato con grep).
2. `make` da `$CL_DIR/verif/scripts`: `Makefile.header.inc` r. 28-34 vuole `CL_DIR` dentro `$(PWD)`; target
   `fnx_cl_f2_base_test: all` dopo la sostituzione del nome; `AXI_MEMORY_MODEL=1` con `C_TEST=test_null` dà
   `FAST_SIM_MODE`, `NO_DDR`, cartella `_sv_fast` (`Makefile.common.inc` r. 99-125). Il `+timeout=1ms` del kit diventa
   un `--define` (Makefile.xsim.inc), e nel banco non c'è nessun watchdog (`grep -i timeout`): i 5,95 ms simulati non
   vengono fermati.
3. Build: `aws_build_dcp_from_cl.py` controlla `CL_DIR` dentro la cartella corrente (r. 321) e `-c` = nome della
   cartella (r. 324-327); con `-t fnx` i DCP sono `fnx_cl_f2.fnx.<passo>.dcp` e `post_route.VIOLATED.dcp`
   (`build_level_1_cl.tcl` r. 40-143, `synth_cl_footer.tcl` r. 25); il log è `fnx.vivado.log` nella cartella degli
   script; ricetta predefinita A1, ma `clk_main_a0` è 250 MHz in A0, A1 e A2 (`Clock_Recipes_User_Guide.md` r. 28-30).
   `pblock_CL` esiste nella shell xdma (`xdma_shell_level_1_fp_cl.xdc` r. 28) ed è letto dopo `post_link` e prima di
   `post_opt` (r. 53): quindi c'è nel DCP `post_opt` che `rapporti.tcl` apre.
4. Test SV: firme di `sh_dpi_tasks.svh` giuste (`que_buffer_to_cl`, `poke_pcis_wc`, `peek_pcis`, `power_up`,
   `chk_prot_err_stat`); `poke_pcis_wc` toglie da sé la sua risposta B (`sh_bfm.sv` r. 1663-1667) e il conteggio
   AW/B del test resta coerente; il canale dati dalla CL scrive la memoria host prima di dare il DMA per finito
   (r. 1945-1953); dopo un DMA dalla CL `c2h_dma_started` torna a 0, quindi la `peek_pcis` della lettura BAR4 non viene
   presa dal motore DMA; le attese `P` della traccia guardano contatori esatti (0x0C) e lo stato (0x48), che non
   superano il valore atteso.
5. Freni e costo: `--instance-initiated-shutdown-behavior terminate`, `DeleteOnTermination`, `shutdown -h` e
   `poweroff -f` messi prima del download; allarme 252 × 300 s = 75.600 s, sotto 86.400; costo al tetto 19,90 €
   rifatto in due modi.
6. `rapporti.tcl` usa solo comandi e proprietà di Vivado esistenti (`version -short`, `open_checkpoint`,
   `report_utilization -pblocks`, `get_timing_paths -to <clock>`, `REQUIREMENT/SLACK/GROUP/LOGIC_LEVELS/DATAPATH_DELAY/
   STARTPOINT_PIN/ENDPOINT_PIN`); gira in tclsh nella prova.

## Rilievi (con la prova)

### R1 — MEDIO: "prima la corsa non può essere finita" è falso; se qualcosa fallisce presto la macchina resta accesa ore senza fare niente
- `lancia.sh` r. 146: "Lancia raccogli.sh … dalle $(ora $PRESTO_MIN): prima la corsa non può essere finita"
  (PRESTO_MIN = 360 min, `tetto.sh` r. 6).
- `sulla_macchina.sh` r. 24-27: `fine()` scrive `FNX|FINE` ed esce con `exit 0` senza spegnere ("resta accesa fino al
  tetto"); `test_macchina.sh` controlla proprio che dopo `FINE` non parta uno spegnimento.
- Strade brevi verso `FINE` che esistono nel codice: `fine kit` (r. 92), `fine cl` (r. 97, 99), e soprattutto XSIM che
  non compila (simulazione finita in pochi minuti, r. 122-136) più una sintesi che si ferma con un errore (la build
  esce, r. 144-151). Il piano stesso dice che "il nostro RTL non è mai passato da Vivado" (§4 passo 5), quindi un
  errore di sintesi è un esito realistico.
- Controesempio con i numeri: kit 5-15 min (stima del piano §4) + CL 1 min + XSIM che fallisce in compilazione (pochi
  minuti) + sintesi che si ferma (decine di minuti) → `FINE` in circa 1 h. Mirco, seguendo il messaggio, lancia
  `raccogli.sh` dopo le 6 h: 5 h accesa senza lavoro × 0,94 €/h (costo.py: 0,8333 $/h / 1,0855 × 1,22) ≈ 4,7 € buttati.
  Se poi segue "rilancialo dopo un'ora o due", di più, fino a circa 19 € al tetto.
- Il tetto di 19,90 € resta vero: per questo è MEDIO e non ALTO. Correzione possibile: togliere la frase o, meglio,
  spegnere la macchina N minuti dopo un `FINE` arrivato prima di PRESTO_MIN (o far controllare a `lancia.sh`/a Mirco
  la console già dopo 1-2 h).

### R2 — BASSO: il conto del caso più lento nel piano lascia fuori tre tempi massimi, e FILE_MAX_MIN non è applicato
- Piano r. 99: "La somma dei massimi dei passi 1-6 è 1.217 min … restano 28 min"; r. 110-111: `FINE` "verso 1.227 min".
- Nel codice ci sono altri tre `timeout 10m` fuori da quei passi: `sulla_macchina.sh` r. 68 (`dnf install
  python3.11`, quasi certo su Rocky 8.10 dove `python3` è 3.6), r. 73 (`dnf install wget`), r. 77 (`git fetch`).
- `FILE_MAX_MIN=5` è scritto in `tetto.sh` r. 9 ma nessun file lo legge (`grep -rn FILE_MAX_MIN` → solo `tetto.sh`);
  il passo 1 è limitato solo da `curl -m 120 --retry 3` per file.
- Conto dal codice: 10 + 10 + 10 + (30+2) + (2+1) + (180+2) + (960+2) + (35+2) = 1.246 min dall'avvio dello user-data,
  più il passo 1; lo spegnimento è a 1.260 min dallo stesso istante. Il margine nel caso peggiore è quindi circa 14 min
  meno il passo 1, non 28-33. (Il piano usa anche 40 min per i rapporti, `tetto.sh` ne ha 35.) Nel caso realistico
  `dnf` e `git` durano secondi: per questo è BASSO.

### R3 — BASSO: "la build va avanti (non usa le IP)" non vale quando il sottomodulo delle IP manca
- `sulla_macchina.sh` r. 90-91: se `VIVADO_VERSION` delle IP non è 2025.2 la simulazione si salta "la build va
  avanti (non usa le IP)".
- Ma ogni passo fa `source hdk_setup.sh -s`, che in quel caso esce con `return 1` a r. 242-249 **prima** di esportare
  `HDK_IP_SRC_DIR`, `HDK_BD_SRC_DIR`, `HDK_BD_GEN_DIR` (r. 257-259); `build_all.tcl` r. 192-210 senza quelle variabili
  stampa `ERROR: … not set` ed esce. Quindi con il sottomodulo non scaricato (es. rete verso GitHub giù) la build muore
  subito. Con il solo LFS mancante invece va avanti davvero: `VIVADO_VERSION` non è un file LFS (`.gitattributes` delle
  IP: solo `*.v *.sv *.vp *.vhd *.xml *.hwdef`).
- Niente soldi persi (Vivado esce in pochi minuti e l'errore va sulla console): BASSO, va solo corretto il commento /
  il piano.

### R4 — BASSO: con la macchina già sparita da AWS, `raccogli.sh` lascia l'allarme e chiede di rilanciare per sempre
- Prova eseguita: `aws` finto che risponde `InvalidInstanceID.NotFound` a `describe-instances --instance-ids` e a
  `get-console-output` (come fa AWS circa un'ora dopo la cancellazione), con `istanza.txt` presente. Uscita di
  `raccogli.sh`: "== STATO NON LETTO (errore di AWS, o macchina cancellata da tempo): non tocco niente, rilancia
  raccogli.sh fra qualche minuto" … "allarmi della corsa rimasti: 1"; chiamate a `delete-alarms`: 0.
- Codice: `raccogli.sh` r. 59-60 fa `continue` prima della cancellazione dell'allarme (r. 68-71).
- Caso tipico: Mirco arriva dopo che la macchina si è cancellata da sola al tetto. Rilanciare non cambia niente.
  L'allarme costa 0 (prime 10 gratis) o 0,10 $/mese, ma "termina tutto" non è vero in questo caso. Correzione: se
  l'errore è `InvalidInstanceID.NotFound`, considerare la macchina terminata e cancellare l'allarme.

## Aperti (si decidono solo con una misura sulla macchina)
- XSIM: compila il test (riferimenti gerarchici a una coda di `sh_bfm`, `$fscanf` in `string`) e la CL? A che velocità
  (righe `FNX|sim_avanzamento`)? `compile_cl_ips.py` sta dentro i 180 min? Valori X all'accensione nella CL.
- Vivado: sintesi del nostro RTL, durata con `AggressiveExplore`, memoria su 64 GiB (righe `FNX|build`, `FNX|kit`).
- Righe `util`: con `head -n 8` la riga `DSPs` può restare fuori se il rapporto ha più righe che corrispondono
  (dipende dal formato vero di `report_utilization`; si vede nella prima corsa).
- CloudWatch: l'allarme 252/252 con `notBreaching` scatta davvero a circa 21 h (mai provato fino in fondo, serve una
  corsa lunga o una prova breve dedicata).
- Disco: il file system cresce a 200 GB (`disco_libero` in `FNX|kit`).

## Conteggio ed esito

| Voto | Numero |
| --- | --- |
| CRITICO | 0 |
| ALTO | 0 |
| MEDIO | 1 (R1) |
| BASSO | 3 (R2, R3, R4) |

**Esito: pulito** (zero CRITICO e zero ALTO provati). R1 e i tre bassi vanno corretti o motivati, e la correzione
ripassa da un revisore nuovo.
