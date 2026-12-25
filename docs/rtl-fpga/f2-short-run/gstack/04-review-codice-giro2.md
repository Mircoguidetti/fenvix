# Revisione gstack `review`, giro 2: kit della seconda corsa breve (commit 2927d7a1)

**CRITICI 0, ALTI 1, MEDI 2, BASSI 3. NON PULITO.**

Le correzioni del giro 1 reggono. L'alto c'era già prima e nessuna prova lo cerca: due `collect.sh` aperti insieme. Si corregge con una riga, provata in una copia. Nessun caso trovato in cui una macchina resta accesa senza freni, e nessun allarme rotto che diventa "RIUSCITA".

## ALTO

### A1. Due `collect.sh` aperti insieme: un allarme che funziona viene scritto "NON FATTA", per sempre
`aws/collect.sh:165` (`main`, niente impedisce un secondo giro), effetto alle righe 83-86 e 13

- **Che cosa succede:** la prima scheda fa scattare l'allarme. La seconda, che stava aspettando, vede l'allarme già scattato, scrive "NON FATTA: l'allarme è già scattato prima della prova" e termina la macchina. La prima giudica "RIUSCITA", ma l'esito scritto non si cambia più.
- **Prova (AWS finto, allarme buono):**

| Le due copie partono | Esito scritto |
| --- | --- |
| mentre si aspetta la prima misura di CPU, 5 giri | 3 volte "già scattato prima della prova", 1 "NON FATTA: AWS non ha risposto", 1 RIUSCITA |
| mentre la corsa sta finendo, 6 giri | 4 volte "già scattato prima della prova", 2 RIUSCITA |

  Nello stesso rapporto si legge `RIUSCITA: l'allarme ha terminato la macchina in 1 secondi` e poi `PROVA DELL'ALLARME: NON FATTA`. Le due copie si rubano anche i file `*.new` (`mv: cannot stat ... history.new`).
- **Quanto è reale:**
  - il comando dice "se la pagina si chiude rilancia lo stesso comando";
  - chiudere la pagina **non** ferma il programma: AWS scrive che riaprendo una scheda chiusa da poco si ritrovano anche i "running processes" ([Session restore](https://docs.aws.amazon.com/cloudshell/latest/userguide/welcome.html)), e che si possono avere fino a 10 shell insieme ([limiti](https://docs.aws.amazon.com/cloudshell/latest/userguide/limits.html));
  - chi incolla nella scheda ripristinata non ha problemi: il secondo comando aspetta. Il guaio nasce se incolla in una scheda **nuova** mentre la prima è ancora in attesa.
- **Perché alto e non critico:** l'errore va dalla parte prudente e la storia stampata sotto mostra che cosa è successo. Però l'esito è falso, e chi ci crede ripaga la corsa (circa 2,27 €).
- **Stessa causa in `launch.sh:96`:** due `launch.sh` partiti a 0,7 secondi di distanza accendono **2 macchine** con 2 allarmi, tutti e due con codice 0. I freni ci sono e `collect.sh` le vede entrambe, ma il massimo diventa il doppio dei 5,10 € scritti. Serve che partano quasi insieme, quindi da solo peserebbe meno.
- **Correzione minima**, prima riga di `main` in `collect.sh` e in `launch.sh`:
  `exec 9> "$HOME/.fnx-short.lock"; flock -n 9 || { echo "ERRORE: questo comando sta già girando in un'altra scheda: aspetta che finisca"; exit 1; }`
  Provata in una copia su `collect.sh`: il secondo caso passa da 2 a 6 RIUSCITA su 6, con un solo scatto. `alarm_works`, `collect_running` e le tre `page_closed*` passano. Su `launch.sh` non l'ho provata. Che `flock` ci sia in CloudShell non l'ho potuto verificare: se manca, il comando non deve bloccarsi. Serve una prova nuova con due copie insieme.

## MEDI

### M1. Una correzione del giro 1 ha rotto uno dei guasti di prova: 85 visti su 86
`tests/run_faults.py`, guasto numero 53
- **Che cosa succede:** la riga nuova `collect.sh:76` ripete il testo che il guasto 53 cerca e che doveva esserci una volta sola. Il guasto non si può più mettere, quindi nessuno controlla più che `collect.sh:137` rifaccia davvero l'allarme mentre la corsa va avanti.
- **Prova:** `python3 tests/run_faults.py 53` stampa `BROKEN aws/collect.sh: 'mancava l\'allarme: lo rifaccio"; make_alarm "$ID"' is there 2 times`. Lo dice anche il vostro giro completo appena finito: `85 of 86 faults seen`.
- **Danno:** `RISULTATI.md:57` dice "visti tutti", e oggi non è vero.
- **Correzione:** allungare il testo cercato fino a `make_alarm "$ID" || {`, che c'è solo alla riga 137. Poi rifare i guasti e salvarli.

### M2. Le misure dell'immagine di riserva si buttano nel confronto, ma non nel conto a 8 FPGA
`compare.py:72-80` (`exchange`)
- **Che cosa succede:** la correzione del giro 1 scarta `base=0x1100` solo per i 37 numeri. Il file intero va poi a `otto.py`, che non guarda la base. Il conto esce con i numeri dell'altra shell, senza avviso. `PIANO.md` dice che quelle misure si buttano, e che se un numero manca si scrive "NON CALCOLATO".
- **Prova:** la corsa del 21/12 con la seconda chiamata segnata `base=0x1100`:
  - `ESITO: INCOMPLETO: 12 su 37`, e subito sotto `strada diretta da 2.74 a 6.38 us`;
  - con M1 e M2 a 1 beat tre volte più lenti in quella chiamata: `strada diretta da 7.79 a 17.41 us ... NON CI STA nel caso pesante`, sempre senza dire da dove viene.
- **Perché medio:** succede solo se le misure PCIM falliscono due volte.
- **Correzione:** dare a `otto.py` una copia del file senza le chiamate con base diversa da `0x0`, così scrive "NON CALCOLATO"; oppure scriverlo nella riga ("numeri dell'immagine di riserva"). E aggiungere il controllo alla prova `other image`.

## BASSI

### B1. Il documento dice 83 casi, le prove salvate ne dicono 117
`RISULTATI.md:56` contro `results/tests.txt`
- **Prova:** nel documento "83 casi"; nel file `117 cases, 0 wrong`. Rifatto da me: 117 casi, 0 sbagliati.
- **Correzione:** cambiare il numero.

### B2. Se l'allarme manca, un solo errore di AWS mentre lo si rifà chiude la prova
`aws/collect.sh:76`, `aws/judge.py:53-54`
- **Prova:** corsa finita, allarme assente, un `InternalError` su `PutMetricAlarm`: `l'allarme non c'è`, poi `termino la macchina`, esito definitivo `NON FATTA: l'allarme non c'è`. Il tempo per riprovare c'era (15 minuti).
- **Perché basso:** servono due guasti insieme, `launch.sh` interrotto e un errore di AWS.
- **Correzione:** rifare l'allarme dentro il ciclo di attesa, oppure rispondere 1 (riprova) invece di 2.

### B3. "AWS non la vede ancora: rilancia fra 2 minuti" anche quando la macchina è sparita da tempo
`aws/collect.sh:20`
- **Prova:** corsa mai raccolta, macchina già dimenticata da AWS. A 165 e a 170 minuti dal lancio: `unknown`, "AWS non la vede ancora: rilancia fra 2 minuti", codice 1. Solo dopo 3 ore dice `gone` e chiude. In quel tempo l'allarme resta, ma non c'è niente acceso.
- **Correzione:** cambiare il testo quando la cartella ha più di un'ora: "AWS non la vede più: rilancia dopo le HH:MM".

## Le correzioni del giro 1, rilette una per una
| Correzione | Esito |
| --- | --- |
| spegnimento lento (`shutting-down`) | giusta. Prova vera: tolta la riga, `alarm_slow_machine` fallisce |
| macchina dimenticata da AWS | giusta. Tolta o allentata, `page_closed_and_late` fallisce |
| pagina chiusa prima dello scatto: "NON FATTA" | giusta. Tolta, `page_closed_before_firing` fallisce |
| ore scritte da `launch.sh` | giuste: partenza + 60 e + 90 minuti |
| allarme mancante rifatto | funziona (resta B2), ma ha rotto un guasto di prova (M1) |
| altro testo dell'azione (`AWS_EC2.InstanceId.Terminate`) | giusta, e "Stop" resta "DA LEGGERE" |
| immagine di riserva | giusta per i 37 numeri nei due programmi; manca il conto a 8 FPGA (M2) |
| disco rimasto | giusta, esce con errore e chiede di rilanciare |
| avviso "NON spegnere la macchina a mano" | c'è |
| `tests.txt` salvato con FAIL | rifatto, ora tutte passate; manca il numero nel documento (B1) |

## Che cosa ho controllato e va bene
- **Prove:** tutte e 53 passano, più i 117 casi di pagina chiusa o errore di AWS, 0 sbagliati. `network_real_sdk` non l'ho rifatta. Dei guasti ho rifatto 53 e 56-62: visti tutti tranne il 53.
- **`judge.py`:** 48 combinazioni di storia, stato, motivo e ora, ciascuna con e senza tempo scaduto. "RIUSCITA" esce in una sola: il nostro codice, azione riuscita, macchina terminata da una chiamata, entro 10 minuti.
- **Spesa:** senza `FNX_SPENDO=si` non parla con AWS. Una risposta persa non accende due macchine. Un secondo lancio dopo il primo è rifiutato.
- **Freni:** 120 minuti, secondo freno, allarme. L'ordine a 90 minuti non supera mai il tetto. L'allarme si cancella solo a macchina terminata.
- **Tempi e costo:** 102 minuti di massimi, sotto 120. 2,27 € e 5,10 € nei due modi.
- **Misure del 21/12:** confrontate riga per riga con `fase3a/aws/sulla_macchina.sh`: stesso ordine e argomenti. I sorgenti in `fase3a/misura` sono uguali al commit `fb19a1f2`. I 21 file di `files.txt` ci sono tutti.
- **Segreti nel diff:** nessuno.

## Le otto prove dell'incarico
| # | Esito |
| --- | --- |
| 1, 2, 4, 6, 7 | coperte |
| 3, allarme | coperta, tranne due comandi insieme (A1) |
| 5, numeri scritti prima | coperta; resta M2 sul conto a 8 FPGA |
| 8, revisioni pulite | non ancora |

## Come ho lavorato
- **Skill `review` completa:** `SKILL.md`, le due `sections/` e il preambolo, `second-look.md`, `gate-integrity.md` e l'unico file in `specialists/` (`cross-cutting.md`), fatto da me sull'intero diff, prove comprese.
- **Saltati:** telemetria, registri, GitHub. **Manca la seconda opinione della skill:** Codex non è installato e non dovevo lanciare altre istanze.
- **Danno che non si annulla:** soldi spesi in una corsa da rifare.
- **Gate edits:** `[skip ci]` nei due commit (RH-14), giustificato dalla regola del progetto sui push. Due guasti spostati dalla prova `sweep` a prove con un nome: non è un allentamento, il vostro giro completo li dà visti.
- **Non verificato:** AWS vero, FPGA vera, compilazione su Rocky 8.
- **File:** prove mie `/tmp/rg2_two.py`, `/tmp/rg2_two2.py`, `/tmp/rg2_misc.py`, `/tmp/rg2_cmp.py`, `/tmp/rg2_judge.py`; copia con la correzione di A1 `/tmp/rg2-fix`. In `/home/claude/fenvix` non ho cambiato niente.
