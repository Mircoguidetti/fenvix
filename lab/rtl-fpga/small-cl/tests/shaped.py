#!/usr/bin/env python3
"""The tests of f2-exchange-prep on the one shape of shape.json, without changing a file of theirs.

`load()` gives record_replay, programs, circuit_faults and stuck as they are but for: the shape of every recording; the programs of shape_programs.py; the two lists not_seen.txt and
not_shown.txt, that are here; and their child processes, which are started through this file. A child that would be started in any other way would go back to the old shapes and pass: so
every child says the shape of the circuits it has built (shape.line), and who has started it refuses an answer without that line or with another one.

Usage: shaped.py circuit_faults|stuck [their arguments]
       shaped.py stuck --new LOG...  writes not_seen.txt from the logs of all the parts, less what the programs of shape_programs.NEW see
       shaped.py stuck --ones        writes what is missing in given_a_one.json.xz: more than an hour if the circuit is another one; without it every part of stuck asks for itself
F2X_TESTS: another folder instead of ../../f2-exchange-prep/tests. SHAPED_FAULT, only for the test: old-child, the children are started as before; bad-questions, the circuit of the questions is wrong.
With circuit_faults, --processes says how many faults at the same time, each with a program on every processor: 1, if there is nothing else to do."""
import ast
import collections
import concurrent.futures
import fnmatch
import glob
import hashlib
import json
import lzma
import os
import re
import subprocess
import sys
import tempfile
import threading
import types

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, '..'))
sys.path.insert(1, HERE)
import shape  # noqa: E402
import shape_programs  # noqa: E402

TESTS = os.path.abspath(os.environ.get('F2X_TESTS', os.path.join(shape.LAB, 'f2-exchange-prep', 'tests')))
MODULES = ('circuit_faults', 'stuck')
_said = set()


def say(conf, words):
    text = shape.line(conf, words)
    if text not in _said:
        _said.add(text)
        print(text, flush=True)


def wrong_shape(output):
    """'' if a child has said the right shape and no other"""
    said = [x for x in output.splitlines() if x.startswith('SHAPE|')]
    if not said:
        return 'it does not say the shape of its circuit'
    return next((f'another shape: {x}' for x in said if not x.startswith(shape.RIGHT)), '')


class _Subprocess(types.ModuleType):
    """`subprocess` as circuit_faults.py and stuck.py see it"""

    def __getattr__(self, name):
        return getattr(subprocess, name)

    @staticmethod
    def run(command, **k):
        theirs = [os.path.join(TESTS, m + '.py') for m in MODULES]
        if len(command) < 2 or command[0] != sys.executable or os.path.abspath(command[1]) not in theirs:
            raise SystemExit(f'shaped.py: a program that it does not know is started: {command[:3]}')
        m = os.path.basename(command[1])[:-3]
        if os.environ.get('SHAPED_FAULT') != 'old-child':
            command = [sys.executable, os.path.abspath(__file__), m, *command[2:]]
        if '--worker' in command and 'right' not in k.get('input', 'right').split():      # a question of stuck.py: the circuit without f2x_tell, in a folder of its own
            env = k.get('env', os.environ)
            k = dict(k, env=dict(env, SHAPED_ASKS='1', F2X_BUILD=os.path.join(env.get('F2X_BUILD', '/tmp/f2-exchange-prep'), 'asks')))
        r = subprocess.run(command, **k)
        why = wrong_shape(r.stdout) if r.returncode == 0 else ''
        if why:
            raise SystemExit(f'shaped.py: the child {command[2:]} is not of this shape: {why}')
        return r


def side_by_side(circuit_faults):
    """child() of circuit_faults.py with as many programs at the same time as there are processors, the short ones first: here a fault that no program sees takes hours. As soon as one program
    sees the fault the others are stopped (not with `every`): the verdict is the same, and who sees it may be another program. The line of the fault says `stopped` for them"""
    programs, unfinished = circuit_faults.PROGRAMS, {}
    order = sorted(range(len(programs)), key=lambda i: (programs[i][2] == 8 or programs[i][0] == 'l-index', programs[i][0][:2] != 'l-', i))

    def child(what, name, env, build, every):
        env = dict(os.environ, **env, F2X_SILENT='1', F2X_BUILD=os.path.join(build, 'f2x'), FNXS_BUILD=os.path.join(build, 'fnxs'))
        lock, running, out, over = threading.Lock(), set(), {}, []

        def stop(p):
            try:
                os.killpg(p.pid, 9)                                            # with the compiler that it may have started
            except ProcessLookupError:
                pass

        def one(i):
            with lock:
                if over:
                    return
                p = subprocess.Popen([sys.executable, os.path.abspath(__file__), 'circuit_faults', '--' + what, name, str(i)], stdout=subprocess.PIPE, stderr=subprocess.PIPE, text=True,
                                     env=env, start_new_session=True)
                running.add(p)
            timer = threading.Timer(3 * 3600, stop, [p])
            timer.start()
            said, errors = p.communicate()
            timer.cancel()
            with lock:
                running.discard(p)
                if over:                                                       # stopped, or not needed any more
                    return
                line = next((x.split('|', 3) for x in said.splitlines() if x.startswith('R|')), None)
                why = wrong_shape(said) if p.returncode == 0 else ''
                if not why and not line and p.returncode >= 0:
                    why = f'exit code {p.returncode}'
                if not why and not line and p.returncode in (-9, -15):
                    why = 'stopped from outside, or after 3 hours'
                if not why:
                    out[i] = (int(line[1]), int(line[2]), line[3]) if line else (int(what != 'replayed'), 1, 'the simulation ends')
                if why or out[i][0] and not every:
                    over.append(why)
                    for q in running:
                        stop(q)
                if why:
                    raise SystemExit(f'{name}, {what} {programs[i]}: {why} {said[-500:]} {errors[-3000:]}')
        with concurrent.futures.ThreadPoolExecutor(os.cpu_count()) as pool:
            for x in [pool.submit(one, i) for i in order]:
                x.result()
        assert over or len(out) == len(programs)
        unfinished.setdefault(name, set()).update(set(range(len(programs))) - set(out))
        return [out.get(i, (0, 0, '')) for i in range(len(programs))]
    plain_one = circuit_faults.one

    def one(name, every=False):
        word, line = plain_one(name, every)
        for i in unfinished.pop(name, ()):
            who = '{} {} {}: '.format(*programs[i])
            line = re.sub('(?<=[|;] )' + re.escape(who) + '(not seen|harmless)', who + 'stopped', line)
        return word, line
    circuit_faults.child, circuit_faults.one = child, one


LISTED = os.path.join(TESTS, 'not_seen.txt')                                   # the bits that the replays of f2-exchange-prep do not see, on their shapes
ONES = os.path.join(HERE, 'given_a_one.json.xz')                               # what stuck.right() answers for every program, with the key of what it was asked of: 7 minutes for the longest programs
ASKS = re.compile(r"\(f2x_stuck::tell \? .*? : (f2x_stuck::held\[\d+\]\[\$bits\()", re.S)      # as stuck.instrumented() writes each register


def without_tell(text):
    """the instrumented text for the questions: each register is only masked. With the call to f2x_tell beside it, never made, the simulation is 3.5 times slower"""
    out, n = ASKS.subn(r'(\1', text)
    if 'f2x_tell(' in out or n != text.count('f2x_stuck::f2x_tell('):
        raise SystemExit('shaped.py: stuck.py writes the held registers in another way')
    return out.replace('& ~(f2x_stuck::held[', '& (f2x_stuck::held[') if os.environ.get('SHAPED_FAULT') == 'bad-questions' else out


def folders(rr):
    """where the circuit and the bench are (what else they are made of comes into the key by its content: texts, recording, words): whole folders, more than record_replay.library() builds with. What changes there and does not matter costs only the time to ask again"""
    f2x, cores = os.path.dirname(TESTS), rr.real_cores
    return [os.environ.get('F2X_HOST', os.path.join(f2x, 'host')), os.path.join(f2x, 'bench'), os.path.dirname(rr.rtl4.__file__), rr.SHELL_TESTS, rr.cores.HOST, rr.cores.RTL, cores.RTL, os.path.join(cores.ROOT, 'bench'), os.path.join(cores.ROOT, 'host'), rr.rtl4.RTL]


def questions(text):
    """of stuck.py, what asks, and main(), that chooses what to ask and prints it. What is after parsed() only puts lists together"""
    text, _, rest = text.partition('\ndef parsed(')
    if not rest or any(f'\ndef {x}(' not in text for x in ('instrumented', 'worker', 'run', 'ask', 'search', 'names', 'right', 'runs', 'main')):
        raise SystemExit('stuck.py has another order: what is after parsed() is not only what puts lists together')
    return text


# of lab/rtl-fpga, what may change between a part of stuck and today: not the circuit, the bench, the model or the programs. All the rest may not. stuck.py and shape_programs.py are looked at by themselves
DOES_NOT_MATTER = ('*.md', '*/results/*', 'clock-250/*', 'cl-v4-clock/aws/*', 'core-v4-shell/aws/*', 'core-v4-shell/regola.py', 'small-cl/aws/*', 'small-cl/cost.py', 'small-cl/tests/*', 'f2-exchange-prep/tests/stuck.py')


def programs_of(text):
    """{name: function or table} of a shape_programs.py, without the docstrings: every one that was there must be there as it was; a new one may be added"""
    out = {}
    for x in ast.parse(text).body:
        if isinstance(x, (ast.FunctionDef, ast.Assign)):
            name = x.name if isinstance(x, ast.FunctionDef) else x.targets[0].id
            if name != 'NEW':
                out[name] = ast.dump(x)
    return out


def same_as(commit):
    """'' if the circuit and the questions of today are those of that commit, or what is not"""
    git = lambda *a: subprocess.run(['git', *a], capture_output=True, text=True, cwd=shape.LAB)        # noqa: E731
    changed, new = git('diff', '--name-only', '--relative', commit, '--', '.'), git('ls-files', '--others', '--exclude-standard')
    then = [git('show', f'{commit}:./{x}') for x in ('f2-exchange-prep/tests/stuck.py', 'small-cl/tests/shape_programs.py')]
    if any(x.returncode for x in (changed, new, *then)):
        return f'git: {changed.stderr or new.stderr or then[0].stderr or then[1].stderr}'
    other = [x for x in changed.stdout.splitlines() + new.stdout.splitlines() if not any(fnmatch.fnmatch(x, y) for y in DOES_NOT_MATTER)]
    if questions(then[0].stdout) != questions(open(os.path.join(TESTS, 'stuck.py'), encoding='utf-8').read()):
        other.append('f2-exchange-prep/tests/stuck.py')
    today = programs_of(open(os.path.join(HERE, 'shape_programs.py'), encoding='utf-8').read())
    return ' '.join(other + [f'shape_programs.{k}' for k, x in programs_of(then[1].stdout).items() if today.get(k) != x])


def key_of(stuck, circuit_faults, rr, i):
    """of what stuck.right(i) is asked: the circuit, the program that replays, the recording and the words that are loaded"""
    h = hashlib.sha256()
    for name, text in sorted(stuck.names.texts.items()):
        h.update(f'{name}\n{text}\n'.encode())
    files = sorted(x for d in folders(rr) for x in glob.glob(os.path.join(d, '*')) if x.endswith(('.c', '.cpp', '.h', '.sv', '.svh', '.v', '.vh', '.vlt', '.py')))
    for x in [*files, *(os.path.join(TESTS, m + '.py') for m in ('record_replay', 'programs', 'circuit_faults'))]:
        h.update(open(x, 'rb').read())
    h.update(questions(open(os.path.join(TESTS, 'stuck.py'), encoding='utf-8').read()).encode())
    h.update(subprocess.run(['verilator', '--version'], capture_output=True, check=True).stdout)
    kind, seed, n = circuit_faults.PROGRAMS[i]
    h.update(repr((kind, seed, n, circuit_faults.ROUNDS.get(kind), circuit_faults.VCYCLES, shape.CONF)).encode())
    with tempfile.TemporaryDirectory() as d:
        rec = rr.Recorded(d, kind, seed, n, circuit_faults.VCYCLES)
        h.update(open(rec.path, 'rb').read())
        h.update(repr((rec.m.p.W, sorted(rec.car.lim.items()))).encode())            # the widths of many registers
        for real in (rec.busy[0], *rec.busy[1:][-1:]):
            h.update(repr((real, list(rec.car.scritture(real, 0)), rec.asked, rec.mask, rec.done)).encode())
    return h.hexdigest()


def fewer_questions(stuck, circuit_faults, rr):
    """stuck.py with the same questions asked faster, and some not asked again. The answers of right(), slow and the same for every part, are kept in ONES and used if their key is the one of today. The
    questions go to a circuit without f2x_tell. And search(): most bits that no replay sees are those of LISTED: every program asks them again, and they take most of the time. With one round they are not
    asked: the first of the 6 rounds is the same one. Two things change: the long look at the rings after the last round moves from round 0 to round 5, and these bits are never asked one by one from the
    start, so two of them can hide each other. Both can leave in the list a bit that could be out, and never the other way round. With 6 rounds they are held in groups of 64, apart from the others: some are seen here, and the group is cut as always. The size of
    the groups of the others follows how many of the others were seen the last time. The circuit of the questions is another one than that of right(): so in every part each program also runs on it
    with nothing held, the short and the long run, and must go right"""
    plain, state, right_so = stuck.search, dict(rate=1, rounds=1, listed=None), set()
    plain_text, plain_right, plain_names = stuck.instrumented, stuck.right, stuck.names

    def instrumented(sources):
        new, ids, free = plain_text(sources)
        names.texts = new
        return {k: without_tell(x) for k, x in new.items()} if os.environ.get('SHAPED_ASKS') else new, ids, free

    def names():
        return plain_names()

    def right(i):
        r = _Subprocess.run([sys.executable, os.path.join(TESTS, 'stuck.py'), '--key', str(i)], capture_output=True, text=True, env=dict(os.environ, F2X_SILENT='1'))
        if r.returncode:
            raise SystemExit(f'program {i}: {(r.stdout[-300:] + r.stderr)[-2500:]}')
        key = re.search(r'^KEY\|(\w{64})$', r.stdout, re.M)[1]
        kept = json.loads(lzma.open(ONES).read()) if os.path.exists(ONES) else {}
        if kept.get(str(i), {}).get('key') == key:
            wide, ones = kept[str(i)]['wide'], kept[str(i)]['ones']
            return collections.Counter({int(k): w for k, w in wide.items()}), [{(int(k), b) for k, bits in x.items() for b in next(iter(stuck.parsed([f'x: {bits}']).values()))} for x in ones]
        if right.only_kept:
            raise SystemExit(f'program {i}: given_a_one.json.xz is not of this circuit and program: --ones first, if the parts of stuck are of this one')
        print(f'program {i}: there are no answers kept for this circuit and program, and to ask takes minutes', flush=True)
        right.keys[i] = key
        return plain_right(i)
    right.keys, right.only_kept = {}, False

    def search(pool, processes, i, real, rounds, bits, _size):
        if state['listed'] is None:
            known = stuck.parsed(open(LISTED, encoding='utf-8').read().splitlines())
            state['listed'] = {(k, b) for k, name in stuck.names()[0].items() for b in known.get(name, ())}
        if rounds != state['rounds']:
            state.update(rounds=rounds, rate=0)
        listed = [q for q in bits if q in state['listed']]
        others = [q for q in bits if q not in state['listed']]
        size = 1 if state['rate'] > .2 else 8 if state['rate'] > .03 else 64
        nothing = pool.submit(stuck.run, i, [f'{real} {n}' for n in stuck.ROUNDS]) if (i, real) not in right_so else None
        seen = plain(pool, processes, i, real, rounds, others, size)
        if nothing:
            said = [x for x in nothing.result()[1] if x in ('seen', 'not seen')]
            if said != ['not seen'] * len(stuck.ROUNDS):
                raise SystemExit(f'program {i}, real {real}: the circuit of the questions is stopped with nothing held: {said}')
            right_so.add((i, real))
        state['rate'] = len(seen) / max(1, len(others))
        more = plain(pool, processes, i, real, rounds, listed, 64) if rounds == stuck.ROUNDS[-1] else set()
        print(f'  {len(others)} in groups of {size}, {len(seen)} seen; {len(listed)} listed by the exchange ' + (f'in groups of 64, {len(more)} seen' if rounds == stuck.ROUNDS[-1] else 'wait for the last rounds'), flush=True)
        return seen | more
    stuck.search, stuck.instrumented, stuck.right, stuck.names = search, instrumented, right, names


def write_ones(stuck, circuit_faults, processes=4):
    """keeps the answers of right() of every program: those kept already, if their key is right, and the others asked now"""
    with concurrent.futures.ThreadPoolExecutor(processes) as pool:
        answers = list(pool.map(stuck.right, range(len(circuit_faults.PROGRAMS))))
    out = json.loads(lzma.open(ONES).read()) if os.path.exists(ONES) else {}
    for i, key in stuck.right.keys.items():
        wide, ones = answers[i]
        by = [collections.defaultdict(list) for _ in ones]
        for x, y in zip(ones, by):
            for k, b in x:
                y[k].append(b)
        out[str(i)] = dict(program=circuit_faults.PROGRAMS[i], key=key, wide=wide, ones=[{k: stuck.runs(y[k]) for k in sorted(y)} for y in by])
    with open(ONES, 'wb') as f:
        f.write(lzma.compress(json.dumps(out, sort_keys=True).encode(), preset=9))
    return 0


def new_programs(stuck, circuit_faults, paths, processes=4):
    """not_seen.txt from the logs of all the parts of stuck, done with or without the programs of shape_programs.NEW, less the bits that those see: a new program can only take bits off the list, so nothing
    else is asked again. Not if it writes more of the circuit than the others: then the parts must be done with it"""
    lines, count, total = stuck.together(paths)
    for path in paths:                                                         # the lines of a part do not say of which circuit: the first line that collect.py writes says of which commit
        commit = re.match(r'# run \d+, commit (\w{40}), ', open(path, encoding='utf-8').read())
        why = same_as(commit[1]) if commit else 'it does not say its commit: not saved by collect.py'
        if why:
            raise SystemExit(f'{path}: not of the circuit, the programs or the questions of today: {why}')
    stuck.right.only_kept = True
    (name, free), known, wide = stuck.names(), stuck.parsed(lines), collections.Counter()
    number, words = {v: k for k, v in name.items()}, {k: next(iter(v)) for k, v in known.items() if isinstance(next(iter(v)), str)}
    first = len(circuit_faults.PROGRAMS) - len(shape_programs.NEW)
    with concurrent.futures.ThreadPoolExecutor(processes) as pool:
        for its, _ in pool.map(stuck.right, range(first)):
            wide.update({k: w - wide[k] for k, w in its.items() if w > wide[k]})
    if sum(wide.values()) != total:
        raise SystemExit(f'the parts are of {total} bits, this circuit has {sum(wide.values())}')
    never, held_not = ({k for k, w in words.items() if w == x} for x in ('never written', 'not held'))
    if held_not != set(free) or never != {name[k] for k in name if not wide[k]}:
        raise SystemExit(f'the registers not held or never written are others: {sorted(held_not ^ set(free))} {sorted(never ^ {name[k] for k in name if not wide[k]})}: lines are missing, or it is another circuit')
    left = [(number[k], b) for k, bits in sorted(known.items()) if k not in words for b in sorted(bits)]          # a name that is not of this circuit stops here
    if any(b >= wide[k] for k, b in left):
        raise SystemExit(f'bits that this circuit does not have: {[(name[k], b) for k, b in left if b >= wide[k]]}')
    with concurrent.futures.ThreadPoolExecutor(processes) as pool:
        stuck.right.only_kept = False
        for i, (kind, seed, _n) in list(enumerate(circuit_faults.PROGRAMS))[first:]:
            its, ones = stuck.right(i)
            more = [k for k, w in its.items() if w > wide[k]]
            if more:
                raise SystemExit(f'{kind} writes more than the other programs: {[name[k] for k in more]}. Do the parts of stuck again')
            for rounds in stuck.ROUNDS:
                for real, given in enumerate(ones):
                    seen = stuck.search(pool, processes, i, real, rounds, [q for q in left if q in given], 64)
                    left = [q for q in left if q not in seen]
                    print(f'{kind} {seed} real {real}, {rounds} rounds: {len(seen)} seen, {len(left)} not seen yet', flush=True)
                    for k in sorted({k for k, _ in seen}):
                        print(f'  now seen: {name[k]}: {stuck.runs(b for x, b in seen if x == k)}', flush=True)
    bits = collections.defaultdict(list)
    for k, b in left:
        bits[name[k]].append(b)
    text = [f'{k}: {words.get(k) or stuck.runs(bits[k])}' for k in sorted({*words, *bits})]
    open(stuck.LIST, 'w', encoding='utf-8').write(f'# Written by shaped.py: {len(left)} of the {total} bits of the registers of the circuit can stay at 0, in all their copies together, and every replay is right. What acts only\n'
                                                  '# through them is not tested by the replays. What the list does not say is at the top of f2-exchange-prep/tests/stuck.py.\n' + '\n'.join(text) + '\n')
    print(f'not_seen.txt: {len(left)} bits, {count} before the new programs')
    return 0


def load():
    """record_replay, patched"""
    sys.path.insert(0, TESTS)
    import record_replay as rr
    if getattr(rr, 'shaped', False):
        return rr
    rr.shaped = True
    programs, prove4 = rr.programs, rr.prove4
    prove4.CONF[0] = prove4.CONF[3] = dict(shape.CONF)                         # the shape of the programs `limite_*`
    for name, (program, vcycles, _old) in list(programs.OURS.items()):
        if name in shape_programs.AGAIN:
            program = (lambda f: lambda c: f(programs, c))(shape_programs.AGAIN[name])
        programs.OURS[name] = (program, vcycles, dict(shape.CONF))
    for name, (program, vcycles) in shape_programs.NEW.items():
        programs.OURS[name] = ((lambda f: lambda c: f(programs, c))(program), vcycles, dict(shape.CONF))
    plain_init, plain_library, plain_machine, plain_write = rr.Recorded.__init__, rr.library, rr.real_cores.machine, rr.patches.write

    def init(self, folder, kind, seed, n, vcycles, conf=None, bus=None):
        plain_init(self, folder, kind, seed, n, vcycles, conf=conf or dict(shape.CONF), bus=bus)
        p = self.m.p
        if (p.NX, p.NY, p.L) != tuple(self.conf[k] for k in ('NX', 'NY', 'L')):
            raise SystemExit(f'{kind} {seed}: the program is of {p.NX} x {p.NY} cores and {p.L} stages')
        say(self.conf, p.W)

    def machine(doc, code, c, *a, **k):                                        # said as soon as the circuit is built: a broken one can go wrong in every run of `whole`, and Recorded never ends
        m = plain_machine(doc, code, c, *a, **k)
        say(c, m.p.W)
        return m

    def write(path, text):                                                     # the programs of side_by_side share the folder: nobody must read half a file
        os.makedirs(os.path.dirname(path), exist_ok=True)
        plain_write(f'{path}.{os.getpid()}', text)
        os.replace(f'{path}.{os.getpid()}', path)

    def library(conf, W, lim, broken=None):
        say(dict(conf, DT=lim['DT']), W)
        return plain_library(conf, W, lim, broken)
    rr.Recorded.__init__, rr.library, rr.real_cores.machine, rr.patches.write = init, library, machine, write
    import circuit_faults
    import stuck
    circuit_faults.PROGRAMS += [(name, 0, 2) for name in shape_programs.NEW]
    circuit_faults.subprocess = stuck.subprocess = _Subprocess('subprocess')
    side_by_side(circuit_faults)
    fewer_questions(stuck, circuit_faults, rr)
    circuit_faults.HERE, stuck.LIST = HERE, os.path.join(HERE, 'not_seen.txt')
    return rr


if __name__ == '__main__':
    load()
    if sys.argv[1:2] not in [[m] for m in MODULES]:
        raise SystemExit(__doc__)
    if sys.argv[1:3] == ['stuck', '--key']:
        import circuit_faults
        import stuck
        stuck.names()
        print('KEY|' + key_of(stuck, circuit_faults, sys.modules['record_replay'], int(sys.argv[3])))
        raise SystemExit
    if sys.argv[1:3] == ['stuck', '--new']:
        raise SystemExit(new_programs(sys.modules['stuck'], sys.modules['circuit_faults'], sys.argv[3:]))
    if sys.argv[1:] == ['stuck', '--ones']:
        raise SystemExit(write_ones(sys.modules['stuck'], sys.modules['circuit_faults']))
    module = sys.modules[sys.argv.pop(1)]
    raise SystemExit(module.main())
