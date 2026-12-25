"""Can the recordings of f2-exchange-prep all be made for ONE shape of the circuit, the one an FPGA image would have?

There they have four shapes, with the latencies of the tests. Here: 4 x 3 cores and every other size as in core-v4-shell/rtl/fnx_cl_f2.sv (L 14, DP 3, DT 2,
XF 512, tables of 4,096). Each program is recorded on simulated FPGAs, compared with the model, then replayed 24 rounds around one simulated FPGA
with the others fake. The nine programs that prove4.py writes for its first shape (limite_*) are given this one instead; three of them (l-agenda, l-long,
l-period) have cycles written by hand for a shorter latency and stop, and `random 2` needs 512 registers. Results: one_shape.txt.
Most programs use 64 words of memory for each core, `l-index` 32,768; a circuit with more takes them (carica4.controlla_misure).
Usage: AWS_FPGA=<aws-fpga at c0671419> F2X_BUILD=<folder> python3 one_shape.py [folder of the recordings] [kinds]    (Verilator 5.054; about an hour)
"""
import os
import sys
import time

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, '..', 'f2-exchange-prep', 'tests'))
import record_replay as rr  # noqa: E402  (first: it sets the paths of the other test folders)
import programs  # noqa: E402

SHAPE = dict(NX=4, NY=3, L=14, DP=3, DT=2)
rr.prove4.CONF[0] = rr.prove4.CONF[3] = SHAPE
folder = sys.argv[1] if len(sys.argv) > 1 else '/tmp/one-shape'
os.makedirs(folder, exist_ok=True)
todo = [(k, 1, 3) for k in programs.OURS] + [('dense', 1, 2), ('dense', 2, 3), ('dense', 3, 8), ('random', 1, 2), ('random', 2, 2)]
bad = 0
for kind, seed, n in todo:
    if sys.argv[2:] and kind not in sys.argv[2:]:
        continue
    start = time.time()
    try:
        rec = rr.Recorded(folder, kind, seed, n, 20, conf=SHAPE)
        right = []
        for real in rec.busy[:3]:
            r = rr.Replay(rec, real, 1)
            rounds, error = r.many(24, 1)
            bad += rounds != 24
            right.append(f'real {real}: {rounds} of 24 {error[:120]}'.strip())
            r.stop()
            del r
        print(f'{kind} {seed}: {rec.n} FPGAs, {rec.done} Vcycles, {rec.m.p.W} words, {os.path.getsize(rec.path)} bytes; {"; ".join(right)}; {time.time() - start:.0f} s', flush=True)
    except (Exception, SystemExit) as e:
        bad += 1
        print(f'{kind} {seed}: NOT POSSIBLE, {type(e).__name__}: {str(e)[:300]}; {time.time() - start:.0f} s', flush=True)
print(f'{bad} wrong or not possible')
sys.exit(bool(bad))
