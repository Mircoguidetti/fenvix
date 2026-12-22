# Revisore esterno, P10 codice, giro 3 (22/12/2026)

Oggetto: `lab/rtl-fpga/fase3/aws/` al commit `352d2d48` (`lancia.sh`, `raccogli.sh`, `sulla_macchina.sh`, `tetto.sh`,
`rapporti.tcl`, `costo.py`, `costo.awk`, `kit/*`, le tre prove) confrontato con `docs/rtl-fpga/fase3/P10-kit-sintesi-piano.md`.
Kit AWS letto in `/home/claude/ext/aws-fpga-hdk` (`git rev-parse HEAD` = `c0671419010779e0ebcc136987ba2c8fd167b063`).
Niente su AWS, niente commit, nessun file del repo cambiato tranne questo. Le mutazioni sono state fatte solo su copie in
`/tmp/rev3`.

| Voto | Quanti | Rilievi |
| --- | --- | --- |
| CRITICO | 0 | — |
| ALTO | 0 | — |
| MEDIO | 1 | M1 `raccogli.sh` r. 32-35 e 54: se `--latest` fallisce una volta, la console salvata con `FNX\|INIZIO` viene sostituita da quella di AWS presa all'avvio, e una corsa viva viene terminata come "mai partita" |
| BASSO | 1 | B1 piano §9 r. 294: la riga del giro 2 sul codice è nella tabella dei giri del piano; nella tabella dei giri sul codice (r. 344) manca |

## Prove eseguite

| Prova | Esito |
| --- | --- |
| `bash lab/rtl-fpga/fase3/aws/test_aws_finto.sh` | `TEST AWS FINTO: OK`, rc 0 |
| `bash lab/rtl-fpga/fase3/aws/test_macchina.sh` (tutti i 17 casi) | `TEST MACCHINA: OK`, rc 0 |
| `bash lab/rtl-fpga/fase3/aws/kit/test_kit.sh` | `test_kit: PASSATO`, rc 0: traccia rifatta uguale; 15 funzioni e 6 segnali; PASS con i semi 0, 7 e 12345 (tempi diversi); FAIL giusto per tutte le alterazioni (R, P, BR, DR, BW, DW riletto, senza E, DW dopo BW) |
| `python3 -I costo.py` e `awk -F= -f costo.awk tetto.sh` | uguali: 5,62 / 9,37 / 19,90 €, 26,5% dei 75 € |
| controesempio M1 (`/tmp/rev3/m/caso.sh`, `aws` finto di `test_aws_finto.sh` r. 12-55) | corsa a 300 min terminata, uscita qui sotto |
| `curl --noproxy '*' -fsSL --retry 3 -m 2` su un server locale che non risponde | 15,0 s = 4 × 2 s + 1 + 2 + 4 s di attesa: `-m` vale per ogni tentativo (serve alla nota sui tempi) |

## Rilievi

### M1 (MEDIO): una lettura `--latest` fallita fa terminare una corsa viva

Codice:
- `raccogli.sh` r. 32: `c=$(aws ec2 get-console-output --instance-id $1 --latest ... 2>/dev/null || true)`; con un errore
  `c` è vuota;
- r. 34: allora si legge la console senza `--latest`;
- r. 35: se non è vuota **sovrascrive** `console-<id>.txt`, anche quando quel file (salvato da un giro prima) ha già
  `FNX|INIZIO`;
- r. 54: con la macchina `running`, `MIN ≥ MAI` (20) e niente `FNX|INIZIO` nel file: `FORZA="corsa mai partita"`, e
  la r. 70 termina.

Cosa dà AWS senza `--latest` su una macchina accesa: "Previously, instance console outputs were only made available
during state transition events" (annuncio AWS del 9/5/2018,
https://aws.amazon.com/about-aws/whats-new/2018/05/get-latest-console-output-on-ec2-instances). Su una macchina in
`running` è quindi la console presa all'accensione, che può fermarsi prima di `FNX|INIZIO`.

Controesempio (aws finto della prova, `/tmp/rev3/m/caso.sh`):
- primo `raccogli.sh`: corsa accesa da 300 min, console con `FNX|INIZIO` e `build_inizio` → `== NON ANCORA FINITA (accesa da 300 min)`;
- poi `--latest` esce con 255 (errore di API) e la console senza `--latest` è quella dell'avvio (`boot`, kernel);
- secondo `raccogli.sh`:
  ```
  == TERMINO COMUNQUE: corsa mai partita dopo 300 min
  == termino i-0finto
  terminata
  ```
  Una chiamata `terminate-instances`. Il file con `FNX|INIZIO` del primo giro è stato sovrascritto.

Perché MEDIO e non ALTO:
- l'effetto è grave: la build si perde, cioè fino a circa 20 € e una delle 5 sintesi;
- serve però che fallisca proprio l'ultima delle 20 letture del giro, dopo i tentativi che il CLI rifà da solo, e che
  la console dell'avvio non abbia `FNX|INIZIO`. Nessuna delle due cose si può misurare qui.

Va contro la domanda (3), "senza mai terminare una corsa ancora in lavoro", e contro la stessa regola del giro 2 (M1:
un errore di lettura non deve toccare niente). Correzioni possibili (non ne ho provata nessuna):
- `FORZA` "mai partita" solo se in questo giro `--latest` ha risposto;
- oppure non sovrascrivere un file che ha già `FNX|INIZIO` con una console senza.

Nessuna prova copre il caso: in `test_aws_finto.sh` `--latest` non fallisce mai con la macchina accesa.

### B1 (BASSO): tabella dei giri nel piano

`P10-kit-sintesi-piano.md` r. 294:
- la riga `| 2 (commit 0c9d0253) | 0/0/1/1 (gstack/30-review-P10-codice-giro2.md ...) | 0/0/1/3 (...codice-giro2.md) |`
  sta nella tabella "Revisioni del piano", fra i giri 3 e 4 del piano;
- la tabella "Giri sul codice" (r. 342-344) ha solo il giro 1.

È solo testo: il conteggio dei giri che CLAUDE.md chiede è sbagliato nel documento, il codice no.

## Confermati (con la prova)

**(1) Spegnimento, cancellazione, allarme**
- Freni nello user-data prima di tutto: `shutdown -h +$TETTO_MIN` e `sleep …; poweroff -f` (`lancia.sh` r. 48-49).
  Spegnimento dalla macchina = terminazione (`--instance-initiated-shutdown-behavior terminate`, r. 98), disco con
  `DeleteOnTermination:true` (r. 99). Controllato dai casi 2 e 12 di `test_aws_finto.sh`.
- Allarme: 252 periodi × 300 s = 75.600 s. La guida dell'API PutMetricAlarm dice: "For alarms with a period of less
  than one hour (3,600 seconds), the total evaluation period can't be longer than one day (86,400 seconds)". Quindi
  75.600 s va bene, e il controllo di `lancia.sh` r. 38 è giusto.
- `notBreaching` per i punti mancanti, azione `ec2:terminate`. Tutta la riga è controllata (`test_aws_finto.sh` r. 68).
- L'allarme si cancella solo con la terminazione confermata: `raccogli.sh` r. 74-77 e `lancia.sh` r. 162-167 (casi 4,
  9, 9b, 20). Con una macchina che AWS non conosce più si cancella lo stesso (caso 20).
- Dopo `FNX|FINE` non parte nessun altro spegnimento (`test_macchina.sh` caso passa: un solo `shutdown -h +1260`).
- `timeout` senza `--foreground` manda il segnale a tutto il gruppo di processi. `aws_build_dcp_from_cl.py` r. 372
  lancia Vivado con `subprocess.run(cmd, shell=True)`, cioè nello stesso gruppo: il tempo massimo ferma anche Vivado.
- Nessun disco resta dopo la terminazione con questa immagine: misurato nella 3a e nella prova licenza ("0 dischi
  rimasti").

**(2) Simulazione e build: comandi e cartelle**
- Nome del test: `Makefile.tests` del modello (`CL_TEMPLATE_base_test: TEST=…; …: all`) diventa `fnx_cl_f2_base_test`
  con `create_new_cl.py` r. 49-52. `Makefile.header.inc` r. 40 lo include e r. 56 dà
  `TEST_NAME=$(CL_DIR)/verif/tests/$(TEST).sv`.
- `make` va lanciato da `verif/scripts`, perché il Makefile controlla `$(PWD)` (r. 30-33). `xelab` elabora
  `xil_defaultlib.$(TEST)` e `xsim` gira in `SIM_DIR` = `…_sv_fast` con `AXI_MEMORY_MODEL=1` (`Makefile.common.inc`
  r. 101-133). È quello che fa `sulla_macchina.sh` r. 133, e `test_macchina.sh` lo controlla con il kit vero.
- Esito: `report_pass_fail_status` stampa `*** TEST PASSED ***` solo con `error_count == 0` e senza errori di
  protocollo (`common_base_test.svh` r. 36-47). `sbaglio()` alza `error_count`. Il filtro `grep -v "\*\*\*Meta"` non
  toglie quella riga.
- Sintesi: `encrypt.tcl` copia `*.{v,sv,vh,svh,inc}` di `design/` anche con `ENCRYPT=0`, e `synth_CL_TEMPLATE.tcl`
  r. 31 legge `*.{s,}v`, quindi entra anche `rf_diviso_rete256_lutram.v`. I DCP si chiamano `${CL}.${TAG}.<passo>.dcp`
  (`build_level_1_cl.tcl` r. 40-143, `synth_cl_footer.tcl` r. 25): con `-t fnx` sono quelli che cercano
  `sulla_macchina.sh` r. 158 e `rapporti.tcl`. Il log `fnx.vivado.log` sta in `build/scripts` (r. 367 dello script AWS).
- `hdk_setup.sh` stampa `AWS HDK setup PASSED.` solo alla fine (r. 294), ed esce prima se manca `VIVADO_VERSION`
  (r. 242-249).

**(3) Console e `raccogli.sh`**
- Sulla console vanno solo righe `FNX|` (`sulla_macchina.sh` r. 12 manda tutto il resto nel log; caso passa).
- `righe=` conta le stesse righe che vanno sulla console (`dice`, `copia`, r. 170: tutte con `tee -a $LOG >> $CON`).
- Il test SV scrive `FNXK`, mai `FNX|FINE|`, quindi una riga copiata non sembra la fine (anche il caso 9c).
- Casi coperti e passati: finita, a metà, oltre l'ora limite, già terminata con la console salvata da AWS, sparita
  con la sola console vecchia, nessuna console, stato non letto, avviso su stderr (casi 3-5b, 9c-11, 17-23).
- Unica eccezione: M1.

**(4) Conti**
- `costo.py` e `costo.awk` danno 5,62 / 9,37 / 19,90 € (26,5% dei 75 €), circa 0,9366 €/h.
- Somma dei massimi: 5 + 30 + 2 + 180 + 960 + 35 = 1.212; con i `-k` 1.221; con l'avvio 1.236.
- 1.435 − 1.221 = 214 min, cioè 2,73 €.

**(5) Prove**
- Le tre prove controllano davvero quello che dice il piano §6. Le ho girate tutte e tre: tutte passate.
- Manca solo il caso di M1.

## Nota senza voto (conto dei tempi)

Lo user-data scarica `sulla_macchina.sh` con `curl --retry 5 -m 120` (`lancia.sh` r. 53) dopo `FNX_T0` e dopo il
`shutdown` (r. 46-48):
- nel caso peggiore sono 6 × 120 + 1 + 2 + 4 + 8 + 16 = 751 s, cioè 12,5 min (forma misurata qui sopra con
  `--retry 3 -m 2` = 15,0 s);
- il §4 non li conta. Ma `FNX|FINE` arriva al più a 12,5 + 1.221 = 1.233,5 min da `FNX_T0`, prima dello spegnimento a
  1.260, e il margine vero rispetto allo spegnimento è 26,5 min, non 24. Nessun effetto sul risultato.

## Aperti (non provabili qui)

- Righe dopo `FNX|INIZIO` oltre i 64 KB della console: stessa conseguenza di M1, già fra gli aperti dei giri 1-2. Il
  massimo delle righe FNX è circa 170 × 300 byte ≈ 51 KB; i messaggi del kernel non sono noti.
- `git-lfs` sull'immagine, Python ≥ 3.10, velocità di XSIM e durata della build: li dice solo la corsa.
- Ho visto che `test_macchina.sh` fa `pkill -f "sleep 100000"`. Ho provato con un mio `sleep 100000` acceso con
  `setsid` e la prova (caso `sha`) non l'ha ucciso: nessun rilievo.

## Esito

**Pulito**: 0 CRITICO, 0 ALTO provati. Restano 1 MEDIO (M1) e 1 BASSO (B1), da correggere o da motivare, e la
correzione ripassa da un revisore nuovo.
