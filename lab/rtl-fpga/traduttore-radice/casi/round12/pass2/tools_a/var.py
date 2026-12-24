"""var.py FILE TOP CLOCK: come jd, con piu' versioni di Verilator (dfg spento)"""
import os, sys; sys.path[:0] = [os.path.dirname(os.path.abspath(__file__)), os.environ["F"]]; os.environ["FRONT"] = os.environ["F"]
import jd; jd.VARIANTS = {"serie": [], "senza-dfg": ["-fno-dfg"], "O0": ["-O0"], "O3": ["-O3"], "pub": ["--public-flat-rw"], "unique": ["--x-initial", "unique", "--x-assign", "unique"], "zero": ["--x-initial", "0", "--x-assign", "0"]}
print(*jd.apart(95, [os.path.abspath(sys.argv[1])], sys.argv[2], jd.parse_clocks(sys.argv[3]), 400))
