# Revisore esterno, P10 codice, giro 2 (commit `0c9d0253`)

| Voto | Numero | Rilievi |
| --- | --- | --- |
| CRITICO | 0 | — |
| ALTO | 0 | — |
| MEDIO | 1 | R1 |
| BASSO | 3 | R2, R3, R4 |

Domanda: i comandi e gli script di `lab/rtl-fpga/fase3/aws/` (`lancia.sh`, `raccogli.sh`, `sulla_macchina.sh`,
`tetto.sh`, `rapporti.tcl`, `kit/*`) fanno davvero quello che dice `docs/rtl-fpga/fase3/P10-kit-sintesi-piano.md`?
Punti: (1) freni e allarme, (2) simulazione XSIM e build Vivado con il kit `c0671419`, (3) risultati sulla console e
lettura con la macchina già spenta, (4) conti di tempo e costo, (5) le prove gratis.

Revisore indipendente: ho ricevuto solo i file e la domanda. Ho letto il rapporto del giro 1 del revisore esterno
solo per non ripetere i suoi punti. Ho lavorato su una copia in `/tmp/rev2/repo`, con le mutazioni in `/tmp/rev2/mut*`.
Niente AWS, niente commit.

## Cosa ha verificato / cosa NON ha verificato

Verificato, con comandi eseguiti qui:
- le tre prove passano sulla copia: `test_aws_finto.sh` → `TEST AWS FINTO: OK` (11 s); `test_macchina.sh` → 18 casi
  ok, `TEST MACCHINA: OK`; `kit/test_kit.sh` → `test_kit: PASSATO` (traccia rifatta uguale, 15 funzioni e 6 segnali,
  PASS con i semi 0/7/12345, FAIL giusto nelle 9 alterazioni, compresa "DW dopo BW");
- lo user-data generato (`FNX_SOLO_USERDATA=1`): 2.224 byte; i due freni vengono prima del download;
- `costo.py` e `costo.awk` danno gli stessi numeri: 5,62 / 9,37 / 19,90 € (360 / 600 / 1.275 min);
- quattro mutazioni (R2, R3) e uno scenario nuovo con l'`aws` finto (R1), descritti sotto.

Verificato leggendo il codice del kit al commit `c0671419` (`/home/claude/ext/aws-fpga-hdk`):
- `aws_build_dcp_from_cl.py`, `build_all.tcl`, `build_level_1_cl.tcl`, `encrypt.tcl`, `synth_CL_TEMPLATE.tcl`,
  `create_new_cl.py`, `hdk_setup.sh`, `Makefile.header.inc`, `Makefile.common.inc`, `Makefile.xsim.inc`,
  `common_base_test.svh`, `aws_gen_clk_constraints.tcl`.

Verificato su fonti pubbliche:
- PutMetricAlarm (documentazione AWS, parametro `Period`): "For alarms with a period of less than one hour (3,600
  seconds), the total evaluation period can't be longer than one day (86,400 seconds)". 252 × 300 = 75.600 s: sta sotto.
- Guida EC2 "Instance console output": la console "returns buffered information that was posted shortly after an
  instance transition state (start, stop, reboot, and terminate)"; l'ultima console si può avere solo sulle Nitro (la
  m7i lo è). Quanto a lungo resta leggibile dopo la terminazione la pagina non lo dice: il piano ha ragione a scrivere
  che AWS non lo documenta.

NON verificato (qui non ci sono Vivado, XSIM e AWS):
- XSIM e Vivado veri, i tempi, la memoria, il formato vero di `report_utilization -pblocks`;
- se il secondo freno (`nohup … poweroff -f`) sopravvive alla fine di `cloud-final.service`. Il primo freno sì:
  nella 3a lo `shutdown -h +15` programmato dallo script ha spento la macchina dopo la sua uscita
  (`fase3a/RISULTATI.md` r. 34-35);
- se le righe FNX stanno sempre negli ultimi 64 KB della console (stima sotto, negli aperti);
- l'allarme vero di CloudWatch che scatta a circa 21 h.

## Confermati (verificati giusti)

1. **Freni e allarme (punto 1).**
   - `--instance-initiated-shutdown-behavior terminate` e `DeleteOnTermination` ci sono (`lancia.sh` r. 98-99).
   - Nello user-data `shutdown -h +$TETTO_MIN` e `poweroff -f` vengono prima di tutto.
   - L'allarme è `CPUUtilization` Maximum ≥ 0, `--period 300`, 252 periodi su 252, `notBreaching`, sulla dimensione
     `InstanceId` della macchina, con l'azione `ec2:terminate`. Sta sotto il limite di un giorno (fonte qui sopra).
   - Se l'allarme non si crea, la macchina viene terminata (r. 128-132).
   - `raccogli.sh` toglie l'allarme solo con la terminazione confermata, anche quando AWS non conosce più la macchina
     (`stato()`, caso 20).
   - Ogni passo lungo gira sotto `timeout -k`, che manda il segnale a tutto il gruppo di processi.
     `test_macchina.sh`, caso `tempi`, controlla che non restino processi `sleep 600`: passato.
2. **Simulazione (punto 2).**
   - `make` parte da `$CL/verif/scripts`, dove `Makefile.header.inc` vuole `CL_DIR` dentro `$(PWD)`.
   - `TEST_NAME = $(CL_DIR)/verif/tests/$(TEST).sv`, cioè il file che lo script copia.
   - `AXI_MEMORY_MODEL=1` con `C_TEST=test_null` dà la cartella `_sv_fast` (`Makefile.common.inc`).
   - `xsim -tclbatch $(SCRIPTS_DIR)/waves.tcl`: lo script sostituisce proprio quel file.
   - `*** TEST PASSED ***` è la stringa di `print_result` (`common_base_test.svh` r. 38), e il filtro del kit
     (`grep -v "\*\*\*Meta"`) non la toglie.
3. **Build (punto 2).**
   - `aws_build_dcp_from_cl.py` lancia Vivado in primo piano (`subprocess.run(..., check=True)`, r. 372), quindi
     `timeout` e `wait` misurano davvero la build.
   - Il log è `{tag}.vivado.log` nella cartella corrente (r. 367), cioè `build/scripts/fnx.vivado.log`, come in
     `sulla_macchina.sh` r. 160.
   - I DCP sono `${CL}.${TAG}.<passo>.dcp` in `build/checkpoints` e i rapporti `*_timing.rpt` in `build/reports`
     (`build_all.tcl` r. 245-251, `build_level_1_cl.tcl` r. 40-154).
   - `encrypt.tcl` copia `design/*.{v,sv,vh,svh,inc}` e la sintesi legge `*.sv` e `*.v`.
   - `clk_main_a0` esiste, a 4 ns (`aws_gen_clk_constraints.tcl` r. 24, 194).
   - `create_new_cl.py` cerca il modello dalla radice git della cartella corrente, e lo script lo lancia dentro il
     clone.
4. **Conti (punto 4).**
   - Passi 1-6: 5 + 30 + 2 + 180 + 960 + 35 = 1.212 min; con i minuti di `-k` fa 1.221; con l'avvio, 1.236.
   - Il download di `sulla_macchina.sh` nello user-data (`--retry 5 -m 120`, al più circa 12,5 min) sta prima di
     `FNX|INIZIO`. Contato dai freni della macchina, il caso peggiore è ≤ 1.234 min, sotto i 1.260 dello spegnimento.
   - Costo: 0,8064 + 200 × 0,08 / 730 + 0,005 = 0,8333 $/h, cioè 0,9366 €/h con cambio e IVA.
     1.275 min = 19,90 €, il 26,5% dei 75 €. Rifatto con i due programmi.
5. **Prove (punto 5).** Controllano davvero:
   - l'ordine dei freni, un solo `shutdown` e nessuno spegnimento dopo `FINE`;
   - le cartelle del kit: lista dei file di XSIM, `xelab` in `_sv_fast`, build da `build/scripts`;
   - i tempi massimi, i DCP rotti o mancanti, i tre casi di Python, le IP rimaste puntatori LFS, le IP assenti;
   - la riga di controllo `righe=`, e l'allarme lasciato se la terminazione non è confermata.
   Le mutazioni `AXI_MEMORY_MODEL` tolto o `waves.tcl` cambiato vengono prese (prova sotto, R3).

## Rilievi (con la prova)

### R1 — MEDIO: con una console parziale già salvata e la macchina ormai sparita, `raccogli.sh` dà risultati falsi invece di "righe perse"

- Il piano (§6.1) chiede, per la macchina già cancellata, che `raccogli.sh` dica "che le righe sono perse, senza
  errori falsi".
- La regola stessa del piano fa salvare una console parziale: si lancia `raccogli.sh` a 14 h e, se la corsa non è
  finita, `console()` scrive `console-$ID.txt` (`raccogli.sh` r. 33).
- Se Mirco poi arriva dopo la cancellazione e AWS non dà più la console:
  - `console()` non sovrascrive il file vecchio;
  - `[ -s $W/console-$ID.txt ]` è vero (r. 76) e stampa le righe vecchie come "RIASSUNTO";
  - la r. 83 scrive "la corsa non è arrivata alla fine".
- Prova eseguita (`/tmp/rev2/m/caso_parziale.sh`, con l'`aws` finto di `test_aws_finto.sh`):
  - primo giro a 840 min → "NON ANCORA FINITA";
  - poi `InvalidInstanceID.NotFound` e console `None` → uscita:
    ```
    == RIASSUNTO i-0finto (da incollare in chat)
    FNX|INIZIO|x
    FNX|build_inizio|300min|massimo 960min
    FNX|build_avanzamento|800min|fnx_cl_f2.fnx.post_place.dcp
    CONTROLLO: riga FNX|FINE assente: la corsa non è arrivata alla fine
    ```
  - la frase "le righe della corsa sono perse" non compare.
- Effetto: chi legge conclude che la build si è fermata (per esempio che ha superato le 16 h) e sceglie il ramo
  sbagliato della §7, cioè un'altra sintesi da circa 15 €. In realtà le righe sono solo perse.
- Il caso 17 di `test_aws_finto.sh` toglie prima la console salvata (`rm -f …/console-*.txt`), quindi questo caso non
  è provato.
- Correzione possibile: ricordare se in questo giro la console è stata letta. Se non lo è stata e il file salvato non
  ha `FNX|FINE`, dire "console non più disponibile: righe perse dopo <ultima riga salvata>", senza la frase sulla
  corsa non finita.

### R2 — BASSO: `test_aws_finto.sh` non controlla periodo, soglia, confronto e macchina dell'allarme

- Il controllo (r. 66-67) cerca solo `--alarm-name …`, `--evaluation-periods 252 --datapoints-to-alarm 252`,
  `notBreaching` e l'azione. Il messaggio dice "allarme che termina dopo 252 x 5 min".
- Tre mutazioni di `lancia.sh`, ognuna su una copia, con `test_aws_finto.sh` rilanciato:

  | Mutazione | Risultato del test | Effetto vero |
  | --- | --- | --- |
  | `--period 300` → `--period 60` | `TEST AWS FINTO: OK` | l'allarme termina la macchina dopo 252 min, a metà della build |
  | `--threshold 0 --comparison-operator GreaterThanOrEqualToThreshold` → `--threshold 100 --comparison-operator GreaterThanThreshold` | `TEST AWS FINTO: OK` | l'allarme non scatta mai |
  | `Value=$ID` → `Value=i-altro` nella dimensione | `TEST AWS FINTO: OK` | l'allarme non scatta mai |

- Il codice di oggi è giusto (`lancia.sh` r. 122-125): per questo è BASSO. La prova però non protegge il freno esterno
  da una modifica.

### R3 — BASSO: `test_macchina.sh` non controlla la shell e la cifratura della build

- Mutazione: in `sulla_macchina.sh`, `-m xdma_shell --no-encrypt -t fnx` → `-m small_shell -t fnx`.
  `bash test_macchina.sh passa violata` → `caso passa: ok`, `caso violata: ok`, `TEST MACCHINA: OK`.
- Con `small_shell` la CL si implementerebbe sulla shell sbagliata. Senza `--no-encrypt` gli errori di sintesi
  diventerebbero illeggibili (piano §4 passo 5). Il Vivado finto non guarda `SHELL_MODE` né `ENCRYPT`, che
  `aws_build_dcp_from_cl.py` esporta (r. 330, 332).
- Controprova: la mutazione `AXI_MEMORY_MODEL=1` tolto viene presa ("MANCA (passa): xelab del test in _sv_fast").
  La prova copre la simulazione, non i parametri della build.
- Il codice di oggi è giusto: BASSO. Correzione: il Vivado finto scrive `SHELL_MODE` ed `ENCRYPT` nel suo log e il
  caso `passa` controlla `xdma_shell` e `0`.

### R4 — BASSO: numeri e frasi del piano rimasti al conto vecchio

- Piano r. 123: "Alzare il tetto al massimo dell'allarme (1.435 min) darebbe 218 min di finestra".
  Con il caso più lento di oggi (r. 101 e 112: `FNX|FINE` a 1.221 min) la finestra è 1.435 − 1.221 = 214 min.
  218 = 1.435 − 1.217, cioè la somma prima delle correzioni del giro 1. I 2,7 € tornano: 175 min × 0,9366 €/h / 60 =
  2,73 €.
- Piano r. 53 e r. 66: "fra le due ore che stampa il comando 1" e "le due ore per `raccogli.sh`".
  Dopo il giro 1, `lancia.sh` (r. 146-151) stampa quattro ore: da quando finisce se va tutto bene, il controllo a 2 h,
  l'ora limite e la fine.
- Solo testo, nessun effetto sul codice.

## Aperti (si decidono solo sulla macchina vera o non si provano qui)

- **64 KB di console.** Somma dei massimi delle righe che il codice può scrivere prima di `FINE`: circa 180 righe ×
  ≤ 302 byte ≈ 54 KB, sotto i 64 KB. Le righe tipiche sono più corte. Messaggi del kernel sulla seriale durante le
  ore di build (per esempio l'OOM) mangerebbero il margine. Se `FNX|INIZIO` uscisse dagli ultimi 64 KB, `raccogli.sh`
  r. 51 terminerebbe come "corsa mai partita" una corsa viva. Non provato che succeda; si vede con `righe=` nella
  prima corsa.
- **Allarme in ritardo.** Un punto di CloudWatch mancante conta come non superato (`notBreaching`) e sposta lo scatto
  di 252 periodi. Restano i due freni sulla macchina.
- **Allarme rimasto.** Se `raccogli.sh` parte da una CloudShell di un'altra regione (cartella home diversa, niente
  `istanza.txt`) e la macchina non è più elencata, `IDS` è vuoto e l'allarme resta. Il controllo finale lo mostra
  ("allarmi della corsa rimasti: 1"); costa al più 0,10 $/mese.
- **`git-lfs` sull'immagine.** `hdk_setup.sh` chiama `check_git_lfs` anche con `-s` (r. 157), quindi senza `git-lfs`
  ogni `source` riprova `sudo dnf install`. La corsa poi si ferma con il messaggio "IP assenti", vero nella sostanza.

## Esito

| Giro | C | A | M | B |
| --- | --- | --- | --- | --- |
| 2 (questo) | 0 | 0 | 1 | 3 |

**Esito: pulito** (zero CRITICO e zero ALTO provati). R1 (MEDIO) e R2-R4 (BASSI) vanno corretti o motivati, e la
correzione ripassa da un revisore nuovo.
