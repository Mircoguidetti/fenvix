"""Translates one circuit and compares it with Verilator on the original files.

  python3 -I check.py FILE.v[,OTHER.v] TOP RESET[,RESET]|- [CLOCK=PERIOD[@PHASE][,...]|- [DEFINE|DEFINE]]      without clocks, they are looked for in the circuit
One line comes out: "0 differenze", "DIFFERENZA ...", "FERMATO: reason" (not translated) or "SENZA RIFERIMENTO: reason" (Verilator refuses the file)."""
import json
import os
import re
import resource
import select
import shutil
import signal
import sys
import tempfile
import threading
import time
import traceback

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
sys.setrecursionlimit(20000)
import bench  # noqa: E402
import netlist  # noqa: E402
import proof  # noqa: E402
import solver  # noqa: E402
import tree  # noqa: E402

CACHE = os.environ.get("FRONT_CACHE", os.path.join(tempfile.gettempdir(), "front-cache"))
TICKS = 150
LARGE = 1 << 18      # words of memory
PLAIN = os.environ.get("FRONT_PLAIN", "1") != "0"   # also against a model without public variables, that Verilator puts in order in its own way: a difference only there is "two answers"
WITHOUT = os.environ.get("FRONT_PLAIN") == "all"   # also against a model without the optimizations of Verilator.
RUNS = [(3, False, False), (5, True, False), (7, True, True)]   # seed, random states, through abbassa.py
FILE = 4 << 30       # bytes of one file: the tree that Verilator writes grows with the square of the processes that write one vector
MEMORY = 3 << 30     # bytes that the process of a circuit may use: four of them stay within 16 GB


def clocks(text):
    out = {}
    for x in text.split(","):
        n, p = x.split("="); p, _, f = p.partition("@"); out[n] = (int(p), int(f or 0))
    return out


def periods(names):
    """the periods that a circuit is tried with when nobody gives them. The edges of two clocks may never come together, always, or one time out of two"""
    names = sorted(names); one = {n: (2, 0) for n in names[:1]}
    return [{**one, **{n: x[k % len(x)] for k, n in enumerate(names[1:])}} for x in (((6, 1), (10, 3), (6, 2)), ((2, 0),), ((4, 0), (6, 0), (10, 1)))] if len(names) > 1 else [one]


def judge(files, top, resets=None, clock=None, defines=(), ticks=TICKS, runs=RUNS, spoil=None, misread=None):
    """(outcome, details); without `clock` the clocks and the resets are looked for in the circuit. The outcomes: same; partial (nothing is different, but some registers
    could not be compared); different; two answers (Verilator with other options gives our values, and the translator has written a note, Netlist.notes); unwarned (the same without a note); no witness (every model of Verilator is different from us, and all of them have the same mistake of their C++ there, cxx.py: only a calculation by hand can say who is right); stop (not translated); no reference (Verilator refuses the file).
    spoil: function that puts a mistake in the translation and says which one (mutants.py)
    misread: key of a mistake to put in the tree that the translator reads (misread.py)"""
    folder = tempfile.mkdtemp(prefix="front_"); results = []
    try:
        try:
            tree.verilator(files, top, folder, defines); t = tree.load(folder, (files, top, defines))
            if clock is None: found, resets = netlist.clocks_of(t); tried = periods(found)
            else: tried = [clocks(clock)]
            if misread: import misread as wrong_reading; t = tree.load(folder, (files, top, defines)); wrong_reading.spoil(t, misread)   # noqa: E702, PLC0415   a tree just read, as in misread.py: looking for the clocks may change it
        except tree.Stop as e: return "stop", str(e)
        except RecursionError: return "stop", DEEP
        ports = {n.strip() for n, d in t.variables.values() if d.get("isPrimaryIO") and d.get("direction") == "INPUT"}; wrong = {*tried[0], *(resets or ())} - ports
        if wrong and clock is not None: return "stop", f"{', '.join(sorted(wrong))}: not an input of {top}"   # with a wrong name another translation would be tried
        for given in tried:
            EARLIER[:] = results; results.append(compared(files, top, defines, folder, t, given, resets, ticks, runs, spoil, len(tried)))
            if len(tried) > 1: results[-1] = results[-1][0], f"[{','.join(f'{n}={p}@{f}' for n, (p, f) in given.items())}] {results[-1][1]}"
            if results[-1][0] == "different": break
        return min(results, key=lambda x: ORDER.index(x[0]))   # the worst one
    except tree.NoReference as e: return "no reference", str(e)
    finally: shutil.rmtree(folder, ignore_errors=True)


ORDER = ["broken", "different", "unwarned", "no witness", "two answers", "stop", "partial", "same"]
FAILED = {"different", "unwarned", "no witness", "broken", "slow"}   # no proof is over while one of these is there: `slow` has to be done again with more time, and `no witness` has to be worked out by hand
CUSTOMER, PUBLIC, PLAINEST = "", "only with public variables", "only with -O0"   # the models, as Tree.doubts calls them

DEEP = "a calculation too deep for this translator: thousands of steps, each one made from the one before"


def compared(files, top, defines, folder, t, given, resets, ticks, runs, spoil, share=1):
    """(outcome, details) with these clocks. share: how many patterns of the clocks there are, that divide the time of the proof"""
    made = {}

    def translation(junk, watch):
        if (junk, watch) not in made: made[junk, watch] = netlist.translate(t, given, lambda: tree.divisions(files, top, defines), junk, watch)[::-1]
        return made[junk, watch]
    try: net, fnx = translation(False, True)
    except tree.Stop as e: return "stop", str(e)
    except RecursionError: return "stop", DEEP
    limits = solver.Limits(net, net.asked(fnx)); runs = [(bench.LIMITS, True, False), *runs]; mistake = spoil(fnx) if spoil else ""; outside = {net.port(n): x for n, x in given.items()}   # also those that the translation has not kept as clocks
    ref = bench.Reference(folder, net, fnx, outside, CACHE, limits); resets = {net.port(n) for n in resets or ()}
    if solver.available: limits.prove(proof.Proof(net, fnx, folder, outside, time.process_time() + proof.SECONDS / share))
    if sum(m["profondita"] for m in fnx.mems.values()) > LARGE: ticks = min(ticks, 30)   # every tick reads, changes and compares all the words

    wrong = limits.proof.wrong if limits.proof else set()   # what only our own translation reads past the end of something: the tree of Verilator has a value of its own there, so it is not "a value that the C++ does not define"
    mistaken = lambda n: n in wrong or re.sub(r"\[\d+\]$", "", n) in wrong   # noqa: E731   the proof speaks of a whole memory, the bench of one of its words
    unknown, where = set(), []   # names of the values that the C++ of the first model does not define; [(model, names of what is different there)]

    def compare(ref, watch=True, runs=runs, late=(), follow=False, sure=False):
        """the differences, and how many of them have no value of their own in the C++ of Verilator. At the end of each one: True if it comes from states chosen at random.
        sure: they may be chosen also when this model hides a value, because it can only make more differences"""
        free = sure or not ref.hidden
        def go(junk): return [(*x, scatter and free) for seed, scatter, lowered in runs if not lowered or fnx.regs or fnx.mems for x in bench.compare(ref, *translation(False, watch), seed, ticks, resets, scatter and free, lowered, junk, late, follow)]
        found = go(None)
        if found and not spoil: found = [(k, "register" if kind == "undefined" and mistaken(n) else kind, n, *x) for k, kind, n, *x in go(translation(True, watch))]; unknown.update(x[2] for x in found if x[1] == "undefined")
        return [x for x in found if x[1] != "undefined"], sum(x[1] == "undefined" for x in found)

    def outputs_of(folder, tidy=False, loose=False):
        """the differences of the outputs with the model in this folder, whose registers are not looked at. tidy: but the bits past their width are taken away, as in the first comparison. loose: without the values that the C++ does not define, also if none has come out so far"""
        second = bench.Reference(folder, net, fnx, outside, CACHE, limits); second.unseen = tidy
        if not tidy: second.state = []
        return [(*x, False) for seed in (bench.LIMITS, 3, 9) for x in bench.compare(second, net, fnx, seed, ticks, resets, False, free=translation(True, True) if undefined or net.empty or loose else None) if x[1] == "output"]

    def outputs_only(options, public):
        """the same with a model made in another way, from the same inputs"""
        other = tempfile.mkdtemp(prefix="front_")
        try: tree.verilator(files, top, other, defines, options, None, public); return outputs_of(other)
        finally: shutil.rmtree(other, ignore_errors=True)

    def shared(found):
        """those of these differences with another model that the first model has too, in the same tick, and the one without optimizations as well: there it is not that model that is different, it is us"""
        for theirs in (lambda: outputs_of(folder, True)), (lambda: outputs_only(["-O0"], True)):
            try: mine = {(x[0], x[2]): x[4] for x in theirs()} if found else {}
            except tree.NoReference: continue   # a model that is not there excuses nothing
            found = [x for x in found if (x[0], x[2]) in mine and (mine[x[0], x[2]] == x[4] or not net.beyond({x[2]}))]   # two models that read what lies beyond a vector, and find two things, do not agree against us
        if found and not undefined and not net.empty: mine = {(x[0], x[2]) for x in outputs_of(folder, True, True)}; found = [x for x in found if (x[0], x[2]) in mine]   # a value that is not defined may come out for the first time with these inputs, the same in all the models: with more than 64 bits what is read past the end is all ones
        return found

    def differences(found, note=""):
        lines = {}
        for k, kind, n, ours, theirs, _ in found: lines.setdefault(n, f"DIFFERENZA tick {k}: {kind} {n}: ours {ours:#x}, Verilator {theirs:#x}")
        return lines, (f"{mistake}|" if spoil else "") + " / ".join(list(lines.values())[:6]) + f" ({len(found)} in all{note})"

    def outcome(found):
        """what these differences with other models are, if nothing else comes after them"""
        return "two answers" if net.notes() and all(net.explained(names & {x[2] for x in found}, model) for model, names in where) else "unwarned"

    def without(options, known=()):
        """the differences of a model without public variables, that nobody can look inside of. It may be the only one that never ends or stops the program: then this is what the circuit gets, together with what the models before it have shown (known)"""
        warned = net.notes(); note = "".join(f"; NOTE {x}" for x in warned)
        if options and known: so_far(outcome(known), f"{differences(known)[1]}; the model of Verilator without optimizations never ends, or stops the program{note}")
        elif options: so_far("partial" if ref.missing else "same", f"0 differenze, but the model of Verilator without optimizations never ends, or stops the program{note}")
        else: so_far("two answers" if warned and outcome(known) == "two answers" and net.explained({n for n, _ in fnx.uscite if not n.startswith("view~")}, CUSTOMER) else "unwarned", f"the model of Verilator that a customer has never ends, or stops the program, and the one with public variables does not{': ' + differences(known)[1] if known else ''}{note}")
        found = outputs_only(options, None); model = PLAINEST if options else CUSTOMER; where.append((model, {x[2] for x in found}))
        if found and undefined and clean and not compare(ref, runs=[(9, False, False)])[0]: same = {(x[0], x[2], x[4]) for x in outputs_of(folder, True)}; found = [x for x in found if (x[0], x[2], x[4]) not in same]   # the value of the first model, that comes from one that is not defined: there our state followed its own, and nothing else was different
        if found: lines, text = differences([*found, *known], note); so_far("two answers" if warned and net.explained(lines, model) and outcome(known) == "two answers" else "unwarned", text)
        return found, shared(found)
    found, undefined = compare(ref); again = found; clean = not found; where.append((PUBLIC, {x[2] for x in found}))   # clean: the first model has nothing else, also with the other seed of `outputs_of`, that `without` looks at
    if spoil and not found: return "same", f"{mistake}|"
    if found:   # nothing that another model does may lose it. If the next one stops the program, where a note says that Verilator is wrong, another simulator has to be asked
        text, asked = differences(found, "".join(f"; NOTE {x}" for x in net.notes()))[1], {x[2] for x in found}
        so_far(*(("no witness", f"{text}; NOBODY SAYS {', '.join(sorted(asked))}") if net.notes() and net.explained(asked, PUBLIC) else ("different", text)))
    alone, left = {x[2] for x in found if not x[-1]}, {x[2] for x in found}   # what is different also without states chosen at random; what no other model has explained yet
    hidden = lambda n: limits.proof and limits.proof.sure(n) and net.explained({n}, PUBLIC) or not mistaken(n) and any(models and CUSTOMER not in models | {None} and re.sub(r"\[\d+\]$", "", n) in {x for v in vs for x in (net.names[v], net.outputs.get(v))} for _, vs, models in net.remarks())   # noqa: E731   a note names this register or output, not only something before it, and says that the model of a customer is right: no output shows it (a copy whose inputs never change), or only from a state chosen at random. Or it is proved that the program of Verilator, as its tree says it, does what we do: only its C++ is different, and the note says why
    if found:   # does Verilator give our values without its optimizations, or when its variables are not all public? Then they have no value of their own. What else that model has in its own way does not matter
        for options, public in ((["-O0"], True), ([], False), (["-fno-dfg"], True)):
            other = tempfile.mkdtemp(prefix="front_"); names = lambda xs: {x[2] for x in xs[0]}   # noqa: E731
            try:
                tree.verilator(files, top, other, defines, options, None, public); second = bench.Reference(other, net, fnx, outside, CACHE, limits); can = second.shows(ref, left)
                if can: left -= can - names(compare(second, sure=True))
                can = {n for n in left & alone if re.sub(r"\[\d+\]$", "", n) not in second.missing}   # it cannot follow the states chosen at random, but it shows them, and they are different also without
                if can: left -= can - names(compare(second, runs=[x for x in runs if not x[1]]))
            except tree.NoReference: pass
            finally: shutil.rmtree(other, ignore_errors=True)
            if all(n.startswith("__V") for n in left) and any(not x[2].startswith("__V") for x in found): left = set()   # variables that Verilator has made for itself: only what they lead to counts
            if not left: break
        again = [x for x in found if x[2] in left]
        try:
            if again and all(n in alone or hidden(n) for n in left) and (not undefined or net.notes() and net.explained(unknown, PUBLIC)):   # the values that the C++ does not define are left out one by one, and a note says so
                apart_ = {x[2] for x in outputs_only([], True)}; seen = lambda n: net.affected({v for v, x in net.names.items() if x == re.sub(r"\[\d+\]$", "", n)} | {v for v, x in net.outputs.items() if x == n}) & apart_   # noqa: E731
                if all(x[2] not in left or x[2] in apart_ or hidden(x[2]) for x in found if x[1] == "output") and all(seen(n) or hidden(n) for n in left) and not outputs_only([], None): again = []   # the model of a customer gives our outputs, where this one does not. It has nothing to say about a register that no output shows, unless the note does
        except tree.NoReference: pass
    elif net.views or net.late_writes: found, more = compare(ref, False, runs[:3], {*net.views, *net.late_writes}, undefined > 0); again = found; undefined += more   # what the engine gets: without the outputs that only the bench needs
    theirs = None   # the outputs where the model of a customer, once it has been looked at, is not worth what ours is
    for options, wanted in (([], PLAIN or ref.cleaned), (["-O0"], WITHOUT)):   # does the model of a customer give the same outputs? Not always, when this one had bits past the width of a register. Also when there are differences already: the reason of one does not explain another
        if wanted and not again:
            more, again = without(options, found); again = [x for x in again if theirs is None or x[2] in theirs]; theirs = theirs if options else {x[2] for x in more}   # where that model gives our value, the others are only another answer
            known = {x[2] for x in found}; found, again = [x for x in more if x[2] not in known] + found, [x for x in again if x[2] not in known]   # those that are known have been explained above
    warned = net.notes(); note = "".join(f"; NOTE {x}" for x in warned)
    if undefined: note = f"; {undefined} values that the C++ of Verilator does not define, or gets wrong (Runner.junk){note}"   # first: the lists of results keep only the beginning of a long text
    if net.clock_outputs: note += f"; {len(net.clock_outputs)} outputs that follow a clock, compared only at the level that it has before its edge"
    if ref.hidden: note += "; no states chosen at random, because there is a latch that cannot be read"
    if ref.cleaned: note += f"; {ref.cleaned} times Verilator had left bits past the width of a register"
    loose = undefined and not (warned and net.explained(unknown, PUBLIC))   # a value that the C++ does not define, and nothing says so
    if found:
        lines, text = differences(found, note)
        if again and not spoil and (asked := {n for n in {x[2] for x in again} if net.unwitnessed({n})}) and all(x[2] in asked or hidden(x[2]) for x in again): return "no witness", f"{text}; NOBODY SAYS {', '.join(sorted(asked))}"   # witness.py asks another simulator for these
        return "different" if again else "two answers" if warned and all(net.explained(names & lines.keys(), model) for model, names in where) and not loose else "unwarned", text
    if loose: return "unwarned", f"0 differenze{note}"
    moved, bits = ref.moved(); note = f", {moved * 100 // max(bits, 1)}% of the bits moved{limits.said()}{note}"   # first too: exam.py looks for it
    text = f"0 differenze ({len(fnx.regs)} registers, {len(fnx.mems)} memories, {len(fnx.nodi)} operations{note})"
    if "WRONG RULE" in text: return "broken", f"the proof takes for granted something that is not so: {text}"
    return ("partial", f"{text} NOT COMPARED {len(ref.missing)}: {', '.join(ref.missing[:3])}") if ref.missing else ("same", text)


def so_far(outcome, details):
    """what the circuit gets if the process ends here: the C++ of another model may stop it at any moment"""
    if SAY: SAY(min([*EARLIER, (outcome, details)], key=lambda x: ORDER.index(x[0])))


EARLIER = []   # the outcomes of the same circuit with other clocks: a worse one is not lost if the process ends now


SAY = None   # only in the process of one circuit


FORK = threading.Lock()   # a child must not get the open pipes of the others: the one that waits for them would see them close too late


ALONE = threading.Lock()
STOPS = "the model of Verilator stops the program"
DIED = "the process of the circuit has died"


def apart(limit, *args, **named):
    """judge in a process of its own: (outcome, details, seconds). A circuit that needs more time or memory gets four times the time and twice the memory, one at a time"""
    start = time.time(); outcome, details = once(limit, MEMORY, *args, **named)
    if outcome == "slow" or outcome == "no reference" and details == tree.DIES or outcome == "broken" and details == DIED:   # some libraries fall when there is no more memory, without saying so
        with ALONE: outcome, details = once(4 * limit, 2 * MEMORY, *args, **named)
    if outcome == "no reference" and details == STOPS: outcome, details = once(limit, MEMORY, *args, solved=False, **named)   # or was it our own solver, that has taken all the memory?
    return outcome, details, round(time.time() - start, 1)


def once(limit, memory, *args, solved=True, **named):
    """the C++ of a circuit may stop the whole process, write on the output, never end or take all the memory. The process sends one line for each `so_far`, and the last one is the outcome"""
    global SAY
    start = time.time(); folder = tempfile.mkdtemp(prefix="circuit_")   # a child that is killed leaves everything there
    with FORK:
        read, write = os.pipe(); child = os.fork()
        if child: os.close(write)
    if not child:
        try:
            os.setsid(); os.close(read); resource.setrlimit(resource.RLIMIT_AS, (memory, memory)); resource.setrlimit(resource.RLIMIT_FSIZE, (FILE, FILE)); tempfile.tempdir = os.environ["TMPDIR"] = folder; quiet = os.open(os.devnull, os.O_WRONLY); os.dup2(quiet, 1); os.dup2(quiet, 2)
            h = open(write, "w"); SAY = lambda r: print(json.dumps(r), file=h, flush=True)   # noqa: SIM115
            if not solved: solver.available, solver.missing = False, "the solver takes too much memory here"
            try: r = judge(*args, **named)
            except MemoryError as e: r = "slow", str(e) or f"more than {memory >> 30} GB of memory"
            except Exception as e: r = "broken", repr(e)[:200] + " " + " < ".join(f"{f.name}:{f.lineno}" for f in reversed(traceback.extract_tb(e.__traceback__)[-3:]))
            SAY(r)
        finally: os._exit(0)
    parts = []
    while select.select([read], [], [], max(0, start + limit - time.time()))[0]:
        parts.append(os.read(read, 1 << 16))
        if not parts[-1]: break
    os.close(read); late = not parts or parts[-1] != b""
    if late: os.killpg(child, signal.SIGKILL)   # only what this call has started: the child leads its own group
    status = os.waitpid(child, 0)[1]; shutil.rmtree(folder, ignore_errors=True); text = b"".join(parts)
    outcome, details = ("slow", f"more than {limit} s") if late else json.loads(text.splitlines()[-1]) if text else ("no reference", "the model of Verilator never ends") if os.waitstatus_to_exitcode(status) == -signal.SIGVTALRM else ("no reference", STOPS) if os.waitstatus_to_exitcode(status) in (1, -signal.SIGABRT) else ("broken", DIED)
    return outcome, details.replace("\n", " ")


WORDS = {"same": "|", "partial": "|", "different": "|", "unwarned": "DUE RISPOSTE SENZA AVVISO:", "no witness": "NESSUN MODELLO DI VERILATOR DÀ IL NOSTRO VALORE, E TUTTI HANNO UN ERRORE LÌ:", "two answers": "VERILATOR HA DUE RISPOSTE:", "stop": "FERMATO:", "no reference": "SENZA RIFERIMENTO:"}


def main(a):
    if len(a) < 3: print(__doc__); return
    outcome, text = once(1 << 20, 1 << 36, [os.path.abspath(f) for f in a[0].split(",")], a[1], [] if a[2] == "-" else a[2].split(","), a[3] if len(a) > 3 and a[3] != "-" else None, [d for d in (a[4] if len(a) > 4 else "").split("|") if d])
    print(a[0], WORDS.get(outcome, "GUASTO:"), text.replace("\n", " "))


if __name__ == "__main__": main(sys.argv[1:])
