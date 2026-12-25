# Frozen copies: not the circuit

The circuit is in `core-v4/rtl/`, `core-v4-shell/rtl/`, `exchange-shell/rtl/` and `scambio-pcim/rtl/` (list: `../sources.txt`). A change made here changes
nothing. These copies are only what the real files are compared with:

| Folder | What it is | Who reads it |
| --- | --- | --- |
| `e2/` | the four files that E2 proved, as they were at commit b1b6b9a1 in `cl-v4-exchange/rtl/` | `lab/rtl-fpga/cl-v4-merge/same_as_e2.py`, `../bench/core_alone.py` (`pair-e2`, only the core) |
| `k1/` | the core of K1, with the queue of the XSENDs in LUTs and the mailbox in half a block RAM, as it was at commit 45449d57 in `core-v4/rtl/` | `../bench/core_alone.py` (`pair-k1`, `pair-k1-256`), `../bench/mailbox_net.py` |
| `before/` | core, bridge and machine of the paid synthesis of 24/12/2026, with the test ring and the memories in block RAMs. The ring itself is still `core-v4-shell/rtl/fnx4_anello.sv` | `../bench/core_alone.py` (`pair`), `../space.py`, `lab/rtl-fpga/cl-v4-merge/same_as_e2.py`; `core-v4-shell/aws/test_aws_finto.sh` and `prova_design.py`, which must refuse it |

Their first lines talk about `make_rtl.py`, which wrote them then and does not any more.
