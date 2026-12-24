# Memo: il debug come motivo per scegliere il nostro simulatore su FPGA

Data: 15/12/2026. Metodo: gstack `office-hours` (fasi 2.75 panorama, 3 premesse, 4 alternative), letto dal commit
`f0b7675` di github.com/garrytan/gstack (in questa sessione gstack non era installato: le sezioni sono state lette e
seguite a mano, non eseguite dagli script). Revisione esterna: in fondo.
Stato: BOZZA. Niente codice. Il piano `docs/rtl-fpga/PIANO-v4.md` non cambia: questo memo propone, Mirco decide.

Etichette: MISURATO (misurato da noi), RIPORTATO (letto in una fonte, con link), DICHIARATO (scritto da un venditore
su se stesso), STIMATO (calcolo o giudizio nostro, con il motivo).

## Cosa vendiamo e a chi (riga obbligatoria prima dei numeri)

Ore di simulazione RTL più veloci di Verilator, dentro la CI, a startup di chip (RISC-V, AI) che usano Verilator e non
comprano emulatori (da `PIANO-v4.md`, riga 35). Questo memo aggiunge: **con le forme d'onda complete attorno a ogni
errore**. Ogni numero fuori da questa riga non conta.

## Stile Olix

Mercato già validato: il debug a visibilità completa lo vendono già Palladium (Cadence), ZeBu (Synopsys), Veloce
(Siemens), a prezzi non pubblici. Attacco diverso: non un emulatore da milioni, ma un motore su FPGA in affitto che dà
le forme d'onda solo dove servono (attorno all'errore).

## 1. Panorama (fase 2.75)

| Strumento | Velocità | Cosa vedi quando un test fallisce | Fonte |
|---|---|---|---|
| Verilator, SoC Rocket/BOOM grandi | 0,2-9,3 kHz | tutto, ma più lento con le tracce | RIPORTATO, [Parendi tab. 3](https://arxiv.org/pdf/2403.04714) |
| Simulazione software di BOOM **con forme d'onda** | 200 Hz; avvio di Linux (circa 700 M cicli) = 41 giorni | tutto | RIPORTATO, [tesi Kim 2019](https://www2.eecs.berkeley.edu/Pubs/TechRpts/2019/EECS-2019-57.pdf) |
| FPGA classiche (HAPS) | 20-50 MHz per SoC complessi | migliaia di segnali per FPGA, fino a milioni di cicli; cambiare segnali = ricostruire l'FPGA, "ore" | DICHIARATO, [Synopsys 1](https://www.synopsys.com/blogs/chip-design/rtl-debug-fpga-prototyping-challenges.html), [Synopsys 2](https://synopsys.com/blogs/chip-design/finding-hardware-bugs-faster.html) |
| Emulatori (Veloce) | 400 kHz nel caso d'esempio | tutto; generare dati di debug rallenta "fino a 100 volte"; replay con forme d'onda su una corsa già fatta | DICHIARATO, [Mentor](https://www.techdesignforums.com/practice/?p=9464), [Siemens](https://www.siemens.com/en-us/products/ic/hav/veloce-workflow-acceleration/) |
| DESSERT (Berkeley, ricerca, FPGA nel cloud AWS F1) | 52,7 MHz Rocket senza controlli; 52,6 con asserzioni; 21,3 con confronto del log | finestra di 1024 cicli prima dell'errore, con tutte le forme d'onda, rigiocata in software | RIPORTATO, [articolo CARRV 2018](https://carrv.github.io/2018/papers/CARRV_2018_paper_10.pdf) |
| FERIVer (ricerca, Zynq piccola) | 20-35 volte Verilator su PicoRV32 | solo i 31 registri del processore, poi rigioca in Icarus e fa la VCD | RIPORTATO, [arXiv 2504.05284](https://arxiv.org/pdf/2504.05284) |
| Manticore (ricerca, motore a processori su FPGA, come il nostro) | batte Verilator in 8 benchmark su 9 | solo `$display`; forme d'onda "lavoro futuro" | RIPORTATO, [arXiv 2301.09413](https://arxiv.org/pdf/2301.09413) |

**Risultati di DESSERT (RIPORTATO, CARRV 2018):** bug trovati dopo 1,9 miliardi di cicli (3,4 min), 14,9 miliardi
(9 min), 62,6 miliardi (22,2 min), 473,7 miliardi (164,6 min); tutti catturati e rigiocati "entro 3 ore" con due
istanze F1. A 200 Hz (simulazione software con forme d'onda) 473,7 miliardi di cicli sono 75 anni (STIMATO:
473,7e9 / 200 / 3,15e7 s all'anno = 75,1).

**DESSERT oggi (MISURATO in questa sessione):** nella documentazione di FireSim (clone del 11/12/2026, cartella
`docs/`) restano la sintesi delle asserzioni e dei printf, che citano DESSERT. La fotografia dello stato con replay non
compare: `grep -ri "snapshot|replay|scan chain"` sui documenti non trova nulla su questo. Conclusione: la parte più
utile di DESSERT non è un prodotto mantenuto. Non ho verificato il codice sorgente di FireSim, solo i documenti.

## 2. Premesse (fase 3)

1. **Il debug è il dolore principale.** Chi verifica passa più tempo a fare debug che in qualsiasi altra attività
   (RIPORTATO, [studio Siemens/Wilson](https://blogs.sw.siemens.com/verificationhorizons/2019/01/02/part-4-the-2018-wilson-research-group-functional-verification-study/), dato FPGA; la percentuale è in un grafico non letto).
   I chip giusti al primo tentativo sono il 14% nel 2024 e il 5% nel 2026 (RIPORTATO, [SemiEngineering](https://semiengineering.com/first-time-silicon-success-plummets), [Siemens 2026](https://blogs.sw.siemens.com/verificationhorizons/2026/09/08/the-2026-functional-verification-study/)).
2. **Il buco è tra due offerte:** veloce ma cieco (FPGA classiche, Verilator senza tracce) contro completo ma caro
   (emulatori). DESSERT mostra che si può stare in mezzo, ma non è un prodotto.
3. **Il nostro motore è adatto più di una FPGA classica.** Motivo: il chip del cliente diventa istruzioni del motore e
   lo stato (registri e memorie) sta nelle memorie del motore (`PIANO-v4.md`, righe 54 e 253). Leggerlo non richiede di
   ricostruire l'FPGA. STIMATO: non c'è ancora il core in RTL, quindi non è misurato.
4. **Abbiamo già i nomi giusti.** FNX-IR tiene per ogni registro il percorso gerarchico con lo stesso nome di Verilator
   (`contratti/FNX-IR.md`, riga 61), tranne i registri marcati `interno` (riga 53: ritardi aggiunti dal convertitore e
   registri senza nome in CIRCT), che vanno ricostruiti o lasciati fuori dalle forme d'onda; e il banco della fase 1 confronta tutto lo stato con Verilator a ogni ciclo:
   PicoRV32, 621.533 cicli uguali (MISURATO dal thread della fase 1, `STIMA-fasi-0-1.md` riga 71). Quindi una
   fotografia del nostro stato si traduce in nomi che Verilator e i visualizzatori capiscono.
5. **Il motore è deterministico.** Stesso stato iniziale, stessi ingressi → stessi cicli. Senza questo non si può
   rigiocare. STIMATO dal disegno (programma statico come Manticore), da provare con un test.

Cosa succede se non facciamo niente: il cliente trova l'errore veloce con noi, poi rifà tutto in Verilator con le tracce
per capire. Se l'errore è a 14,9 miliardi di cicli, a 9,3 kHz sono 18 giorni (STIMATO: 14,9e9 / 9270 / 86400 = 18,6).
La nostra velocità vale poco se il debug resta lì.

## 3. Alternative (fase 4)

**A. Rigiocare sul nostro motore (minima).** Il motore è deterministico: quando un test fallisce al ciclo N, si rilancia
lo stesso test, si corre veloce fino a N − 1024, poi il motore scarica tutto lo stato a ogni ciclo fino a N. Dallo stato
scriviamo noi il file di forme d'onda (FST/VCD), con i nomi di Verilator.
- Sforzo: S-M. Rischio: basso.
- Pro: niente Verilator nel replay; usa determinismo e nomi già pronti; costa solo quando un test fallisce.
- Contro: il replay dura quanto la corsa fino all'errore (per 473,7 miliardi di cicli: un'altra corsa intera); scaricare
  tutto lo stato a ogni ciclo è lento (quanto, dipende dalla dimensione dello stato: non misurato).

**B. Fotografie periodiche + replay in Verilator (architettura ideale).** Il motore salva lo stato ogni K cicli nella
DRAM della FPGA. All'errore si prende l'ultima fotografia prima di N, la si carica in Verilator (scrivendo i registri dal
banco, senza modificare Verilator) e Verilator rigioca gli ultimi cicli con le tracce.
- Sforzo: M-L. Rischio: medio (caricare lo stato in Verilator dall'esterno va provato; memorie grandi; ingressi del
  banco da registrare).
- Pro: il replay dura secondi, non una corsa intera; il cliente debugga nello strumento che conosce; è quello che fanno
  gli emulatori.
- Contro: costo delle fotografie durante la corsa; due simulatori che devono dare lo stesso stato (lo controlla già il
  banco della fase 1).

**C. Due corse sfasate, come DESSERT (laterale).** Due motori corrono lo stesso test, uno avanti di K cicli. Quando il
primo trova l'errore, il secondo si ferma prima e fornisce lo stato.
- Sforzo: M. Rischio: medio.
- Pro: nessuna fotografia periodica; provato da Berkeley su bug a 473,7 miliardi di cicli.
- Contro: costa il doppio delle FPGA per ogni test, sempre: va contro il punto 5 (costo prevedibile e basso).

**RACCOMANDAZIONE: A come primo passo, poi B.** A usa solo pezzi che abbiamo già (determinismo, nomi FNX-IR, confronto
con Verilator) e dà subito al cliente le forme d'onda attorno all'errore. B toglie il difetto di A (rifare tutta la
corsa) quando i test diventano lunghi. C costa il doppio sempre. *Deciso da Claude, da rivedere.*

Piano B se A non regge (scaricare lo stato a ogni ciclo è troppo lento): scaricare solo i segnali scelti dal cliente
(come le FPGA classiche, ma senza ricostruire l'FPGA), e rigiocare il resto in Verilator dalla fotografia (B).

## 4. Quando si fa

Non adesso. Il piano v4 ha prima le fasi 1-3 (compilatore, motore su 1 FPGA). Il test che conta si può fare **gratis**
già alla fine della fase 2, sul modello C++ del motore ciclo per ciclo (`PIANO-v4.md` riga 255): fermare al ciclo N,
scaricare lo stato, scrivere la FST, aprirla con GTKWave o Surfer e confrontarla con quella di Verilator.
Stima (STIMATO, da senior, lavoro per lavoro):
- scrittore FST dai nomi FNX-IR: 1 g (formato pubblico, libreria `fstapi` di GTKWave usata così com'è);
- rigioco deterministico sul modello C++ fino a N − 1024: 0,5 g (il modello esiste già a quel punto);
- confronto automatico con la FST di Verilator sugli stessi cicli: 0,5 g (riusa il banco della fase 1);
- prova su PicoRV32 e Rocket piccolo, correzioni: 1 g.
Totale circa 3 giorni, a 0 €. Sul motore vero (FPGA) la misura del tempo di scarico si fa in fase 3.

## 5. Cosa non so ancora

- Quanto è grande lo stato di Rocket grande (lr10) in byte: decide quanto costa scaricarlo a ogni ciclo. Si può
  contare dal FNX-IR quando il convertitore lo legge (fase 1, S8).
- Se Verilator accetta lo stato scritto dal banco su tutti i registri (serve per B). Non verificato.
- Quanto vale per il cliente: non si chiede ai clienti finché il prodotto non è pronto (regola del progetto).
