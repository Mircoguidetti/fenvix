# Studio del concorrente SilverLining EDA / VeriFire (17/12/2026)

Richiesta di Mirco (17/12, 9:52): "sì" allo studio a fondo di SilverLining, dopo la domanda "questi possono essere
concorrenti?". Solo ricerca, 0 €. Fonti lette il 17/12/2026. Etichette: MISURATO (l'ho misurato io), DICHIARATO (lo dice
il venditore), RIPORTATO (lo dice una fonte terza), STIMATO (ragionamento mio). I conti sono in
`calcoli/conti_verifire.py`, rifatti a parte in `calcoli/conti_verifire.awk` (stessi risultati, controllato). I conti
sono divisioni semplici: l'awk ricontrolla solo la trascrizione dei numeri, non è un metodo diverso. Controlli
fatti dal revisore gstack al giro 3: costo della sintesi da un altro programma con gli stessi prezzi (`costi_v4.py`
del piano v4: 72,51 € / 5 sintesi = 14,50 € a 16 h, × 11/16 = 9,97 €); conto inverso 27.800 Hz × 4.496,40 ≈ 125
milioni; Aldec con la stessa formula (controlla solo la trascrizione): tornano tutti.

**Cosa ha verificato / cosa NON ha verificato.** Verificato: tutto quello che dicono le pagine pubbliche citate (sito
di SilverLining, due blog AWS, GitHub, banche dati aziendali, FireSim, Siemens, Aldec), letto il 17/12/2026; i conti
rifatti con un secondo programma (stessi 10 risultati). NON verificato (dati che non esistono in pubblico): prezzo di VeriFire, velocità su un chip vero misurata
da terzi, dipendenti e clienti veri di SilverLining, se divide un chip su più FPGA (dettagli in sezione 7).

**Cosa vendiamo e a chi (riga di riferimento):** un servizio a ore che fa girare la simulazione RTL di un chip molto
più veloce di Verilator, dentro la CI, per startup di chip che usano Verilator e non comprano emulatori.

## 1. Risposta breve

**Sì, è un concorrente, ma meno pericoloso di come sembrava.** Vende la stessa promessa (chip più veloci da verificare,
su FPGA AWS, a servizio), però:

1. **Il metodo è diverso dal nostro.** VeriFire mette il chip del cliente direttamente sulla FPGA (sintesi a ogni
   modifica) e accanto ci mette un piccolo processore RISC-V che fa da banco di prova, con i test riscritti in C/C++.
   È il metodo di FireSim e della prototipazione su FPGA, non il nostro (chip compilato in un programma per un motore
   fisso).
2. **È un'azienda piccolissima e senza segni pubblici di clienti.** 1 dipendente secondo due banche dati (RIPORTATO),
   nessun cliente nominato, sito con testo segnaposto, nessun prezzo pubblico.
3. **Sulla velocità pura, se il chip entra nella FPGA, il loro metodo vince di molto.** Il nostro vantaggio non è la
   velocità ma niente sintesi a ogni modifica, test che restano quelli del cliente (da dimostrare) e, contro VeriFire,
   chip più grandi di una FPGA. Contro FireSim questo vale solo su AWS e solo oggi: FireAxe divide già un chip su più
   FPGA, ma su FPGA proprie (1,6 MHz) o sulle vecchie F1 (1 MHz), non sulle F2 (sezione 5).

Da CEO non sono d'accordo con una parte della risposta data prima nella chat: VeriFire è concorrente diretto sulla
**promessa e sul canale**, non sul **metodo**. Il più pericoloso resta quello già scritto nel piano (`../PIANO.md` punto 4):
GEM/Jacquard su GPU (gratis, 5-40× DICHIARATI, nessuna sintesi FPGA); come tecnica su FPGA, FireSim, che da giugno
2026 gira sulle F2 ed è gratis (sezione 5), e Lotus (già in `../CONCORRENTI-16-12.md`). Questo studio non ha dati nuovi
su GEM e non cambia quel giudizio.

## 2. Chi è SilverLining EDA

| Dato | Valore | Etichetta e fonte |
| --- | --- | --- |
| Fondatore e CEO | Irfan Waheed: 18 anni nei semiconduttori (verifica, emulazione su FPGA, validazione, secondo la bio AWS), 7 anni RISC-V; prima Apple, Samsung, AMD (Sessionize) | DICHIARATO, [bio autore AWS](https://aws.amazon.com/blogs/hpc/author/irfansilverliningeda/), [Sessionize](https://sessionize.com/irfan-waheed/) |
| Sede e anno | Pflugerville (Texas), fondata nel 2024 | RIPORTATO, [RocketReach](https://rocketreach.co/silverlining-eda-profile_b6f479e2c6ab4b1b), [AeroLeads](https://aeroleads.com/c/silverlining-eda) |
| Dipendenti | 1 (due banche dati, stessa cifra); negli articoli AWS compaiono anche Babar Sohail (applicazioni) e Wajahat Riaz (verifica) | RIPORTATO; il numero vero non si può verificare |
| Finanziamenti | nessuno trovato (ricerca su CB Insights e notizie: niente) | STIMATO: assenza di prove, non prova di assenza |
| Lancio di VeriFire | agosto 2024, su F1 | DICHIARATO, [blog AWS 20/05/2025](https://aws.amazon.com/blogs/hpc/how-to-migrate-a-verifire-emulator-design-from-f1-to-to-f2-instances) |
| Sito | [silverliningeda.cloud](https://silverliningeda.cloud/): frasi generiche, pagina "News" vuota, sezione podcast con titoli segnaposto ("Your podcast title here"); la pagina VeriFire parla ancora solo di F1 | MISURATO (letto il 17/12/2026) |
| GitHub | [SilverLining-EDA](https://github.com/SilverLining-EDA): 9 repository, tutti copie (fork) di progetti aperti: aws-fpga, cva6, opensbi, linux (aggiornati 14-15/10/2026), EmuLiteX, librelane, riscv-arch-test, llama.cpp, busybox; 0 membri pubblici | MISURATO (letto il 17/12/2026) |
| Fiere | non compare nelle liste di startup EDA alla DAC 2025 né nelle novità DAC 2026 | MISURATO su [SemiEngineering DAC 2025](https://semiengineering.com/eda-startups-at-dac-2025/) e [SemiWiki DAC 2026](https://semiwiki.com/eda/370115-whats-new-at-the-2026-dac-exhibits/) |

STIMATO: i fork di ottobre 2026 (CVA6, OpenSBI, Linux, aws-fpga) fanno pensare che stiano portando un processore
RISC-V che avvia Linux sulle F2. È un'inferenza dai nomi, non l'ho verificato aprendo il codice.

## 3. Cosa fa VeriFire, esattamente

Due pezzi (DICHIARATO, [blog AWS 06/11/2024](https://aws.amazon.com/blogs/industries/awsec2fiandverifire)):

- **VeriFire Engine:** un processore RISC-V sintetizzabile che si mette sulla FPGA **insieme al chip del cliente** e si
  collega con AXI o un'interfaccia su misura. Fa da driver, monitor e scoreboard (modo attivo) o solo monitor e
  scoreboard (modo passivo). **I test si scrivono in C o C++** per questo processore.
- **FireBolt:** programmi sull'host basati su GDB: compilano i test, li caricano, leggono pass/fail e log, permettono
  breakpoint e passo-passo sul banco di prova (comandi `firebolt build`, `firebolt debug`, OpenOCD, GDB in tmux).

Il blog dice anche che l'ambiente di simulazione sotto VeriFire è costruito su Verilator (DICHIARATO): i test falliti si
rigiocano lì, alla velocità di Verilator (lo stesso blog: 125 milioni di cicli = 125.000 s, circa 1,5 giorni, DICHIARATO;
cioè circa 1 kHz, conto).

Quindi, STIMATO dalla descrizione: è **prototipazione su FPGA con un banco di prova su processore**, non un emulatore
alla Palladium/Veloce; la simulazione con Verilator serve solo a rigiocare i test falliti. L'esempio pubblico è un'unità di somma in virgola mobile, un circuito
piccolo. Nessuna fonte parla di SoC grandi, di divisione su più FPGA, di SystemVerilog/UVM o di DPI.

### Velocità

| Numero | Etichetta e fonte | Commento |
| --- | --- | --- |
| "up to 125 MHz" sulla FPGA | DICHIARATO, blog AWS 2024 e [pagina VeriFire](https://silverliningeda.cloud/verifire) | l'esempio del blog è una FPU aperta provata con la somma; lì il blog dice che il VeriFire Engine calcola i valori di riferimento "running at 125 MHz"; la frequenza della FPU stessa non è data; un SoC grande sulla stessa FPGA andrebbe più piano (STIMATO) |
| "up to 1 million times" contro una simulazione tradizionale a 125 Hz | DICHIARATO, blog AWS 2024 | 125 MHz / 125 Hz = 1.000.000 (conto) |
| "VeriFire and Verilator-based environments" su F1: 300 Hz - 1 kHz | DICHIARATO, blog AWS 2024 | design non detto; la frase non chiarisce se si riferisce all'ambiente Verilator o a entrambi; letto qui come Verilator (STIMATO), coerente con il conto del blog stesso (125.000 s per 125 milioni di cicli = 1 kHz) |
| "typically 10x simulation speed up" | DICHIARATO, blog AWS 2025 | contraddice il milione; probabilmente conta tutto il flusso (sintesi, caricamento, test) e non solo i cicli (STIMATO) |
| Costruzione dell'immagine FPGA: 2,5 h su F1, 30 min su F2 ("80%" solo nei metadati della pagina, non nel titolo né nel testo) | DICHIARATO, blog AWS 2025 | (150-30)/150 = 80%, il conto torna; design non detto, quasi certamente il sommatore piccolo (STIMATO) |

Nessun numero MISURATO da terzi esiste: non ho trovato articoli, recensioni o prove indipendenti.

### Prezzo e modo di vendita

- **Prezzo: non pubblico.** Nessuna cifra nel sito né nei due blog AWS (MISURATO: lette tutte e quattro le pagine).
- **Canale:** "Verification-as-a-Service", tutto su AWS, venduto tramite AWS Partner Network; scala con AWS Batch a
  "1000's of jobs" (DICHIARATO, blog 2025).
- **AWS Marketplace: nessuna scheda trovata** (ricerca sul Marketplace: escono solo prodotti di un'altra azienda,
  "SilverLining.Cloud", che non c'entra). Assenza nella ricerca, non prova di assenza.
- Il cliente paga anche le ore di F2 ad AWS (STIMATO: il flusso del blog gira nell'account del cliente con l'AMI FPGA).
  Riferimento: f2.6xlarge 1,98 $/h (1 FPGA), f2.48xlarge 15,84 $/h (8 FPGA), RIPORTATO da `../PIANO-v3.md` (tabella dei prezzi;
  listino AWS versione dell'11/12/2026, letto il 14/12).

### Clienti

**Nessun cliente nominato** in nessuna fonte (MISURATO sulle pagine lette). Il comunicato AWS sulle F2 cita altri
clienti (NeuroBlade su F2, AstraZeneca su F1) ma nessuno per l'emulazione di chip
([AWS, F2](https://aws.amazon.com/blogs/aws/now-available-second-generation-fpga-powered-amazon-ec2-instances-f2)).

## 4. Cosa gli manca rispetto al nostro piano

| Punto | VeriFire | Noi (piano) | Chi è avanti |
| --- | --- | --- | --- |
| Velocità se il chip entra in 1 FPGA | fino a 125 MHz su un circuito piccolo (DICHIARATO); per lo stesso metodo su un SoC Rocket, FireSim dichiara circa 150 MHz su 1 FPGA ([FireSim Basics 1.3.1](https://github.com/firesim/firesim/blob/1.3.1/docs/FireSim-Basics.rst), DICHIARATO, documentazione vecchia) | traguardo 27,8 kHz su lr10 con 8 FPGA (obiettivo del piano, `../fase2/NUMERI.md`; il vecchio tetto di 47 kHz di `../HANDOFF.md` è già giudicato ottimista in `../PIANO.md`) | **loro**, di molto: 125 MHz / 27,8 kHz = circa 4.500 volte. Attenzione: design diversi (sommatore contro SoC grande), è solo l'ordine di grandezza |
| Tempo da modifica del chip a test | sintesi e piazzamento a ogni modifica: 30 min sul loro esempio, ore su un SoC grande (STIMATO dal metodo) | compilazione in un programma, niente sintesi (Parendi: 26 s - 40 min, RIPORTATO in `../../memos/rtl-fpga-verifica-14-12.md`) | **noi**, da dimostrare in fase 2-3 |
| Chip più grande di 1 FPGA | nessuna fonte dice che lo fanno; una VU47P ha 2,85 milioni di celle logiche (DICHIARATO, AWS) | piano a 8 FPGA (fase 4) | **noi** contro VeriFire, sulla carta. Contro FireSim/FireAxe: su FPGA proprie no (1,6 MHz, DICHIARATO dagli autori); su AWS oggi sì, perché FireAxe c'è solo su F1 (1 MHz), che un utente riferisce chiusa ai nuovi clienti dal 2025 ([forum FireSim](https://groups.google.com/g/firesim/c/D6WDOyRFPpQ), RIPORTATO), e non è nelle release per F2. I due numeri valgono staccando un core su un'altra FPGA, non per una divisione qualsiasi. Il nostro punto aperto più grande è proprio la comunicazione tra 8 FPGA |
| Test del cliente | da riscrivere in C/C++ per il loro processore | piano: Verilog del cliente; limite noto: niente DPI (Parendi) | pari: entrambi chiedono qualcosa al cliente; noi meno se riusciamo a tenere i testbench Verilog |
| Visibilità per il debug | "100 percent visibility" rigiocando i test falliti in simulazione; breakpoint sul banco di prova (DICHIARATO) | forme d'onda attorno all'errore (idea in `../debug-e-luce/`) | non decidibile: non so come mostrino la visibilità |
| Molti test in parallelo | AWS Batch, "1000's of jobs" (DICHIARATO); la CI non è nominata | servizio dentro la CI (piano) | **loro** sui lavori in parallelo, che esistono già; sulla CI nessuno dei due ha prove |
| Prodotto esiste | sì, dal 2024 (DICHIARATO) | no, siamo in fase 2 | **loro** |
| Prezzo | non pubblico | a ore | non confrontabile |

**Lettura da CEO (STIMATO):**

- VeriFire non risolve il problema che risolviamo noi: chi cambia l'RTL più volte al giorno nella CI paga la sintesi
  ogni volta. È lo stesso punto debole di FireSim e degli emulatori, già scritto nel piano.
- Il fatto che un'azienda di 1-3 persone venda da agosto 2024 (su F2 da maggio 2025) senza clienti pubblici **non dice** che la domanda non
  c'è: dice solo che non ci sono segnali pubblici. Non lo uso né a favore né contro l'idea.
- Il rischio vero è un altro: se VeriFire (o FireSim) aggiunge la divisione su più FPGA e la compilazione veloce, si
  avvicina a noi. Oggi nessuna fonte lo mostra.

## 5. Gli altri tre della lista di Mirco

| Nome | Cosa fa | Numeri | Cloud e prezzo | Rispetto a noi |
| --- | --- | --- | --- | --- |
| **FireSim** (UC Berkeley) | chip messo sulla FPGA con modelli attorno (memoria, rete), open source | 1 MHz su AWS F1 diviso su più FPGA con FireAxe (DICHIARATO dagli autori, già in `../CONCORRENTI-16-12.md`) | gratis; **gira sulle F2 dalla versione 1.21.0 (22/06/2026)**, solo simulazioni su una macchina; la 1.22.0 (15/10/2026) aggiunge i trasferimenti veloci FPGA→host, che il PR 1894 chiama "experimental"; FireAxe sulle F2 non compare in nessuna delle due (RIPORTATO: [annuncio 1.21.0](https://groups.google.com/g/firesim/c/7iS2a-VTZuo), [release](https://github.com/firesim/firesim/releases), [PR 1894](https://github.com/firesim/firesim/pull/1894)) | stesso metodo di VeriFire, gratis e più maturo: per un cliente esperto è l'alternativa "fai da te" più forte; stesse ore di sintesi a ogni modifica |
| **Siemens Veloce** | emulatore grande (Strato CS), prototipazione (Primo CS, proFPGA CS) | da 40 milioni a "40+ miliardi" di porte; "fino a 5×" Strato (DICHIARATO, [comunicato 20/02/2024](https://news.siemens.com/pl-pl/siemens-veloce-cs/)); nessun MHz pubblico | "Veloce Cloud Capacity": abbonamento con livello base e di picco, per chi è già cliente Veloce; prezzo non pubblico; cloud non nominato (DICHIARATO, [blog Siemens 12/01/2026](https://blogs.sw.siemens.com/hardware-assisted-verification/2026/01/12/veloce-cloud-capacity/)) | compete dall'alto: vende a chi ha già Veloce, non a startup che usano Verilator |
| **Aldec HES-DVM** | software che divide il chip su più FPGA per la prototipazione | "Cloud Edition" su AWS Marketplace dal 02/06/2021: fino a 4 FPGA, **2.359,50 $ al mese** (DICHIARATO, [comunicato Aldec](https://www.aldec.com/en/company/news/2021-06-02)) = circa 3,23 $/h su 730 h (conto) | AMI per compilare e dividere; le schede FPGA sono del cliente (Aldec, di terzi o fatte in casa, DICHIARATO dal comunicato, che non nomina F1); che stiano in ufficio è STIMATO | indiretto: prototipazione con sintesi; l'unico dei quattro con un **prezzo pubblico** |

Trovati per caso nella ricerca, solo nominati (non studiati, nessuna ricerca nuova): **Oboe** ("RTL to prototype in
just minutes", emulatore FPGA "semplice ed economico" che si collega alla CI, DICHIARATO da Oboe, letto su
SemiEngineering DAC 2025 e SemiWiki DAC 2026) e **Correva** (prototipazione da 1 a 128 FPGA, DICHIARATO, letto su
SemiWiki). Oboe dichiara proprio la
nostra promessa "dentro la CI": se Mirco vuole, è il prossimo da studiare.

## 6. Cosa cambia per il piano

Niente fasi spostate e nessun costo deciso qui (STIMATO). Due cose da tenere:

1. Nel messaggio di vendita della fase 6, il confronto non è "più veloce" (non lo siamo, se il chip entra nella
   FPGA). Contro VeriFire è "**niente sintesi a ogni modifica e chip più grandi di una FPGA**"; contro FireSim è solo
   "**niente sintesi a ogni modifica**" (più "chip più grandi" solo su AWS e finché FireAxe non arriva sulle F2). Va dimostrato con un
   numero: tempo da modifica dell'RTL a test finito, noi contro sintesi su F2. Prima, a 0 €, si raccolgono i tempi di
   costruzione già pubblicati (FireSim, VeriFire 30 min sul suo esempio). Misurarlo noi costa almeno una sintesi in
   più su m7i.4xlarge in fase 3 (il piano v4 stima 6-16 h per una sintesi del nostro motore sulla VU47P; quella di un
   chip del cliente non è stimata): circa 9,97 € a 11 h, 14,50 € a 16 h con IVA (STIMATO, `calcoli/`), spesa possibile
   solo dopo il sì di Mirco.
   **Condizione:** Oboe dichiara "RTL to prototype in just minutes". Se fosse vero su chip grandi, toccherebbe proprio
   il vantaggio "niente sintesi a ogni modifica": va controllato prima di usare questa frase nella vendita.
2. Da tenere d'occhio, a 0 €: le release di FireSim (divisione su più FPGA sulle F2) e il sito di SilverLining.

## 7. Cosa non ho potuto verificare

- Prezzi di VeriFire e di Veloce Cloud: non pubblici.
- Velocità di VeriFire su un chip vero: nessuna misura di terzi.
- Numero vero di dipendenti e clienti di SilverLining.
- Se VeriFire divide un chip su più FPGA: nessuna fonte lo dice, in nessun senso.
- Se Aldec Cloud Edition 2021 esiste ancora allo stesso prezzo (comunicato di 5 anni fa).
- Se Oboe passa davvero da RTL a prototipo "in minuti" e su che taglia di chip: solo nominato, non studiato.

## 8. Revisione (gstack e revisore esterno)

gstack 1.112.1.0 (commit `2f35fe3`, installato non modificato in `~/.claude/skills/gstack`; il registro della fase 2
usava 1.111.7.0, che non è più scaricabile per commit).

| Giro | Skill gstack | Rilievi gstack | Revisore esterno (nuova istanza di Claude, solo file e domanda) |
| --- | --- | --- | --- |
| 1 | `plan-ceo-review` HOLD SCOPE, avvio 09:58 UTC (`gstack/01-plan-ceo-review.md`) | 0 CRITICO, 2 ALTO (FireAxe divide già su più FPGA; Oboe "in minuti"), 5 MEDIO, 4 BASSO: corretti, 3 solo in parte (visti al giro 2) | PULITO: 0 CRITICO, 0 ALTO, 0 MEDIO, 3 BASSO (etichetta prezzo F2; "su F2 da due anni"; awk non indipendente): corretti |
| 2 | `plan-ceo-review` HOLD SCOPE, avvio 10:08 UTC (`gstack/02-plan-ceo-review-giro2.md`) | 0 CRITICO, 1 ALTO (sez. 6 usava ancora "chip più grandi" contro FireSim), 1 MEDIO (FireAxe non è su AWS oggi), 5 BASSO: corretti | PULITO: 0 CRITICO, 0 ALTO, 1 MEDIO (stesso punto FireAxe), 4 BASSO (etichette DICHIARATO, fonte prezzi F2, "80%", bio, Aldec): corretti |
| 3 | `plan-ceo-review` HOLD SCOPE, avvio 10:15 UTC (`gstack/03-plan-ceo-review-giro3.md`) | **PULITO**: 0 CRITICO, 0 ALTO, 0 MEDIO, 5 BASSO ("80%", data del listino, data FireSim, secondo modo dei conti, rapporti del revisore non salvati): corretti | **PULITO**: 0 CRITICO, 0 ALTO, 0 MEDIO, 5 BASSO (frase 300 Hz-1 kHz, FPU, commento del .py, elenco GitHub, nome Mirco/Mirko: tenuto "Mirco", come nelle istruzioni del progetto): corretti |
| 4 | `plan-ceo-review` HOLD SCOPE, avvio 10:21 UTC (`gstack/04-plan-ceo-review-giro4.md`) | **PULITO**: 0 CRITICO, 0 ALTO, 0 MEDIO, 4 BASSO (commento "80%" nel .py, frase sui 125 MHz, Verilator sotto VeriFire, "secondo modo" dei conti): corretti | **PULITO**: 0 CRITICO, 0 ALTO, 0 MEDIO, 4 BASSO (125 MHz nell'esempio FPU, NeuroBlade su F2, schede Aldec "in ufficio" STIMATO, etichetta Aldec nel .py): corretti |
| 5 | `plan-ceo-review` HOLD SCOPE, avvio 10:28 UTC (`gstack/05-plan-ceo-review-giro5.md`), sulle correzioni del giro 4 | **PULITO**: 0 CRITICO, 0 ALTO, 0 MEDIO, 3 BASSO (tabella spezzata, "non un simulatore", etichette): corretti | **PULITO**: 0 CRITICO, 0 ALTO, 0 MEDIO, 2 BASSO (tabella spezzata, etichetta DICHIARATO): corretti |

I verdetti del revisore esterno di ogni giro sono salvati in `gstack/revisore-esterno.md`. Le ultime correzioni del
giro 5 sono solo di forma (tabella, etichette, una frase) e non sono state rilette da un sesto giro: CLAUDE.md fissa
il limite a 5 giri, e l'ultimo è pulito per entrambi.
