# Round 11: NOT FINISHED (24/12/2026)

**Nothing in this folder has been accepted yet.** These are the raw files of the two reviewers of round 11 (code of commit `70f3ff82`) and of the fourth run on GitHub,
saved so that they are not lost with the machine they were written on. The findings are **open**: the critical and high ones have been seen again on one circuit each, the medium and low ones have not been checked; they are not corrected in `front/`, the counterexamples are not in
`casi/known.tsv`, and the corrections of reviewer A have been tried only in a copy, on about one known case out of five.

Reports: `docs/rtl-fpga/traduttore-radice/gstack/21-review-giro11.md` (reviewer A) and `22-revisore-esterno-giro11.md` (reviewer B).
Where to start again: `docs/rtl-fpga/traduttore-radice/CONSEGNA.md`.

| Folder | What it is |
| --- | --- |
| `reviewer_a/findings/` | one circuit for each finding (C1, C2, M1-M4, B1-B3, P1) and `correzioni_provate.diff`, the corrections tried for C1, C2, M1, M2, M3, B3 (`git apply` from the root of the repository) |
| `reviewer_a/gen/` | random generators. `init.py` (values at time zero) and `zero.py` (what starts at the first evaluation) write the forms that no generator of `front/` writes |
| `reviewer_a/tools/` | `mine.py` is an independent judge; `cov.py`, `covi.py`, `uncov.py`, `uncovi.py` measure which lines of the translator the tests run |
| `reviewer_a/hand/`, `logs/` | circuits written by hand; outcomes and seeds of the random ones |
| `reviewer_b/findings/` | one circuit for each finding, `elenco.tsv` (file, top, clocks), `riprova.py` (does them again), `riprova.txt` (what came out), `jd.py` (an independent judge, only on the outputs, against Verilator with its default options), `zf.py`, `idle.py` |
| `reviewer_b/tools/` | the same judge and the random generators `g2.py` ... `g8.py` |
| `reviewer_b/hand/`, `bad/`, `logs/` | circuits written by hand; random circuits with two answers or slow; list of the public files compared |
| `github_runs/totals.txt` | totals of the four runs on GitHub |
| `github_runs/run4_not_same.txt` | fourth run (51530703716): every line that is not equal or stopped, and the seeds with two answers |
| `github_runs/chain_8003987.sv` | **the only circuit that is still wrong in the fourth run**: `check.py chain_8003987.sv case_8003987 - clk=2 clk2=6@1`. Cause not looked for yet |
| `older_generators/` | generators and judges of the reviewers of rounds 9 and 10; their findings are closed and are in `casi/giro9/`, `casi/round10/` |
| `tools/` | small scripts used to work, not product code: `pull.sh`, `tot.py`, `bad.sh` read a run on GitHub; `shrink.py` makes a wrong circuit smaller; `kn.py` does some known cases again |

The scripts have paths of the old machine inside (`/tmp/cr/...`, `/tmp/rev_g11_a`, `/tmp/rev_g11_b`, `/root/amb.sh`): change them before use. Some names are in Italian, as the reviewers
wrote them: they get English names when the circuits move to the known cases.
