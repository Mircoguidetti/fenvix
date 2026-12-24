"""Translates the whole chip with traduttore-radice/front (only read) and prints time and memory of each step, and where it stops.

python3 -I full.py FRONT_FOLDER ALL_SV EMPTY_FOLDER      needs verilator in the PATH, 9 GB of disk and more than 13 GiB of memory:
on 2026-12-24, on 16 GB, json.loads of the schedule tree (2.6 GB) ended with MemoryError after the clocks were found;
the limit below, 12 GiB, is for a machine of 16 GB: raise it on a larger one
ALL_SV is written by prepare.sh. The only thing the translator refuses, $value$plusargs, is replaced with 0 in a copy: without that option the chip prints nothing."""
import collections
import glob
import os
import pickle
import resource
import subprocess
import sys
import threading
import time
import traceback

sys.path.insert(0, sys.argv[1])
import netlist  # noqa: E402
import tree  # noqa: E402

sys.setrecursionlimit(100000)
folder, start = sys.argv[3], time.time()
text = open(sys.argv[2]).read(); line = """void'($value$plusargs("show_mem_paths=%0b", show_mem_paths));"""
print("replaced:", text.count(line)); os.makedirs(folder + "/trees")
with open(folder + "/chip.sv", "w") as f: f.write(text.replace(line, "show_mem_paths = 1'b0;"))
del text


def trees():
    try: tree.verilator([folder + "/chip.sv"], "chip_earlgrey_verilator", folder + "/trees")
    except tree.NoReference: pass      # it is stopped below, on purpose


def count():      # translates, saves the result and counts its operations
    program = netlist.translate(t, clocks)[0]
    with open(folder + "/program.pickle", "wb") as f: pickle.dump(program, f)
    return len(program.nodi), collections.Counter(x[0] for x in program.nodi.values()), len(program.regs)


worker = threading.Thread(target=trees, daemon=True); worker.start()
old = -1
while True:      # the translator reads only the two trees: Verilator is stopped when they are written
    time.sleep(8); found = glob.glob(folder + "/trees/Vt_*_sched.tree.json"); size = os.path.getsize(found[0]) if found else -1
    if size > 0 and size == old: break
    if not worker.is_alive() and size <= 0: sys.exit("Verilator stopped before writing the trees")
    old = size
subprocess.run(["pkill", "-f", "verilator_bin.*" + folder + "/trees"])
print("trees", round(time.time() - start), "s", flush=True)
resource.setrlimit(resource.RLIMIT_AS, (12 << 30,) * 2)
t = tree.load(folder + "/trees"); print("loaded", round(time.time() - start), "s", flush=True)
clocks = {"clk_i": (2, 0), "cio_spi_device_sck_p2d_i": (6, 1)}
for name, work in (("signals from outside that start a process", lambda: netlist.clocks_of(t)), ("operations, of each kind, registers", count)):
    try: print(name, work(), flush=True)
    except BaseException as e: print(name, "stop:", type(e).__name__, str(e)[:900], flush=True); traceback.print_exc(limit=-3)
    print(round(time.time() - start), "s", resource.getrusage(resource.RUSAGE_SELF).ru_maxrss / 1e6, "GB", flush=True)
