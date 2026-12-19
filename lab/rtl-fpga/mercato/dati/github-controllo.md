# Controllo a mano dei risultati della ricerca nel codice su GitHub (18/12/2026)

Ricerca: `calcoli/github_codice.py` sulle organizzazioni di `dati/github-org.csv` (124 aziende) e
`dati/github-org-2.csv` (52 aziende; 175 aziende diverse in tutto), parole `verilator`, `cocotb`, `uvm_component`; risultati in
`dati/github-codice.csv` e `dati/github-codice-2.csv` (594 ricerche: 3 parole per ognuna delle 198 coppie azienda-organizzazione; nessuna fallita). Le organizzazioni sono scelte a
mano dai candidati di `calcoli/github_org.py` (`dati/github-org-candidati.csv`); un abbinamento sbagliato può solo dare
un "sì" falso, che questo controllo toglie: lo zero su GitHub **non** conta come "no".

Regola: conta un "sì" solo se il file sta in un repo dell'azienda e mostra che l'azienda usa lo strumento per il suo
RTL (banco, Makefile, script di simulazione, regole di build). Non contano: copie di codice altrui (newlib con
`libgloss/epiphany/sbrk.c`, che contiene la parola in un commento; TVM con il suo modulo Verilator; chipyard copiato;
blocchi di PULP), documenti di Zephyr sulla scheda OpenTitan, menzioni in testi non tecnici, organizzazioni che non
sono dell'azienda. I "sì" sono in `dati/github-esito.csv` (letto da `calcoli/prove.py`).

| Azienda | Org | Parola (risultati) | Esito | Motivo |
|---|---|---|---|---|
| Tenstorrent | tenstorrent | verilator 2068, cocotb 2396, uvm 1148 | sì, sì, sì | tt-oca-harness: lint e banchi DV con Verilator, cocotb e UVM |
| FuriosaAI | furiosa-ai | verilator 32, cocotb 98 | verilator no (solo negli esempi della libreria: ricontrollo del 19/12), cocotb sì | cocotbext-fcov: "Executable pilots (Verilator + VCS + Questa)" |
| Enfabrica | enfabrica | verilator 8 | sì | monorepo: bazel/eda/examples/verilator, contenitore di sviluppo hw con Verilator |
| Tachyum | Tachyum-Open-Source | verilator 5 | sì | fma-rtl: "f_mul_add Verilator testbench" |
| AMD | amd | verilator 10, cocotb 24 | sì, sì | mini-isp: Makefile e test cocotb (progetto piccolo, gruppo non detto) |
| Intel | intel | verilator 80, cocotb 22 | sì, sì | ROHD e rohd-cosim (strumento di Intel, non il gruppo Gaudi) |
| Google | google | verilator 37, cocotb 2, uvm 1 | sì, no, no | CFU-Playground usa Verilator; cocotb solo in un linter; uvm solo nella guida di stile |
| Microsoft | microsoft | verilator 203, cocotb 35, uvm 61 | sì, no, sì | cheriot-ibex (lint Verilator, banco UVM); cocotb solo nei testi degli agenti di "discovery" |
| SiFive | sifive | verilator 3424, cocotb 1 | sì, no | riscv-vector-intrinsic-fuzzing usa Verilator; SiFive tiene una copia di Verilator; cocotb in uno script JS |
| BOSC (XiangShan) | OpenXiangShan | verilator 411, cocotb 9, uvm 28 | sì, sì, sì | difftest/verilator.mk; ChiselAIA test cocotb; piattaforma UVM Penglai |
| Loongson | loongson, loongson-community | verilator 21 e 23 | sì | OpenLACores verify/verilator; chiplab sims/verilator |
| T-Head (Alibaba) | XUANTIE-RV, alibaba | verilator 8 e 107 | sì (XUANTIE-RV), no (alibaba) | openc910 smart_run con file per Verilator; in `alibaba` solo pragma in blocchi PULP copiati |
| Morphing Machines | morphingmachines | verilator 39 | sì | emitrtl VerilatorSimulator.scala |
| NVIDIA | nvdla | verilator 36 | sì (dato vecchio, 2017-2018) | nvdla/hw verif/verilator |
| Axelera AI | axelera-ai | verilator 5 | sì | tools.hw.eda: costruisce e distribuisce Verilator per uso interno |
| Morse Micro | MorseMicro | cocotb 8 | sì | sdio-host-model in cocotb |
| Lightelligence | Lightelligence | uvm 7 | no (regola) | draconian_uvm è uno strumento di stile per UVM, non un banco del loro RTL (tolto al giro 1 della revisione) |
| ByteDance | bytedance | cocotb 1, uvm 1 | no, no (regola) | uvm: solo un esempio dimostrativo in ic_flow_platform, non il loro RTL (tolto al giro 1 della revisione); cocotb: dentro un file di domande per modelli |
| Western Digital, Google | chipsalliance | 6672, 315, 1558 | no | CHIPS Alliance è un consorzio, non l'azienda (abbinamento sbagliato, tolto) |
| Samsung | Samsung | verilator 414, uvm 59 | no | Vyond contiene una copia di chipyard (codice altrui) |
| Marvell | MarvellEmbeddedProcessors | verilator 15 | no | modulo Verilator di TVM (codice altrui) |
| EdgeCortix | Edgecortix-Inc | verilator 21 | no | modulo Verilator di TVM (codice altrui) |
| Renesas | renesas | verilator 32 | no | libsystemctlm-soc copiata (di AMD/Xilinx) e documenti di un altro prodotto |
| Groq | groq | verilator 2 | no | esercizio di sicurezza (cybench) dentro un repo di valutazione |
| MatX | MatX-inc | verilator 2 | no | copia di Surfer (visualizzatore di forme d'onda), solo il registro delle modifiche |
| Ainekko | nekkoai | verilator 4 | no (dubbio) | un esempio di Dockerfile in un documento; non è il loro banco |
| Meta | facebookresearch | 2 e 1 | no | file di compiti per modelli |
| Preferred Networks | pfnet | verilator 2 | no | compito per stagisti del 2020 che suggerisce strumenti gratuiti |
| ESWIN | eswincomputing | verilator 1 | no (dubbio) | solo il commento `/*verilator clock_enable*/` in una cella di clock gating |
| Broadcom, Arm, Kalray, Canaan, MIPS, Andes, Espressif | varie | verilator 1 | no | copie di newlib (`libgloss/epiphany/sbrk.c`) |
| STMicroelectronics, Texas Instruments, u-blox, Codasip | varie | verilator 1 | no | documenti di Zephyr o newlib copiati |
