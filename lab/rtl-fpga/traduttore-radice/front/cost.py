"""How much a translation costs in the engine: operations of FNX-IR and instructions of FNX-W (after the legalization of the compiler), with the translator that the
project uses today and with this one.

  python3 -I cost.py FILE.v[,OTHER.v] TOP CLOCK=PERIOD[@PHASE][,...] [DEFINE|DEFINE]"""
import os
import shutil
import sys
import tempfile
import time

HERE = os.path.dirname(os.path.abspath(__file__))
RTL = os.path.join(HERE, "..", "..")
sys.path[:0] = [HERE, os.path.join(RTL, "n5-clock", "fnxir2"), os.path.join(RTL, "fase1", "fnxir"), os.path.join(RTL, "fase2", "compilatore")]
sys.setrecursionlimit(20000)
import abbassa  # noqa: E402
import check  # noqa: E402
import netlist  # noqa: E402
import tree  # noqa: E402


def new(files, top, clock, defines):
    folder = tempfile.mkdtemp(prefix="cost_")
    try: tree.verilator(files, top, folder, defines); return netlist.translate(tree.load(folder, (files, top, defines)), check.clocks(clock), lambda: tree.divisions(files, top, defines))[0]
    finally: shutil.rmtree(folder)


def old(files, top, clock, defines):
    import converti
    import converti2
    text, _ = converti.mlir_da_verilog(files, top, defines)
    return converti2.converti2_testo(text, "verilog", converti2.leggi_clock(clock.split(",")), converti2._forme_negedge(files, top, defines))[0]


def main(a):
    from legalizza import legalizza
    files, defines = [os.path.abspath(f) for f in a[0].split(",")], [d for d in (a[3] if len(a) > 3 else "").split("|") if d]
    for name, f in (("today", old), ("new", new)):
        start = time.time()
        try: v2 = f(files, a[1], a[2], defines)
        except Exception as e: print(f"{a[1]} {name}: not translated: {str(e)[:200]}"); continue
        seconds = time.time() - start; v0, _ = abbassa.abbassa(v2)
        print(f"{a[1]} {name}: {len(v2.regs)} registers, {len(v2.mems)} memories, FNX-IR {len(v2.nodi)} operations, version 0 {len(v0.nodi)}, FNX-W {len(legalizza(v0).istr)} instructions, {seconds:.1f} s", flush=True)


if __name__ == "__main__": main(sys.argv[1:])
