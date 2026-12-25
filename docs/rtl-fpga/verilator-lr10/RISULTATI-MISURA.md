# Verilator su lr10, misurato: 19,96 kHz (25/12/2026)

**Il numero vale. Il più veloce fra i Verilator provati, su un server da 64 core, fa 19,96 kHz su lr10, 2,15 volte i 9,27 dell'articolo di Parendi.** Per essere 5,5 volte più veloci servono quindi **109,8 kHz**, non 51. Con la stima di oggi il nostro motore arriva a **2,7-2,8 volte** a 210 MHz e a **3,2-3,4 volte** a 250 MHz, se in ogni FPGA stanno 324 core (non provato: il circuito di oggi ne tiene 127). Se lo scambio fra le FPGA non costasse niente, a 250 MHz arriverebbe a 4,1-4,3 volte.

**Cosa vendiamo e a chi:** ore di simulazione di chip più veloci di Verilator, ad aziende che fanno chip e oggi usano Verilator. Qui si conta solo la velocità sul chip lr10 (97 core), un chip alla volta, non il prezzo.

## Cosa ha verificato / cosa NON ha verificato
- **MISURATO (server AWS c8a.16xlarge, AMD EPYC 9R45 con 64 core veri, 25/12):** le velocità di Verilator. Le 114 righe originali sono in `lab/rtl-fpga/verilator-lr10/results/aws-c8a-2026-12-25.txt`.
- **MISURATO qui, gratis:** Verilator 5.006 contro 5.054, sul chip piccolo (§2).
- **RIPORTATO (Parendi, arXiv 2403.04714 v2, tab. 2 e 3, §6):** 9,27 e 6,27 kHz, processori, versione, compilatore.
- **STIMATO:** tutto quello che riguarda il nostro motore. I cicli vengono da `lab/rtl-fpga/lavori-lanciabili/synthesis_speed.txt`; il motore non ha mai girato con lr10 su 8 FPGA, 210 e 250 MHz sono ipotesi di clock, e 229,9 MHz viene da una sintesi di prova con 64 core, non con 324.
- **NON verificato:** quanto conta la versione di Verilator su lr10 con molti thread; la velocità su server con più di 64 core o su un server da 28-32 core di un cliente; il programma usato nell'articolo; quanto pesa ciascuna causa del raddoppio (§2).
- **Calcoli:** `read_c8a.py`, rifatto da capo in `read_c8a.awk`. Le 82 righe sono uguali (`results/aws-c8a-reading.txt`, si rifà con `compare_c8a.sh`).

## 1. Il numero vale?
**Sì.** Tutte le 58 corse hanno finito al ciclo giusto con le impronte giuste e non manca nessuna configurazione. Le regole scritte prima della misura danno (il numero: `PIANO.md` §3; il riferimento: `PIANO-97-CORE.md` §3, regola ancora da rivedere con Mirco; con il solo `PIANO.md` sarebbe 19,92, cioè 109,6 kHz):

| | kHz |
| --- | --- |
| Il numero: mediana delle 5 corse finali (da 19,79 a 20,08) | **19,92** |
| Il riferimento per il 5,5×: la mediana più alta di tutta la misura | **19,96** |
| La stessa configurazione nelle 3 corse della tappa delle opzioni (la riga `NO_PROFILES` del kit) | 19,73 |

È la configurazione guida-gcc con 64 thread, senza profili. Le sue 13 corse con lo stesso programma distano al massimo il 3,7%, sotto il limite del 10% della regola. Con clang, il compilatore consigliato dalla guida di Verilator, si ottiene 18,88.

**Che cosa può averlo gonfiato:**
- Il numero di thread e le opzioni sono i migliori fra quelli provati, ma le 5 corse finali sono nuove, quindi la fortuna della scelta non entra nel 19,92. Il 19,96 è per regola la più alta fra più mediane: può contenerne un po', ma dista solo lo 0,2%.
- L'accensione e il caricamento non sono nel tempo contato. È una scelta fissata prima, e favorisce Verilator.
- Servono tutti i 64 core del server per un solo test. Con 32 thread, a parità di opzioni, si perde circa un sesto (15,70 contro 18,93 kHz).
- Con tutti i 97 core del chip al lavoro la velocità è 19,42 kHz. Coppia per coppia la mediana è −2,2%, ma la regola scritta prima dice "non deciso". Per il 5,5× vale comunque il più alto dei due.

**Che cosa può averlo abbassato:**
- **Disturbi:** poco. I 50.000 cicli più veloci di tutta la misura fanno 20,13 kHz, appena lo 0,8% sopra il riferimento. Un disturbo uguale per tutta l'ora non si vedrebbe.
- **`thread-pgo` segnato UNSTEADY** (corse da 17,14 a 19,24): non cambia il numero, perché anche la sua corsa migliore sta sotto 19,96.
- **64 thread su 64 core:** non resta un core libero per il sistema, eppure 64 è il migliore dei nove numeri provati: 18,93 kHz contro 17,96 con 48. La curva sale ancora, ma piano. Un server con più core potrebbe fare un po' di più: **non provato**.
- **I profili con g++ non sono stati provati.** I profili sono stati fatti solo con clang, che senza profili è il 4,3% più lento di g++ (con le opzioni della guida). Un cliente che li mette insieme potrebbe superare 19,96.

Quindi 19,96 è un valore buono per il confronto, e gli errori possibili vanno più verso l'alto che verso il basso. **Non si trova niente che riporti Verilator vicino a 9,27.**

## 2. Perché è il doppio dell'articolo
**Lo stesso chip?** Quasi. Il sorgente è quello pubblico di Parendi per lr10, con la memoria esterna da 64 KiB invece di 128. L'articolo descrive lo stesso schema: griglia 10×10, 97 core grandi.
**Lo stesso programma?** Non si può stabilire: l'articolo non lo nomina. Il nostro è quello di serie nella demo pubblica di Parendi per lr10.

| | Articolo | Nostra misura |
| --- | --- | --- |
| Processore | Xeon 6348 (2021), 28 core e 42 MB di cache L3 per processore | EPYC 9R45, 64 core e 256 MB di L3 |
| Verilator | 5.006 (gennaio 2023) | 5.054 (novembre 2026) |
| Compilatore | g++ 10.5 | g++ 13.3, `-O3 -march=native` |
| Thread | 28, il migliore fra 2 e 32 | 64, il migliore fra 8 e 64 |

Il 2,15 si divide così. I primi due passi vengono dal giro largo, dove ogni prova è fatta una volta sola, e cambiano con il punto di partenza:

| Passo | Partendo da 32 thread | Partendo da 28 thread |
| --- | --- | --- |
| Noi contro i 9,27 dell'articolo: processore, versione, opzioni | × 1,69 (15,70 kHz) | × 1,40 (12,93 kHz) |
| Da lì a 64 thread | × 1,21 | × 1,46 |
| Da clang a g++ | × 1,04 | × 1,04 |
| Differenze fra corse uguali di tappe diverse | × 1,01 | × 1,01 |

- **Più thread:** contano da 1,21 a 1,46 volte. L'articolo prende il migliore fra 2 e 32 thread: da noi è quello a 32. La corsa a 28 è sospetta (§3). **Quale parte sia la più grande non è stabilito.**
- **Le opzioni:** con 64 thread quelle dell'articolo (`-O3`; il resto viene dal Makefile della demo di Parendi) fanno 16,25 kHz. Quelle della guida fanno 18,88 con clang (× 1,16) e 19,73 con g++ (× 1,21).
- **La versione di Verilator:** MISURATA qui, sul chip piccolo (3×3, 6 core) con 2 thread e le opzioni dell'articolo: la 5.054 va più veloce della 5.006 in 8 coppie su 8, da 1,22 a 1,78 volte, mediana 1,42 (`results/verilator-5006-5054.txt`; questo computer è disturbato, quindi la misura è larga). Su lr10 si è provato con 4 thread, ma la 5.006 vuole più dei 12 GB di memoria usabili qui e si ferma: **non misurato**. **IPOTESI:** se su lr10 valesse la mediana, versione (1,42) e opzioni (1,16 con clang) insieme farebbero × 1,65: più del × 1,40 a 28 thread e quasi il × 1,69 a 32. Con i valori estremi si va da 1,42 a 2,07, quindi non è una prova.
- **Il processore:** IPOTESI, non si può separare, perché non abbiamo né lo Xeon 6348 né l'EPYC 9554 dell'articolo. La cache grande da sola non basta a spiegarlo: anche l'EPYC 9554 dell'articolo ha 256 MB di L3, e con 32 thread fa 6,27 kHz. Qui l'EPYC 9R45, con 32 thread, ne fa 15,70, cioè **2,5 volte. Le cause di questo salto non le abbiamo stabilite.**
- **La memoria da 64 KiB e il programma:** IPOTESI che contino poco. La memoria è fuori dai core; e con il programma che fa lavorare tutti i 97 core la mediana delle coppie è −2,2%, non deciso.

## 3. Con la configurazione dell'articolo e con 28-32 core
| Verilator | kHz | 5,5 volte |
| --- | --- | --- |
| Il migliore (64 thread) | 19,96 | 109,8 |
| Opzioni dell'articolo, 64 thread (`PAPER`) | 16,25 | 89,4 |
| Opzioni della guida, 32 thread | 15,70 | 86,3 |
| Opzioni della guida, 28 thread | 12,93 | 71,1 |

Attenzione alle righe con 28 e 32 thread:
- sono **una corsa sola per ogni modo di mettere i thread** (qui la più veloce), con clang. Quella a 28 è sospetta: va più piano di quella a 24 (14,47) e balla da 9,27 a 14,83. Ma anche nell'altro modo 28 thread vanno un po' più piano di 24 (12,70 contro 12,94), quindi il calo può essere vero;
- vengono dallo stesso server da 64 core, usato in parte: un server da 32 core può avere un altro processore e un'altra cache, e **non l'abbiamo misurato**;
- le opzioni dell'articolo con 28-32 thread non sono state misurate.

## 4. Il nostro motore contro questo numero (STIMATO)
8 FPGA, 324 core l'una, invii anticipati. "Volte" è il motore diviso Verilator a 19,96 kHz. I due valori sono i due allungamenti del programma del file della sintesi (1,024 e 1,07).

| | 210 MHz | 229,9 MHz (sintesi di prova con 64 core) | 250 MHz |
| --- | --- | --- | --- |
| Scambio per otto FPGA | **2,83** - 2,71 | 3,10 - 2,97 | **3,37** - 3,22 |
| Limite: lo scambio non costa niente | 3,59 - 3,44 | 3,93 - 3,76 | **4,27** - 4,09 |

Vale solo se 324 core stanno in ogni FPGA e reggono quel clock, se lo scambio fra 8 FPGA dura quanto stimato (mai misurato) e se il chip gira da solo, senza un banco di prova che interviene a ogni ciclo. Il circuito sintetizzato, con lo scambio, ne tiene al più 127. Con le modifiche E2 e K1 ce ne stanno 324 sulla carta (Block RAM al 92%), ma nessuna sintesi l'ha provato. I cicli dello scambio sono quelli a 250 MHz: a 210 e 229,9 MHz ne servono un po' meno, quindi lì le volte con lo scambio per otto sono un po' basse; sopra i 250 ne servono di più.

**I due conti del coordinatore sono confermati:** circa 2,8 volte a 210 MHz e al massimo circa 4,3 a 250 MHz con lo scambio gratis. Con gli invii alla fine, invece che anticipati, lo scambio per otto dà meno: da 2,14 a 2,20 a 210 MHz, da 2,55 a 2,62 a 250.

**Che cosa vuol dire per il 5,5×:**
- A 250 MHz un ciclo del chip deve costare al massimo **2.277 cicli** del motore. Oggi la stima è 3.717-3.884, e 2.931-3.062 anche con lo scambio gratis. Quindi migliorare solo lo scambio non basta.
- Con i cicli di oggi servirebbero almeno 408-426 MHz; con lo scambio gratis 322-336. La tabella di marcia dice che il motore non passa i 250.
- Contro le opzioni dell'articolo (16,25 kHz) a 250 MHz siamo a 4,1 volte, contro 32 thread a 4,3, contro 28 thread a 5,2, sempre con lo scambio per otto e l'allungamento più piccolo. **Nessuno arriva a 5,5.** Con lo scambio gratis si passa solo contro la corsa sospetta a 28 thread (6,6); contro 32 thread si arriva a 5,4.
- **L'obiettivo 1 di `PIANO-v4.md`**, 3 volte il miglior Verilator, passa da 27,8 a **59,9 kHz**. A 250 MHz la stima lo supera (64,4-67,3 kHz), a 229,9 MHz è a cavallo (59,2-61,9), a 210 MHz no (54,1-56,5).

I documenti che usano ancora 9,27 kHz come "miglior Verilator" vanno letti con questo numero nuovo: i loro "volte" si dividono per 2,15.

## 5. La spesa vera (STIMATA dal tempo di accensione)
**Fra 3,63 e 5,67 €**, IVA compresa, a 3,89 € l'ora. Il minimo è 56 minuti: accensione alle 10:45, fine della misura alle 11:41 (ora italiana). Il massimo è 87 minuti, cioè la raccolta delle 12:12 che l'ha trovata già spenta. L'ora esatta dello spegnimento non è nelle righe; la cifra vera la dice solo la fattura di AWS. Il tetto approvato era 22,39 €. Non è rimasto acceso niente. Gli orari e la macchina spenta sono RIPORTATI dalle scritte di CloudShell incollate da Mirco: non sono nelle 114 righe.

## 6. Revisioni
| Giro | gstack `review` completa | Revisore esterno | Dopo |
| --- | --- | --- | --- |
| 1 | 0 critici, 0 alti, 3 medi, 8 bassi: **PULITO** (`gstack/36`) | 0 critici, **1 alto**, 1 medio, 4 bassi: NON PULITO (`gstack/37`) | corretti tutti nei file di questo lavoro; le righe 103 e 139 di `TABELLA-DI-MARCIA.md` sono segnalate al coordinatore. Alto: "più thread è la parte più grande" si reggeva su una corsa sospetta. I numeri principali non sono cambiati |
| 2 | 0 critici, 0 alti, 0 medi, 3 bassi: **PULITO** (`gstack/38`) | 0 critici, 0 alti, 1 medio, 5 bassi: **PULITO** (`gstack/39`) | corretti tutti. Medio: in cima c'era solo il caso migliore della stima del motore |
| Rilettura delle ultime correzioni | non rifatta: nel giro 2 aveva trovato solo bassi | 0 critici, 0 alti, 0 medi, 2 bassi: **PULITO** (`gstack/40`) | corretti con le frasi proposte dal revisore |
