# Verdetti del revisore esterno (nuova istanza di Claude, solo file e domanda)

## Giro 1 (17/12/2026, circa 13:47-13:52 UTC, 4,4 min)
**NON PULITO**: 0 CRITICO, 2 ALTO, 2 MEDIO, 4 BASSO.
- ALTO 1: I4 non fattibile come scritta: memorie con contenuto da file fuori supporto (`contratti/FNX-IR.md` §5,
  `fase1/fnxir/converti.py` righe 975-977); piano B cita male S8h (ROM messa nell'RTL con `WithBootROMFile`).
- ALTO 2: 2.000 kHz è la riga "FPGA" (24 h) della tabella I di Samsung, non Palladium Z2; con solo Palladium
  21,6-50,4 volte, non 21,6-71,9.
- MEDIO 1: "12 su 13 hanno l'emulatore" e "Le altre hanno già ZeBu o Palladium": il CSV dà 11/13 (10 senza Taalas);
  Olix nomina solo il prototipo su FPGA. Il vecchio `testbench-clienti/aziende.csv` ha Olix emulazione=1.
- MEDIO 2: "SV-UVM solo su VCS" falso: `[frameworks.uvm]` ha `tools = ["vcs", "verilator"]`.
- BASSO: tabella IV 780-1.400 kHz; "più chip" incoerente fra Cerebras (1 senza fonte) e Groq (n, ma ISCA descrive
  il C2C); citazioni non testuali di Olix e Groq ("to the cycle" riguarda la stima delle prestazioni); Positron UVM 0
  nel CSV contro "n" nel testo.
- Controllato e giusto: script rilanciati (uscite uguali), citazioni Synopsys/Etched, SambaNova, Fractile,
  Tenstorrent, EPCC, Cadence, TNW, Chips and Cheese, Cerebras, Taalas; file del repo citati; `dividi_fpga` accetta
  già una divisione data (`fissa=`).

## Giro 2 (17/12/2026, circa 14:00-14:04 UTC, 3,2 min)
**NON PULITO**: 0 CRITICO, 1 ALTO, 3 MEDIO, 2 BASSO.
- ALTO: le "60 h" di r7i.8xlarge sono un budget di noleggio (PIANO.md:117, costi_piano.py:16, costi_v4.py:24,
  PIANO-v4.md:411 "ne servono 256"), non la durata di una compilazione: N* = 0 e "l'emulatore vince sempre" poggiano
  su un numero letto male.
- MEDIO: I5 "Per chi" con Cerebras (multi_chip n) e senza Groq (1); Samsung: tutti i numeri usati sono di emulazione
  a livello di porte, non "una parte"; il secondo calcolo delle ore dichiarato non esiste.
- BASSO: Positron "non tile ripetute" contro CSV = 1; "Palladium Z2" nella tabella I è una deduzione.
- Controllato e giusto: conti rilanciati, coppie della tabella IV di Samsung, CSV = tabella, file del repo, motivo
  per togliere I4, fattibilità di I1-I3, I5-I7 (converti.py accetta `--top`), citazioni Synopsys/Etched.

## Giro 3 (17/12/2026, circa 14:10-14:15 UTC, 4,8 min)
**PULITO**: 0 CRITICO, 0 ALTO, 2 MEDIO, 3 BASSO.
- MEDIO: la nota "Olix emulazione = 1 sbagliato" nel vecchio CSV è sbagliata (lì la colonna è "emulazione o
  prototipo FPGA", `mappa.py:21`); i 754,9 s di Verilator sono due compilazioni (`prova_rocket.py:131-137`).
- BASSO: rapporto 64 core / 1 core con il compilatore di oggi 12-15 volte (157,3-168,1 s, `catene-mux.txt`); la
  somma 0,61-0,75 h unisce corse diverse; schede e liste "Per chi" non coincidono del tutto (SambaNova in I6, Groq,
  Lightmatter, Celestial).
- Controllato e giusto: tutti gli script, i numeri del testo, CSV = tabella, liste "Per chi" di I1, I5, I7, Samsung,
  60 h come budget, tempi nostri, fonti web principali, fattibilità delle prove.

## Giro 4 (revisore esterno nuovo, solo file e domanda)

**NON PULITO**: 0 CRITICO, 1 ALTO, 1 MEDIO, 2 BASSO.
- ALTO: il conto "finestra" confrontava blocchi con la compilazione dell'emulatore su un chip intero (Samsung) e ometteva i numeri pubblici Cadence (Z1 140 milioni di porte/ora; Z2 10 miliardi in meno di 10 h). Correzione: conto "finestra" tolto; §1 punto 3 riscritto (fonti in contraddizione, tre misure che mancano); numeri Cadence in `conta.py` punto 3 e in FONTI-GREZZE.md.
- MEDIO: le 60 h di PIANO-v4.md:411 sono un budget di macchina con 2,5 giorni di calendario, non un tempo di compilazione. Correzione: testo riscritto.
- BASSO: titolo di I6 senza SambaNova; nel §6 mancava il caso cocotb. Corretti.
Le correzioni passano al giro 5 (skill gstack + revisore nuovo).

## Giro 5 (revisore esterno nuovo, solo file e domanda, senza leggere gstack/)

**PULITO**: 0 CRITICO, 0 ALTO, 1 MEDIO, 1 BASSO.
- MEDIO: la soglia "86-105 milioni di porte" usava solo Palladium Z1; con Z2 (10 miliardi in meno di 10 h) è 612-753 milioni. Corretto in §1 punto 3 e in `conta.py`/`conta.awk` punto 3.
- BASSO: Groq secondo la fonte resta indipendente (11/13 con Groq). Nota aggiunta nel §2.
Nello stesso giro la skill gstack ha trovato 1 ALTO (core di Parendi = N × N − 3), corretto. Le correzioni del giro 5 non sono ancora state rilette da un revisore nuovo: siamo al quinto giro, il limite di CLAUDE.md.
