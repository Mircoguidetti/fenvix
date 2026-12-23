# Banco dei registri della corsia a gruppo: celle, prove e frequenza (19/12/2026)

Richiesta: Mirco, 19/12 13:47 UTC ("Si"): sintesi gratuita del banco a gruppo (8 porte di scrittura, circa 16 di
lettura, 365-1.931 registri), controllo della piena frequenza, piano B con due gruppi da 4 (così nella richiesta e in `PIANO.md`; dopo Vivado,
in questo documento, piano B = Lf 4 e piano C = due gruppi da 4, §5; "piano B 1/B 2" resta il nome dei passi del
compilatore). Piano approvato: `PIANO.md`
versione 7 (4.096 registri, scelta di Mirco del 19/12 16:14 UTC). Corsa di Vivado su AWS: sì di Mirco del 19/12 18:40
UTC (circa 1,4 €, al più 1,8 €), fatta il 21/12: costo STIMATO 1,08 € (macchina accesa circa 68 minuti: accesa alle 09:02:34 dalla console, terminata da
`raccogli.sh` prima delle 10:10:53, ora del messaggio di Mirco, perché `sulla_macchina.sh` r. 54 la lascia accesa fino
al tetto; limite basso 0,50 € se si fosse spenta alla fine dello script, 31,55 minuti; `vivado/costo_aws.py`; la cifra vera è nella
bolletta di Mirco). Il resto del lavoro: 0 €. Codice in `lab/rtl-fpga/corsia-calendario/registri/`, documenti
qui; il motore, il compilatore, l'interprete e i file delle fasi non sono cambiati: si usano da fuori. **Nota del 23/12/2026:** i numeri con la corsia segnati in `riporti-corsia/RISULTATI.md` §2 vengono da calendari che spezzano riporti o che non sono stati contati; quelli validi della forma scelta sono in `riporti-corsia/RIMISURA.md` (cartella `../../riporti-corsia/`).

**Cosa vendiamo e a chi** (`PIANO-v4.md`): ore di simulazione RTL più veloci di Verilator, dentro la CI, a startup di
chip che usano Verilator. Qui non ci sono numeri di mercato.

Etichette: MISURATO (oggi, da noi), STIMATO (calcolo o modello nostro), RIPORTATO (fonte terza o altro file del repo),
DICHIARATO (venditore).

## Cosa ha verificato / cosa NON ha verificato

- **MISURATO:** porte di lettura e scrittura e registri per banco della corsia (passo 1) su PicoRV32 k 16, Rocket
  piccolo k 64, Rocket grande k 128, Rocket a 6 core k 256 (corsa corta e lunga), Rocket a 64 core (FPGA 0-5 di 8); VCPL del calendario con i vincoli
  dei banchi (passo 4) su PicoRV32, Rocket piccolo, Rocket grande, Rocket a 6 core (corsa corta e lunga) e Rocket a 64 core (FPGA 0-5 di 8), anche con 2 copie e
  con due gruppi da 4; il Verilog della corsia (`corsia.v`) contro un modello della ISA in Verilator (5 forme, 20
  programmi a caso ciascuna, ogni scrittura e ogni `SEND` con il suo ciclo) e con 9 guasti messi apposta (tutti trovati, anche quelli
  di soli tempi); il calendario vero rigiocato in Verilator su PicoRV32 (Lf 2) e Rocket piccolo (Lf 2 e Lf 4), 0
  differenze, e con il riuso dei registri anticipato oltre il margine la prova lo trova; le celle di Yosys 0.72 per 5
  forme.
- **STIMATO:** il costo in core normali per FPGA (formula di N4); i due incroci fra la corsia e i core normali (non
  nel Verilog); le 8 memorie di programma (8 URAM); il VCPL del Rocket a 64 core con i vincoli, 2.243 (FPGA più
  lenta; FPGA 6 e 7 non misurate, §3); che due gruppi da 4 insieme reggano i 250 MHz (Vivado ha misurato un gruppo
  solo, §5); la frequenza massima e il tempo per Vcycle dai WNS (§5).
- **MISURATO con Vivado** (AWS, 21/12, 4 corse, `registri/vivado/risultati/riassunto-aws-20261221.txt`, flusso predefinito di Vivado): WNS e WHS
  della corsia da sola (con l'involucro che registra ingressi e uscite) a 4,0 e 3,2 ns; la frequenza massima da quei
  WNS è STIMATA (1000/(periodo − WNS)).
- **NON verificato:** la frequenza della corsia insieme agli incroci e ai core normali nella stessa FPGA (Vivado ha
  avuto la corsia da sola); il Verilog usato su AWS è quello del commit 7b43e49f (sha256 `af78c049116acfdc` nel
  riassunto), che differisce da quello di oggi solo nei commenti (`git diff 7b43e49f HEAD -- corsia.v`); la codifica vera delle istruzioni dei core veloci (§5); porte del Rocket a 64 core sulle FPGA 6 e 7 (6 su 8
  misurate, §2) e del suo calendario vincolato (6 su 8, §3), e i due gruppi da 4 sul Rocket a 64 core.

## 1. Risposta breve

- **Il vincolo dei banchi costa poco nel calendario** (MISURATO): VCPL 160 contro 155 senza vincoli sul PicoRV32
  (+3%), 666 contro 668 sul Rocket piccolo (uguale), 747 contro 737 sul Rocket grande (+1%), 1.831 contro 1.787 sul
  Rocket a 6 core (+2%; corsa corta 1.902 contro 1.885, +1%). Contro il compilatore di oggi: 4,11×, 2,49×, 2,18×, 2,12× (senza vincolo 4,25×, 2,48×,
  2,21×, 2,18×).
- **Il Verilog fa quello che il calendario chiede** (MISURATO): rigiocati in Verilator i calendari veri, 0 differenze
  su ogni lettura, ogni scrittura e ogni `SEND` con il suo ciclo (PicoRV32: 2.774 letture e 1.232 uscite; Rocket piccolo Lf 2: 9.627
  e 4.859; Rocket piccolo Lf 4: 10.219 e 5.129).
- **Celle** (MISURATO, Yosys): la forma a 8 posti, 4 copie, Lf 2 (scelta prima della frequenza; dopo Vivado la forma
  scelta è la stessa con Lf 4, 26.716 LUT, e 53.384 con gli incroci, STIMATO, §4-§5) è 28.729 LUT (di cui 6.272 per 784 RAM di
  LUT), 1.504 FF, 8 DSP, 0 BRAM. Con gli incroci (STIMATO) 55.397 LUT, il 4% dei LUT della VU47P.
- **Costo in core normali** (STIMATO, formula di N4): **0 core**. I core normali oggi sono legati dai BRAM (420/504
  per FPGA) e la corsia non ne usa; LUT, LUTRAM e URAM restano sopra quel tetto anche con gli incroci per 256 core.
- **Frequenza (MISURATO, Vivado 2025.2 su AWS, 21/12): la forma a 8 posti con Lf 2 NON regge i 250 MHz**: WNS
  −0,229 ns a 4,0 ns, cioè circa 236 MHz (STIMATO). **Con Lf 4 regge**: WNS +0,399 ns a 4,0 ns (circa 278 MHz,
  STIMATO). Un gruppo da 4 posti con Lf 2 regge di poco (WNS +0,087 ns). **Soluzione: Lf 4.** Con i vincoli dei banchi
  Lf 4 costa da −2,7% a +4,8% di VCPL (MISURATO: 694 contro 666 sul Rocket piccolo, 783 contro 747 sul Rocket grande,
  1.851 contro 1.902 sul Rocket a 6 core), ma a 250 MHz invece di 236 il tempo per Vcycle è migliore sul Rocket
  a 6 core (+8,6%) e alla pari su Rocket piccolo e grande (+1,5% e +0,9%, dentro l'incertezza: con la
  seconda stima della frequenza di Lf 2, 240,8 MHz, −0,4% e −1,0%) (STIMATO, `registri/vivado/frequenza.py`; 694 e 783 da `lab/rtl-fpga/riporti-corsia/risultati/rimisura/`, con `frequenza.txt`).
  Contro i due gruppi da 4 (un gruppo da 4 regge i 250 MHz, MISURATO; due insieme STIMATO) Lf 4 è alla pari, dentro
  l'incertezza del calendario (circa 4%: 3,9% per Lf 2 e 4,6% per i due gruppi fra corsa corta e lunga del Rocket a
  6 core): +3,9% sul Rocket a 6 core, −0,1% e −0,5% sul Rocket piccolo e
  grande, −0,6% sul Rocket a 6 core con la corsa lunga. Scelgo Lf 4 per un motivo solo: il margine di tempo (0,399 ns
  contro 0,087), che serve quando nella FPGA entrano anche incroci e core normali (deciso da Claude, da rivedere). Contro il compilatore di oggi con
  Lf 4: 2,39×, 2,08×, 2,10×.

## 2. Porte e registri (passo 1, MISURATO)

Calendario finale del piano B 2 senza vincoli, rifatto con le opzioni di `rifai.sh`; il VCPL rifatto è uguale al
`.json` in ogni corsa. File: `risultati/porte-*.json`.

| Corsa | VCPL | Letture max per ciclo (indirizzi diversi) | Arrivi max per ciclo | Core che mandano / ricevono | Archi a distanza Lf | Registri (compilatore, un banco) | Somma dei 16 banchi | Banco più pieno |
|---|---|---|---|---|---|---|---|---|
| PicoRV32 k 16 | 155 | 28 (26) | 8 | 16 / 16 | 660 | 411 | 427 | 34 |
| Rocket piccolo k 64 | 668 | 28 (25) | 8 | 64 / 63 | 2.705 | 998 | 1.047 | 72 |
| Rocket grande k 128 | 737 | 29 (27) | 8 | 119 / 120 | 3.293 | 1.159 | 1.198 | 95 |
| Rocket a 6 core k 256, corsa corta | 1.885 | 29 (26) | 8 | 169 / 173 | 6.702 | 1.771 | 1.924 | 143 |
| Rocket a 6 core k 256, corsa lunga | 1.787 | 28 (25) | 8 | 171 / 177 | 6.939 | 1.886 | 2.096 | 157 |
| Rocket a 64 core k 256, FPGA 0-5 di 8 (per FPGA, dal più basso al più alto) | 1.926-2.242 | 32 (25-32) | 8 | 143-170 / 164-176 | 4.819-5.899 | 1.754-1.920 | 1.943-2.067 | 146-152 |

Le letture sono più delle "circa 16" della richiesta: fino a 32 per ciclo (Rocket a 64 core; 29 sugli altri chip). Il banco più pieno resta sotto il tetto di
256 (157 al massimo) e la somma sotto 4.096 (2.096 al massimo). I registri contati con un banco solo sono uguali a
quelli del compilatore in ogni corsa (secondo conto indipendente).

Rocket a 64 core: la corsa si è fermata dopo 6 FPGA su 8 (ultima scrittura del registro alle 22:09 del 19/12, senza la riga `# fine`: si è fermata anche la shell, quindi uno stop della macchina; me ne sono accorto alle 23:10) (righe nel
registro `risultati/porte.py_r64_f8_k256_Lf2_s2.log`; il `.json` finale non c'è perché la corsa non è finita). Su
quelle 6 FPGA le letture arrivano a 32 per ciclo, cioè il tetto della corsia (8 posti × 4 campi); i registri restano
sotto i tetti (banco più pieno 152 su 256, somma 2.067 su 4.096) e i core che ricevono (176 al massimo) restano sotto i
177 usati nel conto del costo (§5), quindi il costo non cambia. Le FPGA 6 e 7 non sono misurate: la corsa intera dura
circa 1 ora e mezza (11 minuti circa per FPGA, dai tempi del registro) e si ferma quando la macchina riparte; la rifaccio se serve.

## 3. Calendario con i vincoli (passo 4, MISURATO)

`calendario_vincolato.py` (copia del calendario a lista con posto, porta d'arrivo, banchi dei valori fissi, un
indirizzo per banco e campo per ciclo, un arrivo per porta per ciclo, tetto di 256), con `migliora` e `affina` come
nella corsa vera; `verifica_banchi` ricontrolla tutto da capo dal calendario finale (vuota in ogni corsa) e
`prova_verifica_banchi.py` mostra che trova 4 errori messi apposta. File: `risultati/vincolo-*.json`.

| Corsa | Oggi (migliorato) | Senza vincoli | 4 copie | 2 copie | Due gruppi da 4 (piano C) | Banco più pieno (4 copie) | Somma |
|---|---|---|---|---|---|---|---|
| PicoRV32 k 16 | 658 | 155 | **160** | 173 (+50 copie mancanti) | 179 | 44 | 453 |
| Rocket piccolo k 64 | 1.656 | 668 | **666** | – | 693 | 70 | 1.015 |
| Rocket grande k 128 | 1.626 | 737 | **747** | – | 779 | 98 | 1.249 |
| Rocket a 6 core k 256, corsa lunga | 3.889 | 1.787 | **1.831** | – | 1.840 | 156 | 1.968 |
| Rocket a 6 core k 256, corsa corta | 3.889 | 1.885 | **1.902** | – | 1.924 | 143 | 1.961 |
| Rocket a 64 core k 256, FPGA 0-5 di 8 (per FPGA) | 2.549-3.334 | 1.926-2.242 | **1.926-2.243** (da 0 a +3 cicli per FPGA) | – | non misurato | 146-162 | 1.953-2.081 |

Con 2 copie il VCPL sale (173) ed è anche ottimista: 50 letture chiederebbero un'istruzione di copia in più, non messa
in calendario. Due gruppi da 4 costano dallo 0,5% al 12% di VCPL in più della forma a 4 copie con Lf 2; contro Lf 4 a 250 MHz, la
forma scelta dopo la frequenza, sono alla pari (§5). Il Rocket piccolo con il vincolo dà 666 contro 668: il calendario è un'euristica e il
vincolo cambia le scelte.

Tetto dei banchi: il calendario non si è mai fermato (nessun `ErroreTetto`); il banco più pieno è 162 su 256 (Rocket a 64 core, FPGA 3). La
riserva di registri per banco chiesta dal piano non è nel codice (deciso da Claude, da rivedere): con questo margine
non serve; se un chip arriva vicino al tetto, si mette.

Rocket a 64 core (`risultati/vincolo.py_r64_f8_k256_Lf2_s2.log`): anche questa corsa si è fermata a un riavvio della
macchina (ultima scrittura del registro il 20/12 alle 00:15, riavvio alle 00:19) dopo 6 FPGA su 8. Su ogni FPGA misurata il vincolo dei banchi costa da 0 a 3 cicli (FPGA 0-5:
1.988/1.986, 1.973/1.971, 1.926/1.926, 2.243/2.242, 1.973/1.971, 1.961/1.958), `verifica_banchi` è vuota, nessuna
copia manca e il banco più pieno è 162 su 256. Contro il compilatore di oggi migliorato sulla stessa FPGA (`oggi_migliorato`, come per gli altri chip): da 1,30× a
1,49× (FPGA 3: 3.334/2.243 = 1,486, uguale a `guadagno_contro_oggi_migliorato` del registro). Il VCPL del chip
intero è quello della FPGA più lenta: STIMATO 2.243 (FPGA 3), perché senza vincoli le FPGA 6 e 7 stanno fra 1.926 e
1.986 (`../RISULTATO.md`) e il vincolo costa al massimo 3 cicli sulle FPGA misurate; non MISURATO. I due gruppi da 4
non sono misurati (mancano le FPGA 6 e 7: la macchina si è fermata due volte durante le corse). Soluzione se servono: rendere la corsa riprendibile FPGA per FPGA.

## 4. Verilog e celle (passi 2 e 3)

**Contratto di tempo di `corsia.v`:** scrittura nel banco e uscita dei `SEND` alla fine del ciclo t + Lf (il `SEND`
porta il valore con C = 0, ISA §4); un arrivo scritto alla fine del ciclo X si legge da X + 1. Con Lf 2: OR degli
indirizzi, lettura della LUTRAM, scelta del banco e inoltro al ciclo t, ALU a t + 1. Con Lf 4 (piano: uno stadio in
più prima e uno dopo l'ALU): OR e lettura della LUTRAM a t, uscite dei banchi in registro, scelta del banco e inoltro
a t + 1 (l'inoltro di un valore scritto alla fine di t prende il registro delle scritture), ALU a t + 2, due registri
dopo. La prima versione aveva Lf 4 con soli registri di ritardo dopo l'ALU e i `SEND` a t + 1 (rilievo del giro 1):
corretta.

**Prove (MISURATO, `risultati/prove-verilator.txt`):** `corsia.v` contro il modello della ISA in Python
(`prova_corsia.py`), 20 programmi a caso da 200 cicli per forma; ogni scrittura dei posti e ogni `SEND` confrontati
con il loro ciclo: 0 differenze con 8 posti e 4, 2 e 32 copie, con Lf 4, con un gruppo da 4. I programmi usano letture
a distanza esatta Lf, Lf + 1 e oltre, arrivi alle 8 porte letti al primo ciclo utile, costanti nei campi dei registri
nello stesso ciclo di letture dello stesso banco, scritture dell'host. Nove guasti messi apposta in copie di
`corsia.v` sono tutti trovati: senza inoltro (Lf 2 e Lf 4), Lf 4 che legge il banco nel ciclo sbagliato, senza
maschera dei campi, una copia sola, arrivo un ciclo dopo, `SEND` un ciclo dopo (Lf 2 e Lf 4, valori giusti e solo il
ciclo sbagliato), `SEND` con il riporto. Del `SEND` si controllano valore, core di destinazione e ciclo; il registro
di destinazione (`rd`) non esce da `corsia.v`, perché va con l'incrocio delle partenze, che qui non c'è (§5): non è
provato qui (revisione del giro 2).

**Prova da capo a fondo (MISURATO, `risultati/da-capo-*.txt`):** `prova_da_capo.py` prende il calendario vincolato del
piano B 2 di una corsa, assegna i registri per banco con la regola del compilatore e rigioca il programma in
Verilator: valori a caso per tutto quello che non nasce nella corsia, istruzioni con gli stessi campi letti; si
confrontano gli operandi letti da ogni porta, le scritture e i `SEND` con il loro ciclo.

| Corsa | VCPL | Letture | Uscite | Differenze |
|---|---|---|---|---|
| PicoRV32 k 16, Lf 2 | 160 | 2.774 | 1.232 | 0 |
| Rocket piccolo k 64, Lf 2 | 666 | 9.627 | 4.859 | 0 |
| Rocket piccolo k 64, Lf 4 | 694 | 10.219 | 5.129 | 0 |

Con il riuso dei registri anticipato apposta: la regola del compilatore (si riusa quando l'ultima lettura è ≤
all'emissione di chi scrive) lascia Lf − 1 cicli di margine, perché chi scrive scrive Lf cicli dopo l'emissione. Con
Lf 2: 1 ciclo prima nessuna differenza, 2 cicli prima 1.451 letture sbagliate, 3 cicli 1.504, 6 cicli 1.581. Con Lf 4
(Rocket piccolo): 1, 2 e 3 cicli prima nessuna differenza, 4 cicli prima 5.564 letture sbagliate. Quindi la prova vede il riuso sbagliato e la regola è
giusta (e un po' prudente).

**Celle (MISURATO, Yosys 0.72, `synth_xilinx -family xcup`, `risultati/sintesi.txt`):** LUT = LUT1-6 + INV + SRL16E +
8 per ogni RAM64M8 e RAM32M16 (come `conti_a2.sh`).

| Forma | LUT | RAM64M8 | FF | DSP | BRAM |
|---|---|---|---|---|---|
| 8 posti, 4 copie, Lf 2 (scelta prima della frequenza) | 28.729 | 768 | 1.504 | 8 | 0 |
| 8 posti, 2 copie, Lf 2 | 26.135 | 384 | 1.504 | 8 | 0 |
| 8 posti, 32 copie (replica piena), Lf 2 | 91.287 | 6.144 | 1.504 | 8 | 0 |
| 8 posti, 4 copie, Lf 4 (scelta dopo Vivado) | 26.716 | 768 | 2.808 | 8 | 0 |
| due gruppi da 4 (2 × la sintesi di un gruppo) | 19.574 | 768 | 1.504 | 8 | 0 |

La replica piena costa 3,2× i LUT della forma a 4 copie: le 4 copie per campo sono il punto giusto. Lf 4 ha 1.304 FF in
più (le uscite dei banchi e gli indirizzi in registro). La prima sintesi aveva 40 DSP: gli indici calcolati con una
moltiplicazione (`w*12`) diventavano moltiplicatori; corretto con indici costanti.

Non sintetizzate, con il motivo (deciso da Claude, da rivedere): il riferimento LVT completo (i banchi per chi scrive
tolgono il bisogno della tabella LVT: ogni banco ha una sola porta di scrittura) e le copie in RAMB18 (i BRAM sono la
risorsa che lega i core normali: 64 RAMB18 = 32 BRAM36 = 8 core in meno; la LUTRAM non ne toglie nessuno).

## 5. Costo in core normali e frequenza

**Costo (STIMATO, `costo.py` e secondo conto in awk `costo.sh`, stessi numeri, `risultati/costo.txt`):** core per
FPGA = minimo fra URAM, BRAM, LUT e LUTRAM come in N4, con il core normale del contratto v2 (banco "Rete 256 in
LUTRAM", `n4-memoria/BANCO-DIVISO.md` r. 73: 1.085 LUT, 24.576 bit di LUTRAM, 4 BRAM36). Oggi 420/504 core, legati dai
BRAM. La corsia toglie 8 URAM (memorie di programma: tetto URAM 528/634), i suoi LUT e la sua LUTRAM. Incroci STIMATI
con alberi di mux da 4 a 1 (un LUT6 ciascuno): arrivi su 25 bit (valido, indirizzo nel banco 8, dato 16: all'arrivo
C = 0) 8 × 25 × ceil((n − 1)/3), partenze su 28 bit (valido, `rd` 11, dato 16) n × 28 × 3; n = 177 core (il più
grande misurato) dà 11.800 + 14.868 LUT, n = 256 dà 17.000 + 21.504.

| Forma | Incroci per | LUT in tutto | Tetto LUT | Tetto LUTRAM | Core per FPGA | Costo |
|---|---|---|---|---|---|---|
| 4 copie, Lf 2 | 177 core | 55.397 | 950/1.150 | 1.288/1.549 | 420/504 | **0** |
| 4 copie, Lf 2 | 256 core | 67.233 | 939/1.139 | 1.288/1.549 | 420/504 | 0 |
| 4 copie, Lf 4 | 177 core | 53.384 | 952/1.152 | 1.288/1.549 | 420/504 | 0 |
| 32 copie | 177 core | 117.955 | 892/1.092 | 1.176/1.437 | 420/504 | 0 |
| due gruppi da 4 | 177 core | 46.242 | 958/1.158 | 1.288/1.549 | 420/504 | 0 |

Se un giorno i core normali fossero legati dai LUT, la forma a 4 copie varrebbe circa 51 core normali con Lf 2 (55.397 / 1.085) e 49 con Lf 4 (53.384 / 1.085).
DSP: la corsia ne usa 8 dei 9.024 della VU47P (RIPORTATO, pagina AMD Virtex UltraScale+ HBM), che non legano finché un
core normale ne usa al più 17.

**Codifica dei core veloci (NON scritta, rilievo del giro 1):** `corsia.v` riceve i campi già separati (codice da 5
bit con `LUT` = 30 e la voce `f` in un campo suo, `rd` e a, b, c, d da 12 bit): 70 bit, entro i 72 di un URAM288 da 4K
× 72 per posto, da cui le 8 URAM. Non è la codifica finale: `XSEND #slot` ha 16 bit nella ISA e 12 qui, e la codifica
dei core veloci si scrive con il core vero (fase 3).

**Frequenza (MISURATO con Vivado, 21/12).** Corsa su AWS (m7i.4xlarge, Vivado 2025.2, xcvu47p-fsvh2892-2-e) fatta da
Mirco con i file sotto; 4 corse su 4 finite in 31 minuti (`FNX|FINE`); 0 macchine e 0 dischi rimasti (uscita di
`raccogli.sh` incollata da Mirco, RIPORTATO, `registri/vivado/risultati/raccogli-aws-20261221.txt`). Riassunto completo in
`registri/vivado/risultati/riassunto-aws-20261221.txt`, conti in `registri/vivado/risultati/frequenza.txt`
(`frequenza.py`); quelli con 694 e 783 in `lab/rtl-fpga/riporti-corsia/risultati/rimisura/frequenza.txt`.

| Corsa | Periodo | WNS | WHS | Regge | Frequenza massima (STIMATO) | LUT (Vivado) | FF | Percorso peggiore |
|---|---|---|---|---|---|---|---|---|
| 8 posti, 4 copie, Lf 2 | 4,0 ns | −0,229 | 0,019 | **no** | 236,5 MHz | 18.721 | 2.623 | codice → maschera, OR degli indirizzi, LUTRAM → operando, 11 livelli |
| 8 posti, 4 copie, Lf 4 | 4,0 ns | **+0,399** | 0,019 | **sì** | 277,7 MHz | 18.593 | 3.839 | dato dell'host → LUTRAM, 1 livello |
| 4 posti, 4 copie, Lf 2 | 4,0 ns | +0,087 | 0,020 | sì | 255,6 MHz | 7.316 | 1.337 | codice → operando, 10 livelli |
| 8 posti, 4 copie, Lf 2 | 3,2 ns | −0,952 | 0,015 | no | 240,8 MHz | 19.065 | 2.623 | codice o campo b → operando, 10-11 livelli |

Secondo modo per la forma Lf 2: la corsa a 3,2 ns dà 240,8 MHz contro 236,5 della corsa a 4,0 ns (1,9% di
differenza): la corsia a 8 posti con Lf 2 sta sotto i 250 MHz in tutte e due. Tutte e due usano il flusso
predefinito di `prova.tcl` (`opt_design`, `place_design`, `route_design` senza direttive e senza `phys_opt_design`): un
flusso più spinto potrebbe recuperare parte degli 0,229 ns, non è provato. Vivado conta meno LUT di Yosys (18.721
contro 28.729 per la forma Lf 2), quindi il costo in core del §5 (0 core) resta valido con margine.

Cosa costa il piano B (Lf 4) nel calendario, con i vincoli dei banchi (MISURATO; Lf 2 dalla tabella del §3, Lf 4 da
`vincolo.py` su `br6_k256_Lf4_s4` del 21/12 per il Rocket a 6 core, e per il Rocket piccolo e grande da `lab/rtl-fpga/riporti-corsia/risultati/rimisura/`), e
tempo per Vcycle con Lf 2 a 236,5 MHz e Lf 4 a 250 MHz (STIMATO):

| Chip | VCPL Lf 2 | VCPL Lf 4 | Lf 4 / Lf 2 | µs per Vcycle Lf 2 | µs per Vcycle Lf 4 | Lf 4 più veloce di |
|---|---|---|---|---|---|---|
| Rocket piccolo k 64 | 666 | 694 | 1,042 | 2,817 | 2,776 | +1,5% |
| Rocket grande k 128 | 747 | 783 | 1,048 | 3,159 | 3,132 | +0,9% |
| Rocket a 6 core k 256 | 1.902 | 1.851 | 0,973 | 8,044 | 7,404 | +8,6% |

Il Rocket a 6 core Lf 2 è la corsa corta (stesse opzioni della corsa Lf 4); con la corsa lunga (1.831) Lf 4 resta più
veloce del 4,6%. Sensibilità: con la seconda stima di Lf 2 (240,8 MHz) Lf 4 è −0,4%, −1,0%, +6,7%; Rocket piccolo e grande sono
quindi alla pari, dentro l'incertezza della frequenza (circa 2%) e del calendario (un seme per forma; sul Rocket a 6
core corta e lunga differiscono del 3,9%, 1.902/1.831).

Confronto con il piano C, due gruppi da 4 con Lf 2 a 250 MHz (VCPL MISURATO dalla tabella del §3; che due gruppi
insieme reggano i 250 MHz è STIMATO dalla corsa di un gruppo solo): 693, 779 e 1.924 cicli, cioè 2,772, 3,116 e
7,696 µs; Lf 4 è più veloce del 3,9% sul Rocket a 6 core, alla pari sul Rocket piccolo (−0,1%), più lento dello 0,5% sul
Rocket grande; con la corsa lunga del Rocket a 6 core (1.840, 7,360 µs) più lento dello 0,6%. Quindi nel calendario le
due forme sono alla pari, dentro l'incertezza (circa 4%: 1.902/1.831 = +3,9% per Lf 2 e 1.924/1.840 = +4,6% per i due gruppi, fra corsa corta e
lunga). Scelta: Lf 4, per un motivo solo, il
margine di 0,399 ns contro 0,087 (gli incroci e i core normali nella stessa FPGA allungano i fili; deciso da Claude, da
rivedere). Nelle due corse Lf 4 nuove `verifica_banchi` è vuota, nessuna copia manca, banco più pieno 101 e 109
su 256. Lf 4 conviene finché il suo VCPL resta sotto 1,057 volte quello di Lf 2 (250/236,5): il Rocket grande è a
1,048. Se sul chip vero Lf 4 perde, il piano C sono i due gruppi da 4 posti (un gruppo regge a 4,0 ns, MISURATO; due insieme STIMATO; sul Rocket
grande sono già più veloci dello 0,5%).

Prima della corsa: Yosys non misura i tempi e Vivado qui non si può
installare. In `registri/vivado/` (copie adattate dei file di `vivado-licenza/`, la prova del 19/12): involucro che
registra gli ingressi, `prova.tcl` con periodo e parametri (`-generic`), 4 corse in ordine di importanza (8 posti Lf 2
a 4 ns, Lf 4 a 4 ns, un gruppo da 4 a 4 ns, 8 posti Lf 2 a 3,2 ns; una corsa parte solo se mancano almeno 35 min al
tetto), tetto di 100 min, macchina che si cancella da sola, Vivado lanciato con `exec` (così `timeout` lo ferma) e con
l'ingresso da `/dev/null` (`test_locale.sh` mostra che senza, le corse dopo la prima salterebbero); `test_locale.sh`
passa con un Vivado finto. Costo (STIMATO, `costo_aws.py`): 1,42 € nel caso tipico, al più 1,82 €. Cosa decide la
frequenza, come previsto: con Lf 2 il ciclo t (OR degli 8 indirizzi, LUTRAM, scelta fra 16 banchi, inoltro; Vivado
mette lì tutti i percorsi peggiori); con Lf 4 la parte di scelta passa a t + 1 e il percorso peggiore diventa la
scrittura dell'host nella LUTRAM.

## 6. Cosa resta

- Rocket a 64 core: porte e calendario vincolato misurati su 6 FPGA su 8 (`coda3.sh` e `coda4.sh`; le corse si sono
  fermate ai riavvii della macchina). Le FPGA 6 e 7 e i due gruppi da 4 si fanno solo se servono, con una corsa
  riprendibile FPGA per FPGA.
- Frequenza con gli incroci e i core normali nella stessa FPGA: si misura quando la corsia entra nel chip vero (fase
  3), con la forma Lf 4.
- Tempi: il piano stimava 14 ore per i passi 1-4; il lavoro è stato molto più breve. Per la regola del progetto il
  codice si rivede da capo: lo hanno fatto la revisione gstack completa e il revisore esterno del giro 1, a cui si è
  chiesto di rileggere tutto da zero (rilievi e correzioni sotto).

## Revisione

Ogni giro: skill gstack `review` completa (full review, tutti gli specialisti), eseguita da un'istanza di Claude
(specialisti uno dopo l'altro; Codex non c'è; saltati i passi di PR, log e telemetria) + revisore esterno nuovo con
solo i file e la domanda. Rapporti in `gstack/`.

**Giro 1** (commit faeebfe6, `gstack/giro1.md`). gstack: NON PULITO, 0 critici, 1 ALTO, 2 MEDI, 3 BASSI. Revisore
esterno: NON PULITO, 0 critici, 1 ALTO, 2 MEDI, 3 BASSI. Corretti: Lf 4 senza lo stadio in più del piano e `SEND` a
t + 1 (ALTO, tutti e due); prove che non guardavano il ciclo delle uscite (MEDIO: ora ogni uscita ha il suo ciclo e ci
sono guasti di soli tempi); costo con il core da 545 LUT e senza il tetto della LUTRAM (MEDIO/BASSO: core del
contratto e tetto della LUTRAM); numero vecchio nel §5 (MEDIO: tabella rifatta da `costo.txt`); `SEND` con il riporto
(BASSO); corsa corta del Rocket a 6 core (BASSO: fatta); codifica e riserva dei banchi (BASSI: scritte qui con il
motivo); Vivado con l'ingresso del ciclo e `timeout` che non lo fermava (senza voto: corretti).

**Giro 2** (commit 7b43e49f, `gstack/giro2.md`). gstack: **PULITO**, 0 critici, 0 alti, 0 medi, 3 BASSI. Revisore
esterno: **PULITO**, 0 critici, 0 alti, 0 medi, 3 BASSI. Corretti tutti e sei: `rd` dei `SEND` non provato (scritto
con il motivo, §4); incroci a 25 e 28 bit invece di 26 (§5); piano B sulla corsa corta del Rocket a 6 core (fatto:
1.924); testo del §5 su Lf 4; commento di `corsia.v`; docstring di `guasti_corsia.py`. La corsa di Vivado usa il
commit 7b43e49f, pulito per tutti e due: le correzioni non toccano `vivado/` e in `corsia.v` cambiano solo un
commento.

**Giro 3** (rilettura delle correzioni, commit ab600a94, `gstack/giro3.md`). gstack: **PULITO**, 0 critici, 0 alti, 0
medi, 1 BASSO (file vuoto `risultati/.log`: tolto). Revisore esterno: **PULITO**, 0 critici, 0 alti, 1 MEDIO: il
guasto "`SEND` un ciclo dopo" cambiava anche il valore, quindi non era di soli tempi; corretto (ora valore giusto e
solo il ciclo + 1, e viene trovato).

**Giro 4** (rilettura delle correzioni del giro 3, commit b40e7a11, `gstack/giro4.md`). gstack (`review` completa con
tutti gli specialisti): **PULITO**, 0 critici, 0 alti, 0 medi, 0 bassi. Revisore esterno nuovo (solo file e domanda):
**PULITO**, 0 rilievi. Tutti e due hanno rifatto le prove (MISURATO): il guasto "`SEND` un ciclo dopo" dà gli stessi
`SEND` della versione giusta con ciclo + 1 (Lf 2: 32 su 32 posti; Lf 4: 32 su 32) e le scritture restano uguali;
`prove_verilator.sh` rifatto per intero dà un file identico a `risultati/prove-verilator.txt`.

**Giro 5** (righe nuove del Rocket a 64 core, commit 97295a45, `gstack/giro5.md`). gstack: **PULITO**, 0 critici, 0
alti, 1 MEDIO, 2 BASSI. Revisore esterno: **PULITO**, 0 critici, 0 alti, 2 MEDI, 3 BASSI. Il medio comune: per il
Rocket a 64 core la colonna "Oggi (migliorato)" e il guadagno usavano il compilatore di oggi senza piano B (1,51×
invece di 1,49×); corretto. Gli altri (frasi di riepilogo smentite dalla riga nuova, ora dello stop, VCPL del chip
stimabile) corretti.

**Giro 6** (correzioni del giro 5, commit 5bdf3893, `gstack/giro6.md`). gstack: **PULITO**, 0 critici, 0 alti, 0
medi, 1 BASSO. Revisore esterno: **PULITO**, 0 critici, 0 alti, 0 medi, 1 BASSO. Il basso comune: l'intestazione non
elencava fra gli STIMATI il VCPL del Rocket a 64 core con i vincoli; aggiunto. Aggiunta anche l'ora dell'ultima
scrittura della corsa vincolata (00:15). Queste due righe le rilegge il prossimo giro, insieme ai risultati di Vivado.

**Giro 7** (frequenza di Vivado e Lf 4 nel calendario vincolato, commit 20dd48b4, `gstack/giro7.md`; riletti anche i
due bassi del giro 6, giusti). gstack: **PULITO**, 0 critici, 0 alti, 1 MEDIO (manca il confronto di Lf 4 con i due
gruppi da 4, già misurati), 4 BASSI. Revisore esterno: **PULITO**, 0 critici, 0 alti, 1 MEDIO ("uguale o migliore"
non regge sul Rocket grande con la seconda stima della frequenza), 2 BASSI. Tutti corretti (confronto con i due gruppi
e sensibilità nel §5, `frequenza.py`; uscita di `raccogli.sh` salvata; commento del costo allineato; percorsi descritti
dal codice operativo; flusso predefinito di Vivado dichiarato).

**Giro 8** (correzioni del giro 7, commit 08cb4152, `gstack/giro8.md`). gstack: **PULITO**, 0 critici, 0 alti, 1
MEDIO, 3 BASSI. Revisore esterno: **PULITO**, 0 critici, 0 alti, 1 MEDIO, 2 BASSI. Il medio comune: il confronto con
i due gruppi da 4 non usava la corsa lunga del Rocket a 6 core (1.840: due gruppi più veloci dello 0,6%), quindi "Lf 4
vince su 2 chip su 3" era più debole di come appariva; corretto in "alla pari", con la scelta di Lf 4 motivata solo
dal margine di tempo. Bassi corretti: due gruppi insieme a 250 MHz etichettato STIMATO; "circa 68 minuti"; limite
basso 0,50 € (31,55 minuti); riga originale della console salvata in `raccogli-aws-20261221.txt`.

**Giro 9** (correzioni del giro 8, commit 1f0b5cce, `gstack/giro9.md`). gstack: **PULITO**, 0 critici, 0 alti, 0
medi, 3 BASSI. Revisore esterno: **PULITO**, 0 critici, 0 alti, 1 MEDIO, 2 BASSI. Il medio: "forma scelta" e "piano B"
usati ancora per Lf 2 e per i due gruppi dopo la scelta di Lf 4; corretto (§1, §3, §4, §5: due gruppi = piano C).
Bassi corretti: incertezza scritta in un modo solo (circa 4%: 3,9% e 4,6%); "reggono" dei due gruppi con l'etichetta;
intestazione con le nuove stime.

**Giro 10** (correzioni del giro 9, commit 870be510, `gstack/giro10.md`). gstack: **PULITO**, 0 critici, 0 alti, 0
medi, 2 BASSI. Revisore esterno: **PULITO**, 0 critici, 0 alti, 1 MEDIO, 1 BASSO. Medio: "piano B" voleva dire i due
gruppi in cima al documento e in `PIANO.md`, Lf 4 nel §5; corretto con una riga in cima che dice i nomi. Bassi: un
3,7% rimasto (ora 3,9%); etichetta STIMATO sul 53.384 del §1.

**Giro 11** (correzioni del giro 10, commit 79afdf46, `gstack/giro11.md`). gstack: **PULITO**, 0 critici, 0 alti, 0
medi, 1 BASSO. Revisore esterno: **PULITO**, 0 critici, 0 alti, 0 medi, 1 BASSO. I due bassi riguardano il registro
dei giri (nomi dei piani usati il 19/12, prima di Vivado; un rilievo attribuito a un altro revisore) e restano com'erano
con il motivo in `gstack/giro11.md`. Giri fatti in tutto: 11; ultimo giro pulito.
