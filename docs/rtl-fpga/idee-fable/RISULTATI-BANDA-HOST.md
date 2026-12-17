# Risultati: banda verso l'host e CPU dell'host per le copie spente (17/12/2026)

Seguito di `RISULTATI-TEST3-DUE-ROCKET.md` (proposto lì; sì di Mirco, 17/12 07:30 UTC). Costo 0 €. Programma:
`lab/rtl-fpga/idee-fable/banda_host.py`, rifatto in un secondo modo in `banda_host_verifica.sh` (l'insieme dei valori
riscritto da capo senza `knockout.py`, stessa definizione; conti in awk per tutti i 18 casi; confronto automatico con
il JSON, si ferma se differiscono); uscite in `lab/rtl-fpga/idee-fable/risultati/banda-host.{json,txt}` e
`banda-host-verifica.txt` (18 casi uguali).

## Cosa ha verificato / cosa NON ha verificato

- Verificato (MISURATO): quanti valori e bit ogni copia spenta manda all'host a ogni ciclo (295 valori, 1.892 bit,
  rifatto in due modi), con quante parole se ogni valore si mette in parole da 32 o 64 bit.
- RIPORTATO (fonti in fondo): la shell della F2 parla con l'host con PCIe 4.0 x8 e con un bus PCIM da 512 bit a
  250 MHz; f2.6xlarge ha 1 FPGA e 24 vCPU; sulla F2 il motore DMA XDMA non è supportato, quindi i dati verso l'host
  passano da PCIM (la logica nostra scrive nella memoria dell'host).
- STIMATO: clock del motore 250-500 MHz e 266 core per FPGA (dai piani); la banda PCIe utile senza intestazioni
  (15,75 GB/s, tetto teorico; con circa 24 byte di intestazione per pacchetto da 256 byte, circa 14 GB/s, STIMATO); la CPU che serve all'host (vedi sotto).
- NON verificato: la banda PCIM vera su una F2 (non c'è un numero pubblicato nelle pagine AWS lette; si misura nella
  fase 3a); la velocità di Verilator su una parte sola del chip; la CPU della F2 (la velocità di Verilator è di
  questa macchina).

## In breve

**Sì, la banda basta, con molto margine.** Con il caso migliore del test (24 copie spente da 11 core su una FPGA) le
copie mandano all'host **0,39-0,78 GB/s** con i bit stretti, cioè **2,5-5% della PCIe** della F2 (clock 250-500
MHz). Anche nel caso peggiore, ogni valore in una parola da 64 bit, si arriva a 3,9-7,9 GB/s, cioè 25-50%. E l'host
per far girare in ritardo i moduli spenti dovrebbe usare circa **1,6-3,2 thread su 24 vCPU** (STIMATO). Quindi lo
scambio con l'host non toglie il guadagno di 1,18 del test precedente; resta da misurare sulla F2 vera.

## Cosa si conta

- Cicli simulati al secondo per FPGA = copie × f / VCPL, con copie = 266 // k (MISURATO il VCPL, STIMATI f e 266).
- Banda = bit per ciclo × cicli al secondo. Tre modi di impacchettare: bit stretti (1.892), ogni valore nelle sue
  parole da 32 bit (9.920 bit) o da 64 bit (19.008 bit). Dei 295 valori, 201 sono da 1 bit: per questo le parole
  costano 5-10 volte i bit stretti.
- Thread dell'host = cicli al secondo / velocità di Verilator sui soli moduli spenti. Quella velocità è STIMATA:
  Verilator sul Rocket grande intero fa 170 kHz su un thread di questa macchina (MISURATO in `fase2/NUMERI.md`); i
  moduli spenti sono il 16,15% delle istruzioni (45.483 contro 38.138 a k = 16), quindi circa 1,05 MHz se il lavoro
  di Verilator è in proporzione.

## Numeri

| caso | cicli simulati al secondo per FPGA | GB/s bit stretti | parti della PCIe | GB/s parole da 64 | thread dell'host |
|---|---|---|---|---|---|
| k = 11, 24 copie, 250 MHz | 1,66 M | 0,39 | 2,5% | 3,94 | 1,6 |
| k = 11, 24 copie, 375 MHz | 2,49 M | 0,59 | 3,7% | 5,91 | 2,4 |
| k = 11, 24 copie, 500 MHz | 3,32 M | 0,78 | 5,0% | 7,88 | 3,2 |
| k = 10, 26 copie, 500 MHz | 3,27 M | 0,77 | 4,9% | 7,78 | 3,1 |

Gli altri k fino a 16 (12, 13, 14, 16; il 15 non è stato provato) stanno tutti sotto: tabella in
`risultati/banda-host.txt`. I k più grandi misurati (20, 24, 32, 64, 128) danno meno cicli al secondo e quindi meno
banda: 0,13-0,55 GB/s a 500 MHz con i bit stretti (conto del revisore, giro 3).

## Rischi che restano

1. **PCIM vera:** il tetto di 15,75 GB/s è teorico. Anche se la banda vera fosse un quarto (circa 4 GB/s, STIMATO
   prudente), i bit stretti userebbero il 20% al massimo; le parole da 64 bit no (fino a 7,9 GB/s). Quindi i valori
   vanno spediti stretti, e la logica che li impacchetta va messa nel motore: è lavoro della fase 3, non misurato.
2. **Regole di PCIM** (pagina della shell): solo scritture piene da 512 bit, nessun pacchetto oltre un confine di
   4 KB, timeout di 8 µs per canale. Non cambiano la banda ma vanno nel progetto del motore (fase 3).
3. **Lavoro del motore per spedire:** i 295 valori sono già uscite del programma compilato, quindi il loro costo
   dentro il motore è nel VCPL misurato; il modo di portarli dalla griglia a PCIM non c'è ancora.
4. **CPU dell'host:** la stima in proporzione può sbagliare (la FPU in Verilator può costare più o meno del suo
   16%). Anche se costasse 4 volte tanto, servirebbero circa 13 thread su 24 vCPU;
   ma 24 vCPU sono probabilmente 12 core fisici, quindi lì la velocità per thread calerebbe (NON verificato).
5. **Con 8 FPGA (f2.48xlarge)** ogni FPGA ha la sua PCIe e 24 vCPU (192 / 8): il conto per FPGA resta uguale.

## Verdetto

Lo scambio con l'host **non annulla** il guadagno di 1,18-1,19: banda 2,5-5% della PCIe con i bit stretti, CPU
dell'host 1,6-3,2 thread su 24 (STIMATO). Il guadagno resta "utile" con la regola del piano. Prossimo passo, se
Mirco vuole: misurare un carico diverso con un modulo che si sveglia, per sapere quanto spesso serve il ritorno
all'intero (test 3, rischio 3), STIMATO 3 ore, 0 €.

## Fonti

- Shell F2, interfacce (PCIe 4.0 x8, PCIS e PCIM a 512 bit, clock 250 MHz):
  https://awsdocs-fpga-f2.readthedocs-hosted.com/latest/hdk/docs/AWS-Shell-Interface-Specification.html
- Istanze F2 (f2.6xlarge 1 FPGA, 24 vCPU; f2.48xlarge 8 FPGA, 192 vCPU): https://aws.amazon.com/ec2/instance-types/f2/
- XDMA non supportato sulla F2:
  https://awsdocs-fpga-f2.readthedocs-hosted.com/latest/hdk/cl/examples/cl-dram-hbm-dma/README.html
- Cercato senza trovarlo: un numero misurato di banda PCIe o DMA sulla F2 (esempio CL_MEM_PERF: solo HBM, 400+ GB/s):
  https://awsdocs-fpga-f2.readthedocs-hosted.com/latest/hdk/cl/examples/cl-mem-perf/README.html

## Revisione

Giro 1: skill gstack `review` completa con tutti gli specialisti (testing + testing-reliability + performance +
maintainability + simplification; security + reliability + state-machines + data-migration + api-contract): 0
CRITICAL, 3 INFORMATIONAL corretti (il secondo modo riusava `ingressi_di`: ora riscritto da capo; copriva solo k = 11
e si confrontava a occhio: ora 18 casi con confronto automatico; lo script non si fermava sugli errori e usava un file
fisso in /tmp: ora `set -eu`, `mktemp`, controllo dei dati). Revisore esterno giro 1: PULITO, 0 rilievi; tre note
messe nel testo (intestazioni PCIe, regole di PCIM, core fisici). Giro 2: specialisti (tutte le liste in un agente): NO FINDINGS. Revisore esterno nuovo: PULITO, 0 rilievi; note: il
secondo modo conferma i numeri dato il modello, non il modello (scritto sopra: "stessa definizione"); "12-16"
diceva anche k = 15, mai misurato (corretto). Giro 3: revisore esterno nuovo PULITO (1 BASSO: la frase
sugli altri k taceva 20-128; corretta). Giro 4 (rilettura): revisore esterno nuovo PULITO, 0 rilievi.

Totale: 4 giri. Giro 1: 3 INFORMATIONAL (specialisti), revisore 0; giro 2: 0; giro 3: 1 BASSO; giro 4: 0. Esito: PULITO.
