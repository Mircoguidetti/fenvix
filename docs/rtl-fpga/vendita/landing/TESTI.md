# Landing Fenvix: testi e numeri della bozza privata (16/12/2026)

Richiesta di Mirco (16/12, 15:00, tramite il coordinatore): una bozza di landing per il simulatore RTL su FPGA AWS,
**privata** (artifact visibile solo a lui), **senza modulo di contatto né raccolta email** (regola: niente clienti
prima che il prodotto sia pronto), con **ogni numero etichettato e presentato come obiettivo**, non come risultato.
Design nuovo: della landing vecchia (`fenvix-landing`) si usa solo il nome. Nota: questa sessione non può leggere il
repo `fenvix-landing` (accesso GitHub limitato a `fenvix`), quindi del marchio si usa solo la parola "Fenvix".

**Cosa vendiamo e a chi** (da `HANDOFF.md`): un servizio a ore che fa girare la simulazione RTL di un chip molto più
veloce di Verilator, su FPGA AWS F2, dentro la CI; per startup di chip (RISC-V, AI) che oggi usano Verilator e non
comprano emulatori.

Lingua: la pagina ha due versioni, **italiano** (per Mirco, per giudicare la storia) e **inglese** (la lingua dei
clienti). Stesso contenuto, stessi numeri.

## 1. La frase (il test della storia)

> **IT:** La simulazione RTL del tuo chip su FPGA AWS, dentro la tua CI e dentro il tuo conto AWS. Obiettivo: almeno
> 3 volte il miglior Verilator multithread sui SoC grandi, senza ore di sintesi a ogni modifica.
>
> **EN:** RTL simulation of your chip on AWS FPGAs, inside your CI and inside your own AWS account. Target: at least
> 3x the best multithreaded Verilator on large SoCs, without hours of FPGA synthesis on every change.

Perché questa e non "N volte più veloce di Verilator" da sola (STIMATO, da CEO): sulla velocità pura perdiamo contro
gli emulatori e contro FireSim/FireAxe (1 MHz su F1, RIPORTATO in `CONCORRENTI-16-12.md`). Si punta sulla
combinazione: più veloce di Verilator **e** si ricompila in minuti, non in ore di sintesi, **e** il Verilog non esce
dal conto del cliente. **Attenzione (dal revisore, giro 1):** GEM/Jacquard su GPU (NVIDIA, "fino a 5-40×" i migliori simulatori su CPU, DICHIARATO nel README)
può offrire le stesse tre cose; `PIANO.md` riga 144 lo chiama "l'alternativa più pericolosa". La combinazione quindi
non è un posto libero: è una gara con GEM che si decide con il numero di fase 4 (`PIANO.md` righe 145-146). Per questo
GEM è nella tabella del confronto.

## 2. Testi, sezione per sezione (IT; l'inglese è nella pagina, traduzione fedele)

**Avviso in cima (solo bozza):** Bozza privata, non pubblicata. Ogni numero porta un'etichetta. I numeri su Fenvix
sono obiettivi: il numero vero arriva con la fase 4 (8 FPGA, SoC grande).

**Titolo:** La simulazione RTL del tuo chip, su FPGA AWS, dentro la tua CI.

**Sotto il titolo:** Fenvix è progettato per dividere il tuo design su centinaia di piccoli processori dentro le FPGA
delle istanze AWS F2 ed eseguirlo ciclo per ciclo, con lo stesso risultato di Verilator. Quando cambi il Verilog si
ricompila un programma, non si risintetizza la FPGA. (OBIETTIVO: il motore su FPGA arriva in fase 3.)

**Figura principale (diagramma dei tempi):** stesso millisecondo, due righe di clock su lr10 (SoC Rocket di Chipyard
usato da Parendi):
- Verilator multithread, il migliore misurato da Parendi: 9,27 kHz → 9 cicli in 1 ms. RIPORTATO.
- Fenvix, obiettivo 3×: 27,8 kHz → 28 cicli in 1 ms. OBIETTIVO (calcolo: 3 × 9,27).
- Nota sotto: il 3× è l'obiettivo e la soglia di stop del piano; il numero vero si misura in fase 4. Condizione nota:
  serve far girare il motore ad almeno 281 MHz prima delle perdite di comunicazione (27,8 / 47 × 475), più dei
  250 MHz che dà la shell AWS (RIPORTATO in `PIANO.md`, letto dal revisore del piano, non da noi); un clock
  nostro più alto è possibile sulla carta ma non verificato (STIMATO, `PIANO.md` righe 149-151; revisore giro 2). (Il tetto
  interno di 47 kHz non va sulla pagina: è a 475 MHz, senza stato né comunicazione, e a 250 MHz, il clock della shell
  AWS, scende a 24,7 kHz; revisore giro 1, `PIANO.md` righe 149-151.)

**Il problema.** Un test lungo, come avviare Linux sul chip, gira su una macchina sola: comprare più CPU non lo
accelera. Su lr10 il miglior Verilator multithread arriva a 20,6 volte un core, con 28 thread (RIPORTATO). Gli
emulatori commerciali sono molto più veloci (RIPORTATO, tabella sotto), ma i prezzi non sono pubblici e si comprano a
contratto. Il prototipo su FPGA (FireSim) è veloce, ma ogni modifica del chip chiede ore di sintesi (RIPORTATO).

**Come funziona** (tre passi in colonna, con il disegno dell'architettura):
1. *Legge il tuo design.* Verilog, SystemVerilog o Chisel, letti da strumenti aperti non modificati
   (circt-verilog, firtool). Provato in fase 1 su PicoRV32 e Rocket (MISURATO); alcuni costrutti oggi fermano la
   conversione con un errore chiaro.
2. *Lo compila in un programma.* Il compilatore divide il chip su molti core e calcola un calendario fisso. Oggi, nel
   modello software, compila Rocket piccolo in 98 secondi e Rocket grande in 129 secondi, provando tutte le divisioni fino a
   256 core (MISURATO, fase 2, `lab/rtl-fpga/fase2/risultati/m-gen.txt` righe 49 e 61, con LUT; solo il nostro
   compilatore, la lettura del Verilog non è contata). Il motore nella FPGA resta sempre lo stesso, quindi l'obiettivo è ricompilare in minuti, non in ore di sintesi
   (OBIETTIVO sul SoC grande: misurato solo su Rocket a 1 core; lr10 e Rocket a 64 core non ancora compilati).
3. *Lo esegue sulle FPGA F2.* Fino a 8 FPGA AMD VU47P in una f2.48xlarge (RIPORTATO, pagina AWS F2). Obiettivo: lo
   stesso stato di Verilator a ogni ciclo, come oggi nel nostro interprete sui bit confrontabili (MISURATO in fase 1,
   limiti in "A che punto siamo"; OBIETTIVO per la FPGA: fase 3-4).

**Il tuo design non esce dal tuo conto.** Fenvix è pensato per il Marketplace di AWS e per girare nel tuo conto
(OBIETTIVO: forma di vendita raccomandata in `COME-VENDERE.md` sez. 6, non ancora decisa). Le regole del Marketplace
vietano al venditore di accedere alle istanze del cliente (RIPORTATO, regole AMI). Compilatore e simulazione non
chiameranno server nostri (OBIETTIVO: requisito del progetto, `COME-VENDERE.md` sez. 6-bis). Il motore nella FPGA è
un'immagine AFI, che AWS descrive come cifrata (RIPORTATO, guida AFI F2). Il costo arriverebbe nella bolletta AWS (OBIETTIVO, con il Marketplace). Serve una
quota F2 nel tuo conto, da chiedere ad AWS: 192 vCPU per 8 FPGA; parte da 0 e la risposta può essere lenta o più
bassa (RIPORTATO, `FASE0-crediti-quota.md`).

**A che punto siamo** (registro delle fasi, aggiornato a mano):
- Fase 1, chiusa il 15/12/2026: PicoRV32, Rocket piccolo, Rocket grande a 1 e a 64 core convertiti ed eseguiti dal
  nostro interprete con lo stesso stato di Verilator a ogni ciclo (MISURATO). Limiti: il confronto stretto copre una
  parte dei bit (dal 2% al 94% secondo il chip), il resto dipende da valori non inizializzati; Rocket a 64 core per
  300 cicli e senza programma.
- Fase 2, in corso: compilatore e modello software del motore. Primo numero di velocità stimata.
- Fase 3: il core del motore su 1 FPGA, frequenza misurata.
- Fase 4: 8 FPGA e SoC grande, **il numero vero contro Verilator**. Questa pagina diventa pubblica solo dopo.
- Fasi 5-6: testbench veri e prodotto da provare.

**Confronto** (tabella; i numeri di velocità sono su design diversi e non sono confrontabili tra loro, lo dice una
nota sotto la tabella):
| | Verilator | Emulatori commerciali | FireSim/FireAxe su FPGA | GEM su GPU | Fenvix (obiettivo) |
|---|---|---|---|---|---|
| Velocità | 9,27 kHz su lr10, multithread (RIPORTATO) | circa 800 kHz, stima degli autori di Lotus sui loro design (RIPORTATO) | 1 MHz su F1, SoC da 24 core su 5 FPGA (RIPORTATO) | fino a 5-40× i migliori simulatori su CPU, sui loro design (DICHIARATO) | ≥ 3× il miglior Verilator multithread, ≥ 27,8 kHz su lr10 (OBIETTIVO, condizione del clock nella nota della figura) |
| Dopo una modifica al chip | ricompila su CPU | ricompila per l'emulatore | ore di sintesi FPGA (RIPORTATO) | ricompila per la GPU | ricompila un programma: 98-129 s su Rocket a 1 core (MISURATO, modello software); minuti sul SoC grande (OBIETTIVO) |
| Dove gira | tue macchine | sala del venditore o tua | AWS o FPGA tue | GPU tue o in cloud | il tuo conto AWS (OBIETTIVO) |
| Come si paga | gratis | contratto, prezzi non pubblici | gratis + ore AWS | gratis (Apache-2.0) | da decidere |

**Prezzo:** sul Marketplace AWS, con offerta privata (raccomandato, da decidere); prima un pilot a prezzo fisso. [MODELLO DI PREZZO E CIFRA DA DECIDERE] (nota interna, non va sulla pagina: il Marketplace fattura ore o unità misurate, la "percentuale del risparmio" di `CLAUDE.md` non è un suo modello, `COME-VENDERE.md` sez. 6)

**Chiusura (senza modulo):** Fenvix non è ancora disponibile. Non raccogliamo contatti finché il numero della fase 4
non è misurato.

## 3. Numeri usati e loro etichette

| Numero | Etichetta | Fonte |
|---|---|---|
| 9,27 kHz miglior Verilator multithread su lr10 | RIPORTATO | Parendi, arXiv 2403.04714 (ASPLOS 2025), riportato in `PIANO.md` riga 43 |
| 20,6× un core con 28 thread su lr10 | RIPORTATO | Parendi, riportato in `PIANO.md` riga 33 |
| 27,8 kHz = 3 × 9,27 | OBIETTIVO (calcolo) | `PIANO.md` riga 44 |
| (47 kHz: tolto dalla pagina, vedi la nota sulla figura) | - | - |
| 98 s Rocket piccolo, 129 s Rocket grande (tutti i k fino a 256, con LUT) | MISURATO (modello software) | `lab/rtl-fpga/fase2/risultati/m-gen.txt` righe 49 e 61 |
| GEM fino a 5-40× i simulatori su CPU | DICHIARATO | [README di GEM](https://github.com/NVlabs/GEM), `PIANO.md` riga 143 |
| AFI cifrata | RIPORTATO | guida AFI F2, `COME-VENDERE.md` sez. 3.1 |
| Quota F2 da chiedere | RIPORTATO | `FASE0-crediti-quota.md` |
| 8 FPGA VU47P in f2.48xlarge | RIPORTATO | pagina AWS F2; `docs/memos/rtl-fpga-verifica-14-12.md` riga 85 |
| Regola "seller must not have access to instances" | RIPORTATO | `vendita/COME-VENDERE.md` sez. 3.4 |
| Fase 1: chip e quota stretta 2%-94% | MISURATO | `fase1/RISULTATI-fase1.md` tabella (2,24%-93,70%) |
| FireAxe 1 MHz su F1 | RIPORTATO | `CONCORRENTI-16-12.md` |
| Emulatore circa 800 kHz | RIPORTATO (stima degli autori di Lotus) | `CONCORRENTI-16-12.md`, Lotus tab. IV |

## 4. Scelte da rivedere (deciso da Claude, da rivedere)

- **Lotus non è nella tabella del confronto.** Fa 39,4× Verilator con lo stesso metodo, ma su un sistema proprio da
  circa 86.000 $ con fibre tra le FPGA, non su AWS (RIPORTATO, `CONCORRENTI-16-12.md`). In una pagina per i clienti lo
  lascerei fuori finché non abbiamo il numero di fase 4; nella bozza lo segnalo in una nota a margine.
- **Niente pulsante di contatto.** Al suo posto la frase di chiusura. Quando la pagina diventa pubblica, si aggiunge.
- **Niente costi, durate o soglie interne** delle fasi: sono informazioni per noi, non per il cliente.
