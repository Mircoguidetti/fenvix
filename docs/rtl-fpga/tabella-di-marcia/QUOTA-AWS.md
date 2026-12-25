# Quota AWS per le 8 FPGA: risposta e strada (24/12/2026)

**Date sospese dal 25/12:** Verilator misurato da noi è 2,15 volte più veloce del numero usato prima, e si cerca la strada nuova per il 5,5×. Tutte le date qui sotto non valgono finché non c'è (`TABELLA-DI-MARCIA.md`, in cima).

## La risposta di AWS (chiusa: non si chiede più a Mirco)
- **AWS ha dato 32 vCPU il 19/12, non 192.** Per averne di più prima bisogna usare le 32 (DICHIARATO da Mirco il 24/12, "già detto 100 volte").
- Controllato nell'email di AWS del 19/12: conferma le 32, e dice che oltre le 32 si parla con il loro ufficio vendite (Sales), descrivendo il lavoro. La domanda è chiusa. L'email non scrive "prima usatele": quello lo sappiamo da Mirco.
- La documentazione di AWS dice che le quote salgono da sole con l'uso: "Amazon EC2 automatically increases your On-Demand Instance quotas based on your usage" ([quote EC2](https://docs.aws.amazon.com/ec2/latest/instancetypes/ec2-instance-quotas.html)). Quanto uso serve non è scritto (cercato lì e su re:Post).
- 32 vCPU = **una FPGA** (f2.6xlarge, 24 vCPU). Due FPGA ne vogliono 48, otto 192.
- Finora usate una volta sola: la corsa del 21/12, circa 20 minuti.

## Cosa ha verificato / cosa NON ha verificato
- **Verificato:** email di AWS del 18 e 19/12, documentazione sulle quote, corsa del 21/12, date e costi in due modi (`lab/rtl-fpga/tabella-di-marcia/`).
- **NON verificato, nessuno lo sa prima:** quante ore bastano ad AWS, e se dirà sì. I 7 giorni di attesa sono una stima: la prima risposta ne ha presi 4,2.

## La strada: usare le 32 presto, con lavoro che serve comunque
Niente ore accese a vuoto: ogni ora qui sotto misura qualcosa che manca.

| Passo | Quando (STIMATO) | A cosa serve | Costo |
| --- | --- | --- | --- |
| **Q1.** Seconda corsa breve su una FPGA, con l'immagine pubblica di AWS | 27/12 | la barriera veloce fra i programmi dell'host, mai misurata su F2, e se i numeri del 21/12 si ripetono su un'altra macchina | circa 2,30 €, tetto 5,10 € |
| **QK.** Circuito piccolo con lo scambio e pochi core; un caricatore ridotto; un programma che fa la parte delle altre FPGA; lo script che crea la nostra immagine per la FPGA (AFI), che oggi non c'è | 01/01, dopo il clock nei file veri (il riporto dello scambio è chiuso dal 25/12) | prepararlo e provarlo gratis | 0 € |
| **Q2.** Una sintesi, poi circa 20 ore su una FPGA | 05/01 | il nostro motore e il nostro scambio **per la prima volta su una F2 vera**: oggi sono provati solo in simulazione. **Passa se** i risultati sono uguali a Verilator a ogni ciclo e nessun messaggio dello scambio si perde | sintesi 9-20 €, ore circa 45 €, tetto 68 € |
| **QR.** Nuova domanda ad AWS, con l'uso in mano | domanda verso il 05/01, risposta verso il 12/01 | le 192 | 0 € |
| Scambio misurato su 8 FPGA | 16/01 | era già nel piano | 78 €, tetto 129 €, già approvata |

Le 20 ore di Q2 non sono soldi in più: si anticipano dalle 60 ore già contate nella tappa 5. La sintesi sta nelle 5 già approvate (75 € in tutto): quella del core vecchio già fatta, la prova del 24/12, quella di lr10 e questa. Ne resta una di riserva, perché la seconda prova del core non serve. La sintesi a 324 core proposta il 25/12, che l'avrebbe usata, è sospesa. Se ne serve una sesta, o si passano i 75 €, chiedo un altro sì (9-20 €). **In più c'è solo Q1.** Il sì alle ore va comunque chiesto adesso, perché la tappa 5 non è ancora approvata.

## Cosa cambia nelle date
| | Numero del 5,5× | Prodotto |
| --- | --- | --- |
| **Uso presto (questa strada)** | 11/02, con intoppi 12/03 | 07/03, con intoppi 15/04 |
| Uso solo nella tappa 5 (domanda dopo le prime 20 ore) | 15/02, con intoppi 26/03 | 11/03, con intoppi 30/04 |

Le date del prodotto comprendono la prova sui chip (`PROVA-300-CHIP.md`). Il limite dei 4 mesi è il 16/04: con gli intoppi ci si sta per un giorno usando le 32 presto, si passa di 14 usandole tardi. L'altro guadagno: Q2 dice se lo scambio va su una F2 vera quando delle 30 sintesi ne sono pagate poche (da 1 a 6), non tutte. "Con intoppi" conta 21 giorni di attesa di AWS invece di 7.

## Se AWS dice ancora no
1. Si chiedono 48 vCPU invece di 192 (prima dell'Oregon, al contrario di `PIANO-v4.md`: un passo piccolo è più facile da avere e fa crescere l'uso): due FPGA vere, e lo scambio fra due schede si misura (4 ore, 17,80 €). Più uso, poi di nuovo 192.
2. Oregon, 0 €: ogni regione ha la sua quota. AWS può dire la stessa cosa.
3. Un mese di supporto AWS, 33 €.
4. Si va avanti con le 60 ore della tappa 5, che sono molto più uso, e si richiede ogni 7 giorni.

**Con una FPGA sola il 5,5× non si prova:** lr10 ne vuole 8. Senza le 192 la tappa 6 non parte. Una lista di altri fornitori c'è già (`../provider/CONFRONTO-PROVIDER-FPGA.md`): non ne ho trovato nessuno che affitti a ore 8 FPGA adatte a un'azienda; alcuni cloud non sono stati cercati.

## Testo pronto per AWS Sales (lo manda Mirco, dopo Q2)
> We build an RTL simulation engine that runs on EC2 F2. We were granted 32 vCPUs of Running On-Demand F instances in us-east-1 and we are using them on f2.6xlarge: [hours] hours since December 21, 2026. The design splits one chip across 8 FPGAs in one host, so the next step needs one f2.48xlarge (192 vCPUs). Expected use: one instance at a time, about 4 hours for the first measurement in January and about 50 hours in February. Could you raise the quota to 192 vCPUs? If a smaller step is needed first, 48 vCPUs (one f2.12xlarge) would let us continue.

## Cosa serve da Mirco
Un sì a Q1 e Q2: circa 57-68 €, tetto 93 €, di cui 9-20 € di sintesi già approvata. Il sì comprende un deposito S3 per creare la nostra immagine FPGA (pochi centesimi, si cancella dopo). Se Q2 dovesse aspettare il programma host intero, slitta all'08/01 e restano 9 giorni di margine invece di 12 (STIMATO). Tutto il resto lo prepara Claude.
