# Risultati: Gemmini (acceleratore AI) nel banco di prova (17/12/2026)

Piano: `PIANO-GEMMINI.md` (sì di Mirko "si fai partire prima questo", 17/12 12:39 UTC). Costo 0 €. Codice solo in
`lab/rtl-fpga/gemmini/`; uscite in `lab/rtl-fpga/gemmini/risultati/`. Strumenti esterni usati così come sono
(Gemmini `25809f7`, firtool, Verilator); nessun file del motore, del compilatore, dell'interprete o di fase 2
modificato. Tutti i numeri sono MISURATI su questa macchina, salvo dove scritto.

## Cosa ha verificato / cosa NON ha verificato

- Verificato: Gemmini piccolo (8 × 8) e Gemmini di serie (16 × 16), attaccati a Rocket, passano da firtool, dal
  convertitore e da Verilator con tre passi nostri davanti; un programma nostro fa lavorare Gemmini (moltiplicazione
  di matrici int8 16 × 16) e dà il valore giusto su Verilator; il confronto interprete contro Verilator ciclo per
  ciclo per tutto il programma (vedi L4 e L5); i numeri del compilatore `compila_fpga` usato da fuori; quante parti
  di Gemmini restano ferme in due carichi.
- NON verificato: carichi di Gemmini più lunghi o diversi (convoluzioni, istruzioni `LOOP_WS`/`LOOP_CONV`, traduzione
  degli indirizzi accesa); il knock-out vero su Gemmini (porte a costante e confronto), la sovrapposizione e
  l'idea 7 su Gemmini (qui solo la lista di cosa rimisurare, con un primo numero per il knock-out); la velocità vera
  sulle FPGA (qui istruzioni e VCPL del compilatore); dove passa il cammino critico del compilatore su Gemmini (in
  quali istanze stanno i nodi più lunghi: non misurato).

## In breve

- **Sì, Gemmini passa dal nostro compilatore e dal nostro interprete con risultati uguali a Verilator.** Gemmini
  piccolo (8 × 8) e Gemmini di serie (16 × 16), attaccati a Rocket, con un programma nostro che fa una
  moltiplicazione di matrici: l'interprete è uguale a Verilator a ogni ciclo, sui bit che Verilator non lascia X, per 26.000 cicli (il programma due
  volte, dal reset alla fine) e il programma dà il valore giusto `0x6dbde01e`, uguale a quello rifatto in Python.
- Servono tre passi nostri davanti agli strumenti (plusarg, annotazioni, un `array_concat`): nessuno strumento
  modificato, nessun file del motore toccato. Piano B mai usato.
- **Il compilatore di fase 2 ha tre limiti su Gemmini** (da riportare, non toccati qui): 2.048 registri per core
  (servono almeno 42 core per il piccolo e 70 per quello di serie, e molti k sopra falliscono ancora), memorie di
  Gemmini di serie che a molti k non si dividono, e un VCPL che non scende sotto circa 3.300 (Rocket: circa 2.000
  a 32 core). Una copia di Gemmini piccolo costa 3,5 volte Rocket grande, quella di serie 6,3 volte.
- **Le tre idee valgono la pena di essere rimisurate su Gemmini**, prima il knock-out: con un carico di sola CPU il
  68% del costo di Gemmini piccolo + Rocket è fermo (Rocket grande con un programma solo: 29,4% al massimo, stessa
  misura); con il nostro programma a matrici il 23%, nella stessa fascia di Rocket (13,5-29,4%).

## L1-L3: Gemmini passa, il programma dà il valore giusto

- Tre passi nostri davanti agli strumenti, tutti con test (`test_gemmini.py`): `plusarg_reader` diventa un modulo
  con il valore di serie; 440 annotazioni di enum tolte (solo nomi per le forme d'onda); l'unico `hw.array_concat`
  del circuito (contatori di Gemmini, `CounterFile.scala:209`) riscritto in un `hw.array_create` equivalente, con
  l'ordine controllato contro `circt-opt --canonicalize`.
- Programma (`programma/`): C senza libc, istruzioni RoCC di Gemmini scritte da noi con `.insn`; PMP aperta e `mie`
  azzerato all'avvio; tutti i mvin, poi preload e compute, poi i mvout e un solo fence; la CPU fa la somma di
  controllo di C. Valore atteso, rifatto in Python (`atteso.py`): `0x6dbde01e`.
- Verilator da solo (`verilator_solo.py`, uscite `risultati/l3-*-verilator.txt`): Gemmini piccolo finisce entro il ciclo 12.500, valore `0x6dbde01e`
  GIUSTO, mcycle 12.453, nessun registro d'errore di Gemmini acceso; Gemmini di serie GIUSTO, mcycle 12.435.
  Il revisore esterno (giro 1 della review del codice) ha rifatto il valore in due modi indipendenti (un modello
  Python delle istruzioni e un programma C compilato con gcc): `0x6dbde01e` tutti e due.

## L4-L5: interprete contro Verilator per tutto il programma

**L4, Gemmini piccolo: riuscito.** `prova_gemmini.py --cicli 26000 --controllo` (il banco rialza il reset al ciclo
13.000, quindi il programma gira due volte dal reset alla fine; uscita `risultati/l4-piccolo-risultato.txt`):
- 26.000 cicli con stato e uscite uguali a ogni ciclo sui bit stretti, 8.852 registri e 161 memorie confrontati;
  hash finale `ef5059302a751842`.
- Programma: segno di fine `0xc0ffee01`, valore di controllo `0x6dbde01e` = atteso, mcycle 12.453 (come Verilator da
  solo in L3).
- Bit-ciclo confrontati in modo stretto: 1,96 miliardi; dipendenti da X in Verilator (liberi, regola P1 del banco):
  43,1 miliardi. Il confronto stretto copre quindi il 4,3% dei bit-ciclo: il resto sono bit che Verilator lascia X
  (registri senza reset non ancora scritti, memorie non scritte), dove qualsiasi valore dell'interprete è ammesso.
  È la stessa regola delle prove di fase 1 su Rocket.
- Tempi: conversione 36 s, Verilator 153 s, confronto 7.424 s (3,50 cicli/s con i tre simulatori insieme).
- Il .fnx usato è uguale a quello del codice finale (`array_concat.py` dopo la correzione delle costanti) dopo la
  rinumerazione dei registri interni delle memorie (`idee-fable/uguale_mappa.py`: 16 numeri rinumerati).

**Nomi mai confrontati in modo stretto** (sempre X in Verilator): **da 6.201 (5.375 di Gemmini) con Gemmini fermo a
1.677 (962 di Gemmini)** con il programma che lo usa. Per tutti i 1.677 il tipo è controllato sul .fir
(`classifica_mai_stretti.py`, che usa `fase1/rocket/verifica_mai_stretti.py` da fuori): 1.576 registri senza reset
e 101 memorie, nessun registro con reset e nessuna eccezione. Che il programma non li scriva mai con un valore
definito lo dice Verilator (restano X per tutta la prova); il perché è scritto per gruppi qui sotto. Elenco con i motivi:
`lab/rtl-fpga/gemmini/mai-stretti-piccolo.txt` (da passare a `--mai-stretti-permessi`). La prova è uscita con
codice 1 solo perché girava con un elenco dei permessi vuoto, apposta, per avere l'elenco intero.

Per unità di Gemmini (962): `spad` 332, `mod` (LoopConv) 296, `ex_controller` 157, `mod_1` (LoopMatmul) 113, `tlb`
28, `store_controller` 11, `counters` 10, `load_controller` 10, `reservation_station` 4, `im2col` 1. I gruppi delle
unità che il programma usa, con il motivo. Il piano chiedeva le eccezioni una per una: qui il tipo (registro senza
reset o memoria) è controllato sul .fir nome per nome, mentre il perché il programma non li scrive è scritto per
gruppi, letto dai nomi e dalla configurazione del programma (non controllato nome per nome):
- scratchpad (332): soprattutto i banchi 1-3 e le loro code (i dati del programma stanno tutti nel banco 0), le
  voci del tracker delle letture DMA mai occupate, le maschere di scrittura dell'accumulatore per le righe non
  scritte; in più posizioni di code e pipeline mai riempite anche del banco 0 (per esempio `spad_mems_0/q/ram`,
  `dma_read_pipe_p`), del secondo scrittore `vsm_1`, del `writer` e dello `zero_writer`;
- ex_controller (157): il trasponitore (64 registri, non serve in WS) e le pipeline di `propagate` del Mesh;
- load e store controller, reservation station (25): le copie 1 e 2 dei parametri di `config_ld` (il programma usa
  solo la prima), i registri del pooling (il programma non usa il pooling) e le voci 1-2 del tracker dei comandi di
  store (mai occupate);
- contatori (10): gli 8 flag dei contatori esterni, mai configurati, e il registro d'uscita, mai letto.
La reservation station si riempie tutta (`occupazione_rs.py`, `risultati/occupazione-rs-piccolo.json`: massimo 8
voci di load su 8, 16 di execute su 16, 4 di store su 4, ai cicli 9.488-9.571), quindi nessuna voce resta fuori dal
confronto per mancanza di uso.

**L5, Gemmini di serie (16 × 16): riuscito anche lui**, con lo stesso programma (DIM 16: un blocco solo; uscita
`risultati/l5-serie-risultato.txt`):
- 26.000 cicli uguali a ogni ciclo sui bit stretti, 12.986 registri e 161 memorie confrontati; hash finale
  `a8e0d02e657c13f3`; FNX-IR 123.145 operazioni, 13.030 registri.
- Programma: `0xc0ffee01`, valore `0x6dbde01e` = atteso, mcycle 12.435.
- Bit-ciclo stretti 2,32 miliardi, dipendenti da X 91,7 miliardi (2,5% stretti).
- Tempi: conversione 51 s, Verilator 331 s, confronto 11.299 s (2,30 cicli/s; per parte del tempo girava insieme a L4).
- Nomi mai confrontati in modo stretto: 5.002 (4.287 di Gemmini), tutti con il motivo controllato sul .fir: 4.901
  registri senza reset e 101 memorie (`lab/rtl-fpga/gemmini/mai-stretti-serie.txt`). Sono di più che nel piccolo
  perché con un blocco solo il programma usa poco Gemmini: la reservation station arriva al massimo a 2 voci di load
  su 8, 2 di execute su 16 e 1 di store su 4 (`occupazione_rs.py`, `risultati/occupazione-rs-serie.json`), e le voci
  mai valide (load 2-7, execute 2-15, store 1-3) sono esattamente quelle che restano X (2.432 nomi); nel Mesh
  restano X i registri senza reset delle 256 tile che con un compute solo non ricevono mai un valore definito
  (`last_s`, pipeline di `propagate`) e il trasponitore, più le code di comandi dell'execute controller (25 nomi
  `cmd_q/regs_*` e 29 `mesh/tagq/regs_*`, posizioni della coda mai riempite).

## L6: il compilatore su Gemmini

Costo di una copia per ciclo simulato = k × VCPL (core × cicli), come per Rocket. C = 266 core per FPGA (STIMATO,
come nei test di idee-fable). Base: Rocket grande con lo stesso bus a 128 bit, senza Gemmini (`rocket128`).

| Circuito | Operazioni (di cui Gemmini) | Registri (di cui Gemmini) | k minimo che passa | VCPL al k minimo | VCPL migliore (k) | Costo migliore k × VCPL | Rispetto a rocket128 |
|---|---|---|---|---|---|---|---|
| rocket128 | 33.898 | 2.022 | 12 (provati 8-14, 16, 20, 24, 32; 8-11: programmi oltre 4.096 parole) | 4.054 | 1.987 (32) | 48.648 (k 12) | 1× |
| Gemmini piccolo + Rocket | 83.694 (46.034) | 8.896 (6.566) | 42 (provati 16, 18, 20-44 tutti, poi 48, 52, 56, 64, 72, 80, 96, 128) | 4.107 | 3.343 (96) | 172.494 (k 42) | 3,5× |
| Gemmini di serie + Rocket | 123.145 (85.485) | 13.030 (10.700) | 70 (provati 16, 20, 24-80 tutti, poi 88, 96, 112, 128, 160) | 4.364 | 3.368 (160) | 305.480 (k 70) | 6,3× |

Uscite: `risultati/compilatore-1.json` … `compilatore-5.json` (e i registri delle corse `compilatore-corsa*.txt`).
Il k minimo non è una soglia: sopra di lui alcuni k falliscono ancora (piccolo: 42 passa, 43 no, 44 sì; di serie:
70 passa, 71-76 no, 77 sì, 78 no, 79 sì), perché il limite dei registri dipende da come cade la divisione.

Tre cose che il compilatore di fase 2 deve sapere (da riportare, non da correggere qui: i file di fase 2 non si
toccano):
1. **Limite di 2.048 registri per core.** Sotto k = 42 (piccolo) e k = 70 (di serie), e anche ad alcuni k sopra
   (piccolo 43, di serie 71-76 e 78), la compilazione si ferma con `ErroreCalendario: core N: più di 2.048 registri` (per
   esempio piccolo k = 40: 2.193 registri sul core 29).
   Gemmini ha molti registri in pochi moduli (reservation station, scratchpad), e la divisione non li sparge.
2. **Le memorie di Gemmini di serie non si dividono** a molti k fra 16 e 67 (per esempio 24-27, 29-31, 42, 44,
   48, 52, 53, 56, 57, 59, 60, 67: `ErroreDividi: le memorie (219.680 parole) non stanno`); agli altri k l'errore è
   quello dei registri.
3. **Il VCPL non scende sotto circa 3.300**, anche con 96-160 core, e il cammino critico resta fra 2.964 e 4.575
   istruzioni (rocket128: fra 1.222 e 1.473). Nel piccolo, oltre circa 56 core, più core non aiutano (da k 42 a
   k 56 il VCPL scende da 4.107 a 3.417, poi resta fra 3.343 e 3.921); nel di serie il VCPL scende ancora piano
   (da 4.364 a k 70 a 3.368 a k 160). Perché si ferma intorno a 3.300: NON VERIFICATO. L'ipotesi è un cammino lungo
   dentro Gemmini, ma non ho misurato in quali istanze passa il cammino critico, e il cammino critico del
   compilatore non è un limite sotto cui il VCPL non scende (piccolo k = 72: VCPL 3.367, cammino 4.575).

## L7: quali idee rimisurare su Gemmini

Primo numero (knock-out, stesso metodo del test 3: istanze con le porte ferme fra il ciclo K = N/10 e N = 12.500,
costo L2 attribuito; `spente_gemmini.py`, uscite `risultati/spente-*.json`). Circuito: Gemmini piccolo + Rocket, in
tutti e due i carichi (lo stesso circuito con due ROM: `piccolo.fnx` dalla cartella `gen-piccolo` con il nostro
programma, `piccolo-cpu.fnx` dalle prove rapide con il programma di prova di Rocket `rom-prova64`; controllato
cercando la prima parola di ogni ROM fra le costanti dei due .fnx):

| Carico | Costo totale L2 | Costo dentro Gemmini | Costo fermo | di cui dentro Gemmini |
|---|---|---|---|---|
| Solo CPU (programma di prova di Rocket, Gemmini mai usato) | 121.263 | 65.312 (54%) | 81.949 (68%) | 65.312 (tutto Gemmini) |
| Matrici (il nostro programma) | 121.404 | 65.312 (54%) | 28.173 (23%) | 12.636 (47 istanze) |

Riferimento su Rocket grande con la stessa misura (costo L2 attribuito alle istanze ferme, test 3 di Fable,
`idee-fable/RISULTATI-TEST3.md`, tabella dei numeri): 29,4% con il programma intero (A), 13,5% con il programma FPU
(B) e con A ∩ B. Quindi con le matrici Gemmini non ha più parti ferme di Rocket (23%); la differenza grande è con
un carico che non usa Gemmini (68%), cioè un chip con un acceleratore che lavora solo a tratti.

Parte del fermo nel carico a matrici è dovuta al nostro programma, non a Gemmini: LoopConv e LoopMatmul (`mod`,
`mod_1`: il programma non usa le istruzioni `LOOP_*`), im2col, e i banchi 1-3 dello scratchpad (`spad_mems_1..3`:
i dati del programma stanno tutti nel banco 0). Come nel test 3 (porta AXI e interruzioni), questa parte va tolta
prima di dare un numero all'idea.

| Idea | Perché rimisurarla su Gemmini | Cosa costa | Priorità |
|---|---|---|---|
| Knock-out | Il fermo è 68% con un carico di sola CPU (Rocket con un programma solo: 13,5-29,4%) e 23% con le matrici. E il VCPL su Gemmini non scende con più core (L6): se il cammino lungo passa per parti ferme (da misurare), il knock-out può far scendere il VCPL, cosa che su Rocket non succedeva (−4,3%) | Basso: stesso codice del test 3 (`knockout.py`), da usare da fuori | 1 |
| Idea 7 (chip compilato col suo programma) | Gemmini ha molti registri di configurazione (dataflow, stride, scala, attivazione) che in un carico restano a un valore solo | Basso: conteggio dei valori distinti con l'interprete | 2 |
| Sovrapposizione | Il modello dipende dal grafo degli elementi di stato: Gemmini piccolo ha 6.566 registri nei suoi moduli contro 1.917 registri (più 87 memorie) di Rocket grande | Basso: il programma del grafo (`sovrapposizione/ricorrenze.py`) gira su un FNX-IR qualsiasi | 3 |

## Tempi rispetto alla stima

STIMATO nel piano: 16-19 ore mie (1,5 già fatte) più 2-4 ore di macchina. MISURATO: circa 4 ore e 10 minuti dal
sì di Mirko (12:40 UTC) alla fine di L5 (16:50 UTC), più la revisione di questo documento; le ore di macchina
(L4 2,1 ore e L5 3,2 ore, contando conversione, Verilator e confronto; in parte insieme) sono state circa 3,4 ore
di orologio, dentro la stima.

**La stima delle ore mie era sbagliata di circa 4 volte, per eccesso.** Per la regola di Mirko un lavoro finito
molto prima della stima si considera da junior e si rivede da capo. È stato fatto: 9 specialisti e 6 giri di
revisori esterni nuovi sul codice (`gstack/02-review-codice.md`), e il primo revisore ha rifatto da solo le parti
più a rischio (codifica delle istruzioni confrontata con `gemmini.h` di gemmini-rocc-tests, ROM ricompilata uguale
byte per byte, valore atteso rifatto con un modello Python e con un programma C compilato a parte). Non è emerso
nulla di mancante da buttare e rifare: solo correzioni piccole, tutte rilette. Il motivo dell'errore di stima: avevo
contato ore di ricerca degli errori sulle istruzioni scritte a mano e sul confronto lungo, che non sono servite (il
programma ha dato il valore giusto con Verilator dopo due correzioni piccole, il nome della memoria MMIO letta dal
controllo e le divisioni lente del generatore di dati, e il confronto lungo è stato uguale al primo colpo); e
le revisioni, fatte con più revisori in parallelo, hanno preso meno tempo dei 4-5 giri a documento contati.

## gstack e revisori

- Piano: `plan-eng-review` + revisore esterno, 2 giri, ultimo PULITO (`gstack/01-plan-eng-review.md`).
- Codice: `review` completa con `--all-specialists` (9 specialisti) + revisore esterno, 6 giri (4 sul codice
  intero, 2 sui due script aggiunti dopo), ultimo PULITO (`gstack/02-review-codice.md`).
- Questo documento: `review` sui file prodotti + revisore esterno nuovo a ogni giro, 5 giri e una rilettura,
  ultimo PULITO (`gstack/03-revisione-risultati.md`).
