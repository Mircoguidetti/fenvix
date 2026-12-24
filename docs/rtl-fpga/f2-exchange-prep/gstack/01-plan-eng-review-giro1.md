# Revisione gstack `plan-eng-review`, giro 1, di `PIANO.md` (24/12/2026)

**Esito: PULITO.** 0 critici, 0 alti, 6 medi, 6 bassi. I medi vanno corretti nel piano prima del codice.

## Come è stata fatta
- Skill completa: portata, architettura, qualità, prove, prestazioni. Gli script gstack funzionano (versione 1.111.7.0). Non ho fatto l'aggiornamento proposto: cambia l'installazione, si chiede a parte.
- **Il revisore esterno non è compreso:** gira a parte. Nessun sotto-agente. Nessun codice scritto nel repository; prove in `/tmp/rev-f2x`.
- Ogni scelta qui sotto è "deciso da Claude, da rivedere". Portata: **accettata com'è** (tre pezzi, quelli dell'incarico).
- **NON verificato:** niente su AWS vera né in Verilator (qui non è installato). I comandi li ho provati con la AWS CLI 1.46.3; CloudShell può avere la versione 2.

## Rilievi MEDI
**M1. Il freno esterno non è "già provato": non è mai scattato.** `PIANO.md` r. 11 e r. 45.
- Prova: il 21/12 la macchina è rimasta accesa fra 18 e 25 minuti (`lab/rtl-fpga/fase3a/RISULTATI.md` r. 37), con l'allarme a 120. `docs/rtl-fpga/fase3a/PIANO-3a.md` r. 355 lascia aperta "l'ora vera a cui scatta l'allarme". È provato che si crea e si cancella, non che spegne.
- Cambio: scriverlo così. A fine Q2, a risultati salvati, farlo scattare apposta con `set-alarm-state` prima di `terminate`: prova almeno l'azione (non il conto dei 266 periodi).

**M2. Dopo un'AFI fallita `make_afi.sh` non può riprovare.** r. 23: `client-token` "fatto dall'impronta".
- Prova: AWS scrive "If you retry a request that completed successfully using the same client token and the same parameters, the retry succeeds without performing any further actions", e se un parametro cambia dà `IdempotentParameterMismatch`; `CreateFpgaImage` è nell'elenco ([guida EC2](https://docs.aws.amazon.com/AWSEC2/latest/UserGuide/Run_Instance_Idempotency.html)). La richiesta riesce e l'AFI fallisce dopo (`failed`, per esempio `INACCESSIBLE_INPUT`): stesso file, stesso token, stessa AFI fallita.
- In più il token ha al massimo 64 caratteri, e uno SHA-256 scritto in esadecimale ne ha già 64: un prefisso non ci sta.
- Cambio: token = SHA-256 di (impronta + numero del tentativo). Il numero sale solo se l'AFI di prima è `failed`. Una prova con AFI fallita e poi riuscita.

**M3. `make_afi.sh` deve rifiutare un file non cifrato o con i tempi violati, ma nel file non c'è scritto.** r. 22-23.
- Prova: `aws_build_dcp_from_cl.py`, `generate_dcp_tarball`: il file `post_route.VIOLATED.dcp` viene copiato come `<tag>.SH_CL_routed.dcp`, e nessun campo del manifesto dice "violato" o "cifrato". Lo sa solo la macchina della sintesi, che poi si cancella.
- Cambio: `save_dcp.sh` carica accanto al pacchetto un file piccolo con impronta, tempi e cifratura; `make_afi.sh` si ferma se manca o se l'impronta non torna.

**M4. Finte e vera finiscono nella stessa memoria, nelle prove 2 e 3.** r. 57 e 68: file `fake-<n>` nella cartella di `ring-<slot>`.
- Prova: l'SDK finto sceglie la pagina con `atoi(name + 5)` (`exchange-shell/tests/fake_sdk.c` r. 233, `cores_sdk.h` r. 28). Eseguita la stessa espressione: `ring-0` e `fake-0` danno tutti e due pagina 0, indirizzo `0x4002000000`. La vera sola è sempre `ring-0`; appena il suo numero R non è 0, la finta 0 le va addosso. La prova 2 fa fare la vera a ogni FPGA a turno.
- Cambio: numerare i file delle finte da 1 a 7 in ordine, non con il numero di partecipante. Aggiungere un controllo: indirizzi fisici tutti diversi, se no `mixed_platform` si ferma.

**M5. Il controllo con la vera AWS CLI prende meno di quello che il piano dice.** r. 70: "ogni comando mandato".
- Prova, eseguita con `--generate-cli-skeleton output`: `aws s3 rm` e `aws s3 ls` lo rifiutano ("Unknown options"). Passano invece senza errore: `--treat-missing-data pippo`, `--statistic Pluto`, 9.999 periodi da 5 minuti (34 giorni), una policy IAM con il JSON rotto, `--checksum-sha256` non in base64. Vede solo nomi di opzioni e tipi.
- Cambio: solo comandi `aws s3api`; più controlli nostri su valori ammessi (dal modello di botocore), JSON che si legge, periodi × durata ≤ 86.400 s, impronta di 32 byte in base64. Tutti e cinque i casi sopra fra i guasti apposta.

**M6. I risultati di 20 ore pagate stanno solo su S3, e due cose li cancellano senza controllo.** r. 21, 24 e 44.
- Prova dal testo: la macchina si cancella dopo 10 minuti; il deposito scade a 30 giorni, `results/` compreso; `storage.sh delete` cancella i file e si ferma solo per un'AFI in preparazione o una macchina accesa. Nessun comando del piano li scarica: `collect.sh` (r. 47) termina e basta.
- Cambio: `collect.sh` scarica `results/` e controlla le impronte; `delete` si ferma se ci sono risultati mai scaricati; la scadenza vale solo per `dcp/`.

## Rilievi BASSI
- **B1.** r. 10: "nei file del kit c'è solo la parola 'encrypted' in `AFI_Manifest.md` r. 3" non è vero. C'è anche in `AWS_CLI_FPGA_Commands.md` r. 80 ("includes the encrypted and compiled fpga image") e in `Amazon_FPGA_Images_Afis_Guide.md` r. 5 e 18. La conclusione resta giusta, anzi più forte.
- **B2.** r. 22: `encrypt.tcl` r. 38 cifra `*.{v,sv,vh,inc}`, non gli `.svh`, che però copia. Lo scambio ha `fnxs_crc.svh` (`fnxs_send.sv` r. 59): un controllo "tutti i file" rifiuterebbe una sintesi buona, uno "almeno un file" non basta. Cambio: tutti quelli dei quattro tipi, gli `.svh` solo elencati.
- **B3.** Mancano due richieste dell'incarico: scrivere **quanti cicli copre la registrazione e quanta memoria usa** (prova 2) e **l'elenco di quello che i comandi creano e come si cancella** (prova 5). Manca anche il commit fissato 81d57f47.
- **B4.** r. 22: il tempo massimo di `save_dcp.sh` non ha un numero. Nella sintesi di oggi i passi sommano 1.057 minuti su 1.100 (`core-v4-shell/aws/tetto.sh`): restano 43 minuti per tutto, tre tentativi compresi. Cambio: 15 minuti in tutto, in `limits.sh`.
- **B5.** r. 66: `memory.h` aggiorna `letto` solo per l'host (`host_bell`, r. 111) e per le FPGA simulate (r. 218). Con una finta che legge, dopo 512 righe (A = 9) l'arbitro darebbe un errore falso (r. 228). Il banco deve aggiornare `rings[vera][finta].head`.
- **B6.** r. 73: "circa 5 minuti di installazione" su GitHub non ha una fonte. Va misurato, o scritto STIMATO.

## Controllato e regge
- Freni: 45 + 1.200 + 10 + 60 + 15 = 1.330; 266 × 5 = 1.330 minuti = 79.800 s, sotto gli 86.400 di AWS.
- Costo con i prezzi di `fase3a/costo.py`: 20 ore 45,36 €; tetto 50,27 €; con 15 minuti di avvio 50,84 €. Sotto i 68 €.
- Permessi: la guida del kit chiede solo permessi a chi crea l'AFI, nessuna regola sul deposito. Cifratura: re:Post dice quello che il piano riporta.
- Memoria: 9 pagine per una macchina con un nodo (`prepare_machine.sh`), e la f2.6xlarge ne ha uno (corsa del 21/12). Una vera, sette finte e l'host fanno 9.
- Regola "ciclo k dopo quelli della vera di k − 1": temevo un blocco (ISA v4 §5.5). Contati 359 programmi con un Vcycle alla volta, 0 a rischio. Il core v4 accetta solo quelli (`carica4.py` r. 67). Con due Vcycle in volo la regola andrebbe rivista: basta una riga nei limiti.
- Gli ingressi fra il commit 81d57f47 e quello di oggi (a05b9a82) sono identici (`git diff --stat` vuoto).

## Architettura: due forme a confronto
1. **Quella del piano:** `mixed_platform` sopra `xs_open`, finte aggiunte dopo. 2. **Alternativa:** un SDK finto che mostra 8 FPGA a `xs_open`. La seconda nasconde di più, ma mette codice finto dove si accende il bus master di una FPGA vera. **Tengo la prima.**
```
sintesi → save_dcp → S3 dcp/ → make_afi → AFI     [M2 M3 B2 B4]
launch → macchina → payload → S3 results/ → fine  [M1 M6]
host → mixed_platform → vera | finte ← recording  [M4 B3 B5]
```
**Guasti silenziosi senza prova né controllo:** nessuno, dopo M4 e M6. **Prove da aggiungere:** AFI fallita e riprovata; indirizzi tutti diversi con R da 0 a 7; `delete` con risultati non scaricati; i cinque casi di M5. **Prestazioni:** nessun rilievo; la memoria della registrazione si misura (B3).

**Fuori portata:** circuito piccolo, caricatore, Q1, lanci veri. **Ordine:** i comandi AWS (1 e 2) e le finte (3) non hanno file in comune: si possono fare in parallelo; `limits.sh` prima. **Decisioni aperte:** nessuna; tutte le raccomandazioni sono decise da Claude, da rivedere.

**PULITO** (zero critici e zero alti)
