# Piano FPGA: dove vanno i mesi e i soldi

Dec 14, 2026 · @Mirco Guidetti

## Cosa ho verificato / cosa NON ho verificato

- **Verificato oggi:** i conti dei costi (rifatti con i due programmi del repo, `costi_piano.py` e `costi_piano_awk.sh`: tutti e due danno 1.184,98 $). I prezzi di m7i.4xlarge (0,8064 $/h, 16 vCPU, 64 GiB) e f2.48xlarge (15,84 $/h, 8 FPGA) sul sito [Vantage](https://instances.vantage.sh/aws/ec2/m7i.4xlarge), che copia il listino AWS. Questa macchina ha 4 core e 15 GB, come dice il piano.
- **Verificato oggi anche:** f2.6xlarge (1,98 $/h, 1 FPGA) e r7i.8xlarge (2,1168 $/h, 32 vCPU, 256 GiB) sul sito [Vantage](https://instances.vantage.sh/aws/ec2/f2.6xlarge). Il listino AWS diretto è bloccato dalla rete di questa sessione, quindi uso Vantage, che lo copia.
- **Non verificabile adesso:** le ore di macchina e le settimane. Sono stime scritte nel piano, senza una misura dietro.

**Etichette usate:** MISURATO = calcolato o controllato oggi da me. RIPORTATO = preso da un file del repo o da una fonte, non ricontrollato oggi. STIMATO = una stima del piano, senza misura. DICHIARATO = un numero che dice qualcun altro (articolo o venditore).

## In breve

Il piano dura **21-28 settimane** (STIMATO) e spende **1.184,98 $ su AWS** (conto MISURATO, ore STIMATE), tutto nelle fasi 3-6. Le fasi 1 e 2 costano 0 €: girano su questa macchina.

- **Dove va il tempo:** quasi la metà nelle fasi 2 e 3 (compilatore e core su FPGA), 9-13 settimane su 21-28.
- **Dove vanno i soldi:** il 60% (712,80 $) è l'affitto della macchina con 8 FPGA (f2.48xlarge, 15,84 $/h). Il 23% (274,18 $) sono le sintesi Vivado. Il 17% (198,00 $) è la macchina con 1 FPGA.
- **Perché si paga:** una FPGA VU47P vera si affitta solo su AWS F2. Nessuna offerta gratuita trovata finora (RIPORTATO dal piano).

Attenzione: 21-28 settimane sono circa 4,8-6,5 mesi (MISURATO: 21 / 4,33 = 4,85; 28 / 4,33 = 6,47). Il "5-6 mesi" del piano è arrotondato: il caso peggiore è più vicino a 6 mesi e mezzo.

## Fase per fase

| Fase | Settimane (STIMATO) | Voci di costo (ore STIMATE × prezzo) | Costo (MISURATO) |
| --- | --- | --- | --- |
| 1. Banco di prova con chip RISC-V piccoli | 2 | nessuna, questa macchina | 0 $ |
| 2. Compilatore e modello software: primo numero | 4-6 | nessuna, questa macchina | 0 $ |
| 3. Core su 1 FPGA | 5-7 | 30 sintesi da 6 h = 180 h × 0,8064 $ = 145,15 $; 60 h di f2.6xlarge × 1,98 $ = 118,80 $ | 263,95 $ |
| 4. 8 FPGA e chip grande: numero vero | 4-6 | 20 sintesi da 8 h = 160 h × 0,8064 $ = 129,02 $; 30 h di f2.48xlarge × 15,84 $ = 475,20 $ | 604,22 $ |
| 5. Testbench veri | 3-4 | 40 h di f2.6xlarge = 79,20 $; 5 h di f2.48xlarge = 79,20 $ | 158,40 $ |
| 6. Prodotto da mostrare | 3 | 10 h di f2.48xlarge = 158,40 $; dominio (non contato) | 158,40 $ |
| **Totale** | **21-28** |  | **1.184,98 $** |

### Perché ogni fase dura così (tutto STIMATO, dal piano)

- **Fase 1, 2 settimane:** compilare gli strumenti da sorgente e far girare i chip piccoli con Verilator e con una base che li divide in pezzi.
- **Fase 2, 4-6 settimane:** il compilatore è il pezzo più lungo. A Manticore è servito un dottorato (RIPORTATO), ma noi partiamo da parti già pronte (Parendi o CIRCT). La stima vale per un compilatore che funziona su 3 chip, non completo.
- **Fase 3, 5-7 settimane:** il core è piccolo (545 LUT, DICHIARATO dall'articolo Manticore). Il tempo va soprattutto in attese di sintesi (ore ciascuna) e in prove.
- **Fase 4, 4-6 settimane:** collegare 8 FPGA e misurare quanto parlano tra loro.
- **Fase 5, 3-4 settimane:** solo un pezzo dei testbench veri ($display, file di memoria, un po' di DPI).
- **Fase 6, 3 settimane:** riga di comando, azione per la CI e una pagina con i numeri.

### Perché ogni voce di costo

- **Sintesi Vivado su m7i.4xlarge (0,8064 $/h, MISURATO):** trasforma il core in un circuito per la FPGA. Il piano sceglie una macchina da 64 GiB; questa ne ha 15. Quanta memoria serva davvero per la VU47P non lo so: la [guida AMD](https://docs.amd.com/r/en-US/ug973-vivado-release-notes-install-license/System-Memory-Recommendations) che ho aperto non dà il numero. Prima di pagare, il piano dice di controllare se la sintesi gira su una macchina gratuita (non ancora controllato).
- **f2.6xlarge (1,98 $/h, MISURATO):** la macchina più piccola con 1 FPGA vera. Serve per provare il core sulla FPGA.
- **f2.48xlarge (15,84 $/h, MISURATO):** la macchina con 8 FPGA. Serve solo per il chip grande, che non entra in 1 FPGA.

## Prezzi orari usati

Tutti on-demand, Linux, US East (N. Virginia). In Europa (Francoforte) F2 costa il 25% in più (RIPORTATO: f2.48xlarge 19,80 $/h).

| Macchina | A cosa serve | Prezzo $/h | Etichetta | Ore nel piano (STIMATO) | Costo |
| --- | --- | --- | --- | --- | --- |
| f2.48xlarge (8 FPGA) | chip grande, demo | 15,84 | MISURATO ([Vantage](https://instances.vantage.sh/aws/ec2/f2.48xlarge)) | 45 | 712,80 $ |
| m7i.4xlarge (16 vCPU, 64 GiB) | sintesi Vivado | 0,8064 | MISURATO ([Vantage](https://instances.vantage.sh/aws/ec2/m7i.4xlarge)) | 340 | 274,18 $ |
| f2.6xlarge (1 FPGA) | prove su 1 FPGA | 1,98 | MISURATO (Vantage) | 100 | 198,00 $ |
| r7i.8xlarge (256 GiB) | chip grande in fase 1-2, solo se indispensabile | 2,1168 | MISURATO (Vantage) | 60 | 127,01 $, **fuori dal totale** |

I conti sono rifatti in due modi (`lab/rtl-fpga/script/costi_piano.py` e `costi_piano_awk.sh`): stesso totale, 1.184,98 $.

## Dove le stime sono deboli

I prezzi sono solidi; le ore e le settimane no. Ecco i punti, dal più pesante.

1. **Ore di macchina inventate senza misura.** "30 sintesi da 6 ore" e "20 sintesi da 8 ore" non vengono da una prova. Se ogni sintesi durasse il doppio, le sintesi passerebbero da 274 $ a 548 $ (MISURATO: 274,18 × 2).
2. **Settimane senza misura.** Le durate sono stime del piano. Il piano stesso dice: se i giri di revisione sono 3-5 per passo, si va verso il valore alto.
3. **Rischio più grande, fase 4.** Non sappiamo se le 8 FPGA si parlano direttamente o solo passando dalla CPU. Se passa dalla CPU, la fase 4 può non arrivare al 3× e servono più ore di f2.48xlarge (15,84 $ l'una).
4. **Fase 5, testbench e DPI.** Il piano dice che qui le aziende grandi hanno messo anni. Le 3-4 settimane valgono solo per un pezzo piccolo.
5. **Costi non contati:** dominio, spazio su S3, dischi delle macchine, traffico di rete, e i 127 $ della macchina grande in fase 1-2 se servisse.
6. **Licenza Vivado per la VU47P** sulla macchina AWS: non si sa se è gratis. Se non lo è, è una spesa in più non contata.
7. **Crediti gratuiti** (per esempio AWS Activate): non ancora chiesti. Potrebbero abbassare la spesa, ma non so di quanto.

Le soglie di stop limitano la perdita: se la fase 2 dice che il 3× non è raggiungibile, ci si ferma a 0 $ spesi. Se si ferma la fase 3, la spesa è circa 264 $.

## Revisione

- **gstack:** non è installato su questa macchina, quindi la skill `plan-ceo-review` non è stata usata. Installarlo chiede il sì di Mirko.
- **Revisore esterno** (un'altra istanza di Claude, solo file e domanda), giro 1: VERDICT CLEAN. 0 CRITICO, 0 ALTO, 1 MEDIO, 3 BASSO. Tutti i numeri ricontrollati e giusti. Corretti: la fonte del prezzo di r7i.8xlarge (MEDIO); la frase sui mesi e due frasi che dicevano più del piano (BASSO). Corretto anche il link alla guida AMD (BASSO).
- Giro 2 sulle correzioni (revisore nuovo): VERDICT CLEAN. 0 CRITICO, 0 ALTO, 0 MEDIO, 1 BASSO: i prezzi di f2.6xlarge e r7i.8xlarge si potevano verificare. Verificati e corretti.
  - Giro 3 (revisore nuovo, rilegge prezzi ed etichette): VERDICT CLEAN, 0 rilievi. Esito finale: pulito dopo 3 giri.
