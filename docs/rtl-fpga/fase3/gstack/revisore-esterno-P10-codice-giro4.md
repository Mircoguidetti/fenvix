# Revisore esterno, P10 codice, giro 4 (22/12/2026)

Revisore indipendente: ho ricevuto solo i file e la domanda. Commit letto: `4dc1c3cf` (ramo `claude/agenti`).
File: `lab/rtl-fpga/fase3/aws/` (lancia.sh, raccogli.sh, sulla_macchina.sh, tetto.sh, rapporti.tcl, costo.py, costo.awk,
kit/*, test_*.sh), piano `docs/rtl-fpga/fase3/P10-kit-sintesi-piano.md`, kit AWS al commit `c0671419` in
`/home/claude/ext/aws-fpga-hdk`. Le mutazioni le ho fatte solo su copie in `/tmp/rev4m`.

## Rilievi per voto

| Voto | Numero |
| --- | --- |
| CRITICO | 0 |
| ALTO | 0 |
| MEDIO | 0 |
| BASSO | 4 |

| # | Voto | Rilievo |
| --- | --- | --- |
| B1 | BASSO | nessuna prova controlla il ritardo del secondo freno (`poweroff -f`): con `sleep $TETTO_MIN` (secondi, cioè 21 min) tutte e due le prove passano |
| B2 | BASSO | nessuna prova controlla il tempo massimo del passo 6 (rapporti): togliendo `timeout -k 2m ${RAPPORTI_MAX_MIN}m` le prove passano |
| B3 | BASSO | `raccogli.sh` r. 97 dice "file completo in …" proprio quando mancano righe, ma il file è la stessa console che ha contato; il piano r. 391 dice lo stesso. In più la r. 41 scrive sopra una console salvata prima, anche se aveva più righe |
| B4 | BASSO | macchina sparita: `raccogli.sh` r. 77 non manda da parte lo stderr, quindi nel riassunto compare un errore `InvalidInstanceID.NotFound` subito prima di "già terminata" |

## Prove eseguite

- `bash test_aws_finto.sh`: `TEST AWS FINTO: OK` (18 s).
- `bash test_macchina.sh`, lanciato dopo aver aspettato che finisse quello di un altro revisore: 18 casi su 18 ok,
  `TEST MACCHINA: OK` (4 min 15 s).
- `bash kit/test_kit.sh`: `test_kit: PASSATO` (3 min 51 s). La traccia rifatta è uguale. Firme: 15 funzioni e 6 segnali,
  0 errori. PASS con i semi 0, 7 e 12345. Le 9 tracce alterate danno FAIL.
- `python3 costo.py` e `awk -F= -f costo.awk tetto.sh` danno gli stessi numeri: presto 5,62 €, tipico 9,37 €, tetto 19,90 €
  (1.275 min), cioè il 26,5% di 75 €.
- Conti del tetto: 5+30+2+180+960+35 = 1.212; +9 (margini di `timeout -k`) = 1.221; +15 = 1.236;
  252 × 300 = 75.600 s ≤ 86.400.
- Conteggio della traccia (token di `traccia.txt.gz`): W 6.004, R 406, P 5, DW 1.280, DR 379, BW 2, BR 1, E 1, in
  tutto 8.077 operazioni, come nel piano §5.

## Confermati (letti nel codice o nel kit, e provati dove si poteva)

1. **Freni.**
   - Nello user-data, `shutdown -h +$TETTO_MIN` viene prima di ogni scaricamento (test_aws_finto caso 12; test_macchina
     `freni.log`).
   - `--instance-initiated-shutdown-behavior terminate` e `DeleteOnTermination` sono controllati.
   - L'allarme ha tutti i parametri controllati (caso 2) e il tetto ≤ 1.440 min (caso 16).
   - `raccogli.sh` cancella l'allarme solo se la terminazione è confermata (r. 81-87, caso 9b); per una macchina che AWS
     non conosce più lo cancella (caso 20).
   - Una macchina bloccata ha tre freni: lo spegnimento programmato, il secondo freno e l'allarme esterno. Dopo un
     riavvio lo user-data non riparte, quindi i primi due si perdono: resta solo l'allarme, che basta.
   - Il caso più lento: `FNX|FINE` arriva verso accensione + 16 + 1.221 ≈ 1.237 min. L'allarme non può scattare prima
     di circa 1.255 min, perché servono 252 punti da 5 min e il primo periodo può essere parziale.
2. **Comandi e cartelle del kit.**
   - `create_new_cl.py` cerca il modello dalla radice git (r. 37-44 del kit).
   - `aws_build_dcp_from_cl.py`:
     - controlla `CL_DIR` contro la cartella corrente (r. 321);
     - lancia Vivado in primo piano con `subprocess.run(..., check=True)` (r. 365-374), quindi `timeout` lo copre;
     - la ricetta predefinita A1 dà `clk_main_a0` = 250 MHz (`Clock_Recipes_User_Guide.md` r. 29 e 73).
   - `encrypt.tcl` copia ogni file `*.{v,sv,vh,svh,inc}` di `design/` e `synth_CL_TEMPLATE.tcl` li legge tutti con
     `glob`, quindi i nostri 7 file entrano.
   - Nel kit, `+timeout=1ms` (`Makefile.common.inc` r. 86) non ha effetto: la macro `anp_base_test_timeout` non è usata
     da nessuna parte (grep).
   - `test_macchina` controlla con gli strumenti veri del kit:
     - `xelab` del test nella cartella `_sv_fast`;
     - `TEST_NAME`;
     - la lista di XSIM;
     - la build da `build/scripts` con `xdma_shell`, `ENCRYPT=0`, `CL=fnx_cl_f2`.
   - `aws_build_dcp_from_cl.py` nel modello è un collegamento simbolico (modo 120000). `copytree` copia il file vero e
     la prova lo esegue davvero.
3. **Console e raccogli.sh.**
   - Una corsa viva non si termina in nessuno dei casi provati: avviso su stderr, `--latest` che fallisce, console
     dell'accensione, `FNX|INIZIO` uscito dai 64 KB, stato non letto, `LaunchTime` non letto, bordi 19/21 e 1.274/1.276 min.
   - Il conteggio `righe=` torna.
   - Stima delle righe `FNX` nel caso peggiore, contata da me: circa 182 righe × 300 byte ≈ 55 KB, sotto i 64 KB.
4. **Tempi e costi:** tornano con `tetto.sh` (vedi sopra).
5. **Prove:** coprono quasi tutto (1)-(4), con le due lacune B1 e B2.

## Rilievi (con la prova)

### B1, BASSO: il ritardo del secondo freno non è provato
- Codice giusto oggi: `lancia.sh` r. 49, `sleep ${FNX_FRENO_S:-$((TETTO_MIN*60))}`, cioè 75.600 s.
- Mutazione in `/tmp/rev4m`: `$((TETTO_MIN*60))` diventa `$TETTO_MIN`, quindi `poweroff -f` dopo 1.260 s (21 min),
  che ucciderebbe la corsa al passo 2.
- Con la mutazione `test_aws_finto.sh` dà `TEST AWS FINTO: OK`: il caso 12 cerca solo la parola `poweroff -f`.
- Anche `test_macchina.sh passa tempi` dà OK, perché passa sempre `FNX_FRENO_S=100000` (r. 171) e non usa mai il valore
  predefinito.
- Correzione possibile: nel caso 12, `grep -qF 'sleep ${FNX_FRENO_S:-$((TETTO_MIN*60))}; poweroff -f'`.

### B2, BASSO: il tempo massimo dei rapporti non è provato
- Mutazione: tolto `timeout -k 2m ${RAPPORTI_MAX_MIN}m ` da `sulla_macchina.sh` r. 170.
- `test_macchina.sh passa tempi` dà `TEST MACCHINA: OK`: nessun caso ha un Vivado dei rapporti che non esce.
- Il piano (§6, "ogni passo lungo gira con `timeout -k 2m`") e il conto dei 1.221 min contano su quel tempo massimo.

### B3, BASSO: "file completo" falso, e la console salvata viene scritta sopra
- `raccogli.sh` r. 94-97: `VISTE` si conta da `$W/console-$ID.txt`. Se `VISTE < ATTESE`, quello stesso file non ha le
  righe, eppure il messaggio dice "file completo in …".
- Prova: il caso 5b di `test_aws_finto.sh`, ripetuto in `/tmp/rev4m/.../prova_5b.sh`, stampa
  `CONTROLLO: righe FNX arrivate 3 di 5: MANCANO RIGHE (file completo in …/console-i-0finto.txt)`, ma il file ha 3 righe
  `FNX|`.
- Il piano r. 391 ("il file completo resta in CloudShell") ha lo stesso errore.
- In più la r. 41 scrive sopra la console salvata da un `raccogli.sh` di prima ogni volta che `--latest` risponde. Se le
  prime righe escono dai 64 KB, si perdono anche le copie che le avevano.
- Succede solo oltre i 64 KB: la stima è di circa 55 KB al massimo. Per questo è BASSO.

### B4, BASSO: errore AWS visibile nel riassunto di una macchina sparita
- `raccogli.sh` r. 77 chiama `describe-instances --instance-ids $ID` senza `2>/dev/null`. La r. 30 dello stesso file
  sa che per una macchina sparita AWS risponde `InvalidInstanceID.NotFound`.
- Prova: un AWS finto che dà NotFound a ogni `describe-instances --instance-ids` (caso 20, `/tmp/rev4m/.../prova_20.sh`)
  stampa:
  ```
  == macchina i-0finto: attendo FNX|FINE (al più 10 min)
  An error occurred (InvalidInstanceID.NotFound) when calling the DescribeInstances operation: The instance ID 'i-0finto' does not exist
  già terminata
  ```
- Nessun danno: dopo l'errore l'allarme si cancella e il riassunto è giusto. È solo una riga che confonde, nel caso
  "sparita" della domanda (3).

## Note senza voto (non sono errori seri)
- Il piano r. 127 dà 1.435 min come massimo dell'allarme. `lancia.sh` r. 52 accetta 1.440 (288 × 300 = 86.400 ≤ 86.400).
  Non cambia niente, perché il valore non si usa.
- `lancia.sh` stampa come fine della finestra accensione + 1.275 min. L'allarme può terminare la macchina già verso
  1.255-1.265 min. La console resta comunque leggibile da `raccogli.sh` senza `--latest`, e `FNX|FINE` arriva al più
  tardi verso 1.237 min, quindi non si perdono risultati.

## Aperti (solo la corsa vera li dice)
- XSIM e Vivado veri: quanto dura la compilazione delle IP, quanto va veloce XSIM, se gli XDC del modello vanno bene
  per la nostra CL.
- Righe del kernel che riempiono la console seriale durante la corsa: non provato che succeda. Se succedesse oltre
  64 KB, toccherebbe B3 e la condizione "mai partita".

## Esito

**Pulito: 0 CRITICO, 0 ALTO** provati. Ci sono 4 BASSO provati, da correggere o da scrivere con il motivo.
