"""Proof M6 of docs/rtl-fpga/multi-fpga/PIANO.md: the proofs see a fault put in the new code, at least one for each rule of §3.

Each fault is one change in a copy of this folder; the copy without changes goes first and has to pass. A fault that nothing sees ends with exit code 1.

    python faults.py [--processes 2] [--only WORDS OF ONE FAULT] [--part I N]
"""
import argparse
import concurrent.futures as cf
import os
import shutil
import subprocess
import sys
import tempfile

HERE = os.path.dirname(os.path.abspath(__file__))
LAB = os.path.dirname(HERE)
ROOT = os.path.dirname(os.path.dirname(LAB))
PROOFS = (('rules', 0, 150), ('same', 0, 20), ('spoiled', 0, 14), ('random', 0, 24), ('circuit', 0, 12), ('random', 24, 60), ('random', 84, 120), ('files', 0, 2), ('remedies', 0, 27))     # until the first that does not pass
M, C, D, E, V, H, W = 'multi_graph.py', 'compile_multi.py', 'deadlines.py', 'emit_multi.py', 'verify_multi.py', 'lane.py', 'work_folder.py'
N, P, T, R, X = 'lane_choice.py', 'placement.py', 'github/table.py', 'remedies.py', 'fast_multi.py'
FAULTS = (                                                  # (what is wrong, file, text, its replacement)
    ('the XRCV does not wait for its batch', M, "self.deadline.get(where[z.scrive], 0) if self.arrives(z) else 0", "0"),
    ('the XSEND does not know the exchange', M, "return d + max(0, self.X - self.deadline.get(self.state_slots[z.dest], 0)) if self.leaves(z) else d", "return d"),
    ('one cycle of the exchange is lost', M, "return d + max(0, self.X - self.deadline.get(", "return d + max(0, self.X - 1 - self.deadline.get("),
    ('state slots that start from 0, on the ones of the outputs', M, "first = len(self.slots)", "first = 0"),
    ('the instruction has the old slot', M, "            z.dest += first\n", "            pass\n"),
    ('words sent with the name of another', M, "at = {x: (s['nome'], j) for", "at = {x: (s['nome'], max(0, j - 1)) for"),
    ('the work behind a word forgets the exchange', M, "end[i] += max(0, self.X - deadline.get(w, 0))", "pass"),
    ('the work behind a word: the least of its readers', M, "behind[w] = max(behind.get(w, 0), int(out[i]))", "behind[w] = int(out[i])"),
    ('the work that no word starts is not looked at', M, "return behind, int(out.max(initial=0))", "return behind, 0"),
    ('deadlines one cycle too late', D, "max(0, cycles - v)", "max(0, cycles - v + 1)"),
    ('one FPGA alone decides the deadline of a word', D, "min(new[w], max(0, cycles - v))", "max(0, cycles - v)"),
    ('deadlines found in one round', D, "        if new == out:\n            return out, fits\n        out = new\n    return out, False", "        return new, fits\n    return out, False"),
    ('a Vcycle that is too short is good', D, "fits = fits and v <= cycles", "pass"),
    ('the earliest deadline is one cycle too early', D, "max(new[w], v - cycles)", "max(new[w], v - cycles - 1)"),
    ('the earliest deadlines found in one round', D, "            return out\n        out = new\n", "            return out\n        return new\n"),
    ('the work before a word forgets the exchange', M, "int(out[i] + self.end[i]) + self.X for", "int(out[i] + self.end[i]) for"),
    ('the work before a word does not wait for the words of others', M, "begin[i] = deadline.get(w, 0)", "begin[i] = 0"),
    ('one value too many', D, "if len(points(limits(half))) <= count:", "if len(points(limits(half))) <= count + 1:"),
    ('values for all the FPGAs together', D, "words = [w for w in late if owner[w] == p]", "words = list(late)"),
    ('the values are not the nearest', D, "while good - bad > 1 / 1024:", "while good - bad > 1:"),
    ('a word after the latest', D, "min(1, part + far)", "part + far"),
    ('a value that is not between the limits', D, "next(x for x in some if x >= low)", "some[0]"),
    ('one part of the way for all the programs', C, "for part in o.parts:", "for part in o.parts[:1]:"),
    ('always the same number of deadlines', C, "range(o.levels, -1, -1)", "(o.levels, 0)"),
    ('no last try without deadlines', C, "range(o.levels, -1, -1)", "range(o.levels, 0, -1)"),
    ('the last deadlines tried, not the best', C, "(best is None or worst < best[1])", "True"),
    ('the longest program is kept', C, "worst < best[1]", "worst > best[1]"),
    ('the shortest Vcycle is not the shortest', D, "low = half + 1", "low = half + 2"),
    ('the table: the seeds of the confirmation count for the lane', T, "lambda n: best(of, s, n, 'lane'), CHOICE, LANE, True)", "lambda n: best(of, s, n, 'lane'), CHOICE + CONFIRM, LANE, True)"),
    ('the table: a torus that is not there', T, "if set(by_torus) == TORUSES[kind] else None", "if by_torus else None"),
    ('the table: a split chosen and confirmed on the same seeds', T, "CONFIRM, SPLIT, False)", "CHOICE, SPLIT, False)"),
    ('the table: a split that nobody tried', T, "if len(medians) < len(SPLITS):", "if len(medians) < 2:"),
    ('the table: two exchanges together', T, "out[report['exchange']]", "out[1919]"),
    ('the table: only the compiler of the lane', T, "for x in of.values() for r in x.values()}", "for (_s, _n, k), x in of.items() if k == 'lane' for r in x.values()}"),
    ('the table: another Verilator', T, "VERILATOR = 19.96", "VERILATOR = 9.27"),
    ('the table: one seed may be worse', T, "min(gain.values()) > 1", "True"),
    ('the C++ does not wait for the head', H, "'ready_at(HEAD, HEAD + n), missing(n, 0);'", "'ready_at(n, 0), missing(n, 0);'"),
    ('the registers of the network are never too many', R, "        graph.later = {z.n:", "        graph.later = {} and {z.n:"),
    ('no instruction is moved', R, "        yield from self._moved('')\n", ""),
    ('the lane stays', R, "if any(x.fast for x in self.placed):", "if False:"),
    ('the memories are arranged as before', R, "place(part, o, seed, level=True)", "place(part, o, seed)"),
    ('the memories and the lane together', R, "        if self.o.lane:\n", "        if False:\n"),
    ('nothing is moved after the first other placement', R, "            yield from self._moved(name + ', ')\n", ""),
    ('an instruction that leaves the lane is counted there', R, "fast = {k for k in fast if new.core[k] == lane_core}", "fast = set(fast)"),
    ('the other FPGA keeps the placements refused', C, "ways[p].full.append((left[p][0], deadline, x))", "ways[0].full.append((left[p][0], deadline, x))"),
    ('the report does not say what was tried', C, "    if remedied:\n", "    if False:\n"),
    ('an answer for other deadlines', C, "tuple(deadline.get(w, 0) for _i, w in (*x.behind.arriving, *x.behind.leaving))", "None"),
    ('an answer to another question', C, "p: (f.__name__, tuple(", "p: (None, tuple("),
    ('inputs that do not have the time to go in', C, "bound <= o.exchange and fits and", "bound <= o.exchange and"),
    ('what the check finds is not looked at', C, "    if errors:\n        raise CheckFailed(f'the program", "    if False:\n        raise CheckFailed(f'the program"),
    ('the files of the program of before stay', C, "        remove_old(x.out)\n", "        pass\n"),
    ('a file of another program is good', X, "if hashlib.sha256(content).hexdigest() != digest:", "if False:"),
    ('first contents of the memories in run_chip.py', 'run_chip.py', "if m.doc['isa'] > 100:", "if False:"),
    ('the table: the lane is worth as little as the split', T, "LANE, SPLIT = 1.05,", "LANE, SPLIT = 1.03,"),
    ('the deadlines are never tried', C, "for part in o.parts:", "for part in ():"),
    ('the Vcycle is as long as the shortest FPGA', C, "max([q.cycles for q in parts] + [o.L])", "min([q.cycles for q in parts])"),
    ('the credit is not looked at', C, "max(shortest, -(-held // Q))", "shortest"),
    ('the credit is short of one cycle', C, "-(-held // Q)", "held // Q"),
    ('the credit forgets the way back', C, "o.exchange + o.back + spread if", "o.exchange + spread if"),
    ('the credit forgets the spread of the sends', C, "o.L + max(ts) - min(ts) if ts", "o.L if ts"),
    ('the exchange tolerated is one too long', C, "late = [cycles + b['scadenza'] - o.L", "late = [cycles + b['scadenza'] + 1 - o.L"),
    ('the exchange tolerated forgets the credit', C, "(room - spread) // 2)", "room)"),
    ('the Vcycle is always guaranteed', C, "guaranteed=bound is not None and bound <= o.exchange and", "guaranteed=bound is not None and"),
    ('the longest exchange is short', C, "loader.scambio_massimo(o.transport, o.ports)", "loader.scambio_massimo(0, o.ports)"),
    ('the engine may have too much work', C, "            why = loader.lavoro_di_troppo\n", "            why = None\n"),
    ('a program that is too short is refused', C, "        doc = dict(doc, vcpl=cycles)\n", "        raise CompileError(why)\n"),
    ('a full queue is refused', C, "                cycles = short + short // 16 + 1\n", "                raise CompileError(why)\n"),
    ('the computation is longer than the program', C, "min(x.computation, facts['cycles'])", "x.computation"),
    ('a Vcycle longer than the batches need', C, "or found[0]['vcpl'] - short > 1:", "or found[0]['vcpl'] - short > 8:"),
    ('fewer deadlines, and the first program is kept', C, "last[-1]['cycles'] < best[-1]['cycles']", "False"),
    ('nothing says that the host has more to write', C, "if fr.reads and not fr.images:", "if False:"),
    ('the folder is good for any chip', W, "if old != key or not", "if not"),
    ('the folder does not look at the sources', W, "_sha(source_files()), F,", "F,"),
    ('a file of the folder can be another one', W, "if _digest(data) != digest:", "if False:"),
    ('the files of a compilation that was stopped are good', W, "return _digest(f.read()) == part[1]", "return True"),
    ('the folder does not look at the partition', W, "partition and _sha([partition])", "None"),
    ('the folder does not look at the state to keep', W, "F, keep_dead_state, *own]", "F, *own]"),
    ('the folder does not look at the cores', W, "own = [] if partition else [o.NX * o.NY, o.every]", "own = []"),
    ('the splits for other stages are good', W, "(o.NX, o.NY, o.every, o.L,", "(o.NX, o.NY, o.every,"),
    ('the native scheduler stops, and nobody knows', N, "if run.returncode:", "if False:"),
    ('a program with the lane is guaranteed', C, "bound <= o.exchange and fits and doc['isa'] % 100 == 4", "bound <= o.exchange and fits"),
    ('the splits of another chip are good', W, "sources, part[1])", "sources)"),
    ('the native scheduler never chooses', P, "if not self.o.native:", "if True:"),
    ('the lane chosen by the lane compiler is not tried', P, "len(W.istr) < SMALL", "False"),
    ('the lane is taken even when it does not help', P, "min([best, *ways], key", "min(ways, key"),
    ('the native scheduler numbers the instructions wrong', N, "return {ks[i] for i in", "return {ks[i - 1] for i in"),
    ('the native scheduler does not know the inputs', N, "            source[x] = INPUT\n", "            pass\n"),
    ('the first values in the lane are not looked for', C, "cores = [*out.doc['core'], *(", "cores = [*out.doc['core']] or [*("),
    ('the second number forgets an exchange', C, "2 * o.exchange + HOST - first_input", "o.exchange + HOST - first_input"),
    ('the second number forgets the steps of a pause', C, "else reactive + step - 1", "else reactive"),
    ('a batch has the deadline of its last reader', E, "scadenza=min(to.received[w][0] for", "scadenza=max(to.received[w][0] for"),
    ('one batch for all the deadlines', E, "groups[deadline.get(w, 0)]", "groups[0]"),
    ('the first XRCV of the place is not the first', E, "at[0] = min(at[0], first[c, x])", "at[0] = max(at[0], first[c, x])"),
    ('no first value in the cassettes', E, "cassette[c].append([q, first_values(*w)])", "cassette[c].append([q, 0])"),
    ('the places of an FPGA have the number of FPGA 0', E, "place = self.p, lambda x: [self.p, *x[1:]]", "place = self.p, lambda x: [0, *x[1:]]"),
    ('the places of a batch in the wrong core', E, "at[1].append([c, q])", "at[1].append([0, q])"),
    ('X is not the one asked for', C, "shortest, QUEUES[0], o.exchange)", "shortest, QUEUES[0], max(1, o.exchange - 1))"),
    ('the check: any first value is good', V, "if first.get(c, {}).get(q) != verify_program.word_of(self.whole['first'][n], j):", "if False:"),
    ('the check: any value in the slot is good', V, "elif self.sent.pop(s) != self.next.get(w):", "elif self.sent.pop(s) is None:"),
    ('the check: a word may leave late', V, "if t + self.L + self.whole['X'] > self.end + deadline:", "if False:"),
    ('the check: a word twice for one FPGA', V, "if (n, j, b['a']) in self.sent_to:", "if False:"),
    ('the check: a slot for two words', V, "if self.carried.setdefault(v['casella'], (n, j)) != (n, j):", "self.carried.setdefault(v['casella'], (n, j))\n                    if False:"),
)


HANGING = 0                                                 # faults that make the compiler itself loop
NEVER_ENDS = 'never ends'                                   # counted apart: a proof that hangs for a reason of its own would look like this


def tree(root):
    """the repository as links, with a copy of this folder"""
    lab = os.path.join(root, 'lab', 'rtl-fpga')
    os.makedirs(lab)
    os.symlink(os.path.join(ROOT, 'docs'), os.path.join(root, 'docs'))
    for x in os.listdir(LAB):
        if x != os.path.basename(HERE):
            os.symlink(os.path.join(LAB, x), os.path.join(lab, x))
    copy = os.path.join(lab, os.path.basename(HERE))
    shutil.copytree(HERE, copy, ignore=shutil.ignore_patterns('__pycache__'))
    return copy


def attempt(fault):
    """-> the proof that sees the fault and what it says, or None"""
    with tempfile.TemporaryDirectory() as root:
        copy = tree(root)
        if fault:
            _what, file, old, new = fault
            with open(os.path.join(copy, file), encoding='utf-8') as f:
                text = f.read()
            if text.count(old) != 1:
                return 'NOT THERE', f'{text.count(old)} times in {file}: {old}'
            with open(os.path.join(copy, file), 'w', encoding='utf-8') as f:
                f.write(text.replace(old, new))
        for proof, first, count in sorted(PROOFS, key=lambda x: x[0] != 'files') if fault and fault[1] == W else PROOFS:
            try:
                run = subprocess.run([sys.executable, '-B', 'tests.py', proof, '--from', str(first), '--count', str(count), '--processes', '1', '--first-only', '--no-needs'],
                                     cwd=copy, capture_output=True, text=True, timeout=300)
            except subprocess.TimeoutExpired:
                return proof, NEVER_ENDS
            if any(x in run.stderr + run.stdout for x in ('SyntaxError', 'NameError', 'ImportError')):
                return 'NOT THERE', 'the fault does not even run'
            if run.returncode:
                lines = (run.stdout + run.stderr).strip().split('\n')
                return proof, next((x for x in lines if x.startswith('seed')), lines[-1])[:200]
    return None


def main():
    a = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    a.add_argument('--processes', type=int, default=2)
    a.add_argument('--only', default='')
    a.add_argument('--part', nargs=2, type=int, default=(0, 1), metavar=('I', 'N'), help='only the I-th of N parts, from 0')
    x = a.parse_args()
    if not 0 <= x.part[0] < x.part[1]:
        a.error('--part I N: I from 0 to N - 1')
    todo = [f for f in FAULTS if x.only in f[0]][x.part[0]::x.part[1]]
    if not todo:
        a.error(f'no fault with "{x.only}" in its name')
    wrong = attempt(None)
    if wrong:
        sys.exit(f'the copy without faults does not pass: {wrong}')
    escaped = hung = 0
    with cf.ThreadPoolExecutor(x.processes) as pool:
        for fault, seen in zip(todo, pool.map(attempt, todo)):
            bad = seen is None or seen[0] == 'NOT THERE'
            escaped += bad
            hung += not bad and seen[1] == NEVER_ENDS
            print('ESCAPED' if bad else 'seen   ', fault[0], '|', *(seen or ()), flush=True)
    print(f'{len(todo)} faults, {escaped} escaped, {hung} never end: read them one by one')
    return int(bool(escaped or hung > HANGING))


if __name__ == '__main__':
    sys.exit(main())
