# Prova della licenza Vivado per la VU47P (F2): risultati (19/12/2026)

Richiesta: Mirco, 19/12 08:33 UTC ("si"). Piano: `PIANO.md`. Programmi: `lab/rtl-fpga/vivado-licenza/` (commit
`559edd9`). Eseguita da Mirco in AWS CloudShell il 19/12. Macchina `i-067b8d0bd418eff6b`, m7i.4xlarge, us-east-1, immagine
FPGA Developer AMI 1.19.5 (Vivado 2025.2).

## In breve

**Sì: Vivado nell'immagine AWS ha la licenza per la VU47P anche su una macchina normale (m7i.4xlarge), per la sintesi
e per l'implementazione (MISURATO).** Il punto di `FASE0-crediti-quota.md` §4, prima solo RIPORTATO da un forum, ora
è MISURATO. La fase 3 può fare le sintesi su macchine normali, senza istanze F2, come il piano già supponeva.

## Cosa ha verificato / cosa NON ha verificato

- **MISURATO** (righe `FNX|` della console della macchina, lette da 3 schermate di CloudShell mandate da Mirco e
  ricopiate a mano in `lab/rtl-fpga/vivado-licenza/risultati/righe-fnx.txt`): licenza, tipo di macchina, codici di
  uscita di Vivado, risorse e margini di tempo dopo il collegamento (route), cancellazione di macchina e disco.
- **CALCOLATO** dai numeri MISURATI (`frequenza.py`, rifatto in `frequenza.awk`, stesso risultato,
  `risultati/frequenza.txt`): frequenze e LUT di logica.
- **STIMATO:** il costo della corsa (dagli orari, non dalla fattura AWS).
- **NON verificato:** la riga `Got license ... 'Implementation'` della corsa 2d si legge solo in parte (tagliata in
  alto nella schermata) e quelle della corsa del banco diviso non sono nelle schermate (il comando di Mirco non le
  filtrava). Il file intero della console è in CloudShell
  (`~/fnx-vivado-20261219-092839/console-i-067b8d0bd418eff6b.txt`); il download dal telefono non è riuscito.
  Questo non cambia l'esito (sotto, punto 2). Non verificato nemmeno perché la 2d ha 299 flip-flop contro i 172 del
  banco diviso (serve il report completo, che era sul disco cancellato).

## 1. Licenza (MISURATO)

| Prova | Riga | Fonte |
| --- | --- | --- |
| Tipo di macchina | `FNX|INIZIO|2026-12-19T09:29:37Z|m7i.4xlarge` (dai metadati della macchina) | schermata 1 |
| Vivado trovato | `/opt/Xilinx/2025.2/Vivado/settings64.sh` | schermata 1 |
| Licenza di sintesi | `INFO: [Common 17-349] Got license for feature 'Synthesis' and/or device 'xcvu47p'` | schermata 2 |
| Licenza di implementazione | `...'Implementation' and/or device 'xcvu47p'` (inizio della riga tagliato) | schermata 2 |
| Banco diviso | `corsa_uscita|involucro_diviso|codice=0|5min`, poi tempi e risorse dopo il collegamento | schermata 3 |

## 2. Perché l'esito è sicuro anche senza le righe intere

`prova.tcl` fa `synth_design`, poi `opt_design`, `place_design`, `route_design`, e solo dopo scrive i report di tempi e
risorse finali. Vivado ferma lo script con un errore se manca la licenza (è il caso provato in `test_locale.sh`,
codice 1). Tutte e due le corse hanno scritto i report finali (`totali_tempi`, `util`, `impulso`) e il banco diviso è
uscito con codice 0: quindi sintesi e implementazione sono state fatte, cioè la licenza c'era. L'unica riga di licenza
intera nelle schermate è "Got license", mai "valid license was not found".

## 3. Risorse e frequenza (MISURATO, frequenza CALCOLATA)

Sintesi, piazzamento e collegamento fuori contesto (out-of-context) su `xcvu47p-fsvh2892-2-e`, clock a 1,6 ns, con
ingressi e uscite registrati dall'involucro. Il banco dei registri da solo: **non è la frequenza del core**.

| Variante (N4, A2) | LUT totali | di cui LUTRAM | LUT di logica | FF | Blocchi BRAM (36 Kb) | URAM | WNS / WPWS (ns) | Frequenza |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| 3. Banco diviso (`rf_2w4r_diviso.v`) | 36 | 0 | 36 | 172 | 4 | 0 | +0,173 / +0,031 | **637 MHz**, limite dei BRAM |
| 2d. LVT XOR con RAM64M8 (`rf_2w4r_lvt_xor_m8.v`) | 700 | 512 | 188 | 299 | 8 | 0 | −0,183 / +0,031 | **561 MHz**, limite di setup |

Frequenza = 1000 / max(1,6 − WNS, 1,6 − WPWS). Banco diviso: setup 1,427 ns (701 MHz), impulso 1,569 ns (637 MHz). 2d:
setup 1,783 ns (561 MHz), impulso 1,569 ns (637 MHz). Il limite d'impulso di 1,569 ns è il "Min Period" dei RAMB36E2
(riga `FNX|impulso`), cioè i **637 MHz di AMD DS923 per i BRAM -2 in READ_FIRST** citati (RIPORTATO) in
`n4-memoria/RISULTATI-A4-A2.md`: ora MISURATO sulla parte di AWS.

**Confronto con Yosys** (`n4-memoria/RISULTATI-A4-A2.md`, tabella A2, solo il banco senza involucro):
- BRAM: uguali. Banco diviso 4 blocchi (Yosys 8 RAMB18E2 = 4 blocchi da 36 Kb); 2d 8 blocchi (Yosys 8 RAMB36E2). I
  tetti di core per FPGA della tabella A2 che dipendono dai BRAM (420 / 504 e 210 / 252) restano quelli.
- LUT: Vivado ne usa meno. Banco diviso 36 contro 68; 2d 188 di logica contro 285 (le 512 LUTRAM sono le 64 RAM64M8
  × 8, uguali). L'involucro aggiunge solo flip-flop, nessun LUT.

**Limite della misura:** nella prova fuori contesto il clock non ha un buffer (`HD.CLK_SRC` non impostato); AMD UG905
lo consiglia "for more accurate timing analysis" (RIPORTATO). I numeri sono da rileggere nella fase 3, con il core
intero e i vincoli veri.

## 4. Macchina, disco e costo

- **Cancellazione (MISURATO, controllo finale di `raccogli.sh`):** "macchine della prova non terminate: 0", "dischi
  della prova rimasti: 0".
- **Durata sulla macchina (MISURATO):** da `INIZIO` a `FINE` 10 min (banco diviso 5 min, 2d 5 min). La stima del piano
  era 25-45 min: Vivado è stato più veloce del previsto. Il resto del tempo la macchina ha aspettato `raccogli.sh`.
- **Costo (STIMATO, `frequenza.py` e `frequenza.awk`):** dalle 09:28 alle 10:22 UTC circa, 54 min: **0,76 $ = 0,85 €**
  con IVA, sotto i 2 € approvati. Il numero vero si legge nella fattura AWS (Billing, "Bills", dicembre).

## Revisione

Gli script sono passati da 6 giri di gstack `review` (full, 12 specialisti più l'audit dei casi limite) e dal
revisore esterno: gli ultimi 4 giri sono PULITI (`gstack/01-review-script.md`). La revisione di questo file è in
`gstack/02-review-risultati.md`.

## Cosa cambia per il piano

- La fase 3 fa sintesi e implementazione su m7i (quota Standard 64 vCPU, approvata): la quota F serve solo per caricare
  le immagini sulla FPGA vera.
- Primo numero vero: il banco dei registri diviso va a 637 MHz, cioè al limite dei BRAM della parte di AWS. Il core
  intero andrà più piano: lo dirà la sintesi del core in fase 3.
- `FASE0-crediti-quota.md` §4 va aggiornato (non è un file di questa cartella: lo segnalo al coordinatore).
