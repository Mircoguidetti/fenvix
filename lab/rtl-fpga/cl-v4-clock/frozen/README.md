# Frozen copies: not the circuit

The bridge and the top of `core-v4-shell/rtl/` as they were before the clock of the cores was put apart (commit 62112e95, K1 inside). A change made here
changes nothing. They are only what `run_tests.py same` and `measure_crossing.py` compare with: with the crossing off, the CL must do the same thing at
every cycle. `make_rtl.py --check` stops if one of them changes.

If one day bridge or top change for another reason, `same` stops being true and says nothing any more: then it goes away together with this folder.
