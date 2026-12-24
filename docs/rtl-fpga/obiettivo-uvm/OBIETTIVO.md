# Obiettivo 2: con un banco UVM vero, battere Verilator e VCS su più core, in tempo e in costo (22/12/2026)

Base di `../PIANO-v4.md` §2 (obiettivo 2) e fase 5 ("Pacchetti UVM"). Se i due testi non sono d'accordo vale il piano.
Tutti i conti: `lab/rtl-fpga/obiettivo-uvm/soglie.py`, rifatti in un secondo modo in `soglie.awk` (uscite uguali).

**Aggiornamento del 24/12/2026:** le soglie di costo del §3 (2,45× compresa) sono superate da `COSTO-CLIENTE.md`, che usa la compilazione di lr10 misurata.
Il 2,45× è un pareggio, non un risparmio. **Mirco ha deciso il 24/12:** 4× il miglior Verilator per andare da un cliente, 5× VCS per vendere sul chip grande (`VELOCITA-SIMULATORI-A-PAGAMENTO.md`). Sono superati anche il test di riferimento del §3 (ora: una corsa per compilazione, almeno 4×) e la tabella del §4, che è per il 2,45× con il motore al 3×. Per il 4× con il motore al 5,5× il banco deve costare 2,75-4,17 volte meno se pesa il 20%, 11-17 se pesa il 50% (viaggio da 0 a 2,5 µs, STIMATO); con il motore al 3× non ci si arriva.

**Cosa vendiamo e a chi (solo per questo obiettivo):** ore di simulazione RTL più veloci del simulatore che il cliente usa
oggi, ad aziende con chip grandi e test UVM che durano ore o giorni.

## Cosa ha verificato / cosa NON ha verificato

- **Verificato:** i conti, in due modi; le cinque fonti web, rilette con uno strumento che riassume le pagine e non
  sull'originale (dal contenitore quei siti sono bloccati); che l'obiettivo non fosse già scritto altrove nel repository.
- **NON verificato:** la velocità di VCS con UVM, a uno o più core (serve una licenza); quanto rendono i pacchetti con il motore vero (prima misura in Verilator: `../uvm-packets/RISULTATI.md`);
  quanti clienti hanno test UVM di ore o giorni.

## 1. Perché il banco conta

Il banco UVM gira sulla CPU e frena qualunque motore: se pesa una quota b del tempo, il tetto è 1/b.

| Quota del banco | Tetto con motore infinito | Noi senza pacchetti, se il motore arriva al 3× |
| --- | --- | --- |
| 20% | 5× | 2,14× |
| 50% | 2× | 1,50× |
| 90% | 1,11× | 1,07× |

(STIMATO, viaggio host-FPGA a 0.) Quanto pesa davvero: "more than 50%", a volte più del 90%, per i banchi del 2017
(RIPORTATO, [EDN](https://www.edn.com/hardware-assisted-verification-from-its-dawn-to-systemverilog-uvm-and-transactors/)).
Il nostro banco di prova, che tocca il chip a ogni ciclo, arriva su lr10 al 20% con circa 4 agenti e al 50% con circa 21-22
(STIMATO da un costo MISURATO su PicoRV32 sulla prima CPU, `lab/rtl-fpga/g0-u0/agenti/RISULTATI.md`; sulla seconda CPU il
banco costa di più e, se il tempo di Verilator su lr10 resta fisso, bastano meno agenti).

## 2. Contro chi si misura

Stesso chip, stesse transazioni, stesso esito. Tempo = dal lancio del test al risultato, con la compilazione scritta a parte.

1. **Verilator multithread, il più veloce fra due modi:** con il banco di oggi, e con gli stessi pacchetti nostri (sono
   Verilog sintetizzabile, quindi il cliente potrebbe usarli lì, gratis). Se il banco non compila in Verilator, il banco
   sta nel simulatore del cliente e solo il chip in Verilator.
2. **VCS, il più veloce fra 1 core e più core con HyperSim, con e senza pacchetti.** Synopsys l'ha annunciato il 12/11/2026: "typically 4, 8, 12, or 16" core, stesso banco
   UVM, un'opzione in più nei comandi; nessun numero di velocità
   (DICHIARATO, [Synopsys](https://www.synopsys.com/blogs/chip-design/vcs-hypersim-scaling-soc-verification.html)).
   Quanto occupa la licenza: 8 ore a 9,27 kHz sono 267 milioni di cicli; Verilator a 1 thread su lr10 va a 0,45 kHz
   (RIPORTATO, `lab/rtl-fpga/dati/parendi_tab3.csv`) e il simulatore a pagamento, in GEM, da 1,09 a 24,26 volte più
   veloce, 3,20 in media (`../mercato/MERCATO.md` §4 e §6): una corsa a 1 core dura circa 52 ore con la media, da 7 a 151 ai
   due estremi, solo chip; con le fonti dove VCS è più lento di Verilator, di più (STIMATO).

"In tempo vinciamo" vale senza la compilazione. Contandola, con una corsa sola su lr10 si va in pari a
circa 1,8-3,4 ore di Verilator a 2,54× e 2,1-4,1 a 2,06× (STIMATO); sul test di riferimento da 8 ore vinciamo comunque.

**Il banco di confronto è già scritto bene.** In un esempio su Questa un pezzo di banco che lavora a ogni clock costa il 47%
di tempo in più, e riscriverne un pezzo ha reso 2 volte più veloci alcuni test di un SoC da circa 40 milioni di porte
(RIPORTATO, [Adva](https://dvcon-proceedings.org/wp-content/uploads/accelerating-rtl-simulation-techniques.pdf)). Quel
guadagno il cliente lo ha da solo: non si conta come nostro.

## 3. Quanto veloci per costare meno di Verilator

Formula e ingressi di `studi/prezzi/PREZZI.md` §3.3 (STIMATO). Il costo che conta è quello **tutto compreso**: macchine,
compilazione, nostro prezzo medio di 23 $/h e un quarto delle ore di lavoro passate ad aspettare (dalle 9 alle 17, dal lunedì
al venerdì). Sul test di riferimento si scrivono la durata in Verilator, l'ora di lancio e **quante corse si fanno con la
stessa compilazione**, perché la nostra compilazione è lunga.

Velocità minima, banco compreso, contro Verilator. "Media dei lanci" = ogni ora dalle 9 alle 16, dal lunedì al venerdì:

| Test in Verilator e compilazione | Lancio alle 9 | Media dei lanci |
| --- | --- | --- |
| 8 ore, lr10, 3 corse per compilazione | **2,3-2,4×** | **3,8-4,1×** |
| 8 ore, lr10, 1 corsa per compilazione | 2,6-3,1× | 4,5-5,8× |
| 8 ore, chip come il Rocket a 64 core, 1 corsa | 2,4× | 3,9-4,0× |
| 4 ore, lr10, 3 corse per compilazione | 2,4-2,7× | 2,9-3,3× |
| 16,5 ore, 64 core, 1 corsa | - | 6,7-6,9× |
| da 24 a 151 ore (ogni mezz'ora), 64 core, 1 corsa | - | 4,6-5,6× |

La compilazione nostra è 2.202-2.711 s sul 64 core (MISURATO, somma di corse diverse; Verilator 377 s, STIMATO;
`../aziende-ai/ANALISI.md` §1). Su lr10 nessuno l'ha misurata: 1,3-2,4 ore la nostra, 0,2-0,3 quella di Verilator (STIMATO,
2,16-3,22 volte il 64 core, dalle operazioni e dalla crescita vista in `lab/rtl-fpga/fase2/risultati/catene-mux.txt`; altre coppie di corse, con impostazioni diverse, danno fino a 4,4 volte). Le 60 ore
di macchina che il piano mette per il SoC grande in fase 4 sono un budget, non una misura. Il tempo vero lo dà N8, in fase 4:
se supera 2,4 ore queste soglie si rifanno.

- **Con i pacchetti che ci aspettiamo e a 23 $/h costiamo meno di Verilator solo in un caso stretto:** a 2,54× (§4), test da circa
  3-5 a 8-9 ore di Verilator, lanciati alle 9, su lr10 con 3 corse per compilazione. Con il lancio alle 11 il massimo scende a
  circa 6 ore. Con una corsa sola per compilazione, su lr10, nessuna durata conviene; nel caso migliore (2,68× e
  compilazione più corta) conviene da 6,2 a 8,1 ore.
- **Oltre le 10 ore vinciamo in tempo su Verilator, di solito non in costo.** Di notte e nel fine settimana la FPGA costa più della CPU.
- **Come si allarga il caso: prezzo o velocità.** Prezzo massimo a cui il cliente non perde, media dei lanci, compilazione del
  64 core: test da 4 ore 10,5-12,6 $/h a 2,54× e 19,0-21,6 a 3×; da 8 ore 2,1-3,0 e 8,4-9,4; da 16,5 ore nessun prezzo; da 24 a 151 ore, secondo la
  durata, da nessun prezzo a 5,3 a 2,54× e da 1,6 a 9,1 a 3×.
  Il prezzo lo decide Mirco dopo i numeri della fase 4.
- **Se nessuno aspetta mai**, un test solo chiede 5,55× anche regalando il nostro prezzo. Nelle **regressioni notturne**, dove
  Verilator gira a 1 thread su ogni core, servono 16,86× a prezzo 0 e 41,34× al prezzo medio (STIMATO, `PREZZI.md` §3.3): con
  il motore al 3× quel mercato non è nostro.
- **Contro VCS** si aggiunge la licenza: quando il banco gira nel VCS del cliente la licenza resta accesa anche con noi,
  quindi il risparmio è (S_c − 1) × L, con S_c = noi / VCS e L = costo della licenza per ora (`../mercato/MERCATO.md` §6). I
  conti a 1 core sono lì; a più core si fanno con licenza e tempi veri.

**Il test di riferimento, fissato prima di misurare:** 8 ore in Verilator, lr10 (o un chip della stessa taglia), 3 corse per
compilazione, lancio alle 9, 23 $/h. L'obiettivo in costo è raggiunto se lì il costo tutto compreso è più basso, cioè circa da
2,45× in su. Accanto si scrive sempre il risultato in media sui lanci, così il caso favorevole non passa per la regola. Deciso
da Claude, da rivedere.

## 4. Cosa devono dare i pacchetti

Quante volte meno tempo di CPU deve costare il banco per arrivare a **2,45×**, la soglia di un test da 8 ore lanciato alle 9
con 3 corse per compilazione, contro Verilator **con gli stessi pacchetti**, il confronto più duro (STIMATO, motore al 3×,
costo dei pacchetti nel chip a 0):

| Quota del banco oggi | Viaggio 0 | 2,5 µs per ciclo (10 µs ogni 4 cicli) | 10 µs a ogni ciclo |
| --- | --- | --- | --- |
| 20% | 1,98 | 2,86 | impossibile |
| 50% | 7,91 | 11,46 | impossibile |
| 60% | 11,86 | 17,19 | impossibile |

- **I viaggi vanno raggruppati.** 2,5 µs vale con un agente, o con più agenti che mandano le transazioni insieme; molti agenti
  ciascuno per conto suo portano verso i 10 µs, dove non si arriva. È un requisito dei pacchetti.
- **Quanto ci aspettiamo:** l'unica stima che abbiamo è "circa un quarto dei passaggi" del banco
  (`lab/rtl-fpga/g0-u0/agenti/RISULTATI.md`, STIMATO). Se il banco costasse 4 volte meno, con il motore al 3× saremmo a
  2,54-2,68× con il banco al 20% e a 2,06-2,14× con il banco al 50% (viaggio da 2,5 µs a 0). Nel primo caso si supera 2,45×;
  nel secondo vinciamo in tempo su Verilator, non in costo.
- **Il margine del motore è piccolo.** Con pacchetti perfetti basterebbe 2,60× (viaggio 2,5 µs); con quelli che ci aspettiamo
  (4 volte meno, banco al 20%) servono 2,69-2,87×, e con il banco al 50% 3,84-4,22× (viaggio da 0 a 2,5 µs). Che lr10
  arrivi al 3× non è ancora sicuro: il margine (VCPL ammesso / VCPL stimato, sopra 1 ci arriva) va da 0,56 a 1,11 con il
  compilatore di oggi e, con A2, da 0,56 a 1,63 secondo quanto A2 toglie in lr10 (STIMATO a 250 MHz,
  `../fase3a/a2/RISULTATI-A2.md` §3; supera la stima 2,74-3,26× di `studi/prezzi/PREZZI.md` §5). Lo decide il FNX-IR di lr10.
- **Contro VCS non si sa.** A 1 core e senza pacchetti i conti di `../mercato/MERCATO.md` §6 vanno da 0,76× a oltre 11×,
  secondo la fonte e il chip.

Mentor, dividendo il banco in due sugli emulatori, ha avuto da 60 a 491 volte contro il
simulatore (RIPORTATO,
[articolo](https://dvcon-proceedings.org/wp-content/uploads/uvm-and-emulation-how-to-get-your-ultimate-testbench-acceleration-speed-up.pdf)):
dice che la strada esiste, non quanto daremo noi.

## 5. I test lunghi esistono?

Sì. Lo stesso articolo Mentor elenca nove chip con banchi "SystemVerilog and UVM": da mezz'ora a 151 ore di simulazione, tre
sopra le 50 ore (RIPORTATO; non dice quali dei nove usano UVM). Quanti clienti così ci siano non lo sappiamo. Su più core un altro articolo Mentor, su
Questa, ha avuto da 2,3 a 3 volte su processori e SoC e 1,3 su una memoria (tabella 2c), ma l'unico progetto indicato come OVM è andato
più piano, 1,2 volte (RIPORTATO,
[articolo](https://dvcon-proceedings.org/wp-content/uploads/verification-with-multi-core-parallel-simulations-have-you-found-your-sweet-spot-yet.pdf)).

## 6. Lasciato fuori, con il motivo

- "Verilator va 4-6 volte più veloce di VCS": riferito al coordinatore come il parere di una persona
  sola con un VCS vecchio; la fonte non è salvata nel repository, quindi non si usa. In `../mercato/MERCATO.md` §4 c'è
  una raccolta più larga dove le fonti si contraddicono: in GEM il simulatore a pagamento è in media 3,20 volte più veloce
  di Verilator a 1 thread, in ESSENT e Snyder è più lento (0,095-0,92 e 0,23-0,42).
- La velocità di VCS in kHz data da Gemini e ChatGPT: nessuna fonte.
