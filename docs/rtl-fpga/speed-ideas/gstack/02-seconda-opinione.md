# Seconda opinione indipendente sulle idee (25/12/2026)

Un'altra istanza di Claude, lanciata con solo l'elenco dei file da leggere e la domanda di Mirco (nessuna mia idea, nessuna mia conclusione). Sola lettura, nessuna compilazione. Durata 10,7 minuti. Qui sotto il suo rapporto, in inglese come è arrivato; ho tolto solo l'elenco finale dei file. **I suoi numeri di guadagno sono sue estrapolazioni**: nel foglio `../IDEE.md` valgono solo quelli che ho ricontrollato.

---

**Verdict:** two ideas are worth doing (1 and 2), one is worth a half-day diagnostic before deciding (3), and one is marginal (4). I found nothing new for the 250 MHz clock. None of them reaches 5.5x alone; they are 3-5% on the compute side and 290-430 cycles on the exchange side, on top of A and B.

### 1. Balance the 8 FPGAs on compiled instructions, not operations (best)
**Mechanism.** `dividi_fpga.py` gives KaHyPar vertex weights in FNX-IR operations (epsilon 3%). The engine's cycle depends on instructions after legalization, and the instructions-per-operation ratio differs between chip regions. On lr10 the two FPGAs that hold most of the NoC end up with about 24% fewer instructions than the six tile FPGAs. The machine runs at the pace of the fullest FPGA while two sit a quarter empty. The fix is to weight vertices by estimated compiled instructions and, optionally, let the two light FPGAs take more than an equal share until the per-FPGA cycle lengths equalize.

**Evidence (lr10).**
- `lab/rtl-fpga/compilatore-v4/risultati/p8-lr10.rapporto.json`, `conti`: operations per FPGA 311,944 / 311,921 / 289,678 / 311,934 / 311,923 / 295,597 / 322,125 / 311,916; instructions per FPGA 533,134 / 533,317 / 417,143 / 531,052 / 531,362 / 405,179 / 547,296 / 533,184. Mean is 503,958; the fullest FPGA (6) is 8.6% above it, FPGAs 2 and 5 are 17-20% below.
- `lab/rtl-fpga/corsia-lr10/risultati/p?-k315-N4-s1.json` (with the lane, where load dominates): six tile FPGAs, mean nodes per core 1,710-1,751, cycle length 2,160-2,194; FPGAs 2 and 5, 1,304-1,345 and 1,578-1,624. That is about 570 cycles of unused headroom on two FPGAs.
- The same pattern on the 6-core chip (`lab/rtl-fpga/lavori-lanciabili/road/results/real-compiler.txt`): instructions per FPGA run from 26,675 to 43,103, and the fullest FPGA (1) is the slowest (2,414 at 5 stages).
- The tooling to estimate instructions per operation already exists: `fase2/compilatore/costo.py` and `lab/rtl-fpga/divisione-urgenti/pesi.py`.

**Gain.** Compute side only; X is unchanged. Fullest FPGA drops 7.5% in load with an equal split, about 10% if FPGAs 2 and 5 are over-filled. Measured sensitivity of cycle length to load with the lane: FPGA 6 going from 315 to 420 cores is −24.8% load and −11.9% cycle length, a slope of about 0.48. Expected: −3.5% to −5%, about 70-105 cycles on roughly 2,200. This is my extrapolation, not a measurement. Applied to the unreviewed A+B figure of 2,272: about 2,165-2,200.

**Optional second part (unverified).** Inside an FPGA the fullest core is 5-13% above the mean despite the 3% epsilon (for example 1,915 against 1,751). Sends and copies are added after the division and are not in the weights. A second pass with weights that include them might give another 1-3%. I could not check what the excess consists of.

**Relation to A and B.** Additive: they cut waiting, this cuts load. It pays only after A or B. Without them FPGA 5 is chain-limited and already sets the pace in some seeds (2,549-2,814 at 331 cores), so loading it more would hurt.

**Smallest free experiment.** Rerun the FPGA division of lr10 with instruction weights and feed it through the existing `--divisione FILE` option; run only `fronte` and read instructions per FPGA and words exchanged; kill it if max/mean instructions stays above about 1.03 or crossing words grow more than about 20% (today 3,239); otherwise compile only the slowest FPGA at 5 stages and compare cycle length.

**Effort and risk.** 1-2 days. Risks: the per-operation estimate is imperfect; moving tile logic into the NoC FPGAs may raise the cut or delay their sends; the memory-grouping constraints may resist.

**Novelty check.** Not in the documents as an action. Found only: a reviewer note that weights are operations (`idee-fable/REVISIONE.md` line 62), the urgent-only use in `divisione-urgenti`, and `corsia-lr10/PIANO.md` line 55, which notes mean load of 1,242-1,655 per core across FPGAs without acting on it.

### 2. Read the lot lines without waiting for the bell
**Mechanism.** Today the receiver polls the bell line (one PCIe read, 288 cycles), then issues a second read for the lot lines (about 288-344 cycles). Because lots have fixed length and position in the ring, the receiver can read the next expected header and lines directly. The header already carries `pos`, `k`, session and CRC, and a read that lands too early is rejected and reread (contract rule 3). This removes one read round trip. A further variant times the read from the previous cycle's arrival phase so the request is already in flight while the sender writes.

**Evidence.** `docs/rtl-fpga/scambio-pcim/PROGETTO-scambio.md` §4 gives the breakdown: about 640-740 cycles for an 8-line lot, of which 288 is the bell read. `lab/rtl-fpga/fase3a/RISULTATI.md`: read 288 cycles. lr10 lots are small: 10-41 lines of 64 B per FPGA per cycle (`batches-measure.txt`), so reading lines speculatively is cheap for the six FPGAs with two partners. For the two with seven partners continuous polling of all lines would approach the read bandwidth, so they need the timed variant or a slower cadence.

**Already in the documents?** Partly. The same §4 says reading the lines together with the bells "removes one read (288 cycles) and costs bandwidth; not done now", because on the 64-core Rocket the period did not improve below X = 1,700. It is not in STRADA §2 and was never evaluated for lr10, where X sits on the binding path. The timed variant I did not find.

**Gain.** New estimate (X = 1,636-1,919). Saves 288 cycles if delays are as on one FPGA, about 430 with the 1.5 factor. X becomes about 1,204-1,631. If A's 2,805 is exchange-bound, as stated, it becomes about 2,373-2,517. With the old estimate (2,288) it becomes about 1,856-2,000, still too slow without deadlines. No effect when compute binds.

**Relation to A, B and deadlines.** Fully additive: it is a pure reduction of X.

**Smallest free experiment.** Recompile lr10 at 5 stages with `--exchange` set to X−288 and X−432 and read the period; kill it if the period drops less than about 150. Then prototype the receive policy in the existing fake-host-memory bench and count rereads and read bandwidth on the busiest receiver.

**Effort and risk.** 3-5 days for RTL and bench; it is a circuit change in `fnxs_receive`. Risks: the real write-visibility ordering on F2 is unknown, so rereads could eat the gain; bandwidth on the two busy FPGAs; only an AWS run settles it.

### 3. Find out why the last send stays late at 5 stages, then fix placement (diagnostic first)
**Mechanism.** A cross-core value costs the producer's latency plus a send of L + hops + 1 (`compilatore-v4/tempi.py`). At 14 stages hops are minor; at 5 stages each crossing on a critical chain costs 6 + hops against 5 in-core. Torus placement (`fase2/compilatore/dividi.py`, `_posti`) is a greedy swap minimizing traffic-weighted hops, with no notion of criticality. Step 1 of the core division spreads urgent instructions in equal parts over all 324 cores (`dividi4.py`); that rule was tuned on the 64-core Rocket, where urgent work was 11-26% of instructions. On lr10 the tile FPGAs have 1,527-4,684 urgent instructions, about 5-14 per core, so the urgent cones are fragmented across cores. The fix would be criticality-weighted placement and packing urgent work into fewer adjacent cores.

**Evidence, and its limits.** Small Rocket, 32 cores, 14 stages (`fase2/COMPILATORE.md`): of 441 cycles above the pure chain, 151 are network. That a penalty appears at 5 stages on lr10 is my hypothesis: no lr10 path decomposition at 5 stages found.

**Gain.** Unknown until the diagnostic. If crossings dominate, plausibly 100-300 cycles on the last send, so exchange path only. Overlaps partly with B and adds to deadlines.

**Smallest free experiment.** Take the 5-stage lr10 schedule the other account already produced and split the path to the last send into four parts: in-core latency, send latency, hops, and waiting for a core slot. Kill it if hops plus sends are under about 15% of that path. Half a day. The fix would be 3-5 days.

### 4. Close the scheduler's gap to its own lower bound (marginal)
`corsia-lr10/risultati`: 331 cores no lane 2,549 against bound 2,441 (4%); 315 cores with lane 2,194 against 2,059 (6%); 420 cores with lane 1,933 against 1,797 (7.5%). An iterative priority correction already exists and is worth about 1%. I would not put it in a top three.

### 250 MHz: nothing new
The limiting path at 229.9 MHz is unknown (`SINTESI-V4-24-12.md`); the free-frequency core clock is already built; reading the full timing report is already step 3 of the road.

### Looked at and dropped
Direct FPGA-to-FPGA transfer (AWS says no). Host thread relaying lines (1.61 µs measured, no better than idea 2). Moving the cut to the other side of the crossing registers (same bound as deadlines). A different, geometric split (today's split already cuts only NoC links; only about 3,000 words cross). Copying logic between cores instead of sending (already listed as alternative E in `fase2/COMPILATORE.md` §5).
