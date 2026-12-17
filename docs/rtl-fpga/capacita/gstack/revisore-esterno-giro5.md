# Revisore esterno, giro 5: CAPACITA.md (17/12/2026)

Revisore indipendente (istanza di Claude nuova). Ho letto solo `CAPACITA.md`, `calcoli/` e i file di partenza; non
ho letto `gstack/`. Nessun file modificato oltre a questo. Nessuna compilazione del motore.

## Verdetto: PULITO

Zero CRITICO, zero ALTO provati. Un rilievo BASSO (un numero MISURATO del §6 preso dal campo sbagliato) e due punti
aperti BASSO. I numeri principali li ho rifatti dai file di partenza (non da `dati.txt`) con un mio programma e sono
uguali.

## Cosa ho fatto

1. Rieseguito i due programmi del lavoro: `python3 -I capacita.py dati.txt | diff - risultato_capacita.txt` e
   `awk -f capacita.awk dati.txt | diff - risultato_capacita_awk.txt`: nessuna differenza.
2. Scritto `/tmp/rev5/check.py`, che legge direttamente `sposta-64core-cpp.txt`, `t8-64core-k80.txt`,
   `catene-mux.txt` righe 74-81, `gemmini/risultati/compilatore-corsa*.txt` e rifà i conti. Risultati (tutti uguali
   al documento):
   - 64 core: 1.470.854 operazioni, carico 718; costo 8 FPGA 1,0767 × 1,0282 = 1,1071 (anche come 8 × FPGA più
     carica / chip = 1,1071); k 80 = 2.298 per core, fermato da `core 28: 2604 registri, più di 2.048`.
   - Tetto a 8 FPGA: 4.096 × 718,19 / 1.292 = 2.277. Tetti da 1 FPGA: Rocket 128 2.873, Gemmini 8×8 2.581, Gemmini
     16×16 2.137.
   - Porte per operazione 3,73-4,86; provato 5,48-7,15 M porte; limite di oggi 4,89 / 5,88 M operazioni; tetto C3
     4,85 / 5,83 M operazioni, 18,1-28,3 M porte; 1 FPGA livello B 0,41-0,90 M.
   - lr10: bisogno 1.936-2.296 (266 core) e 1.609-1.908 (320 core) operazioni per core.
   - Quota ripetuta 0,9934; core per FPGA con programma condiviso 319/383, 354/425, 375/450, 395/474.
   - Copie di Gemmini 16×16: 3 (266) e 4 (320). Rapporti: Samsung 35-181 volte, ZeBu 134-345 volte.
3. Controllato le fonti pubbliche (WebFetch/WebSearch, frasi qui sotto) e il codice del compilatore (solo lettura).

## Punti confermati

| Punto del documento | Prova |
| --- | --- |
| 8 FPGA VU47P in f2.48xlarge | aws.amazon.com/ec2/instance-types/f2: "powered by up to 8 AMD Virtex UltraScale+ HBM VU47P FPGAs"; tabella: 8 per f2.48xlarge |
| Provato: 64 core su 8 FPGA, 256 core per FPGA, 1,47 M operazioni (MISURATO) | `sposta-64core-cpp.txt` riga 2: "F = 8, k = 256 ... operazioni 1470854 -> 1504983" e confronto con l'interprete a 300 cicli |
| Limite di oggi: k 80 (2.298) si ferma sui registri | `t8-64core-k80.txt`: "ErroreCalendario: core 28: 2604 registri, più di 2.048" |
| Costo 8 FPGA 1,107 | somma per FPGA 1.583.657 = 1.504.983 + 78.674 copie; max 203.541; conto rifatto |
| Tetto 2.277 usa parole vere (NOP comprese) | `fpga_lenta.py` "per core max" = `info['istruzioni']` = `len(p)` del programma (`compila.py` riga 160) |
| Carichi a 1 FPGA (2.825, 1.902, 1.539, 2.092 e 1.710 fermati sui registri, 44-56 fermati sulle memorie) | `compilatore-corsa.txt` righe 4, 17, 23-27; `compilatore-corsa-2.txt` righe 3, 10 |
| Rocket piccolo a k 4: 4.177 parole su 4.096 | `catene-mux.txt` riga 19 |
| Parendi: lr10 e lr2 | arXiv 2403.04714: "Using a generic gate library, we estimated sr2 and lr2 to have about 200 and 320 thousand gates, respectively, while sr15 and lr10 have about 20 million gates (excluding SRAMs)"; tab. 3 "#I is the millions of x64 instructions per RTL cycle (Verilator)" lr10 5,12, lr2 0,09; "We use Verilator v5.006"; "lrN is similar to srN, but we use large cores with an FPU and VM" |
| Noi Verilator 5.054 | `fase2/risultati/istruzioni-verilator.txt` riga 2 |
| Manticore | arXiv 2301.09413 tab. 7: 545 LUT, 4 BRAM, 2 URAM, 1 DSP per core su U200; "The quantity of URAMs limits the number of cores to 398"; nota: "Out of 800 available URAMs, the cache requires four" |
| Gemmini fig. 6a | arXiv 1911.09925: "Spatial Array (16x16)" 116K µm², "Scratchpad (256 KB)" 544K, "CPU (Rocket, 1 core)" 171K, Intel 22FFL |
| ZeBu Server 5 | scheda Synopsys mar. 2023: "Max Capacity Up to 3.8 billion gates, single rack" (DICHIARATO) |
| FoldSim | arXiv 2611.26472: "with 4,096 logical Rocket tiles sharing just two physical copies"; "the 1,024-node datacenter uses 865 k versus 174 M" LUT; AMD Alveo V80 |
| NVDLA | WikiChip: configurazione grande 1.024 MAC int8, 2,4 mm², 16 nm; nessun numero di porte |
| Tenstorrent 120 tile | arXiv 2611.04740 (testo): "Hardware results are measured on a Blackhole accelerator which reports 120 Tensix tiles" (il nome "p150" non è legato al numero nel testo: dettaglio, non cambia nulla) |
| `SEND` con indirizzo assoluto del core | `contratti/ISA.md` riga 99: "`SEND #core, #rd, a` manda V[a] al registro rd del core `core`" |
| 2 URAM di dati per i chip con memoria da 64 KiB | `catene-mux.txt` riga 77: `mem/srams/mem` 524.288 bit = 64 KiB; `compila.py` `W_MAX` 32.768 parole |
| Core per FPGA 266/320/400/480, BRAM 420/504, LUT 2.392 | conti rifatti; dati VU47P in `PROGETTO-fase2.md` riga 22 |
| Samsung 1-2 miliardi di porte, non IA | `aziende-ai/FONTI-GREZZE.md` riga 58 e `ANALISI.md` righe 150-155 |
| Risposta alle 4 parti della domanda e a C3, C7 | presenti: §1-§4 (porte e core, 1 e 8 FPGA), §6 (programma condiviso e memoria usata), §7 (Gemmini, pezzo di chip IA non trovato, detto apertamente) |

## Punti corretti (con la prova)

### R1 (BASSO): la "memoria usata" del §6 conta il programma dal campo sbagliato

Il documento (§1 punto 8 e §6) dice, MISURATO: programma 18,4-20,0 Mbit per FPGA, "almeno il 72-73%" della memoria
usata, URAM di programma piene al 27,5-29,8%. Questi numeri vengono dal campo "istruzioni del programma" di
`catene-mux.txt` (es. 312.307 per la FPGA 0), che **non sono le parole del programma**.

Prova dal codice:
- `analisi/fpga_lenta.py` righe 91-92 stampa "istruzioni del programma" come `len(W.istr)`, cioè le istruzioni
  FNX-W della FPGA; "per core max ... media" invece è `info['istruzioni']`, che `compila.py` riga 160 definisce
  `{c: len(p) for (_f, c), p in prog.items()}`: le parole vere del programma di ogni core (NOP e SEND compresi).
- `calendario.py` riga 106: `if d['nome'] == 'SET': continue`: i `SET` di `W.istr` non diventano parole del
  programma.
- Controesempio con i numeri della FPGA 0 (`catene-mux.txt` riga 74): media 1.129 × 256 core = 289.024 parole, non
  312.307.

Con le parole vere (media × 256 × 64 bit, mio programma `/tmp/rev5/check.py`):

| | Documento | Corretto |
| --- | --- | --- |
| Programma per FPGA | 18,4-20,0 Mbit | **17,5-18,5 Mbit** |
| Programma / memoria usata (almeno) | 72-73% | **70-71%** |
| Programma / URAM di programma | 27,5-29,8% | **26,0-27,6%** |
| Dati / URAM di dati | 1,66-1,87% | 1,66-1,87% (giusto) |

Le conclusioni non cambiano (il programma resta circa 70% della memoria usata; la leva più grande resta quella dei
dati). Il tetto di 2.277 non è toccato: usa "per core max" (1.292), che sono parole vere. Il secondo modo (awk) non
l'ha visto perché legge lo stesso campo da `dati.txt`. Correzione: in `dati.txt` usare media × 256 (o, meglio,
rifare la somma di `len(p)` se si rilancia `fpga_lenta.py`).

## Punti aperti (da decidere con una misura)

### A1 (BASSO): c'è una corsa salvata del 64 core fermata sui registri a 1.436 operazioni per core, non citata

Il documento dice (§1 punto 2): "Il limite esatto fra 718 e 2.298 non è misurato". `fase2/risultati/fra-fpga.txt`
riga 128 (MISURATO 16-17/12): "F=4, k 256 (1.024 core), tetto 8 GB: ErroreCalendario "core 194: 3082 registri, più di
2.048"", cioè 1.470.854 / 1.024 = **1.436 operazioni per core, fermata sui registri**.

Non ribalta la frase: quella corsa è con il compilatore di prima delle catene e dello spostamento e con F 4, e il
compilatore di oggi a 2.298 chiede 2.604 registri contro 3.082 di allora a 1.436, quindi è migliorato molto sui
registri. Ma è un dato salvato che va nella stessa direzione del §1 punto 5 ("è probabile che serva il salvataggio
dei registri") e della nota del §1 punto 3 ("un chip più grande potrebbe fermarsi prima"). Proposta: citarlo come
"con il compilatore di prima"; il limite vero con il compilatore di oggi resta O2.

### A2 (BASSO): lr2 "0,09 M" è arrotondato

Parendi tab. 3 dà lr2 = 0,09 M istruzioni x86 per ciclo (due cifre). Se il valore vero è fra 0,085 e 0,095, le porte
per operazione di lr2 vanno da 3,53 a 4,68 (invece di 3,73-4,42), quindi il minimo dell'intervallo potrebbe scendere
da 3,73 a circa 3,5. Non è un errore del documento (usa il numero pubblicato); è un limite in più del ponte, già
coperto da O3 (porte del nostro Rocket con Yosys).

## Nota sui punti STIMATI

Le parti più forti del documento (lr10 "ci sta a 320 core, al bordo a 266" dopo il salvataggio dei registri; +20-41%
con il programma condiviso; +57-58% con la memoria dati diversa per core) sono STIMATE e scritte come tali, con le
condizioni (sintesi del core, corsa O2, cambio dell'ISA, memoria più grande di lr10 entro 64 KiB). Non ho trovato
dati salvati che le smentiscano.

## Fonti lette

- [arXiv 2403.04714 (Parendi)](https://arxiv.org/pdf/2403.04714)
- [arXiv 2301.09413 (Manticore)](https://arxiv.org/pdf/2301.09413)
- [arXiv 1911.09925 (Gemmini)](https://arxiv.org/pdf/1911.09925)
- [arXiv 2611.26472 (FoldSim)](https://arxiv.org/pdf/2611.26472)
- [arXiv 2611.04740](https://arxiv.org/pdf/2611.04740)
- [Scheda ZeBu Server 5, mar. 2023](https://origin-www.synopsys.com/content/dam/synopsys/verification/technical-papers/zebu-server5-spec-mar2023.pdf)
- [WikiChip NVDLA](https://en.wikichip.org/wiki/nvidia/microarchitectures/nvdla)
- [AWS EC2 F2](https://aws.amazon.com/ec2/instance-types/f2/)
