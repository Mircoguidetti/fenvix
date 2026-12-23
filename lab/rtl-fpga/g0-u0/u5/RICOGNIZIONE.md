# U5: quali banchi UVM pubblici si possono usare oggi (ricognizione del 21/12/2026)

U5 nel piano (`docs/rtl-fpga/PIANO-v4.md` r. 479): "prove su 2-3 banchi UVM pubblici che girano in Verilator, su chip
con un clock", con "stesso esito e stessa copertura con e senza guscio". Il guscio generale è G1-G4 (r. 75 della
tabella delle dipendenze), che non c'è ancora. Questa ricognizione dice quali banchi pubblici ci sono e cosa li ferma.
Non è U5: è il primo passo per sceglierli (il piano, r. 550: "quando si scelgono i banchi di U5 il loro chip si passa
prima dal convertitore").

## Cosa ha verificato / cosa NON ha verificato

- **Verificato:** l'elenco dei file e il codice del chip di ogni banco qui sotto (letti dal repository al commit
  scritto); il passaggio dal convertitore della fase 1 (`fase1/fnxir/converti.py`, FNX-IR v0) per tre chip (`mem-tb`,
  `adder` e `regfile`), con il messaggio di errore copiato; il reset degli altri chip, letto nel codice.
- **NON verificato (21/12):** che questi banchi compilino e girino con il nostro Verilator 5.054 (non li ho costruiti: la
  macchina era occupata dalle misure con N agenti); il convertitore sulla MMU di C910 (letto il codice, non lanciato); la licenza dei sorgenti del Cookbook.
  **Il 22/12 i primi due punti sono verificati** in `banchi/RISULTATI.md` (costruiti e fatti girare; convertitore di N5
  lanciato sui tre chip); resta non verificata la licenza del Cookbook. Che `tt-whisper-mmu` fosse privato il 21/12 è
  letto dal commento in `.gitmodules`, l'accesso non era stato provato.
- **Dove ho cercato:** il repository di prove di Antmicro sulle funzioni di Verilator (che elenca i banchi UVM che
  Antmicro fa girare in Verilator), i blog di Antmicro del 2024 e del 2025, ricerche sul web "UVM testbench Verilator"
  (sotto, con i link).

## Aggiornamento del 22/12/2026 (proposta 2 fatta: `banchi/RISULTATI.md`)

- I tre banchi (`regfile`, `adder`, MMU di C910) si costruiscono e girano in Verilator 5.054 senza cambiare i loro file
  (MISURATO). Il banco del regfile non pilota mai il reset: con i 20 semi provati non controlla nessuna lettura, e su
  300 semi dà errori falsi con il chip giusto (revisione del giro 1); con l'opzione di Verilator
  `+verilator+rand+reset+1` (tutte le variabili a 1 all'inizio, quindi niente reset), senza cambiare il banco,
  controlla 38 letture della sequenza su 300 semi e vede il chip rotto (38 differenze in 35 semi;
  `banchi/prova_regfile_reset.sh`, revisioni dei giri 2 e 3); adder e MMU vedono il chip rotto.
- `tenstorrent/tt-whisper-mmu` adesso è pubblico (`git ls-remote`: `main` = ad5ce96d, lo stesso commit del
  sottomodulo): la cartella finta del punto 1 di "Cosa propongo" non serve più, e quel punto è superato.
- Nel convertitore di N5 passa solo l'adder; il regfile si ferma su regole del convertitore, la MMU prima su un errore
  di conteggio del convertitore (la stessa memoria con 3 larghezze; corretto da N5 il 22/12 alle 13:28 UTC, commit 47210950) e
  poi su altre regole (in `banchi/RISULTATI.md`,
  con la soluzione).

## Risultato in breve (21/12/2026, prima dell'aggiornamento)

Nessuno dei banchi pubblici trovati si può usare oggi per U5 così com'è. Anche l'esempio di Antmicro usato in U0 non
ha un chip suo: il registro `reg_dut` l'abbiamo scritto noi (`../u0/reg_dut.v` r. 1; nel repository di Antmicro ci sono
solo i file `sig_*`, `tb.sv`, README, LICENSE e il workflow, `git ls-tree` del commit e2c9b49a). Dei 4 banchi con un
chip di RTL vera, 3 (`regfile`, `adder` e la MMU di C910) sono fermati dal **reset asincrono attivo basso**, che FNX-IR v0 non accetta
(MISURATO su `adder`: "reset asincrono non preso direttamente da un ingresso ... non supportato in v0 (S8c-bis)"; letto
nel codice per `regfile` e C910). FNX-IR v2 del thread N5 lo accetta (piano, r. 77). Quindi U5 dipende da N5 oltre che
da G1-G4.

## I banchi guardati

| Banco | Commit | Chip | Gira in Verilator | Cosa lo ferma per U5 |
| --- | --- | --- | --- | --- |
| Esempio Antmicro (`antmicro/verilator-uvm-example`) | e2c9b49a | nessuno suo (in U0 il registro `reg_dut` l'abbiamo aggiunto noi) | sì (U0, MISURATO) | non ha un chip: come prova del guscio vale solo con il nostro registro (U0) |
| `mem-tb` (Antmicro, `verilator-verification-features-tests`, `tests/uvm-testbenches/mem-tb`, da verificationguide.com) | 589d1af9 | memoria 4×8 | sì per Antmicro (RIPORTATO, blog del 10/2023) | il convertitore si ferma (MISURATO): `mem` scritta con `=` in `always @(posedge reset)` e letta in un altro blocco (Q5). Il chip ha due fronti (clk e reset): non è un chip con un clock |
| `axi-vip` (`antmicro/axi-vip`, ramo `verilator`) | 933d67da | nessuno | sì per Antmicro (RIPORTATO, blog 09/2024) | non ha un chip: il master AXI parla con la memoria del VIP (`axi_tb_top.sv`), quindi non c'è niente da mettere dietro il guscio |
| UVM Cookbook di Siemens (33 esempi provati da Antmicro, 21 passano, `output-master/uvm-cookbook.xml`) | - | vari | 21 su 33 per Antmicro (RIPORTATO, 12/09/2025, Verilator di sviluppo) | i sorgenti non sono nel repository: lo script li prende da una cartella locale (`UVM_COOKBOOK`), scaricata da Verification Academy (NON VERIFICATO se serve un account) |
| `iamavolk/UVM_3.1_Testbench` (MIT) | f6afd725 | regfile 16×8 | sì per l'autore (DICHIARATO, Verilator 5.055 di sviluppo, UVM della CHIPS Alliance) | reset asincrono attivo basso (`always_ff @(posedge vif.clk, negedge vif.rst_n)`, letto); la porta del chip è un'interface (`regfile_if vif`): il convertitore v0 si ferma prima del reset, perché Verilator (che il convertitore usa per controllare il testo) dice "Unsupported: Interfaced port on top level module" (MISURATO); si risolve con un modulo intorno al chip con porte semplici, scritto da noi e non dentro il chip del cliente |
| `cheajguevara/Verilator_UVM` | 41aed9ff | sommatore con uscite a registro | sì per l'autore (DICHIARATO) | reset asincrono attivo basso (MISURATO col convertitore, sopra) |
| `tenstorrent/tt-riscv-mmu-tb` (MMU di OpenC910, Verilator di default, v5.050) | b0847b7d | MMU di C910 (`akumartt/openc910`, ramo `tt-mmu-fixes`, f3bbd357) | sì per Tenstorrent (DICHIARATO nel README) | reset asincrono (`always @(posedge lru_clk or negedge cpurst_b)`, `ct_mmu_iplru.v` r. 396, letto); il modello di riferimento `tt-whisper-mmu` era un repository privato il 21/12 (`.gitmodules`: "the repo is still private"; il 22/12 è pubblico, vedi l'aggiornamento) e la costruzione con Verilator lo collega sempre, per ogni test (`Makefile` r. 642-655: `$(WHISPER_OBJ)` e `$(DVMMU_LIB)`; la stessa regola stampa "EXPERIMENTAL: building full UVM TB with Verilator"); lo scoreboard confronta ogni traduzione con quel modello (README r. 16-17). Il clock gating invece non ferma: `gated_clk_cell` è `assign clk_out = clk_in` (il 22/12 smentito per il convertitore di N5: si ferma perché il fronte del blocco è un filo e non una porta di ingresso, `banchi/RISULTATI.md`) |
| `Samip08/Ibex_dv` | fd11c3df | Ibex | Ibex sì, il banco no (DICHIARATO: nel README la voce "UVM environment, coverage model" non è ancora spuntata) | non è UVM in SystemVerilog: è pyuvm con cocotb (fase 5b), e il banco non c'è ancora |

## Cosa propongo (soluzione concreta, 0 €)

1. **U5 si fa dopo N5 e G1-G4**, come dice già il piano per i chip con reset asincrono. Con FNX-IR v2 i candidati
   diventano tre: `regfile` (piccolo, ma serve anche il caso dell'interface come porta), `adder` (piccolo), e la MMU di
   C910 del banco di Tenstorrent, il più utile da mostrare (banco UVM vero di un'azienda di chip, Verilator come
   simulatore di default). Per la MMU il modello privato non si può saltare scegliendo un test (il Makefile lo collega
   sempre). Due strade: aspettare che Tenstorrent lo renda pubblico (il commento in `.gitmodules` dice che l'indirizzo
   cambierà "when it is made public"), oppure rifare noi la cartella privata `external/tt-whisper-mmu` con una versione finta:
   non basta una libreria, perché il `Makefile` lancia `make` in quella cartella (r. 354) e compila
   `sv/checkers/whisper_dv_mmu_dpi.cpp` con `-I` su di essa (r. 356-357), e quel file include `DvMmu.hpp` e usa una
   classe C++ (`DvMmu`) e tipi `WdRiscv::*` (r. 33 e seguenti). Quindi servono un'intestazione, una libreria e un
   Makefile finti, tutti nostri (il banco resta com'è). Con il modello finto lo scoreboard non ha più il riferimento, e
   la prova di U5 diventa "stesse uscite del chip, ciclo per ciclo, con e senza guscio" (come la traccia completa di
   G0), non "lo scoreboard passa". NON VERIFICATO quante funzioni e quanti tipi servono davvero.
2. **Prima di N5, a 0 € e senza toccare file di altri:** costruire e far girare in Verilator 5.054 i tre banchi (senza
   guscio), per sapere se compilano con la nostra versione; e passare i loro chip dal convertitore di N5
   (`n5-clock/fnxir2/converti2.py`) da fuori, guardando la memoria (piano r. 550). Stima: 2-4 h (STIMATO: 3 banchi,
   circa 1 h l'uno fra dipendenze, costruzione e lettura degli errori).
3. **Da scrivere nel piano** (non è un mio file): U5 dipende anche da N5, non solo da G1-G4, perché 3 dei 4 banchi
   pubblici con un chip vero hanno il reset asincrono.

## Fonti

- Antmicro, "Initial open source support for UVM testbenches in Verilator", 10/2023:
  https://antmicro.com/blog/2023/10/running-simple-uvm-testbenches-in-verilator/
- Antmicro, "Enabling open source UVM verification of AXI-based systems in Verilator", 09/2024:
  https://antmicro.com/blog/2024/09/open-source-uvm-verification-axi-in-verilator
- Antmicro, "Support for upstream UVM 2017 in Verilator", 10/2025:
  https://antmicro.com/blog/2025/10/support-for-upstream-uvm-2017-in-verilator
- https://github.com/antmicro/verilator-verification-features-tests (commit 589d1af9)
- https://github.com/antmicro/axi-vip (ramo `verilator`, commit 933d67da)
- https://github.com/iamavolk/UVM_3.1_Testbench (commit f6afd725)
- https://github.com/cheajguevara/Verilator_UVM (commit 41aed9ff)
- https://github.com/tenstorrent/tt-riscv-mmu-tb (commit b0847b7d) e https://github.com/akumartt/openc910 (ramo
  `tt-mmu-fixes`, commit f3bbd357)
- https://github.com/Samip08/Ibex_dv (commit fd11c3df)
