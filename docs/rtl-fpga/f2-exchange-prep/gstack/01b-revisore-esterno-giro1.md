# Revisore esterno, giro 1: `PIANO.md` (24/12/2026)

Domanda: il piano, fatto com'è scritto, soddisfa l'incarico senza fatti sbagliati, spese non sicure o disegni che non possono funzionare?
Solo errori provati. Critici 0, alti 0, medi 4, bassi 5.

## Medi

**M1. Le pagine grandi finiscono quando si cambia il numero della FPGA vera** (§3, `fake-<n>`; vale se `n` è il numero del partecipante, come fa capire "firmati con il suo numero").
- `exchange-shell/host/prepare_machine.sh` r. 11: su un nodo NUMA riserva 9 pagine. La f2.6xlarge ha un nodo (`fase3a/RISULTATI.md`, M9).
- I file non si cancellano mai (il piano stesso, regola 8) e ognuno tiene la sua pagina.
- Conto con 8 partecipanti: con la vera numero 0 servono `ring-0`, `ring-host`, `fake-1`…`fake-7` = 9 pagine. Poi, con la vera numero 1, serve anche `fake-0`: è la decima. L'apertura fallisce ("no free huge page"): lo stesso caso, file presenti e pagine finite, è già in `exchange-shell/tests/huge_pages.sh` r. 37-39.
- L'SDK finto non lo vede: la memoria è finta. Si vedrebbe solo sulla macchina a pagamento.
- Correzione: nomi per posto (`fake-0`…`fake-6`, 7 file sempre uguali), oppure 10 pagine come secondo argomento di `prepare_machine.sh`. Più una prova che cambia numero.

**M2. La prova 5 non si può fare com'è scritta:** `--generate-cli-skeleton output` non va per "ogni comando". Provato con AWS CLI 1.46.3 e 2.44.8:
- `iam create-role`, `iam create-instance-profile` e `iam get-role` con argomenti **giusti** danno errore ("Invalid length for parameter Role.RoleId"): si lamenta della risposta finta, non del comando. Sono comandi che servono a `storage.sh`;
- `aws s3 rm` e `aws s3 cp`: "Unknown options: --generate-cli-skeleton";
- `cloudwatch put-metric-alarm --evaluation-periods 9999 --period 300 --comparison-operator Wrong`: accettato, codice 0. `iam put-role-policy --policy-document bad`: accettato. Proprio sul freno esterno il controllo non vede un valore sbagliato.
- Correzione: AWS CLI vera contro un server finto locale (`--endpoint-url`), e controlli nostri su valori ammessi, limite di 86.400 s e JSON dei permessi.

**M3. `client-token` fatto solo dall'impronta: dopo una creazione fallita non si riprova** (§1, `make_afi.sh`).
- AWS: "If you retry a request that completed successfully using the same client token and the same parameters, the retry succeeds without performing any further actions"; con parametri diversi dà `IdempotentParameterMismatch` ([idempotenza EC2](https://docs.aws.amazon.com/AWSEC2/latest/UserGuide/Run_Instance_Idempotency.html)).
- La creazione è asincrona: la richiesta riesce e l'immagine può fallire dopo. Rilanciare lo stesso file non ne crea un'altra. Se il deposito è stato rifatto (nome a caso nuovo), lo stesso file dà l'errore di parametri diversi.
- Correzione: nel token anche il deposito e un numero di tentativo, che sale solo se l'immagine di prima è `failed` o cancellata.

**M4. "Già provato il 21/12" non è vero per l'allarme** (§"Verificato, l'allarme di AWS").
- `fase3a/RISULTATI.md`, "La corsa": la macchina si è spenta da sola dopo circa 18-25 minuti; l'allarme era a 120. È stato creato, **non è mai scattato**.
- `PIANO-3a.md` r. 355 lo lascia aperto: "l'ora vera a cui scatta l'allarme". Nel repository non ho trovato una prova dopo.
- È l'unico freno fuori dalla macchina, e qui deve reggere 266 punti. Il limite di 24 ore invece è giusto (pagina di AWS riletta).
- Correzione: scrivere "creato il 21/12, mai visto scattare" e metterlo tra le cose non verificate.

## Bassi

**B1. Fatto sbagliato sulla cifratura.** Il piano dice che nel kit "c'è solo la parola encrypted in `AFI_Manifest.md` r. 3". C'è anche in `hdk/docs/AWS_CLI_FPGA_Commands.md` r. 80 ("The tar file includes the encrypted and compiled fpga image") e in `Amazon_FPGA_Images_Afis_Guide.md` r. 5 e 18. La conclusione (togliere `--no-encrypt`) resta giusta, anzi più forte.

**B2. Il controllo "è cifrato" non dice che cosa fa con i `.svh`.** `encrypt.tcl` r. 28 li copia, ma r. 38 cifra solo `v, sv, vh, inc`. Il nostro scambio ne ha uno: `fnxs_crc.svh`, incluso da `fnxs_send.sv` r. 59 e `fnxs_receive.sv` r. 48. Se si chiede `pragma protect` in tutti i file, una sintesi buona viene rifiutata. Se AWS accetta un `.svh` in chiaro si sa solo creando un'AFI vera: nei documenti del kit non è scritto.

**B3. Manca un pezzo della prova 2 dell'incarico:** "si scrive quanti cicli copre e quanta memoria usa". Nel piano non c'è.

**B4. L'elenco finale non può essere vuoto** (prova 5). Il meccanismo riusato crea, se mancano, il ruolo `AWSServiceRoleForCloudWatchEvents` e, con l'email, il budget `fnx-10usd-mese` (`core-v4-shell/aws/lancia.sh`), e nessuno li cancella. Sono gratis o quasi, ma l'incarico chiede l'elenco di tutto quello che si crea e come si cancella: vanno scritti.

**B5. `storage.sh delete` può cancellare i risultati delle 20 ore.** I risultati stanno in `results/` dello stesso deposito. Le due condizioni che lo fermano (AFI in preparazione, macchina accesa) non guardano se sono stati scaricati, e il piano non dice quale comando li scarica.

## Controllato e giusto
- Tempi: 45 + 1.200 + 10 + 60 + 15 = 1.330; 266 × 300 s = 79.800 s, sotto 86.400.
- Costi rifatti: 20 ore 45,36 €; tetto più avvio (1.345 min) 50,84 €, sotto 68 €. Prezzo riletto oggi dal listino di AWS (Price List, us-east-1): f2.6xlarge 1,98 $ l'ora.
- Cifratura: le frasi della guida del comando e di re:Post ci sono. Il kit impacchetta anche con i tempi violati.
- Regola "ciclo k dopo quello della vera k − 1": non si blocca, perché il core v4 fa un Vcycle alla volta (`carica4.py` r. 67). **Con due Vcycle in volo va rivista** (ISA §5.5).
- `xs_open` con una sola FPGA e un `fnxs_host` più grande: compatibile con `fnxs_host.h`, letto riga per riga (il codice nuovo non c'è ancora, quindi niente da eseguire).

**PULITO** (zero critici, zero alti)
