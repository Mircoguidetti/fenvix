# Revisore esterno di EMULATORI.md (un'istanza nuova di Claude a ogni giro, solo file e domanda)

## Giro 1 (19/12/2026)

Esito: **NON PULITO** (0 CRITICO, 1 ALTO, 6 MEDIO, 5 BASSO). Ha rifatto i conti (uguali), riletto tutti i file del
repo citati e tutte le fonti web (uguali), cercato fonti contrarie sulle attese per l'emulatore (nessuna).
Le skill gstack dello stesso giro (`01-plan-ceo-review.md`, `02-review.md`): NON PULITO, 0 CRITICO, 3 ALTO, 3 MEDIO,
1 BASSO; l'istanza gstack non aveva lo strumento Agent, quindi gli specialisti sono stati applicati da lei sola.

Rilievi e cosa ho fatto (prima ho controllato ogni prova; tutte reggono):
- A1 (e gstack 3) ALTO: "S_c decide da solo" contraddetto da ANALISI.md e da §5. Corretto: S_c per il gruppo C, le tre
  misure di ANALISI.md per il posto in mezzo.
- gstack 1 ALTO: costo per ora usato come costo per test. Rifatto il conto (emulatore 21,6-50,4 volte più veloce):
  per lo stesso test l'emulatore costa 0,12-0,68 volte noi al prezzo medio. Programmi in `lab/.../costo_test.py` e
  `.awk` (uscite uguali). Il §1 punto 3 ora dice che la porta è il tempo, non il costo.
- gstack 2 / M5: verdetto "Sbagliato" su Etched. Corretto in "Non deciso dalle fonti".
- M1 / gstack 4: soglia 2,2 era di S. Corretto in 2,43 (1,58 a prezzo 0), `calcoli/uscita_costo.txt`.
- M2 / gstack 5: intervallo S_c ora 0,76-11,5.
- M3: "almeno 228-571 $" non è un minimo per test. Corretto ("un sistema Palladium"; lavori insieme sulla macchina).
- M4: aggiunta la fonte SemiEngineering 29/10/2020 (HPE "keep the emulator busy", Arteris 24 x 7), riletta da me.
- M6: aggiunta la riga Rizzatti (sotto 1 cent per porta, sotto 10 M$ per 1 miliardo), anche in `conti.py`/`.awk`.
- B1 / gstack 6: 50 M$ di SemiAnalysis era un esempio. Tolto dalla tabella come cliente, scritto come esempio.
- B2 / gstack 7: Wilson 2024 ora punta al PDF, dove le due frasi ci sono (lette con lo strumento).
- B3: la cartella `gstack/` ora c'è. B4: deepchip 580 ora RIPORTATO. B5: link al PDF Cadence aggiunto.

## Giro 2 (19/12/2026, revisore nuovo)

Esito: **NON PULITO** (0 CRITICO, 1 ALTO, 2 MEDIO, 6 BASSO). Conti rifatti (uguali), file del repo e fonti web
rilette (uguali); trovata in più una conferma Synopsys 21/10/2024 ("capacity is maxed out" nei picchi, DICHIARATO).
Skill gstack dello stesso giro (`03-…`, `04-…`): NON PULITO, 0 CRITICO, 1 ALTO, 1 MEDIO, 4 BASSO (specialisti
applicati da una sola istanza, senza Agent).

Rilievi (prove controllate da me) e correzioni:
- Revisore A1 ALTO: in regressione (w = 0) decide il costo della licenza per ora contro L*, non S_c; le soglie 1,58 e
  2,43 sono per w = 0,25. Prova: `../MERCATO.md` righe 300-308 e `calcoli/uscita_costo.txt`. Corretto in §1 punti 2 e 4
  e §5 (riga nuova: prezzo della licenza per ora, non pubblico).
- gstack A1 ALTO: il conto contro l'emulatore valeva solo con il banco riscritto; con lo stesso banco UVM l'emulatore va
  meno di 10 volte la simulazione (Mentor). Aggiunti `banco_uvm.py` e `.awk` (uscite uguali): emulatore più caro di noi
  per ogni S_c sopra 0,68-1,70. §1 punto 2 ora divide i due casi.
- Revisore M1: con l'hardware da comprare 0,14-2,04, segno non deciso: scritto. Revisore M2: Cadence e Metrics ora
  DICHIARATO/obiettivo, tolto "spesso". gstack M1: riga nuova in §5 sul prezzo dell'affitto dell'emulatore (non pubblico).
- Bassi: ammortamento 5-7 anni ora RIPORTATO (SemiAnalysis, frase riletta); 2% → 2,7%; Rizzatti pubblicato il
  24/02/2023; ZeBu Cloud "consumption-based", senza unità; intervallo S_c senza ESSENT e Snyder, scritto; hardware ZeBu
  con software Palladium, scritto; Metrics RIPORTATO anche in `conti.py`/`.awk`; "l'emulatore pieno è solo uno dei
  motivi" corretto; la nostra compilazione "ordine di grandezza", non misura diretta.

## Giro 3 (19/12/2026, revisore nuovo)

Esito: **NON PULITO** (0 CRITICO, 1 ALTO, 1 MEDIO, 1 BASSO). Conti, file del repo e fonti web rifatti e riletti
(uguali); nessuna fonte con tempi di attesa per l'emulatore. Skill gstack dello stesso giro (`05-…`, `06-…`): NON
PULITO, 0 CRITICO, 1 ALTO, 1 MEDIO, 1 BASSO, stesso problema visto da due lati (specialisti da una sola istanza).

Rilievi (prove controllate da me: frasi DVCon "two separate hierarchies", "5X", "around 10%" e scheda Palladium Z1
"2304 simultaneous users", "4MG job-size granularity", rilette con WebFetch) e correzioni:
- ALTO (tutti e due): `banco_uvm.py` usava "meno di 10 volte" come tetto fisso e l'ora del sistema intero per un test;
  il tetto è 1 diviso il peso del banco sulla CPU, e con N lavori insieme il costo per test si divide per N. Tolti
  `banco_uvm.py/.awk` e le uscite (git li tiene nella storia); §1 punto 2 ora dice che il costo per test contro
  l'emulatore non è deciso e non è un argomento di vendita; §1 punto 4: S_c decide due cose, non tre; §2 riga nuova
  sui lavori in parallelo; §4 riga Amdahl riscritta con il tetto giusto.
- MEDIO (rev.) / M1 (gstack): "almeno" senza riserva sulla condivisione: superato dalla stessa correzione.
- BASSO: compilazione dell'emulatore "ore" ora come in `ANALISI.md` (aperta sui blocchi); data di Rizzatti 2023 anche
  in §3.1, `conti.py`, `conti.awk` e uscite.

## Giro 4 (19/12/2026, revisore nuovo)

Esito: **PULITO** (0 CRITICO, 0 ALTO, 2 MEDIO, 3 BASSO). Skill gstack dello stesso giro (`07-…`, `08-…`): **PULITO**,
0 CRITICO, 0 ALTO, 0 MEDIO, 2 BASSO (specialisti da una sola istanza, senza Agent). Conti rifatti in tre modi (python,
awk, bc), fonti rilette, nessuna fonte con tempi di attesa per l'emulatore.

Correzioni (prove controllate da me, frasi rilette con WebFetch):
- M1: il conto per test usava un test che occupa tutto l'emulatore da 1 miliardo di porte, che noi non possiamo far
  girare. Aggiunto in `costo_test.py`/`.awk` il caso B (test della taglia di lr10, 2% della macchina piena): 0,0023-0,041
  al prezzo medio. §1 punto 2 ora dice che sui test della nostra taglia l'emulatore costa meno di noi, salvo banco UVM
  non portato (non misurato); il caso A resta come limite.
- M2: "quindi il lavoro di un team spesso non ci trova posto" ora è STIMATO e "a volte", con il rimando al §3.2.
- B1: l'autore di deepchip 580 stava valutando Metrics ("not running production projects with the simulator today").
- B2: titolo esatto del webinar "Cloud-Scale Emulation for Fast-Moving Startups".
- B3: S_c fino a 0,58-0,59 nelle altre combinazioni di `calcoli/uscita_costo.txt`.
- gstack B1: la riga sui lavori in parallelo è sostituita dal caso B, con etichetta. gstack B2: ipotesi dei due casi
  scritte in testa ai programmi.
- Aggiunta (segnalata dal revisore come utile, riletta da me): SemiEngineering 27/05/2021, la spesa per emulazione e
  prototipi ha superato quella per la simulazione RTL nel 4° trimestre 2018 (Siemens EDA), crescita 14-15% l'anno.

## Giro 5 (19/12/2026, revisore nuovo)

Esito: **NON PULITO** (0 CRITICO, 1 ALTO, 1 MEDIO, 2 BASSO). Skill gstack dello stesso giro (`09-…`, `10-…`): **PULITO**,
0 CRITICO, 0 ALTO, 2 MEDIO, 1 BASSO (lo stesso rilievo sulla fonte AMD/SiFive come MEDIO; specialisti da una sola istanza).

Correzioni (fonte riletta da me con WebFetch, frasi uguali):
- ALTO: fonte di clienti mancante, [Tech Design Forums 28/10/2021](https://www.techdesignforums.com/?p=10441), panel DVCon
  Europe: AMD "When a 5 billion-gate design comes on, it scatters the smaller ones", "You need to displace the smaller
  jobs to make way", "A cloud or burst model is something the industry clearly needs"; SiFive "You will never have
  enough emulators". Aggiunta in §1 (tabella e punto 1, al posto di "STIMATO: nessuna fonte lo dice") e in §3.1.
- MEDIO: Olix (round da 312 M$, nessun emulatore negli annunci, solo FPGA) e Fractile (720 M$, cocotb e Verilator) da
  `ANALISI.md` aggiunte al pezzo 4, con la cautela che un annuncio non prova cosa c'è in casa. Esito resta "Non deciso".
- BASSO: "$1.5B+" e quote attribuiti a SemiAnalysis (non a SemiEngineering); L* 3,61-9,10 con la sua condizione (Piano B,
  G = 20,6; con G = 2,30 58,78-189,60); "cliente" → "utente anonimo che lo valutava" anche in `conti.py`/`.awk` e uscite;
  §4 "Metrics (migliaia di lavori)" corretto.
- **Queste correzioni non sono ancora rilette da un revisore nuovo:** il giro 5 era l'ultimo permesso da CLAUDE.md
  ("se dopo 5 giri non è ancora pulito, mi fermo e lo dico a Mirco"). Il giro 6 parte solo con il sì di Mirco.

## Giro 6 (20/12/2026, revisore nuovo, con il sì di Mirco)

Esito: **PULITO** (0 CRITICO, 0 ALTO, 0 MEDIO, 3 BASSO). Skill gstack dello stesso giro (`11-…`, `12-…`): **PULITO**,
0 CRITICO, 0 ALTO, 1 MEDIO, 2 BASSO. Le correzioni del giro 5 sono giuste; fonti, file del repo e conti riletti e rifatti
(anche con bc). Nessuna fonte con tempi di attesa né con lavori spostati in simulazione.

Correzioni:
- MEDIO (gstack): "dove vadano quei lavori nessuna fonte lo dice" contraddetto da AMD ("Smaller jobs may be on a batch
  schedule to get on the system when they can"): i lavori piccoli aspettano il turno. Corretto in §1 punto 1, con
  rimando al punto 3 (l'attesa è RIPORTATA, il passaggio in simulazione è STIMATO).
- BASSI: "cioè della nostra taglia" ora STIMATO; Fractile "appena sopra l'intervallo"; "rilette dal giro 1" → "dai giri
  1-6"; SemiAnalysis 3-5 M$ comprende la manutenzione (non "si contraddice"); Metrics "SystemVerilog e VHDL".

## Giro 7 (20/12/2026, revisore nuovo, solo sulle correzioni del giro 6)

Esito: **PULITO** (0 CRITICO, 0 ALTO, 0 MEDIO, 3 BASSO). Skill gstack (`13-…`, `14-…`): **PULITO**, 1 BASSO. Frasi
di Tech Design Forums, SemiAnalysis, Siemens/Altair e Fractile rilette (uguali).
Correzioni dei bassi: storia delle riletture precisa (giri 4 e 5 hanno trovato due citazioni sbagliate, corrette);
SemiAnalysis 2-3 e 3-5 M$: la fonte non dice come stanno insieme; "aspettano" → "possono aspettare" (la fonte dice
"may be"); Fractile in `ANALISI.md` §4.3.

## Giro 8 (20/12/2026, revisore nuovo, solo sulle correzioni del giro 7)

Esito: **PULITO** (0 CRITICO, 0 ALTO, 0 MEDIO, 2 BASSO). Skill gstack (`15-…`, `16-…`): **PULITO**, 1 BASSO (lo stesso).
Le correzioni del giro 7 sono giuste (SemiAnalysis "does not explain how the two figures relate"; "may be"; §4.3). gstack
ha riletto anche deepchip 522, Synopsys 2024 ed Etched, PDF Wilson 2024, white paper Cadence: uguali.
Bassi: la frase sulla storia delle riletture saltava il giro 1 (link di Wilson 2024) e diceva "al giro 7 uguali" per tutte
le fonti mentre ne erano state rilette 4-9. Correzione: la frase ora dice solo che le frasi sbagliate trovate (giri 1, 4
e 5) sono corrette e rimanda a questo registro. **Questa sola frase non è stata riletta da un revisore nuovo:** non
porta fatti nuovi, rimanda al registro.
