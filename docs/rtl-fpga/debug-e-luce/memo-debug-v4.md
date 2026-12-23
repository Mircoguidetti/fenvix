# Memo: il debug come motivo per scegliere il nostro simulatore su FPGA (v4)

Data: 15/12/2026. Metodo: gstack `office-hours` (fasi 2.75 panorama, 3 premesse, 4 alternative), letto dal commit
`f0b7675` di github.com/garrytan/gstack (in questa sessione gstack non era installato: le sezioni sono state lette e
seguite a mano, non eseguite dagli script). Revisione esterna: giro 1 NON PULITO (10 rilievi), giro 2 NON PULITO (2 ALTO, 2 MEDIO, 2 BASSO), giro 3 **PULITO** (3 MEDIO, 2 BASSO, corretti); correzioni in fondo.
Stato: BOZZA. Niente codice. Il piano `docs/rtl-fpga/PIANO-v4.md` non cambia: questo memo propone, Mirco decide.

Etichette: MISURATO (misurato da noi), RIPORTATO (letto in una fonte, con link), DICHIARATO (scritto da un venditore
su se stesso), STIMATO (calcolo o giudizio nostro, con il motivo).

## Cosa vendiamo e a chi (riga obbligatoria prima dei numeri)

Ore di simulazione RTL più veloci di Verilator, dentro la CI, a startup di chip (RISC-V, AI) che usano Verilator e non
comprano emulatori (`PIANO-v4.md`, riga 35). Questo memo aggiunge: **con le forme d'onda complete attorno a ogni
errore**. Ogni numero fuori da questa riga non conta.

## Stile Olix

Mercato già validato: il debug a visibilità completa lo vendono già Palladium, ZeBu, Veloce (prezzi non pubblici) e, in
cloud, VeriFire (sotto). Attacco diverso: motore su FPGA in affitto, senza sintesi a ogni modifica del chip, che dà le
forme d'onda solo dove servono (attorno all'errore).

## 1. Panorama (fase 2.75)

| Strumento | Velocità | Cosa vedi quando un test fallisce | Fonte |
|---|---|---|---|
| Verilator, SoC Rocket grandi (sr15, lr10), senza tracce | 0,33-9,27 kHz | tutto, ma più lento con le tracce (di quanto: non trovato) | RIPORTATO, [Parendi tab. 3](https://arxiv.org/pdf/2403.04714) |
| Simulazione software di BOOM **con forme d'onda** | 200 Hz; avvio di Linux (circa 700 M cicli) = 41 giorni | tutto | RIPORTATO, [tesi Kim 2019](https://www2.eecs.berkeley.edu/Pubs/TechRpts/2019/EECS-2019-57.pdf) |
| FPGA classiche (HAPS) | 20-50 MHz per SoC complessi | migliaia di segnali per FPGA, fino a milioni di cicli; cambiare i punti di sonda = ricompilazione incrementale; ricostruzione completa = ore; GSV fotografa tutto lo stato, ma fermando il clock ciclo per ciclo | DICHIARATO, [Synopsys 1](https://www.synopsys.com/blogs/chip-design/rtl-debug-fpga-prototyping-challenges.html), [Synopsys 2](https://synopsys.com/blogs/chip-design/finding-hardware-bugs-faster.html) |
| Emulatori (Veloce) | 400 kHz nel caso d'esempio | tutto; generare dati di debug rallenta "fino a 100 volte"; replay con forme d'onda su una corsa già fatta | DICHIARATO, [Mentor](https://www.techdesignforums.com/practice/?p=9464), [Siemens](https://www.siemens.com/en-us/products/ic/hav/veloce-workflow-acceleration/) |
| **VeriFire** (SilverLining EDA, AWS F1/F2, servizio) | "fino a 1 milione di volte" rispetto a 125 Hz; "typically 10x"; costruzione 30 min su F2 | "100 percent visibility"; rigioca i test falliti in simulazione; debug con GDB, breakpoint, passo-passo, log. Le forme d'onda non sono nominate | DICHIARATO, [AWS 2024](https://aws.amazon.com/blogs/industries/awsec2fiandverifire), [AWS 2025](https://aws.amazon.com/blogs/hpc/how-to-migrate-a-verifire-emulator-design-from-f1-to-to-f2-instances) |
| DESSERT (Berkeley, ricerca, AWS F1) | 52,7 MHz Rocket senza controlli; 52,6 con asserzioni; 21,3 con confronto del log | finestra di 1024 cicli prima dell'errore, con tutte le forme d'onda, rigiocata in software | RIPORTATO, [CARRV 2018](https://carrv.github.io/2018/papers/CARRV_2018_paper_10.pdf) |
| FERIVer (ricerca, Zynq piccola) | 20-35 volte Verilator su PicoRV32 | solo i 31 registri del processore, poi rigioca in Icarus e fa la VCD | RIPORTATO, [arXiv 2504.05284](https://arxiv.org/pdf/2504.05284) |
| Manticore (ricerca, motore a processori su FPGA, come il nostro) | batte Verilator in 8 benchmark su 9 | solo `$display`; forme d'onda "lavoro futuro" | RIPORTATO, [arXiv 2301.09413](https://arxiv.org/pdf/2301.09413) |

**DESSERT, risultati (RIPORTATO, CARRV 2018):** bug trovati dopo 1,9 miliardi di cicli (3,4 min), 14,9 miliardi
(9 min), 62,6 miliardi (22,2 min), 473,7 miliardi (164,6 min); tutti catturati e rigiocati "entro 3 ore" con due
istanze F1. È deterministico grazie alla trasformazione FAME1; gli autori notano che sui prototipi FPGA i bug possono
dipendere dai ritardi di DRAM e I/O dell'host. A 200 Hz (software con forme d'onda) 473,7 miliardi di cicli sono 75 anni
(STIMATO: 473,7e9 / 200 / 3,1536e7 s all'anno = 75,1).

**DESSERT oggi (MISURATO in questa sessione):** nella documentazione di FireSim (clone dell'11/12/2026, `docs/`)
restano sintesi delle asserzioni e dei printf, che citano DESSERT. Fotografia dello stato con replay: non compare
(`grep -ri "snapshot|replay|scan chain"`). Non ho verificato il codice sorgente, solo i documenti.

**VeriFire è già nel nostro piano** (`PIANO-v3.md` riga 49, `MAPPA-REPO.md` sezione 6.3) come concorrente. Metodo: chip
messo direttamente sulla FPGA, quindi una costruzione (30 min su F2, DICHIARATO) a ogni modifica. Regola del progetto:
un concorrente che vende lo stesso servizio è un buon segno (`MAPPA-REPO.md` sezione 6.2), non un motivo per fermarsi.

## 2. Premesse (fase 3)

1. **Il debug è il dolore principale.** Chi verifica passa più tempo a fare debug che in qualsiasi altra attività
   (RIPORTATO, [studio Siemens/Wilson](https://blogs.sw.siemens.com/verificationhorizons/2019/01/02/part-4-the-2018-wilson-research-group-functional-verification-study/), dato FPGA; la percentuale è in un grafico non letto).
   Chip giusti al primo tentativo: 14% nel 2024, 5% nel 2026 (RIPORTATO, [SemiEngineering](https://semiengineering.com/first-time-silicon-success-plummets), [Siemens 2026](https://blogs.sw.siemens.com/verificationhorizons/2026/09/08/the-2026-functional-verification-study/); non ricontrollati dal revisore).
2. **Il posto in mezzo non è vuoto, ma è poco occupato.** Tra "veloce ma si vede poco" e "si vede tutto ma costa
   milioni" ci sono VeriFire (servizio, visibilità dichiarata, chip sulla FPGA) e DESSERT (ricerca, non mantenuto).
   Nessuna delle fonti lette descrive un servizio che consegni le forme d'onda complete della finestra dell'errore
   senza sintesi a ogni modifica. STIMATO: su VeriFire ho letto solo due pagine AWS.
3. **Il nostro motore non ha bisogno di sintesi a ogni modifica del chip.** Il chip del cliente diventa istruzioni del
   motore; la sintesi è solo per il core del motore (`PIANO-v3.md` riga 40: "compilazione in minuti, non ore di sintesi
   a ogni modifica, come FireSim", vantaggio **da dimostrare in fase 4**). Che lo stato si possa leggere dalle memorie
   del motore senza toccare l'FPGA è STIMATO dal disegno a processori (come Manticore, che legge i registri dalla DDR
   per `$display`, RIPORTATO): nel piano non è scritto, va messo nel progetto del core (fase 3).
4. **Abbiamo già i nomi giusti e un ricalcolatore.** FNX-IR tiene i registri con il percorso gerarchico di Verilator
   (`contratti/FNX-IR.md`, riga 61), tranne quelli `interno` (riga 53). L'interprete FNX-IR ricalcola ogni filo da
   registri, memorie e ingressi (i fili però oggi non hanno nome, vedi A), ed è uguale a Verilator su PicoRV32 per 621.533 cicli (MISURATO, `STIMA-fasi-0-1.md`
   riga 71). Limite: in FNX-IR non esistono X e Z (riga 26); dove Verilog ha X, noi mostriamo un valore fisso.
5. **Il determinismo va costruito, non è gratis.** Il motore da solo è deterministico per costruzione (programma
   statico). Ma i testbench veri arrivano in fase 5 (`PIANO-v4.md` righe 337-351: C++/DPI sulla CPU che parla con le
   FPGA come i bridge di FireSim) e le 8 FPGA si parlano solo attraverso la memoria dell'host (riga 42). Serve quindi
   **registrare gli ingressi** che il motore riceve dall'esterno (testbench, host) nella finestra, come fa DESSERT.

Cosa succede se non facciamo niente: il cliente trova l'errore veloce con noi, poi rifà tutto in software con le tracce.
Un bug a 14,9 miliardi di cicli (BOOM, DESSERT) a 200 Hz con forme d'onda sono 862 giorni (STIMATO: 14,9e9 / 200 /
86400 = 862); anche senza tracce, al miglior Verilator multithread su un Rocket grande (9,27 kHz) sono 18,6 giorni
(STIMATO: 14,9e9 / 9270 / 86400). Basi diverse (BOOM e Rocket): sono ordini di grandezza, non una misura.

## 3. Alternative (fase 4)

**A. Una fotografia + ricalcolo nel nostro interprete (minima).** Al ciclo N − 1024 il motore scarica **una volta**
registri e memorie; per i 1024 cicli registra solo gli ingressi esterni. L'interprete FNX-IR riparte da quella
fotografia, rigioca i 1024 cicli e calcola ogni filo; noi scriviamo la FST di registri, memorie e porte di primo livello, con i
nomi di Verilator (in FNX-IR il percorso usa `/`, Verilator usa `.`: mappatura banale). Per arrivare a N − 1024 si rilancia il test. Il rilancio è fedele solo se il banco è deterministico
(test sintetizzabili, senza DPI: prima versione) oppure se si registrano **tutti** gli ingressi esterni dal ciclo 0,
perché durante la prima corsa N non si conosce. Con B il rilancio sparisce.

**Nomi dei fili (rilievo giro 2).** Oggi in FNX-IR hanno un nome solo ingressi, registri, memorie e uscite; le
operazioni sono numeri (`%ID`, `contratti/FNX-IR.md` righe 36-44) e il convertitore appiattisce la gerarchia
(strada FIRRTL, riga 103; sulla strada Verilog si deduce dalla riga 60). Quindi oggi A dà forme d'onda complete di **registri, memorie e porte di primo livello**, con i nomi di Verilator; i
fili combinatori e le porte dei sottomoduli si ricalcolano ma senza nome. Per averli col nome serve una versione nuova del contratto (nome
facoltativo sulle operazioni, preso dai nomi che CIRCT conserva: non verificato quanti ne conserva).
- Sforzo: M. Rischio: medio (registrazione degli ingressi; X mostrate come valori fissi; registri `interno`; un solo
  clock e niente reset asincrono in FNX-IR, righe 18 e 113: un SoC con più domini di clock non si ricalcola).
- Pro: niente Verilator nel replay; usa interprete, nomi e confronto già fatti in fase 1; si scarica lo stato una
  volta, non a ogni ciclo.
- Contro: senza fotografie periodiche, il rilancio dura quanto la corsa fino all'errore; le X non si vedono.

**B. Fotografie periodiche + replay (architettura ideale).** Come A, ma il motore salva lo stato ogni K cicli nella DRAM
della FPGA, così il replay parte da poco prima di N senza rifare la corsa. Il replay può avvenire nel nostro interprete
(come A) o in Verilator, che ha già il salvataggio e ripristino (`--savable`, VerilatedSave/VerilatedRestore,
RIPORTATO dal revisore, da verificare): bisogna tradurre la nostra fotografia nel suo formato senza modificare
Verilator.
- Sforzo: M-L. Rischio: medio.
- Pro: replay in secondi; in Verilator il cliente vede anche le X e usa lo strumento che conosce.
- Contro: costo delle fotografie durante la corsa (dimensione dello stato non misurata); il formato di `--savable`
  non è pubblico come contratto.

**C. Due corse sfasate, come DESSERT (laterale).** Due motori corrono lo stesso test, uno avanti di K cicli; quando il
primo trova l'errore, il secondo fornisce lo stato.
- Sforzo: M. Rischio: medio.
- Pro: nessuna fotografia periodica; provato da Berkeley su bug a 473,7 miliardi di cicli.
- Contro: costa il doppio delle FPGA per ogni test, sempre: va contro il costo prevedibile e basso (punto 5 della
  conversazione con Mirco, non delle premesse).

**RACCOMANDAZIONE: A come primo passo, poi B.** A usa i pezzi che abbiamo già (interprete, nomi FNX-IR di registri e
memorie, confronto con Verilator) e scarica lo stato una sola volta. B toglie il rilancio quando i test diventano lunghi.
C costa il doppio sempre. *Deciso da Claude, da rivedere.*

Piano B se la registrazione degli ingressi non regge (troppi dati dall'host): limitare la prima versione ai test
sintetizzabili, senza DPI (è già la voce B della fase 5, `PIANO-v4.md`), dove gli ingressi esterni sono pochi.

## 4. Quando si fa e cosa prova

Non adesso: il piano v4 ha prima le fasi 1-3. Un primo test **gratis** si può fare alla fine della fase 2 sul modello
C++ del motore (`PIANO-v4.md` riga 255): fotografia al ciclo N − 1024, ricalcolo nell'interprete, FST, confronto con la
FST di Verilator sugli stessi cicli (bit X esclusi, come la regola P1 della fase 1).

**Cosa NON prova** (rilievo 9 del revisore): sul modello C++ il determinismo è garantito per costruzione, quindi non
prova la premessa 5; non misura il tempo di scarico sulla FPGA (fase 3) né le 8 FPGA collegate dall'host (fase 4);
non prova i testbench DPI (fase 5). Prova solo che fotografia + ricalcolo danno le stesse forme d'onda di Verilator.

Stima del test gratis (STIMATO, da senior, lavoro per lavoro):
- scrittore FST dai nomi FNX-IR, fili combinatori compresi: 1 g (libreria `fstapi` di GTKWave usata così com'è);
- fotografia e ripartenza dell'interprete da uno stato dato: 0,5 g (l'interprete esiste; serve l'ingresso di stato);
- registrazione e riproduzione degli ingressi del banco, solo per la finestra di 1024 cicli: 0,5 g (il banco della
  fase 1 già li genera). Registrare dal ciclo 0 su corse lunghe (fino a 473,7 miliardi di cicli) non è stimato né
  dimensionato: si decide in fase 5 con i testbench veri;
- confronto automatico con la FST di Verilator, bit X esclusi, registri `interno` dichiarati: 1 g;
- prova su PicoRV32 e Rocket piccolo, correzioni: 1 g;
- nomi dei fili in FNX-IR (contratto nuovo, convertitore, interprete): 1,5 g (rilievo giro 2), **valida solo se CIRCT
  conserva i nomi** dopo l'appiattimento (non verificato); se no, piano B: nomi solo per registri, memorie e porte;
- dallo stato del modello C++ del motore (memorie dei core) a registri e memorie FNX-IR: 0,5 g (rilievo giro 2);
- due FST di Verilator per la regola P1 (x-assign 0 e 1): 0,5 g (il banco fa già le due corse, serve la traccia);
- revisioni gstack e revisore esterno: 1 g (in fase 1 il tempo vero è andato soprattutto lì, `STIMA-fasi-0-1.md`).
Totale circa 7,5 giorni, 0 €. Le parti vere (FPGA, host, DPI) vanno stimate dentro le fasi 3-5 quando esistono.

## 5. Cosa non so ancora

- Dimensione dello stato di Rocket grande (lr10) in byte: decide il costo di una fotografia. Si conta dal FNX-IR quando
  il convertitore lo legge (fase 1, S8).
- Se `--savable` di Verilator permette di caricare uno stato fatto da noi senza modificarlo. Non verificato.
- Come VeriFire mostra la "100 percent visibility" (forme d'onda o solo GDB/log): lette solo due pagine AWS.
- Quanto vale per il cliente: non si chiede ai clienti finché il prodotto non è pronto (regola del progetto).

## 6. Correzioni dopo il revisore esterno, giro 1

| # | Rilievo | Esito |
|---|---|---|
| 1 | CRITICO: VeriFire non citato | **accettato in parte**: aggiunto al panorama e alla premessa 2. Difesa: VeriFire era già nel nostro piano (`PIANO-v3.md` r. 49) e mette il chip sulla FPGA (costruzione a ogni modifica); non trovo forme d'onda nelle sue pagine. Il "posto vuoto" diventa "poco occupato". Non chiude l'idea (regola: concorrenti = buon segno) |
| 2 | ALTO: citazioni sbagliate premessa 3 | accettato: righe 54/253 non lo dicevano. Ora citata `PIANO-v3.md` r. 40; la lettura dello stato è marcata STIMATO, senza fonte nel piano |
| 3 | ALTO: determinismo e testbench | accettato: premessa 5 riscritta, ingressi registrati in A, piano B sui test sintetizzabili |
| 4 | ALTO: fili combinatori, `interno`, X | accettato: A ora ricalcola ogni filo nell'interprete; X e `interno` dichiarati |
| 5 | MEDIO: 0,2 kHz, BOOM in Parendi, basi mescolate | accettato: 0,33-9,27 kHz solo Rocket; conto rifatto con basi dichiarate |
| 6 | MEDIO: Synopsys citato male | accettato: ricompilazione incrementale, GSV aggiunto |
| 7 | MEDIO: `--savable` di Verilator; ingressi da registrare | accettato in B (da verificare) e in A |
| 8 | MEDIO: scaricare una volta, non a ogni ciclo | accettato: è il nuovo disegno di A |
| 9 | MEDIO: 3 giorni solo per la parte facile | accettato: scritto cosa non prova; stima rifatta a 4 g per il solo test gratis |
| 10 | BASSO: punto 5 confuso; nome | primo accettato; il nome resta "Mirco" (è il nome del progetto e di `PIANO-v4.md`) |

## 7. Correzioni dopo il revisore esterno, giro 2

| # | Rilievo | Esito |
|---|---|---|
| 1 | ALTO: i fili combinatori non hanno nome in FNX-IR | accettato (verificato, righe 36-44): A promette ora registri, memorie e porte; fili con nome = contratto nuovo, +1,5 g |
| 2 | ALTO: A si contraddice sul determinismo | accettato: rilancio fedele solo con banco deterministico o ingressi registrati dal ciclo 0 |
| 3 | MEDIO: un solo clock | accettato: aggiunto ai rischi di A |
| 4 | MEDIO: stima senza nomi, mappatura dello stato, due FST, revisioni | accettato: stima da 4 a 7,5 g |
| 5 | BASSO: 75,1 contro 75,2 | corretto: il conto usa 3,1536e7 s all'anno |
| 6 | BASSO: nome | resta "Mirco" |

## 8. Revisore esterno, giro 3: PULITO

3 MEDIO (testo vecchio sui nomi di ogni filo; "porte" = solo di primo livello; stima dei nomi e degli ingressi dal
ciclo 0 dipendente da punti non verificati) e 2 BASSO (riga 103 invece di 98-105; `/` contro `.`): tutti corretti
nel testo sopra.
