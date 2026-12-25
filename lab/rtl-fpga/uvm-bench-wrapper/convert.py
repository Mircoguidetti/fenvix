"""lr10-fnxir/converti_lr10.py, not changed, that also saves what the converter dropped or warned about, for `genera.py --rapporto`.
Usage: FERMO=... python3.11 -I convert.py LR10_DIR REPORT.json verilog --top NAME files... -o OUT.fnx"""
import json
import os
import sys
import threading

lr10, report = sys.argv[1], os.path.abspath(sys.argv[2])
sys.path.insert(0, lr10)
import converti_lr10 as C  # noqa: E402

original = C.converti.converti_testo


def with_report(*a, **k):
    fnx, found = original(*a, **k)
    with open(report, 'w') as f:
        json.dump({'scartate': found['scartate'], 'avvisi': found['avvisi']}, f, indent=1, sort_keys=True)
    return fnx, found


C.converti.converti_testo = with_report
args = [os.path.abspath(x) if os.path.exists(x) or x.endswith('.fnx') else x for x in sys.argv[3:]]
result = []
os.chdir(C.converti_leggero.FNXIR)
sys.setrecursionlimit(2_000_000)
threading.stack_size(1 << 30)
t = threading.Thread(target=lambda: result.append(C.converti.main(args)))
t.start()
t.join()
sys.exit(result[0] if result else 1)
