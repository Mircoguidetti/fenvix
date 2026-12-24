"""Translates one circuit and compares it with Verilator on the original files.

  python3 -I check.py FILE.v[,OTHER.v] TOP RESET[,RESET]|- CLOCK=PERIOD[@PHASE][,...] [DEFINE|DEFINE]
One line comes out: "0 differenze", "DIFFERENZA ...", "FERMATO: reason" (not translated) or "SENZA RIFERIMENTO: reason" (Verilator refuses the file)."""
import json
import os
import select
import shutil
import signal
import sys
import tempfile
import time
import traceback

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
sys.setrecursionlimit(20000)
import bench  # noqa: E402
import netlist  # noqa: E402
import tree  # noqa: E402

CACHE = os.environ.get("FRONT_CACHE", os.path.join(tempfile.gettempdir(), "front-cache"))
TICKS = 150
RUNS = [(3, False, False), (5, True, False), (7, True, True)]   # seed, random states, through abbassa.py


def clocks(text):
    out = {}
    for x in text.split(","):
        n, p = x.split("="); p, _, f = p.partition("@"); out[n] = (int(p), int(f or 0))
    return out


def judge(files, top, resets=None, clock=None, defines=(), ticks=TICKS, runs=RUNS, spoil=None):
    """(outcome, details); without `clock` the clocks and the resets are looked for in the circuit. spoil: function that puts a mistake in the translation and says
    which one (mutants.py)"""
    folder = tempfile.mkdtemp(prefix="front_")
    try:
        try:
            tree.verilator(files, top, folder, defines); t = tree.load(folder)
            if clock is None:
                found, resets = netlist.clocks_of(t)
                given = {n: (6, 1) if k else (2, 0) for k, n in enumerate(sorted(found))}
            else: given = clocks(clock)
            fate = lambda: tree.divisions(files, top, defines)   # noqa: E731
            fnx, net = netlist.translate(t, given, fate, watch=True)
        except tree.Stop as e: return "stop", str(e)
        mistake = spoil(fnx) if spoil else ""
        ref = bench.Reference(folder, net, fnx, {n: x for n, x in given.items() if n in net.inputs.values()}, CACHE)

        def compare(other=None):
            return [x for seed, scatter, lowered in runs if not lowered or fnx.regs or fnx.mems for x in bench.compare(ref, net, fnx, seed, ticks, resets, scatter, lowered, other)]
        found, undefined = compare(), 0
        if spoil: return "different" if found else "same", f"{mistake}|{found[:1]}"
        if found:   # is our value wrong, or does the C++ of Verilator have no value of its own there?
            fnx2, net2 = netlist.translate(t, given, fate, other=True, watch=True); found = compare((net2, fnx2))
            undefined = sum(x[1] == "undefined" for x in found); found = [x for x in found if x[1] != "undefined"]
        note = f"; {undefined} values that the C++ of Verilator does not define, or gets wrong (Runner.other)" if undefined else ""
        if found:
            lines = {}
            for k, kind, n, ours, theirs in found: lines.setdefault(n, f"DIFFERENZA tick {k}: {kind} {n}: ours {ours:#x}, Verilator {theirs:#x}")
            return "different", " / ".join(list(lines.values())[:6]) + f" ({len(found)} in all{note})"
        moved, bits = ref.moved(); note += f", {moved * 100 // max(bits, 1)}% of the bits moved"
        missing = [n for n in ref.missing if not n.split(".")[-1].startswith("__V")]
        return "same", f"0 differenze ({len(fnx.regs)} registers, {len(fnx.mems)} memories, {len(fnx.nodi)} operations{note})" + (f" NOT COMPARED: {', '.join(missing[:3])}" if missing else "")
    except tree.NoReference as e: return "no reference", str(e)
    finally: shutil.rmtree(folder, ignore_errors=True)


def apart(limit, *args, **named):
    """judge in a process of its own: the C++ of a circuit may stop the whole process, write on the output or never end. (outcome, details, seconds)"""
    start, (read, write) = time.time(), os.pipe(); child = os.fork()
    if not child:
        try:
            os.setsid(); os.close(read); quiet = os.open(os.devnull, os.O_WRONLY); os.dup2(quiet, 1); os.dup2(quiet, 2)
            try: r = judge(*args, **named)
            except Exception as e: r = "broken", repr(e)[:200] + " " + " < ".join(f"{f.name}:{f.lineno}" for f in reversed(traceback.extract_tb(e.__traceback__)[-3:]))
            with open(write, "w") as h: json.dump(r, h)
        finally: os._exit(0)
    os.close(write); parts = []
    while select.select([read], [], [], max(0, start + limit - time.time()))[0]:
        parts.append(os.read(read, 1 << 16))
        if not parts[-1]: break
    os.close(read); late = not parts or parts[-1] != b""
    if late: os.killpg(child, signal.SIGKILL)   # only what this call has started: the child leads its own group
    status = os.waitpid(child, 0)[1]; text = b"".join(parts)
    outcome, details = ("slow", f"more than {limit} s") if late else json.loads(text) if text else ("no reference", "the model of Verilator stops the program") if os.waitstatus_to_exitcode(status) in (1, -signal.SIGABRT) else ("broken", "the process of the circuit has died")
    return outcome, details.replace("\n", " "), round(time.time() - start, 1)


WORDS = {"same": "|", "different": "|", "stop": "FERMATO:", "no reference": "SENZA RIFERIMENTO:"}


def main(a):
    outcome, text = judge([os.path.abspath(f) for f in a[0].split(",")], a[1], [] if a[2] == "-" else a[2].split(","), a[3], [d for d in (a[4] if len(a) > 4 else "").split("|") if d])
    print(a[0], WORDS[outcome], text.replace("\n", " "))


if __name__ == "__main__": main(sys.argv[1:])
