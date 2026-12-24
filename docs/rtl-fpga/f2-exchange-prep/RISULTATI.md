# Risultati: tutto pronto per provare lo scambio su una sola FPGA vera (24/12/2026)

**Sì, i tre pezzi ci sono e passano le prove che si possono fare senza AWS e senza una FPGA.** Sono i comandi per ottenere la nostra immagine FPGA, i freni di spesa per una corsa di circa 20 ore, e il programma che fa la parte delle altre 1-7 FPGA. Spesa: 0 €. Non è stato creato niente su AWS.
Codice, in inglese: `lab/rtl-fpga/f2-exchange-prep/` (parte da `README.md`). Piano: `PIANO.md`. Le scelte sono "decise da Claude, da rivedere".

## Cosa ha verificato / cosa NON ha verificato
**Verificato, eseguendo i programmi qui o su GitHub:**
- i comandi AWS e i freni, contro un AWS finto che ricorda che cosa è stato creato. Davanti c'è la **vera** AWS CLI, e il pacchetto della sintesi lo fa il **vero** script del kit di AWS con un Vivado finto;
- il modulo dello scambio vero, simulato, con 1-7 FPGA finte: da solo e dietro le porte della shell di AWS;
- una corsa registrata con 2-8 FPGA simulate e ripetuta con una sola simulata e le altre finte: ogni valore uguale;
- il programma che accende e spegne, su una macchina finta e sulle pagine di memoria grandi **vere** (GitHub).

**NON verificato, perché serve AWS (una spesa o il sì di Mirco):**
- che AWS accetti il nostro file e quanto ci mette a fare l'immagine;
- che nel disco dell'FPGA Developer AMI ci sia il comando `aws`: se manca, `save_dcp.sh check` e `on_machine.sh` si fermano subito, prima di spendere. Si vedrà nella corsa breve Q1;
- che l'allarme di AWS termini davvero la macchina: finora nessuno l'ha visto scattare;
- tutto quello che riguarda la FPGA vera: shell, orologio a 250 MHz, tempi del PCIe.

**Cercato e non trovato:** un prezzo per tenere un'immagine FPGA nell'account (pagina F2 di AWS e guida delle AFI).

## 1. Che cosa si crea su AWS e come si cancella
Ogni comando si lancia solo da Mirco. Il ruolo IAM chiede un sì a parte (`FNX_SI=si`), la macchina un altro (`FNX_SPENDO=si`).

| Che cosa | Chi lo crea | Chi lo cancella |
| --- | --- | --- |
| Deposito S3 `fnx-afi-…`, privato | `storage.sh create` | `storage.sh delete`. I file della sintesi scadono da soli dopo 30 giorni |
| Ruolo e profilo IAM `fnx-afi-writer`: possono solo scrivere in due cartelle di quel deposito | `storage.sh create` | `storage.sh delete` |
| Immagine FPGA (AFI) | `make_afi.sh` | `delete_afi.sh`, a parte, con il nome scritto a mano |
| Macchina f2.6xlarge e il suo disco | `launch.sh` | si cancellano da soli; altrimenti l'allarme o `collect.sh` |
| Allarme `fnx-f2x-…` | `launch.sh` | `collect.sh`, quando la macchina non c'è più |
| Ruolo di servizio `AWSServiceRoleForCloudWatchEvents` | `launch.sh`, solo se manca | **resta**: è gratis e lo vuole AWS per gli allarmi. Si toglie da IAM, a mano |

`storage.sh delete` si ferma se butterebbe via una sintesi non ancora diventata immagine, o risultati mai scaricati. Non viene creato nessun avviso di spesa ("budget").

## 2. Quanto costa una corsa
Calcolato in due modi (`cost.py` in dollari al minuto, `cost.awk` in centesimi voce per voce), con lo stesso risultato. Prezzi già usati nel progetto: 1,98 $ l'ora la macchina, 0,08 $ per GB al mese il disco, 0,005 $ l'ora l'indirizzo; cambio 1,0855, IVA 22%.

| Caso | Minuti | Costo |
| --- | --- | --- |
| 20 ore di corsa | 1.200 | **45,36 €** |
| Corsa intera, con preparazione e salvataggio | 1.270 | 48,00 € |
| Peggior caso, fino al tetto | 1.345 | 50,84 € |

Il limite di QA era 68 €. I freni, dal più vicino: tempo massimo di ogni passo; corsa ferma da 20 minuti; spegnimento a fine lavoro; due spegnimenti programmati al tetto; allarme di AWS da fuori. Una copia parziale dei risultati va su S3 ogni ora.

## 3. Risultati delle prove
Righe stampate: `lab/rtl-fpga/f2-exchange-prep/results/`.

@@RESULTS@@

## 4. Che cosa va aggiunto ai comandi della sintesi, che sono di altri
Senza queste righe la sintesi resta una misura e **non** può diventare un'immagine. Valgono per `core-v4-shell/aws/` e `fase3/aws/`; io non li ho toccati.
1. In `lancia.sh`: `--iam-instance-profile Name=fnx-afi-writer` in `run-instances`, `save_dcp.sh` fra i file da scaricare, e il nome del deposito passato alla macchina.
2. In `sulla_macchina.sh`, prima della build: `bash save_dcp.sh check <deposito>`. Se dice no, si ferma tutto prima di spendere la sintesi.
3. Nella riga della build: togliere `--no-encrypt`. AWS non fa un'immagine da un file in chiaro.
4. Subito dopo la build, prima dello spegnimento: `bash save_dcp.sh save <deposito> $CL fnx`.

La sintesi di prova in programma il 25/12 usa `--no-encrypt` e non salva il file: resta valida come misura.

## 5. Limiti
- Le FPGA finte ripetono una corsa registrata, non calcolano. Venti ore si coprono ripetendo molte volte una corsa corta: un errore che nasce solo dopo milioni di cicli diversi non si vede.
- Le finte sono più veloci di FPGA vere. La prova dice se lo scambio è giusto, non quanto è veloce con 8 FPGA.
- Un bit sbagliato in un valore che il programma non usa non si vede a metà corsa. Nei valori mandati dalla FPGA vera si vede sempre.
- Se si cambia core (strada B) si rifà la registrazione.
- Il programma che `launch.sh` deve lanciare per le 20 ore (carica i core, chiama `replay_many`) non c'è: dipende dal caricatore, che è un altro lavoro.

## 6. Da dire con chiarezza
Mentre scrivevo l'AWS finto, due comandi di prova sono arrivati per sbaglio all'AWS vero. Erano due letture (`iam get-role`) con credenziali inventate: AWS le ha rifiutate e non è successo niente. Adesso ci sono due blocchi: la chiamata in rete è sostituita, e in più l'indirizzo di uscita è finto.

## 7. Revisione
@@REVIEW@@
