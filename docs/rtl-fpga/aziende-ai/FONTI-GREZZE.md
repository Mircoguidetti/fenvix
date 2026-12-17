# Note grezze delle fonti (lette il 17/12/2026), base di ANALISI.md
## Etched
- wafer.substack breaking-down-etcheds-sohu: 20x H100 DICHIARATO; 500k tok/s llama70B 8 chip DICHIARATO; 144GB/chip; brevetti US20240378175A1 (chip identici affiancati, array 100x100 -> 100x400), US20240419516A1 (systolic + circuito attenzione, HBM dedicata). Nodo e area non detti.
- Emulation Engineer HAPS (jobs.primary.vc/companies/etched/jobs/81280202): "Own HAPS bring-up", "partitioning, multi-FPGA timing closure, clocking, memory mapping, and full-chip assembly", "Stand up new subsystem configurations so more of the chip is available to software earlier", "Trace issues across FPGA boundaries with waveform capture", ZeBu/Palladium/Veloce preferred, Verdi/SimVision; pain: "Close timing on a partition that doesn't want to close".
- Formal Verification DV (jobs.primary.vc/.../82249255): JasperGold/VC Formal/Questa Formal; scope "compute arrays, DMA engines, NoCs, memory systems, PCIe, Ethernet"; "deep corner-case bugs", "proof convergence".
- aziende.csv: UVM principale, builtin 6461601 "Proficiency with UVM and SystemVerilog".
## SambaNova
- arXiv 2405.07518 SN40L: TSMC 5nm; 2 die per socket; 1040 PCU + 1040 PMU per socket; 520 MiB SRAM; 64 GiB HBM; fino a 1,5 TiB DDR; nodo 8 socket.
- SambaNova Senior Principal HW Emulation Engineer (jobs.abven.com/companies/sambanova-systems-2/jobs/90329119): "Palladium, Veloce, or Zebu", "Depth on Cadence Palladium"; "scenarios that simulation cannot reach in useful time"; "Our software teams bring up drivers, runtime, and compiler against the emulation model months before silicon"; "When the model is fast, accurate, and available, three organizations move faster; when it is not, they wait"; "profile and remove bottlenecks in models, transactors, and testbench collateral so turnaround stays fast"; "reproduce post-silicon issues on emulation when lab debug needs a controllable, fully visible model"; "co-emulation infrastructure"; FPGA prototyping/partitioning preferred.
- SambaNova DV engineer (.../90433780): SV+UVM richiesti; chip-level control/init, clocking, recovery; "Claude/AI tools" preferiti.
## Fractile
- greenhouse 4874020101: "Cocotb (used for all our testbench collateral), Verilator, Icarus Verilog"; UVM/SystemC desiderabili; Bazel; formal; SVA.
- DCD gen 2025: in-memory compute; 23 dipendenti ott 2024; seed 15M$; test chip TSMC; "100x faster, 10x cheaper" DICHIARATO; solo simulazione allora.
- TechCrunch 11/11/2026: Series C 720M$; DRAM impilata sopra ogni chip; "pivot"; primi chip e sistemi 2027.
## Tenstorrent
- riscv.org blog 08/2024: Blackhole 768 RISC-V core (titolo Register).
- arXiv 2611.04740 (Wolfpine, EPCC): Tensix tile = L1 SRAM + 5 baby RISC-V (2 data movement + 3 TRISC) + coprocessore; p150 con 120 tile funzionanti; ttsim = simulatore C++ interno, bit-exact, senza trace/dump.
- Cadence ChipStack case study: "over 60% of the engineering hours spent developing a chip go toward design verification" (DICHIARATO Cadence); 104h -> <20h formal.
- Verification kit 12/09/2022: Whisper ISS lockstep con RTL, "compatible with emulation and FPGA".
- Emulation validation lead (utoronto 51112239): "Palladium, Veloce, ZeBu, HAPS, custom FPGA emulation solutions", "commercial and open-source emulation platforms", "deploy workloads ranging from operating systems to applications", "Improve on emulation performance".
- GitHub tt-oca-harness (Apache 2.0, beta 22/10/2026, full 01/2027): smc_sim_cfg.toml: default_framework = "cocotb" (cocotb/PyUVM), default_tool = "verilator", tools vcs/verilator/xcelium; SV-UVM via --framework uvm su VCS; stubs prim_sync3 per Verilator (CDC, X); tt-oca-harness-aou/hw/ip/aou/dv/uvm_dpi_verilator.cc. Anche rv_tester (SV+C++), tt-riscv-dbg CI Verilator, tt-opentitan.
- aziende.csv: UVM, greenhouse 5004671007.
## Positron
- Register 04/02/2026 (tollbit.theregister.com/2026/02/04/positron_hbm_no_need): Asimov LPDDR5x 864GB->2,3TB per chip via CXL; ~3 TB/s (stima autore); systolic 512x512 a 2 GHz (DICHIARATO), core Armv9 (non RISC-V); 400 W; 16 Tbps chip-chip; Titan = 4 chip; fino a 4096 Titan in mesh; spedizione "next year" (2027).
- EETAsia 26/02/2025: Atlas = 4 FPGA Altera Agilex-7M, 32GB HBM2e ciascuna; ASIC solo LPDDR, campioni Q1 2026, TSMC N5 Arizona (considerato).
- Lead Emulation Engineer (builtin 8431701, tolto 24/04/2026): Palladium Z1/Z2/Z3, SCE-MI e DPI per co-simulazione/emulazione ibrida, Verdi/SimVision; PCIe Gen6/7, 112G, Ethernet, DDR, AXI/NoC; dolori: partizione e compilazione su Palladium multi-rack, "runtime predictability and compile efficiency at multi-billion-gate scale", firmware e OS bring-up mesi prima del tape-out. (parafrasi della pagina, non citazione)
## Olix
- careers digital-design-verification-engineer: SV/UVM, CocoTB, gate-level, SVA, formal (Jasper nice), CDC/RDC, UPF; MATLAB/Python modelli; FPGA prototyping; X-1 = DX-1 (MoE) + AX-1 (attention); SRAM impilata, interconnessione ottica, compilatore deterministico; sfide: "multi-GSPS input rates, continuous streaming data paths, CDC/RDC in GHz-class clock domains".
- SiliconANGLE 03/08/2026: Series C 312M$, val 3,3B$; DX-1 modello in SRAM; ottica "slow and wide" NRZ; >10.000 tok/s su 100B (DICHIARATO); spedizioni H1 2027.
## Cerebras
- PR 13/03/2024: WSE-3 4.000 mld transistor, 5nm, 900.000 core, 44GB SRAM.
- blog 13/01/2025: 970.000 core fisici, 900.000 attivi; core ~0,05 mm2; core di riserva e routing ridondante.
- DV engineer (builtin 9617530): "SystemVerilog testbench, DPI and UVM"; simulation, emulation, silicon bring-up.
- Emulation engineer (builtin 3966589, tolto 15/03/2025): Zebu/Palladium/Veloce; TBA/TBX/SA, ICE con speed bridge; "loading bin and elf in CPU memory and execution with self checking"; "emulation for AI-ML with multiple CPU cores".
- Synopsys blog "A Bumblebee Moment for AI Silicon" (synopsys.com/blogs/chip-design/bumblebee-moment-ai-silicon.html): "Etched deployed 16 units of ZeBu Server 5 for complete Sohu chip emulation"; 48 server (16 runtime, 32 "for model builds"); Llama 8B, 1 milione token, 32 layer; confronto bit-exact con modello C di riferimento; iterazione software "six minutes to two minutes"; 40 sviluppatori software, >30 corse di validazione/ora.
- Synopsys success story etched-ai-silicon-validation: ZeBu Server 5, "full-scale Llama 8B workloads in a pre-silicon environment" (modificata 24/08/2026).
## Groq
- ISCA 2020: 14nm, 25x29 mm, 26,8 mld transistor, 220 MiB SRAM, 900 MHz; 20 superlane x 16 lane, 88 MEM slice, 5.120 ALU vettoriali, 4 piani MXM 320x320, 144 code istruzioni; determinismo "to the cycle".
- greenhouse 6623938003 Sr ASIC DV: SV/UVM "Highly valued, not required"; formal, netlist sim, UPF; "simulation, emulation and silicon".
- Tom's Hardware 29/12/2025: Nvidia 20 mld $ licenza non esclusiva + assunzioni (Jonathan Ross, Sunny Madra); Groq "will continue to operate as an independent company"; GroqCloud continua "for now".
## FuriosaAI
- chipsandcheese HC2024: RNGD TSMC 5nm, 48GB HBM3 (2 stack), 1,5 TB/s, 150 W; PE = 1 core CPU scalare + Tensor Unit; TU = 64 slice attive + 1 di riserva, 512 KB/slice, 32 MB/TU, 256 MB chip (=> 8 TU, inferenza dell'articolo).
- furiosa.ai careers Senior Emulation Engineer: "Synopsys ZeBu and Cadence Palladium"; NPU "from platform bring-up to full-system integration"; PCIe, Ethernet, HBM/DDR.
- furiosa.ai jobs DV engineer: SV/UVM da zero, Python, Chisel un plus; PCIe, UCIe, DDR; sottosistemi ARM/RISC-V.
## Taalas
- Next Platform 19/02/2026: HC1 TSMC N6, 815 mm2, 53 mld transistor (autore); pesi in "mask ROM recall fabric" + SRAM per KV; cambio modello = "two layers of metal"; da pesi a schede PCIe "in two months" (DICHIARATO); 25 dipendenti; >200M$ raccolti; 8B parametri, prossima 20B; 17.000 tok/s (titoli, DICHIARATO).
- taalas.com DV engineer: "Create UVM, C and python testbenches"; formal ed emulazione "potentially"; CDC; PCIe/USB/DDR.
## Lightmatter
- BusinessWire 31/03/2025: Passage M1000 interposer attivo 3D a 8 tile, 114 Tbps ottici, 256 fibre, 448 Gbps/fibra, WDM 8 lunghezze d'onda, GF Fotonix, >4.000 mm2 (7.735 mm2 package).
- greenhouse 5026014008: UVM, Xcelium/ModelSim/Questa/VCS, "strong emphasis on emulation for design verification", RNM e AMS, Python; digitale+analogico+fotonico.
## Celestial AI
- Marvell PR 02/12/2025: acquisizione ~3,25 mld $ (+ fino a 2,25 mld earnout), chiusura Q1 2026; chiplet Photonic Fabric 16 Tbps, impilato 3D sotto/sopra XPU; ricavi da H2 FY2028.
- Verification & Emulation Methodology Engineer (jobs.engine.xyz 58262876): SV/UVM, Xcelium/VCS/Questa, Palladium/Protium, ZeBu, Veloce, Python, CI, "compute farm"; emulazione per "HW/SW co-verification, performance validation, and debug acceleration".
## Enfabrica
- Blocks&Files 19/09/2025: Nvidia acquisisce team e IP, >900M$ cash+azioni (CNBC/Reuters 18/09/2025).
- builtin 2722018 HW Emulation Engineer (Enfabrica, ~77 dipendenti): Palladium/Zebu/Veloce; "correlate stimulus between simulation and emulation"; riprodurre guasti del silicio sull'emulatore; UVM e C/C++ preferiti.
## Fonti aggiunte dopo il giro 3 della revisione (usate in ANALISI.md)
- Samsung, "Expedited Gate Level Verification: Unleashing the Potential of Netlist Integrated Emulation Platforms", DVCon India 2024 (dvcon-proceedings.org/wp-content/uploads/5B1-DVCon_India_2024_Final_Paper_3974.pdf): tab. I "FPGA vs ASIC Emulators Comparison", ~1,5 mld porte: FPGA 24 h a 2.000 kHz, ASIC 18 h a 600 kHz; tab. IV flusso ASIC: SoC1 (1 mld) 12 h a 1.100 kHz e 8 h a 1.400 kHz; SoC2 (2 mld) 18 h a 780 kHz e 13 h a 1.050 kHz; tab. II 42:36 h RTL, 4:57 h netlist; "implemented on the Cadence Palladium Z2 emulator"; tutto a livello di porte.
- TNW 30/06/2026 (thenextweb.com/news/etched-800-million-jane-street-tsmc-inference-chip): Etched 800 M$ raccolti, >1 mld $ contratti, A0 al primo giro su TSMC N4P, >400 persone, spedizioni estate 2026.
- Antmicro 27/05/2025 (antmicro.com/blog/2025/05/improving-verilator-hierarchical-mode): modalità gerarchica di Verilator, blocchi `hier_block` compilati a parte e ricompilati solo se cambiano; nessun numero nel testo.
- SiliconANGLE 24/02/2026 (sambanova SN50): memoria a 3 livelli, fino a 256 acceleratori, 350 M$ serie E, collaborazione con Intel.
- SiliconANGLE 22/06/2026 (Groq 650 M$): Groq cloud su 13 data center; LPU 3 presentata da Nvidia.
- Marvell 02/02/2026: acquisto di Celestial AI chiuso.
- Next Platform/The Register via tollbit (stesse pagine dei link nel testo).

## Fonti aggiunte dopo il giro 4 (numeri DICHIARATI da Cadence sulla compilazione dell'emulatore)

- Cadence, Palladium Z1, annuncio 16/11/2015 (eejournal.com/archives/news/20151116-05; scheda palladium-z1-ds.pdf su cadence.com): "Up to 140 million gates per hour with a single workstation for RTL" (DICHIARATO). Conto in `calcoli/conta.py` punto 3: nel tempo del nostro flusso misurato (2.202-2.711 s) Z1 compilerebbe 85,6-105,4 milioni di porte (STIMATO dal numero DICHIARATO).
- Cadence, Palladium Z2 e Protium X2, annuncio 05-06/04/2021 (businesswire.com/news/home/20210405005185/en/): "compiling 10 billion gates in under 10 hours" (DICHIARATO). In contrasto di ordine di grandezza con i tempi misurati da Samsung (DVCon India 2024, sopra): per questo nel §1 punto 3 la compilazione dell'emulatore sui blocchi resta "non pubblica, fonti in contraddizione".
