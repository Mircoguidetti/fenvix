# Banco UVM di riferimento: candidati e scelta (24/12/2026)

**No, un banco pubblico adatto non c'è: lo scriviamo noi, sulla famiglia di lr10, e in ogni numero diciamo che è nostro.**
Criteri C1-C8 in `CRITERI.md`, salvati nel ramo (commit c604fd9b) prima di cercare.

## Cosa ha verificato / cosa NON ha verificato
- **Verificato:** i file dei repository qui sotto, letti al commit scritto (copie prese il 24/12). La riga dice il primo criterio
  che manca, con la prova.
- **NON verificato:** i banchi privati delle aziende; i banchi scritti dentro tesi senza codice pubblico; la ricerca nel codice di
  GitHub ha dato 0 risultati per "ProbeAckData uvm_monitor" e "uvm_agent tilelink ReleaseAck", ma copre solo i rami principali
  che GitHub indicizza. Nessuno di questi banchi è stato costruito qui, perché nessuno passa la lettura; i tre già provati
  restano quelli di `lab/rtl-fpga/g0-u0/u5/banchi/RISULTATI.md`.

## Banchi con un chip o un core

| Candidato | Commit | Primo criterio che manca | Prova |
| --- | --- | --- | --- |
| `ahmed-inam/dual-core-ooo-riscv` (il più vicino) | 220a3a03 | C2: 2 core fissi | `rtl/common/platform_cfg_pkg.sv` r. 4, `NUM_HARTS = 2`; 10.283 righe in tutto. Gira in Verilator con 5 agenti fissi (README r. 221), quindi manca anche C4 |
| `hjsanjana/mesi-coherency-uvm` | ad284b6a | C2: 4 cache e un bus, senza core | README |
| `dighrasker/MultiCore_L2_Cache` | c9eb32a1 | C2: solo una cache L2 | cartella `verilog` |
| `magicYang1573/NoC-UVM-Testbench` (rete di OpenPiton) | 4e91879d | C2: solo la rete; poi C3: VCS | `mesh_uvm/Makefile` r. 1-27 |
| `taichi-ishitani/tnoc` | 7e9841ff | C2: solo la rete; poi C3: VCS e Xcelium | `sim/` |
| `PacoReinaCampo/MPSoC-DV` | 87897963 | C2: il banco "mpsoc" è lo stesso modello a un agente usato per una periferica | `verification/uvm/library/mpsoc/tl/peripheral_uvm_environment.sv` |
| `engmateusnebias-ship-it/rv64-soc-platform` (Rocket con TileLink) | bc8f91c8 | C1: il banco UVM non c'è, è "Planned" | README r. 106; `verif/uvm/` contiene solo `.gitkeep` |
| `ed766/ucie_chiplet_soc` | 15b938b6 | C2: un core RV32I piccolo; poi C7: nessuna licenza | README r. 3 e 155 |
| OpenTitan, chip intero | e73a27ba | C2: un core Ibex; poi C3: VCS | `hw/top_earlgrey/dv/chip_sim_cfg.hjson` r. 18 |
| Ibex | 222e3759 | C2: un core; poi C3 | `dv/uvm/core_ibex/yaml/rtl_simulation.yaml` |
| CORE-V-VERIF e CVA6 | f93b9a0e, bc70d82d | C2: un core; poi C3: la guida elenca xrun, vcs, vsim, riviera, dsim | [guida](https://core-v-verif-verification-strategy.readthedocs.io/en/latest/quick_start.html) |
| VeeR EL2 | 072538a7 | C2: il banco UVM in Verilator è solo sulla memoria DCCM | `testbench/uvm/mem/Makefile` |
| Caliptra | 078c5f06 | C2: c'è un banco UVM anche sul chip intero, ma il chip ha un solo core | `src/integration/uvmf_caliptra_top/` |
| NVDLA | ramo `master`, 1a65f1f5 (RIPORTATO dal revisore esterno) | C2: è un acceleratore, senza core | `verif/tests/uvm_tests/` |
| MMU di C910, `adder`, `regfile` | già provati | C2: blocchi | `lab/rtl-fpga/g0-u0/u5/banchi/RISULTATI.md` |
| Due core CVA6 (tesi del Politecnico di Torino) | nessun codice trovato | C7 | [tesi](https://webthesis.biblio.polito.it/36460/1/tesi.pdf) |

Nessun file con "uvm" nel nome, nel ramo principale letto il 24/12: OpenPiton 1c6bfd2d, BlackParrot 7e1de813, XiangShan
d9ba7699, Chipyard a7946ede, SiYuan 54aa4b1f, Muntjac 9bd00ad4. Il testo dentro i file non è stato cercato. La FOSSi Foundation propone di scrivere i primi banchi UVM di
BlackParrot come progetto per studenti ([2026](https://fossi-foundation.org/gsoc/gsoc26-ideas)).

## Seconda domanda: c'è un agente UVM per TileLink con i 5 canali da riusare?
No.

| Candidato | Commit | Perché no |
| --- | --- | --- |
| `tl_agent` di OpenTitan | e73a27ba | solo TL-UL: due direzioni, `h2d` e `d2h`, senza i canali B, C, E (`hw/dv/sv/tl_agent/tl_if.sv`) |
| `fischeti/tilelink` | 7cf9d4ad | non è UVM, e "TL-C (channels B, C, E) is out of scope" (`docs/verification.md`) |
| Cadence e Synopsys | - | a pagamento |

## Scelta (deciso da Claude, da rivedere)
- **Banco:** nostro. Codice in `lab/rtl-fpga/uvm-reference-bench/`.
- **Chip per provarlo qui:** il 3×3 di Parendi, `BigRocket3x3CoreMeshConfig`, 6 core. **Chip del test di riferimento:** lr10,
  `BigRocket10x10CoreMeshConfig`, 97 core. Stesso repository pubblico, commit 46cb8a77.
- **Perché non il Rocket a 64 core, come dice il piano:** ha una sola uscita, `vivo`, e i bus chiusi dentro. La porta di un core
  ha invece gli stessi nomi e le stesse larghezze nel 3×3, nel 5×5 e in lr10 (cambia solo il numero del core, 3, 5 e 7 bit).
- **Per 14-22 agenti senza lr10:** il 5×5, 22 core, fino a 24 agenti.

## Limite da sapere: la licenza del Verilog di lr10
Il repository `epfl-vlsc/parendi-paperspace-demo`, da cui viene lr10, **non ha nessun file di licenza** (commit 46cb8a77). Quindi
il nostro criterio C7 vale per il banco, che è nostro, ma non per il chip. È così per tutto il progetto, non solo qui.
- **Oggi:** il Verilog non entra nel nostro repository, che è pubblico; si scarica da loro.
- **Prima di pubblicare i numeri o dare il banco a un cliente:** chiedere la licenza agli autori (serve il sì di Mirco, è un messaggio
  a terzi), oppure rigenerare le stesse configurazioni da Chipyard, che una licenza ce l'ha. NON VERIFICATO che esca lo stesso Verilog.
