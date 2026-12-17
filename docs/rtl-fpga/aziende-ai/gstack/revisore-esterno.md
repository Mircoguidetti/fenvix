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
