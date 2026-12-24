# plan-ceo-review: come sapere quanto va un simulatore a pagamento (24/12/2026)

Skill gstack `plan-ceo-review`, modo HOLD SCOPE, senza domande (scelta sempre la raccomandata: "deciso da Claude, da rivedere"). Oggetto: `VELOCITA-SIMULATORI-A-PAGAMENTO.md` e `paid_simulator.py`. Nessun altro file cambiato.

**Verdetto: NON PULITO. 1 CRITICO, 2 ALTO, 3 MEDIO, 2 BASSO.**

**La strada è giusta, il numero no.** Usare misure già pubblicate è il modo gratis di farsi un'idea prima. Ma i kHz di NVIDIA non si possono mettere accanto ai nostri: sullo stesso tipo di chip, il nostro Verilator va 18 volte più veloce del loro. Si confronta il **rapporto** fra i due simulatori, non i kHz. Fatto così, su Gemmini oggi la stima va da **0,3 a 7 volte**: non lo sappiamo ancora, e potremmo essere più lenti.

## Cosa ha verificato / cosa NON ha verificato
- **Verificato:** `paid_simulator.py` rifatto, e rifatto in awk: stessi numeri. Il CSV, `COSTO-CLIENTE.md`, `MERCATO.md` §4 e §6, `PIANO-v4.md`, l'elenco dei chip e le nostre misure di Verilator su Gemmini.
- **Letto con lo strumento che riassume le pagine:** GEM, EULA Siemens V8.0, condizioni di Synopsys (prova e cloud), FAQ di EDA Playground. I PDF di GEM e Siemens non si scaricano da qui (403).
- **NON verificato:** perché il Verilator di GEM è così più lento (macchina, configurazione, test o opzioni); la velocità di un simulatore a pagamento sul nostro Gemmini; la nostra su FPGA. Il file del revisore esterno (`16-...`) non l'ho letto.

## Rilievi

### 1. CRITICO. "5,6-14,3 volte" e "in bilico, non persa" confrontano due cose diverse
- **Testo:** "Su Gemmini il solo chip andrebbe 5,6-14,3 volte più veloce. Se una CPU di oggi va il doppio di quella (ipotesi), 2,8-7,2."
- **Prova:** il repository ha già Verilator a 1 thread sul nostro Gemmini 16×16, MISURATO: **44.199-50.935 cicli/s** (`../../luce-giro5-ia/RISULTATO.md` §4; `lab/rtl-fpga/luce-giro5-ia/risultati/misura-gemmini16-stessi-cicli.txt`). In GEM, Verilator a 1 thread su Gemmini fa **2.460-2.537**. Sono **17-21 volte**, non 2.
- **Non c'è via d'uscita:** se i due chip o i due test sono diversi, i nostri 74 kHz non si confrontano con i loro 5,2-13,2. Se sono uguali, la differenza di macchina e opzioni è circa 18, non 2.
- **Conto con il rapporto.** Ipotesi: il rapporto fra i due simulatori resta quello della fonte.

| Rapporto a pagamento / Verilator 1 thread | A pagamento sul nostro Gemmini | Noi (74 kHz), solo chip |
| --- | --- | --- |
| GEM su Gemmini: 2,11 e 5,20 | 93-265 kHz | **0,28-0,80 volte** (0,29-0,81 con il banco al 20%) |
| Snyder, su un altro chip: 0,23-0,42 | 10-21 kHz | 3,5-7,3 volte |

- **Perché è critico:** è la figura che Mirco vuole evitare. Con il numero di oggi si andrebbe dal cliente convinti di essere 5 volte più veloci, e si potrebbe essere più lenti.
- **Testo proposto**, al posto del paragrafo "Su Gemmini...":
> I kHz di NVIDIA non si confrontano con i nostri: sul nostro Gemmini, Verilator a 1 thread fa 44-51 kHz (MISURATO), sul loro 2,5. Si usa il rapporto: in GEM, su Gemmini, il simulatore a pagamento va 2,1-5,2 volte Verilator. Sul nostro farebbe 93-265 kHz, e noi con 74 kHz saremmo a **0,3-0,8 volte: più lenti**. Con il rapporto di Snyder, su un altro chip (0,23-0,42), saremmo a 3,5-7,3 volte. **Oggi non si sa chi vince su Gemmini** (STIMATO).

Nella tabella, nella riga Gemmini: "non confrontabile, vedi sotto". `paid_simulator.py` deve partire dal rapporto e dal nostro Verilator, non da `cpu in (1, 2)`.

### 2. ALTO. La soglia non è 5 per tutti: Gemmini sta in 1 FPGA e lì basta 2,3-2,5
- **Testo:** "La soglia per vendere è 5 (`COSTO-CLIENTE.md`)"; punto 4, "almeno a 5 volte".
- **Prova:** la stessa riga del memo dice "1 FPGA". `COSTO-CLIENTE.md` §1: contro un simulatore a pagamento 1 FPGA chiede 2,3-2,4× (test da 4 ore) o 2,4-2,5× (10 minuti); il 5 è per 8 FPGA e 8 ore. `customer_cost.txt`: `need, 1 FPGA, 4 h, paid, low license: ... rule 2.41`.
- **Effetto:** con i numeri del memo (2,5-5,3 nel caso peggiore) Gemmini passerebbe sempre. "In bilico" è quindi sbagliato anche con i suoi stessi conti. Va corretto insieme al rilievo 1, altrimenti l'errore diventa più ottimista.
- **Nota:** anche `COSTO-CLIENTE.md`, proposta 2, dice "almeno 5×" senza distinguere la taglia. Va allineato.
- **Testo proposto:**
> La soglia dipende da quante FPGA servono (`COSTO-CLIENTE.md` §1): circa 2,5 volte con 1 FPGA, 5 volte con 8. Gemmini sta in 1 FPGA: la sua soglia è 2,5.

### 3. ALTO. I "quattro chip pubblici, già fra i 300" sono in realtà uno pronto, due da sistemare e uno non pubblico
- **Testo:** "Chip pubblico: OpenPiton a 8 core"; "Verificato: che i quattro chip di GEM sono nell'elenco dei 300"; "Sono già fra i 300".
- **Prova:**
  - GEM chiama il suo OpenPiton "an **internal** multi-core CPU design derived from OpenPiton". Quel chip non si può rifare uguale. È anche l'unico grande.
  - `lab/rtl-fpga/chip-campaign/names.tsv`: NVDLA "only some parts can be used"; OpenPiton "the .tmp.h files come from its own preprocessor". In `results/sample.tsv` OpenPiton è "not measured", di NVDLA si legge un pezzo da 262 celle.
  - Il nostro Rocket nell'elenco ha 64 core ed è una configurazione nostra. GEM dice solo "generate RTL using Chipyard", senza dire quale configurazione.
  - Il piano non è più di 300 chip: 210 (`PROVA-300-CHIP.md`), e pronti ce ne sono 25. Dei quattro nomi, fra i 25 ci sono solo Gemmini e Rocket.
- **Testo proposto**, punto 1:
> 1. **Prima, a 0 €:** Gemmini e Rocket, generati con Chipyard e con i loro test ufficiali. NVIDIA non dice la configurazione: si cerca quella con circa le stesse porte (1.831.381 e 346.687) e si scrive che è una scelta nostra. NVDLA dopo, se si riesce a leggerlo intero. L'OpenPiton di NVIDIA è interno, non pubblico: non si può rifare.
> 2. Su ogni chip si misura Verilator qui e si confronta con il Verilator di GEM. Se non tornano, si usa solo il rapporto fra i due simulatori.

Nella sezione "Verificato": "nell'elenco dei candidati ci sono i progetti con quei nomi; pronti sono solo Gemmini e Rocket, in configurazioni nostre".

### 4. MEDIO. Il punto 4 non evita la brutta figura
- **Testo:** "quando su quei chip siamo almeno a 5 volte, test compreso. Il cliente allora conferma un numero che ci aspettiamo, non lo scopre."
- **Prova:** nel CSV di GEM il rapporto a pagamento / Verilator va da **1,09 a 24,3** secondo chip e test: vincere su un chip non dice quanto si va su quello del cliente. "Test compreso" poi non si può controllare: GEM non pubblica nessun numero con un banco UVM.
- **Testo proposto:**
> 4. **A chi paga il simulatore si va solo dopo** aver passato la soglia sui chip pubblici, e **senza una gara dal vivo**:
>    - prima il cliente guarda nei suoi registri quanti cicli fa il suo test e in quanto tempo;
>    - noi stimiamo la nostra velocità sul suo chip con il compilatore, senza FPGA;
>    - il confronto lo fa lui, in privato, e ci dice solo se gli conviene. Il suo contratto può vietargli di darci i numeri (Siemens, §8.1);
>    - se la stima è sotto la soglia, ci fermiamo lì: nessuna prova.
>
>    Il numero sui chip pubblici serve a decidere se bussare, non a promettere una velocità.

### 5. MEDIO. "Più veloci di un simulatore a pagamento" va oltre la prova e contro il piano
- **Testo:** "si potrà dire «più veloci di un simulatore a pagamento»".
- **Prova:** `PIANO-v4.md` §2: "Senza una licenza si può dire solo «battuto Verilator», mai «battuto VCS»", e il confronto giusto è con il più veloce fra 1 core e più core. In GEM il simulatore gira a **1 core** su uno Xeon Gold 6136, perché a più thread si bloccava.
- **Testo proposto:**
> **Limite:** NVIDIA non dice il nome del simulatore, e lo ha usato a un core su uno Xeon Gold 6136. Fuori si dice solo "battuto Verilator" (`PIANO-v4.md` §2). Il confronto con GEM resta interno, per decidere se andare avanti.

### 6. MEDIO. Mancano i numeri sfavorevoli e le fonti contrarie che abbiamo già
- **Testo:** "OpenPiton a 8 core: non stimato"; usata solo GEM.
- **Prova:** `MERCATO.md` §6 ha una stima (modello, non una misura) con i dati di quel chip: **0,76-0,91 volte** se il chip scala come quelli di GEM ("il cliente perde anche a prezzo 0"); 1,69-3,36 se il chip scala come lr10. Il §4 dice che le fonti sono in disaccordo di oltre 10 volte (GEM 3,20; ESSENT 0,28; Snyder 0,23-0,42). Il memo non lo riporta.
- **Testo proposto**, sotto la tabella:
> Per un chip come OpenPiton a 8 core c'è solo un modello (`MERCATO.md` §6): da 0,8 a 3,4 volte, sotto la soglia di 5. Le fonti pubbliche non sono d'accordo: per GEM il simulatore a pagamento è in media 3,2 volte Verilator, per ESSENT e Snyder è più lento. GEM da sola non basta a decidere.

### 7. BASSO. "Rifatti in awk", ma il file awk non c'è
- **Prova:** in `lab/rtl-fpga/obiettivo-uvm/` ci sono solo `customer_cost.awk` e `soglie.awk`; nessuno dei due contiene Gemmini. Non c'è nemmeno un'uscita salvata. L'ho rifatto io: 4,42-8,03 e 2,54-5,25, uguali. Il conto torna, manca la prova.
- **Testo proposto:** salvare `paid_simulator.awk` e `paid_simulator.txt`, e scrivere "(`paid_simulator.py` e `.awk`, uscite uguali)".

### 8. BASSO. Mancano i collegamenti, e la condizione più chiara di Synopsys non è citata
- **Prova:** nel memo non c'è nessun indirizzo web. "Valgono le stesse condizioni" è poco preciso: quelle del cloud sono più esplicite della prova. Il §9.3.7 vieta di usare il programma "for benchmarking purposes" e di pubblicare i risultati, il §9.3.5 di usarlo per un prodotto concorrente.
- **Testo proposto:**
> Synopsys Cloud: vieta l'uso "for benchmarking purposes" e per un prodotto concorrente ([condizioni](https://www.synopsys.com/cloud/service-agreement.html), §9.3.5 e §9.3.7). Prova: solo "deciding whether to purchase a license" ([condizioni](https://evalportal.synopsys.com/Account/TermsConditions)). Siemens: [EULA V8.0](https://www.plm.automation.siemens.com/media/global/en/EULA-V8-0-online-EDA-ST-PN248002_FINAL_tcm27-94514.pdf). EDA Playground: [FAQ](https://eda-playground.readthedocs.io/en/latest/faq.html). GEM: [articolo](https://d1qx31qr3h6wln.cloudfront.net/publications/GEM.pdf).

## Risposta breve per Mirco (proposta)
> Sì, ci si può fare un'idea prima e gratis, ma non un numero sicuro. Si prende un chip pubblico su cui altri hanno già confrontato un simulatore a pagamento con Verilator, e noi misuriamo Verilator sullo stesso chip. Oggi, su Gemmini, può venire da 0,3 a 7 volte: non basta per andare da chi paga VCS. Si parte da chi usa Verilator, che misuriamo da soli. Quando si va dagli altri, il confronto lo fanno loro in privato, non davanti a noi.

## Passaggi della skill
- **Premessa (0A):** il problema è vero. Il memo risolve "un'idea prima", non "quanto va dal cliente".
- **Cosa c'è già (0B):** Verilator su Gemmini misurato, rapporti in `MERCATO.md`, soglie in `customer_cost.py`. Il memo non usa il primo e usa male l'ultimo.
- **Alternative (0C-0D):** A) memo com'è; **B) stesso memo con il rapporto, le soglie giuste e il confronto in privato (scelta)**; C) comprare una licenza: scartata, vietata per un concorrente e a pagamento.
- **Tempi (0I):** prima il rapporto e la soglia nel programma, poi la configurazione di Gemmini in Chipyard. Blocco possibile: non trovare quella di GEM.

```
OGGI                      CON IL MEMO CORRETTO             FRA 12 MESI
kHz di macchine diverse -> rapporto + Verilator nostro  -> velocità vera su FPGA e
soglia 5 per tutti         soglia per numero di FPGA       confronti fatti dai clienti

chip pubblico -> Verilator qui = Verilator di GEM?
                   | sì -> si confrontano i kHz
                   | no -> solo il rapporto -> sopra la soglia? | no -> solo clienti Verilator
                                                                | sì -> stima sul chip del cliente
                                                                        -> confronto privato
```

| Sezione | Esito |
| --- | --- |
| 1 Architettura | rilievi 1 e 3 |
| 2 Errori | 3 casi: basi diverse, chip che non si legge, stima sotto la soglia. Nessuno gestito nel memo |
| 3 Sicurezza e contratti | rilievo 8; il cliente può non poterci dare i numeri (rilievo 4) |
| 4 Flusso dei dati | rilievo 1: manca il controllo che le due basi siano uguali |
| 5 Qualità | `paid_simulator.py`: conto giusto, ingresso sbagliato (rilievo 1) |
| 6 Prove | rilievo 7. Controllo da aggiungere: il programma si ferma se il nostro Verilator e quello di GEM differiscono più di 2 volte |
| 7 Prestazioni | nessun problema: conto immediato |
| 8 Tracciabilità | uscita non salvata (rilievo 7), collegamenti assenti (rilievo 8) |
| 9 Uscita | nessun rischio tecnico; da non dire fuori: rilievo 5 |
| 10 Futuro | si annulla facilmente (5/5) |
| 11 Grafica | saltata, non c'è interfaccia |

| Caso di errore | Gestito? | Cosa vede Mirco |
| --- | --- | --- |
| Confronto fra basi diverse | No | niente: **buco critico** (rilievo 1) |
| Il chip del cliente è diverso da quelli pubblici | No | lo scopre dal cliente (rilievo 4) |
| Chip pubblico che non si legge | No | il passo 1 si ferma (rilievo 3) |

REALITY: premise-table finding 4 premesse smentite o incomplete, unverified=2 (causa delle 18 volte; configurazione di Gemmini in GEM) docs/rtl-fpga/obiettivo-uvm/VELOCITA-SIMULATORI-A-PAGAMENTO.md:6
REALITY: already-done finding Verilator su Gemmini era già misurato docs/rtl-fpga/luce-giro5-ia/RISULTATO.md:90
REALITY: surface-check pass paid_simulator.py gira lab/rtl-fpga/obiettivo-uvm/paid_simulator.py:1
REALITY: binding-decisions finding la frase finale contraddice il piano docs/rtl-fpga/PIANO-v4.md:93
REALITY: numbers finding soglia 5 usata per 1 FPGA docs/rtl-fpga/obiettivo-uvm/COSTO-CLIENTE.md:33
REALITY: deferred-asks pass nessuna issue collegata docs/rtl-fpga/obiettivo-uvm/VELOCITA-SIMULATORI-A-PAGAMENTO.md:3
REALITY: pr-count pass nessuna pull request docs/rtl-fpga/obiettivo-uvm/VELOCITA-SIMULATORI-A-PAGAMENTO.md:1

**Fuori da questa revisione:** comprare licenze, il prezzo, la scelta del cliente (Mirco), le ore di FPGA (serve il suo sì).
**Saltati:** telemetria, aggiornamento, installazione, registri di gstack, push (come chiesto). Revisore esterno: lanciato a parte dal coordinatore, non da questa skill.

## GSTACK REVIEW REPORT
| Review | Stato | Rilievi |
| --- | --- | --- |
| CEO Review (HOLD SCOPE) | issues_open | 1 CRITICO, 2 ALTO, 3 MEDIO, 2 BASSO |
| Outside Review | fuori da questa corsa | non letto |

- **VERDICT:** NON PULITO. Si corregge, poi rilegge un revisore nuovo.

**UNRESOLVED DECISIONS:**
- Mirco: confermare che da chi paga VCS si va solo con la soglia divisa per taglia (2,5 con 1 FPGA, 5 con 8) e con il confronto fatto dal cliente in privato.
