#!/usr/bin/env python3
"""The tests of f2-exchange-prep on the one shape of shape.json, without changing a file of theirs.

`load()` gives record_replay, programs, circuit_faults and stuck as they are but for: the shape of every recording; the programs of shape_programs.py; the two lists not_seen.txt and
not_shown.txt, that are here; and their child processes, which are started through this file. A child that would be started in any other way would go back to the old shapes and pass: so
every child says the shape of the circuits it has built (shape.line), and who has started it refuses an answer without that line or with another one.

Usage: shaped.py circuit_faults|stuck [their arguments]
F2X_TESTS: another folder instead of ../../f2-exchange-prep/tests. SHAPED_FAULT=old-child: only for the test, the children are started as before.
With circuit_faults, --processes says how many faults at the same time, each with a program on every processor: 1, if there is nothing else to do."""
import concurrent.futures
import os
import re
import subprocess
import sys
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
    circuit_faults.subprocess = stuck.subprocess = _Subprocess('subprocess')
    side_by_side(circuit_faults)
    circuit_faults.HERE, stuck.LIST = HERE, os.path.join(HERE, 'not_seen.txt')
    return rr


if __name__ == '__main__':
    load()
    if sys.argv[1:2] not in [[m] for m in MODULES]:
        raise SystemExit(__doc__)
    module = sys.modules[sys.argv.pop(1)]
    raise SystemExit(module.main())
