# P10, codice: gstack `review`, giro 2 (22/12/2026)

Oggetto: commit `0c9d0253` (diff da `0654ed3b`), solo la parte P10: `lab/rtl-fpga/fase3/aws/` e
`docs/rtl-fpga/fase3/P10-kit-sintesi-piano.md`. Kit AWS letto in `/home/claude/ext/aws-fpga-hdk` (commit `c0671419`,
verificato con `git log -1`). Niente su AWS, niente commit, niente modifiche ai file del repo tranne questo rapporto.

| Voto | Quanti | Rilievi |
| --- | --- | --- |
| CRITICO | 0 | — |
| ALTO | 0 | — |
| MEDIO | 1 | M1 `raccogli.sh` r. 27: `stato()` mette stderr nel valore dello stato |
| BASSO | 1 | B1 `test_macchina.sh` r. 260 (e 215, 164): `pkill -f "sleep 600"` uccide processi non della prova |

## Come è stata fatta

- Skill: `gstack` (instradamento) → `review` con "full review --all-specialists". La skill `review` è partita in
  esecuzione separata (forked) e ha dato un solo rilievo (M1 qui sotto, voto "important"). La voce esterna della
  skill (Codex) non c'è.
- Specialisti: questa istanza non ha lo strumento per lanciare sotto-agenti, quindi li ho fatti io, uno per uno
  (sezione "Specialisti"). Deciso da Claude, da rivedere.
- Prove eseguite qui (gratis):
  - `bash test_aws_finto.sh` → `TEST AWS FINTO: OK` (12 s);
  - `bash test_macchina.sh` → 17 casi `ok`, `TEST MACCHINA: OK` (3 min 48 s; kit vero in `/tmp/p10/af-p10`);
  - `bash kit/test_kit.sh` → traccia rifatta uguale, 15 funzioni e 6 segnali controllati, lint pulito, PASS con i
    semi 0, 7 e 12345, 9 alterazioni tutte "giusto" (compresa la nuova "DW dopo BW"), `test_kit: PASSATO` (4 min 10 s).

## Rilievi

### M1 (MEDIO) — `raccogli.sh` r. 27: con stderr nel valore, `raccogli.sh` può terminare una corsa che sta andando

Codice (r. 27-28):
```
stato() { local o; if o=$(aws ec2 describe-instances ... --output text 2>&1); then echo "$o"
  elif grep -q 'InvalidInstanceID.NotFound' <<<"$o"; then echo terminated; else echo sconosciuto; fi; }
```
Quando il comando riesce, `o` contiene anche stderr. Con qualsiasi testo su stderr (un avviso del CLI o di Python)
lo stato non è più `running`. Allora la r. 40 esce dal ciclo, la r. 55 (`[ "$S" = running ]`) è falsa, la r. 62
non trova `sconosciuto`, la r. 66 non trova `terminated`, e la r. 67 chiama `terminate-instances`.
La versione della 3a (`fase3a/aws/raccogli.sh` r. 24) usava `2>/dev/null`: questo è un passo indietro portato dalla
correzione R4 del giro 1.

Prova (eseguita in una cartella temporanea, poi tolta). Il finto `aws` stampa un avviso su stderr e `running` su
stdout. La console ha `FNX|INIZIO` e `FNX|build_inizio`, senza `FNX|FINE`, e la macchina è accesa da 300 min:
```
case "$*" in
  *get-console-output*) printf 'FNX|INIZIO|x\nFNX|build_inizio|30min|massimo 960min\n';;
  *describe-instances*State.Name*) echo "...connectionpool.py: Warning: esempio" >&2; echo running;;
  *LaunchTime*) date -u -d '-300 min' +%Y-%m-%dT%H:%M:%SZ;;
  *terminate-instances*) echo shutting-down;;  *wait*) exit 0;;  *) echo 0;;
esac
```
Lanciato con `PATH=<finto>:$PATH HOME=<cartella con fnx-p10-1/istanza.txt> FNX_LOCALE=/home/claude/fenvix
FNX_ATTESA_S=0 bash lab/rtl-fpga/fase3/aws/raccogli.sh`:
```
== macchina i-0finto: attendo FNX|FINE (al più 10 min)
  stato /usr/lib/python3/dist-packages/urllib3/connectionpool.py: Warning: esempio
running
...
== termino i-0finto
```
`grep -c terminate-instances chiamate.log` → `1`. Una build a metà verrebbe terminata e il controllo a 2 h, che
`lancia.sh` presenta come "non tocca niente", la toccherebbe.

Perché MEDIO e non ALTO: il meccanismo è provato, ma non ho provato che in CloudShell il CLI scriva su stderr quando
riesce. Anzi, c'è un indizio contrario: `fase3a/aws/lancia.sh` r. 94 fa `ID=$OUT` con `2>&1` su `run-instances`, e
la corsa del 20/12 è andata. Il danno però è grande: fino a 16 h di build perse, circa 15 € e una delle 5 sintesi.
Correzione suggerita (non fatta): stderr in un file a parte (o in una seconda variabile), guardato solo quando il
comando fallisce, e un caso in `test_aws_finto.sh` con un avviso su stderr e `running` su stdout.

### B1 (BASSO) — `test_macchina.sh` r. 260 (e r. 215, 164): la prova uccide processi che non ha creato

La r. 260 (nuova nel caso `kit_tempo` del giro 1) fa `pkill -f "sleep 600"`. Uccide qualsiasi processo della
macchina con quel testo nella riga di comando, non solo i finti della prova. Anche la r. 215 (`pgrep`/`pkill` sullo
stesso testo) e la r. 164 (`pkill -f "sleep 100000"`) fanno lo stesso; c'erano già prima del giro 1. Con un
`sleep 600` estraneo acceso, la r. 215 fa anche fallire per sbaglio il caso `tempi`. La regola di `CLAUDE.md`
("processi creati da me per la prova") chiede di toccare solo i processi della prova.

Prova (eseguita):
```
$ (setsid sleep 600 &) ; pgrep -fa "^sleep 600$"
30522 sleep 600
$ bash test_macchina.sh kit_tempo
caso kit_tempo: ok
TEST MACCHINA: OK
$ pgrep -fa "^sleep 600$" || echo "lo sleep 600 estraneo non c'è più"
lo sleep 600 estraneo non c'è più
```
Correzione suggerita: salvare i pid dei finti (o metterli in un gruppo di processi proprio) e fermare solo quelli;
oppure usare un testo unico per la prova, per esempio `sleep 600.$$`.

## Correzioni del giro 1: controllate (confermate)

| Punto del giro 1 | Controllo | Esito |
| --- | --- | --- |
| R1 MEDIO (avviso di fine anticipata) | `lancia.sh` r. 146-149; caso `ore` di `test_aws_finto.sh` con "fra circa 2 ore (23/12 10:00 UTC (11:00 in Italia))", passato | giusto, tranne M1 (il controllo a 2 h può toccare la macchina se stderr non è vuoto) |
| tempi dei passi 1 e 2 | `sulla_macchina.sh` r. 34-40 (`resto1`, 300 s) e r. 51-52, 74, 79, 83, 88 (`resto2` al più 10 min per comando, `resto2_tutto` per `hdk_setup.sh`); caso `kit_tempo` passato (`|1min`, nessun `|2min`) | giusto |
| conto del caso più lento | 5+30+2+180+960+35 = 1.212; più 2+1+2+2+2 = 9 di `-k` fa 1.221; più 15 dell'avvio fa 1.236; 1.260 − 1.236 = 24 | giusto, rifatto a mano |
| R3 IP assenti | `hdk_setup.sh` r. 242-249 (`return 1` se `VIVADO_VERSION` non torna) prima delle r. 257-259 (export `HDK_IP_SRC_DIR`, `HDK_BD_*`); `build_all.tcl` r. 192-197 fa `exit` senza; `sulla_macchina.sh` r. 99 ferma la corsa; caso `ip_assenti` passato | giusto |
| la build non legge le IP (solo puntatori LFS: va avanti) | in `synth_CL_TEMPLATE.tcl` r. 41-81 tutti i `read_ip` sono commentati; `grep` di `read_ip`/`cl_ip`/`/ip/` negli script della build: nessuna riga attiva | giusto |
| R4 macchina sparita | `raccogli.sh` r. 27-28; caso 20 passato (`già terminata`, allarme cancellato, nessuno "STATO NON LETTO") | giusto per l'errore NotFound; il ramo del successo ha M1 |
| DW dopo BW | `sh_bfm.sv` r. 702-705: ogni ultima battuta W toglie 1 al contatore del suo id e `h2c_dma_done` = contatore a 0; `poke_pcis_wc` (r. 1599 e seguenti) mette battute con id 0 senza alzare il contatore (lo alza solo il motore DMA, r. 1884). Il test (r. 214-219) e `tb_finto.sv` lo imitano; l'alterazione "DW dopo BW" dà FAIL con il messaggio giusto | giusto |
| righe di utilizzo 12 | `sulla_macchina.sh` r. 172 | giusto |
| taglia della traccia (piano §5) | conto qui sulla traccia: W 6.004, R 406, P 5, DW 1.280, DR 379, BW 2, BR 1 (somma 8.077, come l'intestazione `FNXTRACCIA 1 8077`); 1.389.638 parole = 10,60 MiB; 79.579 byte | giusto |
| costo | `python3 costo.py` e `awk -F= -f costo.awk tetto.sh`: 5,62 / 9,37 / 19,90 € (26,5%), uguali fra loro e al piano | giusto |

Altri punti del codice controllati sul kit (confermati):
- `-t fnx`: `aws_build_dcp_from_cl.py` r. 334-340 usa l'etichetta data; i DCP si chiamano `${CL}.${TAG}.<passo>.dcp`
  (`synth_cl_footer.tcl` r. 25, `build_level_1_cl.tcl` r. 40, 77, 99, 119, 141, 143); il log è
  `{build_tag}.vivado.log` nella cartella corrente (r. 367), cioè `build/scripts/fnx.vivado.log`, quello che legge
  `sulla_macchina.sh` r. 160; i rapporti `*_timing.rpt` vanno in `build/reports` (`build_all.tcl` r. 249).
- `xdma_shell` è in `SUPPORTED_SHELLS` (r. 30); `pblock_CL` esiste in `xdma_shell_level_1_fp_cl.xdc` r. 28;
  `clk_main_a0` è creato in `aws_gen_clk_constraints.tcl` r. 194 (dopo il collegamento il nome può cambiare:
  `rapporti.tcl` r. 82 lo dice senza fermarsi).
- `create_new_cl.py`: rinomina `CL_TEMPLATE` anche nel `Makefile.tests` (`CL_TEMPLATE_base_test: all` diventa
  `fnx_cl_f2_base_test: all`); `synth_design -top ${CL}` vuole il modulo `fnx_cl_f2`, che c'è (`f2/fnx_cl_f2.sv` r. 27);
  `encrypt.tcl` copia `*.{v,sv,vh,svh,inc}` di `design/`, quindi anche `rf_diviso_rete256_lutram.v`.
- Python 3.6 (caso "nessun Python"): `create_new_cl.py` usa `list[str]` solo come annotazione di una variabile locale,
  che Python non valuta; in `aws_build_dcp_from_cl.py` l'unica riga 3.7+ è `capture_output` (r. 92), usata dopo
  Vivado: è l'insidia già scritta nel piano.

## Specialisti (fatti in linea, uno per uno)

- **testing**: i test coprono i casi del piano. Manca un caso per il successo con stderr non vuoto (parte di M1).
  B1 riguarda la pulizia della prova.
- **reliability / correttezza**: M1. Tempi massimi, conto dei minuti, ordine dei passi, `fine` con il conteggio
  delle righe (caso `righe_giuste` in ogni caso di `test_macchina.sh`): giusti.
- **security**: nessun rilievo. Il codice si scarica a un commit fisso con sha256; lo user-data non ha segreti; le
  ricerche non portano nomi. `FNX_EMAIL` entra nel JSON del budget senza escape, ma è un valore che Mirco scrive
  per sé: nessun danno concreto.
- **performance**: nessun rilievo. I tempi di XSIM e di Vivado restano da misurare nella corsa, come dice il piano.
- **api-contract** (firme del kit): nessun rilievo; `prova_test.py` controlla 15 funzioni e 6 segnali, 0 errori.
- **data-migration**: non si applica.
- **state-machines**: non si applica (nessuna macchina a stati di proposte o approvazioni); `NO FINDINGS`.
- **maintainability / simplification**: osservazione senza voto. `FILE_MAX_MIN=5` sta in `tetto.sh`, ma
  `sulla_macchina.sh` r. 34 usa 300 s scritti a mano: il commento lo spiega, perché `tetto.sh` lì non è ancora
  scaricato. Se si cambia `tetto.sh`, il passo 1 non lo segue.
- **cross-cutting**: M1 tocca insieme `raccogli.sh`, l'avviso di `lancia.sh` (controllo a 2 h) e il piano §4.

## Aperti (senza prova, non contano come rilievi)

1. `lancia.sh` r. 112 fa `ID=$OUT` con `2>&1`: è la stessa forma di M1, già nella 3a (r. 94), dove ha funzionato
   il 20/12. Con stderr non vuoto l'allarme non si crea e la terminazione fallisce, ma i freni sulla macchina
   restano. Da sistemare insieme a M1.
2. Se nei 64 KB più recenti della console (`--latest`) non c'è più `FNX|INIZIO`, `raccogli.sh` decide
   "corsa mai partita" e termina (r. 51). Stima del massimo delle righe FNX di `sulla_macchina.sh`: circa 180 righe da al
   più 300 byte, cioè circa 54 KB, meno di 64 KB. Prima della build sono al più circa 25 KB. Servirebbero più di
   39 KB di messaggi del kernel durante la corsa: non provato.
3. Con `git-lfs` assente e `dnf` bloccato, ogni `hdk_setup.sh -s` (anche in `amb` alla r. 95, fuori da ogni
   `timeout`) prova `sudo dnf install -y git-lfs` (`hdk_setup.sh` r. 157 e r. 75-87): la r. 95 potrebbe restare
   ferma fino al tetto. Non provato che l'immagine non abbia `git-lfs`.

## Esito

Giro 2 della `review` gstack sul codice P10: 0 CRITICO, 0 ALTO, 1 MEDIO, 1 BASSO, tutti provati.
**Pulito** (zero CRITICO e zero ALTO provati). Per le regole del progetto, M1 e B1 vanno corretti o scritti con il
motivo, e la correzione ripassa da un revisore nuovo.
