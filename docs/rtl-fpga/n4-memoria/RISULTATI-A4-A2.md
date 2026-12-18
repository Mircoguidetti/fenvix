# Risultati delle prove A4 e A2 (N4), 18/12/2026

Richiesta: Mirco, 18/12 12:59 UTC ("Sì ad A4 e A2 … O8 sì, O5 no per ora"). Piano: `PIANO-A4-A2.md`. Costo 0 €,
questa macchina. Programmi in `lab/rtl-fpga/n4-memoria/a4/` e `lab/rtl-fpga/n4-memoria/a2/`.

## Cosa ha verificato / cosa NON ha verificato

- **MISURATO:** A4 con due corse di Verilator 5.054 sul Verilog di lr10 di Parendi; A2 con Yosys 0.72 per
  UltraScale+ (celle dopo la sintesi).
- **RIPORTATO:** come Manticore porta i messaggi della rete nel banco dei registri (arXiv 2301.09413); quali FPGA ha il
  Vivado gratuito (pagina AMD "Vivado licensing options").
- **STIMATO:** i core per FPGA (formula del piano); la variante a doppia frequenza (non sintetizzata).
- **NON verificato:** i tempi (frequenza) di tutte le varianti: Yosys non piazza; i LUT che darebbe Vivado.

## A4: lr10 con il banco di prova a 64 KiB

(in corso)

## A2: quanti BRAM per core usa il banco dei registri

**Vivado:** non si può avere qui. La rete della sessione rifiuta www.xilinx.com, download.amd.com e www.amd.com (403),
serve un account AMD, e il livello gratuito di Vivado (BASIC) non ha le Virtex UltraScale+: le ha da CORE in su, a
pagamento; gratis ci sono le Kintex UltraScale+ KU3P e KU5P (RIPORTATO, pagina AMD "Vivado licensing options", letta
il 18/12). La sintesi è fatta con **Yosys 0.72** (`yowasp-yosys` da PyPI, versione fissata) con
`synth_xilinx -family xcup`: famiglia UltraScale+, gli stessi blocchi RAMB36E2 / RAMB18E2 della VU47P. Yosys conta le
celle; non piazza e non dice la frequenza.

**Cosa si sintetizza:** solo il banco dei registri del core: 2.048 registri da 17 bit (`V` 16 bit + `C`, `ISA.md`
§1), 4 letture per ciclo (`LUT` legge 4 registri), lettura sincrona. Il contratto chiede **2 scritture per ciclo**:
"una porta di scrittura dalla rete, oltre a quella della pipeline" (`ISA.md` §4 r. 122-123).

**Risultato (MISURATO, `a2/sintesi_a2.sh`, `risultati/a2-sintesi.txt` e `a2-*.stat`; nessuna memoria finita in
LUTRAM o flip-flop):**

| Variante | Scritture | BRAM da 36 Kb | LUT in più | FF | Core per FPGA (STIMATO) |
| --- | --- | --- | --- | --- | --- |
| 1. 4 copie da 1 lettura e 1 scrittura (come Manticore) | 1 | **4** (4 RAMB36E2) | 0 | 0 | **420 / 504** (tetto BRAM) |
| 2. Tabella "chi ha scritto per ultimo" (LVT), 2 banchi × 4 copie | 2 | **8** (8 RAMB36E2) | 10.814 | 2.052 | **95 / 114** (tetto LUT; BRAM 210 / 252) |
| 3. Banco diviso: registri 0-1.023 scritti dalla pipeline, 1.024-2.047 dalla rete | 2 | **4** (8 RAMB18E2) | 68 | 4 | **420 / 504** (tetto BRAM) |
| 4. 2 copie a frequenza doppia (non sintetizzata) | 1 | 2 (STIMATO) | — | — | 533 / 640 (tetto URAM), se i BRAM reggono il doppio della frequenza |

Core per FPGA = min(URAM, BRAM, LUT) (STIMATO, `a2/conti_a2.sh`, `risultati/a2-conti.txt`, due modi con gli stessi
numeri): URAM con O8 "1 core su 4" 533 / 640; BRAM floor(1.680 / b) e floor(2.016 / b); LUT con 1.303.640 LUT della
VU47P (`CAPACITA.md` §2) e 545 LUT per core di Manticore più i LUT in più della variante. Il secondo modo conta i BRAM
dalla forma dei blocchi (RAMB36E2 = 2.048 × 18, RAMB18E2 = 1.024 × 18): stessi numeri di Yosys.

**Cosa vuol dire:**
- Con il contratto di oggi (2 scritture) fatto nel modo diretto (variante 2) i core per FPGA scendono da 420 / 504 a
  **95 / 114**: la tabella LVT da 2.048 bit con 2 scritture e 4 letture costa circa 10.800 LUT per core (Yosys; Vivado
  può darne un numero diverso: il grosso viene dalla tabella in flip-flop, letta in 4 posti su 2.048 e scritta da 2 porte).
- Manticore non ha questo problema: i messaggi della rete diventano istruzioni `SET` scritte nella memoria di
  programma, quindi il banco ha una sola porta di scrittura (RIPORTATO, arXiv 2301.09413, app. A.2: "Each message is
  translated on the fly to a SET instruction and is written into instruction memory"; §5.1: "four write-mirrored and
  identical BRAMs"). `ISA.md` r. 126 dice "Differenza da Manticore: nessuna", ma la r. 123 (porta della rete in più) è
  una differenza.
- **Raccomandazione (decisione di Mirco, perché cambia il contratto `ISA.md` §4):** tenere 4 BRAM per core in uno di
  due modi. (a) Come Manticore: la porta della rete scrive nella memoria di programma come `SET` (1 scrittura nel
  banco, variante 1); costa un'istruzione per messaggio ricevuto. (b) Banco diviso (variante 3): i `SEND` scrivono solo
  nei registri 1.024-2.047, la pipeline solo in 0-1.023; nessuna istruzione in più, ma metà dei registri per ciascuno.
  Con tutti e due restano i 420 / 504 core per FPGA usati per O8. La variante 4 (2 BRAM) darebbe 533 / 640, ma solo se
  i BRAM reggono il doppio della frequenza del core: si vede solo con la sintesi vera della fase 3 (O1).

## Revisione

(in corso)
