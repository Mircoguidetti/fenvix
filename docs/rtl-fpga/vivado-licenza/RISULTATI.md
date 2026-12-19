# Prova della licenza Vivado per la VU47P (F2): risultati (19/12/2026)

Richiesta: Mirco, 19/12 08:33 UTC ("si"). Piano: `PIANO.md`. Programmi: `lab/rtl-fpga/vivado-licenza/` (commit
`559edd9`). Eseguita da Mirco in AWS CloudShell il 19/12. Macchina `i-067b8d0bd418eff6b`, m7i.4xlarge, us-east-1, immagine
FPGA Developer AMI 1.19.5 (scelta fissa in `lancia.sh`; nelle schermate si vede solo il percorso di Vivado 2025.2).

## In breve

**Sì: Vivado nell'immagine AWS ha la licenza per la VU47P anche su una macchina normale (m7i.4xlarge), per la sintesi
(MISURATO: riga "Got license ... 'Synthesis'") e per l'implementazione (DEDOTTO: riga tagliata più report finali
scritti dopo il collegamento, punto 2).** Il punto di `FASE0-crediti-quota.md` §4, prima solo RIPORTATO da un forum,
ora è MISURATO per la sintesi e dedotto con forza per l'implementazione. La fase 3 può fare le sintesi su macchine normali, senza istanze F2, come il piano già supponeva.

## Cosa ha verificato / cosa NON ha verificato

- **MISURATO** (righe `FNX|` della console della macchina, lette da 3 schermate di CloudShell mandate da Mirco e
  ricopiate a mano in `lab/rtl-fpga/vivado-licenza/risultati/righe-fnx.txt`): licenza di sintesi, tipo di macchina,
  codice di uscita della corsa del banco diviso (quello della 2d non è nelle schermate), risorse e margini di tempo
  dopo il collegamento (route) di tutte e due le corse, "Min Period" dei BRAM della 2d, cancellazione di macchina e
  disco.
- **CALCOLATO** dai numeri MISURATI (`frequenza.py`, rifatto in `frequenza.awk`, stesso risultato,
  `risultati/frequenza.txt`): frequenze e LUT di logica. I 561 MHz della 2d sono
  CALCOLATI con lo stesso conto ma da uno slack negativo, quindi sono un'estrapolazione (punto 3).
- **DEDOTTO** (ragionamento sui dati, non letto in una riga): la licenza di implementazione (punto 2) e che il limite
  d'impulso del banco diviso sia il "Min Period" dei suoi BRAM (punto 3).
- **STIMATO:** il costo della corsa (tetto dagli orari, non dalla fattura AWS).
- **NON verificato:** la riga `Got license ... 'Implementation'` della corsa 2d si legge solo in parte (tagliata in
  alto nella schermata) e quelle della corsa del banco diviso non sono nelle schermate (il comando di Mirco non le
  filtrava). Il file intero della console è in CloudShell
  (`~/fnx-vivado-20261219-092839/console-i-067b8d0bd418eff6b.txt`); il download dal telefono non è riuscito
  (RIFERITO da Mirco, non nelle schermate).
  Questo non cambia l'esito (sotto, punto 2). Flip-flop: gli involucri ne hanno 168 (diviso) e 170 (2d), contati
  dal codice; il banco diviso ne ha quindi 4, come Yosys (DEDOTTO: suppone che Vivado non tolga né
  duplichi registri). Non verificato perché la 2d ne ha 129 oltre l'involucro
  contro i 4 di Yosys (serve il report completo, che era sul disco cancellato). Non verificati i termini d'uso della
  licenza dell'immagine AWS (se vale anche per un servizio a clienti): la prova dice solo che lo strumento gira.

## 1. Licenza (MISURATO)

| Prova | Riga | Fonte |
| --- | --- | --- |
| Tipo di macchina | `FNX¦INIZIO¦2026-12-19T09:29:37Z¦m7i.4xlarge` (dai metadati della macchina) | schermata 1 |
| Vivado trovato | `/opt/Xilinx/2025.2/Vivado/settings64.sh` | schermata 1 |
| Licenza di sintesi | `INFO: [Common 17-349] Got license for feature 'Synthesis' and/or device 'xcvu47p'` | schermata 2 |
| Licenza di implementazione | `...'Implementation' and/or device 'xcvu47p'` (inizio della riga tagliato) | schermata 2 |
| Banco diviso | `corsa_uscita¦involucro_diviso¦codice=0¦5min`, poi tempi e risorse dopo il collegamento | schermata 3 |

(Nella tabella `¦` sta per la barra verticale delle righe vere, che romperebbe le colonne.)

## 2. Licenza di implementazione: perché è dedotta con forza

`prova.tcl` fa `synth_design`, poi `opt_design`, `place_design`, `route_design`, e solo dopo scrive i report di tempi e
risorse finali. Tutte e due le corse hanno scritto i report finali (`totali_tempi` e `util` per entrambe, `impulso`
visto solo per la 2d) e il banco diviso è uscito con codice 0. Quindi piazzamento e collegamento sono finiti: è la prova principale. In più
`sulla_macchina.sh` stampa ogni riga `ERROR` o `CRITICAL WARNING` di Vivado come `FNX¦errore¦`, e nelle schermate non
ce n'è nessuna (il comando della schermata 3 le cercava). La riga tagliata `...'Implementation' and/or device
'xcvu47p'` sta subito prima di "Got license ... 'Synthesis'" perché lo script ordina le righe (`sort -u`): è della
stessa corsa 2d. Da sola la sua fine non basta, perché anche il messaggio d'errore di licenza finisce così. Non l'ho provato con un Vivado senza licenza: `test_locale.sh` usa un Vivado finto e prova solo che i
nostri script leggono l'errore. Per chiuderlo con una riga intera basta un comando in CloudShell (in fondo).

## 3. Risorse e frequenza (MISURATO, frequenza CALCOLATA)

Sintesi, piazzamento e collegamento fuori contesto (out-of-context) su `xcvu47p-fsvh2892-2-e`, clock a 1,6 ns, con
ingressi e uscite registrati dall'involucro. Il banco dei registri da solo: **non è la frequenza del core**.

| Variante (N4, A2) | LUT totali | di cui LUTRAM | LUT di logica | FF | Blocchi BRAM (36 Kb) | URAM | WNS / WPWS (ns) | Frequenza |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| 3. Banco diviso (`rf_2w4r_diviso.v`) | 36 | 0 | 36 | 172 | 4 | 0 | +0,173 / +0,031 | **637 MHz** (CALCOLATO; che sia il limite dei BRAM è DEDOTTO), limite d'impulso |
| 2d. LVT XOR con RAM64M8 (`rf_2w4r_lvt_xor_m8.v`) | 700 | 512 | 188 | 299 | 8 | 0 | −0,183 / +0,031 | **561 MHz** (CALCOLATO, estrapolato da slack negativo), limite di setup |

Frequenza = 1000 / max(1,6 − WNS, 1,6 − WPWS). Banco diviso: setup 1,427 ns (701 MHz), impulso 1,569 ns (637 MHz). 2d:
setup 1,783 ns (561 MHz), impulso 1,569 ns (637 MHz). Per la 2d il limite d'impulso di 1,569 ns è il "Min Period" dei
RAMB36E2 (riga `FNX¦impulso`, MISURATO), cioè i **637 MHz di AMD DS923 per i BRAM -2 in READ_FIRST** citati
(RIPORTATO) in `n4-memoria/RISULTATI-A4-A2.md`. Per il banco diviso la riga `impulso` non è nelle schermate: c'è solo
WPWS = 0,031, identico; che sia il "Min Period" dei suoi BRAM (RAMB18E2 secondo Yosys) è DEDOTTO, perché il banco
diviso non ha altri elementi con un periodo minimo vicino (36 LUT e flip-flop). Il setup del banco diviso (701 MHz) è
solo un limite inferiore, perché lo slack è positivo. I 561 MHz della 2d vengono da uno slack negativo a 1,6 ns: una
corsa con il clock vicino a 1,78 ns potrebbe dare un numero un po' diverso.

**Confronto con Yosys** (`n4-memoria/RISULTATI-A4-A2.md`, tabella A2, solo il banco senza involucro):
- BRAM: uguali. Banco diviso 4 blocchi (Yosys 8 RAMB18E2 = 4 blocchi da 36 Kb); 2d 8 blocchi (Yosys 8 RAMB36E2). I
  tetti di core per FPGA della tabella A2 che dipendono dai BRAM (420 / 504 e 210 / 252) restano quelli.
- LUT: Vivado ne usa meno. Banco diviso 36 contro 68; 2d 188 di logica contro 285 (le 512 LUTRAM sono le 64 RAM64M8
  × 8, uguali). Il codice degli involucri ha solo registri, quindi non dovrebbe aggiungere LUT; non l'ho misurato con
  una corsa senza involucro. La differenza viene quindi da Vivado o dall'involucro, non separabili con questa prova.

**Limite della misura:** nella prova fuori contesto il clock non ha un buffer (`HD.CLK_SRC` non impostato); AMD UG905
lo consiglia "for more accurate timing analysis" (RIPORTATO). I numeri sono da rileggere nella fase 3, con il core
intero e i vincoli veri.

## 4. Macchina, disco e costo

- **Cancellazione (MISURATO, controllo finale di `raccogli.sh`):** "macchine della prova non terminate: 0", "dischi
  della prova rimasti: 0".
- **Durata sulla macchina (MISURATO):** da `INIZIO` a `FINE` 10 min; uscita del banco diviso a 5 min (MISURATO); i minuti sono interi
  troncati e la partenza della 2d non è nelle schermate, quindi la 2d ha girato circa 4-6 min (DEDOTTO). La stima del
  piano era 25-45 min: Vivado è stato più veloce del previsto. Il resto del tempo la macchina ha aspettato `raccogli.sh`.
- **Costo (STIMATO, tetto, `frequenza.py` e `frequenza.awk`):** dalle 09:28 UTC (nome della cartella) al più tardi
  alle 10:21 UTC (la schermata delle 11:21 mostra già 0 macchine; supposto che il telefono di Mirco sia in ora italiana, UTC+1: con il
  tetto di 115 min degli script il costo resta comunque sotto 1,82 €); conto 54 min per prudenza, con il disco
  al massimo accettato da `lancia.sh` (300 GB): **0,76 $ = 0,85 €** con IVA, sotto i 2 € approvati. I due programmi
  rifanno lo stesso conto con gli stessi dati (prezzi copiati da `costo.py`): per il costo non sono due metodi
  indipendenti; il controllo indipendente è la fattura. Il numero vero si legge nella fattura AWS (Billing, "Bills", dicembre).

## Revisione

Gli script sono passati da 6 giri di gstack `review` (full, 12 specialisti più l'audit dei casi limite) e dal
revisore esterno: gli ultimi 4 giri sono PULITI (`gstack/01-review-script.md`). La revisione di questo file è in
`gstack/02-review-risultati.md`.

## Cosa cambia per il piano

- La fase 3 fa sintesi e implementazione su m7i (quota Standard 64 vCPU, approvata): la quota F serve solo per caricare
  le immagini sulla FPGA vera.
- Primo numero vero: il banco dei registri diviso ha un limite di 637 MHz (CALCOLATO da WPWS, con la corsa a 1,6 ns,
  cioè 625 MHz, chiusa); che sia il limite dei BRAM della parte di AWS è DEDOTTO dal WPWS uguale a quello della 2d. Il core
  intero andrà più piano: lo dirà la sintesi del core in fase 3.
- `FASE0-crediti-quota.md` §4 e l'intestazione di `n4-memoria/RISULTATI-A4-A2.md` (che dà ancora "NON verificato" la
  frequenza e i LUT di Vivado) vanno aggiornati: non sono file di questa cartella, lo segnalo al coordinatore.

## Per chiudere le righe tagliate (facoltativo, gratis)

In CloudShell: `grep -a 'license\|impulso' ~/fnx-vivado-20261219-092839/console-*.txt` e una foto del risultato.
