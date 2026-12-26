"""One test for each rule of the plan (docs/rtl-fpga/lane-compiler/PIANO.md §3) that random circuits do not pin down by themselves.

    python tests.py [NAME ...]        exit code 1 when a test does not pass
"""
import contextlib
import glob
import io
import json
import os
import subprocess
import sys
import tempfile
import traceback
import types

import paths
import circuits
import compile_lane as C
import dividi4
import emit_v5
import fast_run
import fnx
import graph as G
import images as IMAGES
import lane_registers
import modello_v5 as V5
import proofs
import schedule as S
import search
import verify_program


def chip(build, name='t'):
    f = fnx.Fnx()
    f.nome, f.clock = name, 'clk'
    build(f)
    return fnx.leggi_testo(f.testo())


def counter(f):
    """a 40-bit counter with an enable: one carry chain of three words"""
    x, r = f.ingresso('enable', 1), f.registro('count', 40, 5)
    f.prossimo(r, f.op('mux', 40, [x, f.op('add', 40, [r, f.op('const', 40, [], [1])]), r]))
    f.uscita('value', r)


def straight(f):
    """input -> two operations -> output"""
    x, y = f.ingresso('x', 16), f.ingresso('y', 16)
    f.uscita('z', f.op('add', 16, [f.op('mul', 16, [x, y]), x]))


def dead(f):
    counter(f)
    r, m = f.registro('nobody', 9, 3), f.memoria('unused', 8, 4, 'unused')
    f.prossimo(r, f.op('add', 9, [r, f.op('const', 9, [], [1])]))
    f.scrivi(m, f.op('extract', 1, [r], [0]), f.op('extract', 2, [r], [0]), f.op('extract', 8, [r], [0]))


def run_cli(args):
    out, err = io.StringIO(), io.StringIO()
    with contextlib.redirect_stdout(out), contextlib.redirect_stderr(err):
        try:
            code = C.main(args)
        except SystemExit as e:
            code = e.code
    return code, out.getvalue(), err.getvalue()


@contextlib.contextmanager
def changed(where, **new):
    old = {k: getattr(where, k) for k in new}
    for k, v in new.items():
        setattr(where, k, v)
    try:
        yield
    finally:
        for k, v in old.items():
            setattr(where, k, v)


def raises(kind, text, f, *args, **kw):
    try:
        f(*args, **kw)
    except kind as e:
        assert text in str(e), f'{text!r} is not in {e}'
        return
    raise AssertionError(f'{kind.__name__} not raised')


def write(folder, f, name='chip.fnx'):
    with open(os.path.join(folder, name), 'w', encoding='utf-8') as h:
        h.write(f.testo())
    return os.path.join(folder, name)


# ---------------------------------------------------------------------------------------------------------------- command line and files
def test_files_of_a_program_with_the_lane():
    with tempfile.TemporaryDirectory() as d:
        source, out = write(d, chip(counter)), os.path.join(d, 'p')
        code, text, err = run_cli([source, '--torus', '2x1', '--seeds', '1', '2', '--out', out])
        assert code == 0, err
        files = sorted(os.path.basename(x) for x in glob.glob(out + '*'))
        assert files == ['p.fnxc.bin', 'p.fnxp.bin', 'p.fnxp.json', 'p.report.json'], files
        p = V5.Programma.da_file(out)
        assert p.isa == 5
        proofs.run_both(chip(counter), p, 1, proofs.collections.Counter())
        with open(out + '.report.json', encoding='utf-8') as h:
            report = json.load(h)
        assert report['vcpl'] == p.vcpl == report['vcpl_with_lane'] and report['isa'] == 5 and report['vcpl_without_lane'] > 0
        assert [x['seed'] for x in report['seeds']] == [1, 2] and report['carries'] == 2 and 0 < report['lane_instructions'] < report['instructions'], report
        assert report['lane_instructions'] == sum(map(len, p.veloci[0].values()))
        assert report['instructions'] == sum(len(x) for x in p.prog.values()) + sum(op != 'XSEND' for x in p.veloci[0].values() for _s, op, _v in x)
        assert report['latencies'] == {'L': 14, 'Lf': 4, 'Sc': 4} and report['torus'] == [2, 1] and report['memories_every'] == 1
        last = json.loads(text.strip().split('\n')[-1])
        assert last['vcpl'] == p.vcpl and 'seeds' not in last and len(text.strip().split('\n')) == 3


def test_first_contents_of_the_memories():
    """`isa` 104 and 105: from the file of the chip to the machines; the words are those of the image"""
    def build(f):
        at, rom, unused = f.registro('at', 2, 0), f.memoria('rom', 40, 4, 'rom'), f.memoria('unused', 8, 4, 'unused')
        f.prossimo(at, f.op('add', 2, [at, f.op('const', 2, [], [1])]))
        for m, w in (rom, 40), (unused, 8):
            f.scrivi(m, f.ingresso(f'en{w}', 1), at, f.op('const', w, [], [0]))
        f.uscita('word', f.op('memr', 40, [rom, at]))
        f.uscita('count', f.op('add', 40, [f.op('memr', 40, [rom, at]), f.op('const', 40, [], [1])]))
    words = [68, 51 << 32, 0, 17]
    f = chip(build).with_images({'rom': IMAGES.Image({k: v for k, v in enumerate(words) if v}, True), 'unused': IMAGES.Image({1: 1}, False)})
    with tempfile.TemporaryDirectory() as d:
        source, out = write(d, f), os.path.join(d, 'p')
        for lane in True, False:
            assert run_cli([source, '--torus', '2x1', '--out', out, *([] if lane else ['--no-lane'])])[0] == 0
            assert os.path.exists(out + '.fnxc.bin') == lane                 # the kind of program decides its files, with images too
            with open(out + '.fnxp.json', encoding='utf-8') as h:
                doc = json.load(h)
            assert doc['isa'] == 104 + lane and list(doc['immagini']) == doc['loadable'] == ['rom'] and doc['derivati'] == []
            p = C.compile_chip(f, 2, 1, lane=lane)
            assert p.machine.memories_with_images()[1].images.keys() == {'rom'}
            machine = (V5 if lane else paths.MODEL4).Macchina(p.machine)
            for k in range(5):
                machine.corsa(1, lambda _j: {'en40': 0, 'en8': 0})
                seen = machine.leggi_uscita('word'), machine.leggi_uscita('count')
                assert seen == (words[k % 4], words[k % 4] + 1), (lane, k, seen)
        with changed(C.program_images, attach=lambda doc, _images, _derived: doc):
            raises(C.CheckFailed, 'first contents of the memories: images lost', C.compile_chip, f, 2, 1)


def test_files_of_a_program_without_the_lane():
    with tempfile.TemporaryDirectory() as d:
        source, out = write(d, chip(counter)), os.path.join(d, 'p')
        assert run_cli([source, '--torus', '1x1', '--out', out])[0] == 0
        code, _text, err = run_cli([source, '--torus', '1x1', '--no-lane', '--out', out])     # over the files of the first one
        assert code == 0, err
        files = sorted(os.path.basename(x) for x in glob.glob(out + '*'))
        assert files == ['p.fnxp.bin', 'p.fnxp.json', 'p.report.json'], files                 # the lane file of the first run is gone
        with open(out + '.report.json', encoding='utf-8') as h:
            report = json.load(h)
        assert report['isa'] == 4 and report['vcpl'] == report['vcpl_without_lane'] and report['vcpl_with_lane'] > 0
        with open(out + '.fnxp.json', encoding='utf-8') as h:
            doc = json.load(h)
        with open(out + '.fnxp.bin', 'rb') as h:
            data = h.read()
        words = {(0, k['core']): [int.from_bytes(data[8 * i:8 * i + 8], 'little') for i in range(k['inizio'], k['inizio'] + k['lunghezza'])] for k in doc['core']}
        assert doc['isa'] == 4 and doc['bin_sha256'] == C.hashlib.sha256(data).hexdigest()
        proofs.run_both(chip(counter), paths.MODEL4.Programma(doc, words), 1, proofs.collections.Counter())


def test_refusals_leave_no_file():
    with tempfile.TemporaryDirectory() as d:
        source, out = write(d, chip(counter)), os.path.join(d, 'p')
        with open(os.path.join(d, 'broken.fnx'), 'w', encoding='utf-8') as h:
            h.write('not a chip')
        for args, text in ((['--torus', '1x1', '--fpgas', '2'], 'does only one'), (['--torus', '0x2'], 'over zero'), (['--torus', '4'], 'two numbers'),
                           (['--torus', '1x0'], 'over zero'), (['--torus', '1x1', '--memories-every', '0'], 'over zero')):
            for suffix in C.SUFFIXES:
                with open(out + suffix, 'w', encoding='utf-8') as h:
                    h.write('old')
            code, _out, err = run_cli([source, *args, '--out', out])
            assert code and text in err, (args, code, err)
            if '--fpgas' in args:
                assert not glob.glob(out + '*'), 'files of an earlier run are still there'
        for name in ('broken.fnx', 'missing.fnx'):
            code, _out, err = run_cli([os.path.join(d, name), '--torus', '1x1', '--out', out])
            assert code == 1 and err, name
        assert not glob.glob(out + '*')


def test_a_failed_write_leaves_nothing():
    p, real = C.compile_chip(chip(counter), 1, 1), os.replace
    for good in range(5):
        with tempfile.TemporaryDirectory() as d:
            out, moved = os.path.join(d, 'p'), []

            def replace(a, b, good=good, moved=moved):
                if len(moved) == good:
                    raise OSError('disk full')
                moved.append(b)
                real(a, b)
            with changed(C.os, replace=replace):
                if good < 4:
                    raises(OSError, 'disk full', C.write_files, out, p)
                    assert not glob.glob(out + '*'), good
                else:
                    C.write_files(out, p)
                    assert moved[-1].endswith('.fnxp.json') and len(glob.glob(out + '*')) == 4


def test_refused_before_any_work():
    """a folder that is not there, a text that is not UTF-8, more cores than a program can name"""
    def never(*_a, **_k):
        raise AssertionError('the compiler started')
    with tempfile.TemporaryDirectory() as d:
        source = write(d, chip(counter))
        with open(os.path.join(d, 'bytes.fnx'), 'wb') as h:
            h.write(b'\xff\xfe')
        with changed(C, front_end=never):
            for file, torus, out, text in ((source, '1x1', os.path.join(d, 'missing', 'p'), 'does not exist'), (os.path.join(d, 'bytes.fnx'), '1x1', os.path.join(d, 'p'), 'utf-8'),
                                           (source, '2x1024', os.path.join(d, 'p'), '2048 cores, more than the 2047')):
                code, _o, err = run_cli([file, '--torus', torus, '--out', out])
                assert code == 1 and text in err and 'Traceback' not in err, err
            raises(AssertionError, 'the compiler started', C.compile_chip, chip(counter), 2047, 1)


def test_a_failed_check_writes_nothing():
    emit = emit_v5.emit

    def wrong(*a):
        doc, words, data = emit(*a)
        core = next(k for k in [*doc['core'], *doc.get('corsie', ())] if k['init'])
        core['init'][0][1] ^= 1
        return doc, words, data

    with tempfile.TemporaryDirectory() as d:
        source, out = write(d, chip(counter)), os.path.join(d, 'p')
        for no_lane in ([], ['--no-lane']):
            with changed(emit_v5, emit=wrong):
                code, _o, err = run_cli([source, '--torus', '1x1', *no_lane, '--out', out])
            assert code == 1 and 'CheckFailed' in err and not glob.glob(out + '*'), err
        # an XSEND of the lane in the last cycles would block a bench that answers to the outputs: here it is counted as done after Lf cycles
        short = lambda self, z: self.pipe(z.core) + (z.h + 1 if z.tipo in G.SENDS else 0)
        with changed(G.Graph, duration=short):
            code, _o, err = run_cli([write(d, chip(straight)), '--torus', '1x1', '--out', out])
        assert code == 1 and 'would block the machine' in err and not glob.glob(out + '*'), err


def test_command_line():
    """what is needed, what is taken when it is not given, and the exit code of the real command"""
    with tempfile.TemporaryDirectory() as d:
        source = write(d, chip(counter))
        for args, text in ((['--out', 'p'], '--torus'), (['--torus', '1x1'], '--out')):
            code, _o, err = run_cli([source, *args])
            assert code == 2 and text in err.split('required')[-1], err
        here = os.getcwd()
        os.chdir(d)                                          # a name without a folder goes in the folder where we are
        try:
            assert run_cli(['chip.fnx', '--torus', '2x1', '--out', 'p'])[0] == 0
            code = subprocess.run([sys.executable, os.path.join(paths.HERE, 'compile_lane.py'), 'missing.fnx', '--torus', '1x1', '--out', 'q'], capture_output=True).returncode
        finally:
            os.chdir(here)
        assert code == 1
        with open(os.path.join(d, 'p.report.json'), encoding='utf-8') as h:
            report = json.load(h)
        assert report['seed'] == report['memories_every'] == 1 and 0 <= report['seconds'] < 60, report
    q = C.compile_chip(chip(counter), 2, 1)
    assert {k: v for k, v in q.report.items() if k != 'seconds'} == {k: v for k, v in report.items() if k != 'seconds'}
    # sizes of the built core (ISA-v4.md §1), one FPGA
    assert [q.doc[k] for k in ('F', 'voli', 'R', 'Rn', 'Rnd', 'W', 'P', 'Cp', 'X', 'Q')] == [1, 1, 2048, 256, 0, 16384, 4096, 256, 1, 2], q.doc


def test_dead_state():
    with tempfile.TemporaryDirectory() as d:
        source, out = write(d, chip(dead)), os.path.join(d, 'p')
        for keep in ([], ['--keep-dead-state']):
            assert run_cli([source, '--torus', '1x1', *keep, '--out', out])[0] == 0
            with open(out + '.report.json', encoding='utf-8') as h:
                report = json.load(h)
            p = V5.Programma.da_file(out)
            assert set(report['dead_state_removed']) == (set() if keep else {'nobody', 'unused'})
            assert ('nobody' in p.registri, 'unused' in p.memorie) == (bool(keep), bool(keep))
    assert set(C.front_end(chip(dead))[1]) == {'nobody', 'unused'}
    only = chip(lambda f: (f.prossimo(f.registro('r', 4, 1), f.op('const', 4, [], [2])), f.uscita('o', f.ingresso('i', 4))))
    raises(C.CompileError, 'use --keep-dead-state', C.compile_chip, only, 1, 1)


# ---------------------------------------------------------------------------------------------------------------- choice of the seed
def test_shortest_program_wins_then_lowest_seed():
    f = circuits.circuit(30)
    p = C.compile_chip(f, 3, 2, 1, (5, 3, 1, 2, 4, 1), options=proofs.SHORT)
    rows = p.report['seeds']
    assert [r['seed'] for r in rows] == [1, 2, 3, 4, 5]
    best = min(rows, key=lambda r: (r['schedule_with_lane'], r['seed']))
    assert (p.report['seed'], p.report['vcpl'], p.doc['vcpl'], best['vcpl']) == (best['seed'], *[best['schedule_with_lane']] * 3)
    assert (p.report['vcpl_without_lane'], p.report['vcpl_with_lane']) == (best['schedule_without_lane'], best['vcpl'])
    q = C.compile_chip(f, 3, 2, 1, (5, 3, 1, 2, 4), lane=False, options=proofs.SHORT)
    best = min(rows, key=lambda r: (r['schedule_without_lane'], r['seed']))
    assert (q.report['seed'], q.report['vcpl']) == (best['seed'], best['schedule_without_lane'])
    assert (q.report['vcpl_without_lane'], q.report['vcpl_with_lane']) == (best['schedule_without_lane'], best['schedule_with_lane'])
    assert len({r['schedule_with_lane'] for r in rows}) > 1, 'the seeds are all alike: this chip proves nothing'
    same = C.compile_chip(chip(counter), 1, 1, 1, (3, 2))
    assert same.report['seed'] == 2


def test_the_shorter_of_the_two_ways():
    """on tiny chips the first choice of the lane can be worse than no lane at all: then the program is the one without"""
    found = proofs.collections.Counter()
    for seed in range(1, 32):
        x = proofs.prepare(seed)
        if type(x) is str:
            continue
        try:
            p = C.compile_chip(x[0], 2, 1, 1, (1,), keep_dead_state=True, options=proofs.SHORT)
        except C.CompileError:
            continue
        report = p.report
        ways = [v for v in (report['vcpl_without_lane'], report['vcpl_with_lane']) if v is not None]
        assert report['vcpl'] == min(ways) == p.doc['vcpl'] and ('why_none' in report) == (len(ways) == 1), report
        same = len(set(ways)) == 1                           # as many cycles both ways: the simpler program
        assert report['isa'] == (4 if report['vcpl'] == report['vcpl_without_lane'] else 5) and (report['lane_instructions'] > 0) == (report['isa'] == 5), report
        found[report['isa'], same] += len(ways) == 2
    assert found[4, False] and found[5, False], found


def test_send_to_the_lane_of_a_program_without_lane():
    """a wrong program gets an answer, not an exception"""
    f = chip(lambda f: [f.prossimo(x, f.op('add', 16, [x, y])) or f.uscita(f'o{i}', x) for x, y, i in (lambda q: [(q[i], q[i - 1], i) for i in range(12)])(
        [f.registro(f'r{i}', 16, i) for i in range(12)])])
    p = C.compile_chip(f, 2, 1, lane=False, options=proofs.SHORT)
    streams = proofs.unpack(p.doc, p.words, p.data)
    (core, _slot), (t, _op, v) = next((k, x) for k, xs in streams.items() for x in xs if x[1] == 'SEND')
    v['core'] = 2
    errors, _counts = verify_program.check(*proofs.pack(p.doc, streams), p.W, 1)
    assert errors.pop('SEND to a core that is not in the document') == [(t, core, 2)] and errors, errors


def test_no_seed_fits_says_why_for_each():
    wide = chip(lambda f: [f.uscita(f'o{i}', f.op('xor', 16 * 40, [a, b])) for i, (a, b) in enumerate(
        (f.ingresso(f'a{i}', 16 * 40), f.ingresso(f'b{i}', 16 * 40)) for i in range(4))])      # 320 input words on one core
    raises(C.CompileError, 'seed 1: 320 input words are needed, and the cores have 256 places; seed 2: 320', C.compile_chip, wide, 1, 1, 1, (1, 2))
    full = chip(lambda f: f.uscita('o', f.ingresso('i', 16 * 256)))
    assert C.compile_chip(full, 1, 1, options=proofs.SHORT).counts['instructions'] == 512       # as many input words as places
    only_schedule = types.SimpleNamespace(rounds=0, step_rounds=0, steps=0, patience=1)
    with changed(search.Search, first_choice=lambda self, base: set()):                        # these chips are about limits, not about the search
        C.compile_chip(wide, 2, 1, 1, (1,), lane=False, options=only_schedule)
    many = chip(lambda f: [f.uscita(f'o{i}', x) or f.prossimo(x, x) for i, x in enumerate(f.registro(f'r{i}', 16 * 100, 1) for i in range(18))])
    with changed(search.Search, first_choice=lambda self, base: set()):
        raises(C.CompileError, 'registers: core 0 needs', C.compile_chip, many, 1, 1, 1, (1,), lane=False, options=only_schedule)
    memory = chip(lambda f: f.uscita('o', f.op('memr', 16, [f.memoria('m', 16, 40000, 'm'), f.ingresso('i', 16)])))
    raises(C.CompileError, '40000 parole) non stanno in 1 core', C.compile_chip, memory, 1, 1)
    for lane, model in (True, V5), (False, paths.MODEL4):                # with a second core it is cut in two
        p = C.compile_chip(memory, 2, 1, keep_dead_state=True, lane=lane)
        assert 'pezzi' in p.doc['memorie']['m'] and type(p.machine) is model.Programma, (lane, p.doc['isa'])


def test_a_seed_without_a_placement():
    real = dividi4.dividi

    def dividi(W, exported, NX, NY, every, seed, passes):
        if seed == 2:
            raise C.ErroreDividi('no place')
        return real(W, exported, NX, NY, every, seed, passes)
    with changed(dividi4, dividi=dividi):
        rows = C.compile_chip(chip(counter), 2, 1, 1, (1, 2, 3)).report['seeds']
    assert rows[1] == dict(seed=2, refused='no place') and 'refused' not in rows[0] and 'refused' not in rows[2], rows


def copies(n):
    """a chain that reads n registers: in the lane it needs a copy of all of them"""
    def build(f):
        regs = [f.registro(f'r{i}', 16, i) for i in range(n)]
        x = regs[0]
        for i, y in enumerate(regs[1:]):
            x = f.op(('mul', 'xor')[i % 2], 16, [x, y])
        for y in regs:
            f.prossimo(y, f.op('mul', 16, [y, y]))
        f.uscita('o', x)
    return chip(build)


def test_when_the_best_schedule_does_not_fit():
    """16 banks hold 2,048 copies: with 2,100 the whole chain does not fit, seven eighths of it do; then the others, down to no lane"""
    f = copies(2100)
    p = C.compile_chip(f, 4, 4, options=proofs.SHORT)
    row = p.report['seeds'][0]
    assert [x[1:] for x in row['do_not_fit']] == [[2099, 'lane bank 0: 263 registers, more than 256']], row
    assert len(p.candidate.instructions) == 2099 * 7 // 8 < p.report['lane_instructions'] and p.report['vcpl'] == p.doc['vcpl'] == p.report['vcpl_with_lane'] < p.report['vcpl_without_lane'] / 2
    proofs.run_both(f, p.machine, 1, proofs.collections.Counter(), slow=False)
    f, real, asked = chip(two_memories), C.finish, []

    def finish(candidate, every, depth):
        asked.append((len(candidate.instructions), candidate.vcpl))
        if candidate.instructions:
            raise C.CompileError(f'no room {len(asked)}')
        return real(candidate, every, depth)
    with changed(C, finish=finish):
        p = C.compile_chip(f, 2, 1)
        row = p.report['seeds'][0]
        plain = asked.pop()                                  # the last question is about the program the other way, here again the one without lane
        assert p.doc['isa'] == 4 and p.report['vcpl'] == p.report['vcpl_without_lane'] == plain[1] and p.report['vcpl_with_lane'] is None and p.report['why_none'] == 'no room 1', p.report
        assert plain == asked[-1] and plain[0] == 0 == p.report['lane_instructions']
        assert row['do_not_fit'] == [[v, n, f'no room {i + 1}'] for i, (n, v) in enumerate(asked[:-1])] and len(asked) > 7, asked
    with changed(C, finish=lambda *_a: finish(types.SimpleNamespace(instructions=[1], vcpl=0), 1, 1)):
        asked.clear()
        raises(C.CompileError, 'seed 1: no room 1', C.compile_chip, f, 2, 1)
        asked.clear()
        raises(C.CompileError, 'seed 1: no room 1', C.compile_chip, f, 2, 1, lane=False)
        assert len(asked) == 1, 'without lane there is only one schedule'


def test_from_best():
    """the order: the best, the others with a lane from the shortest, smaller parts of the best, no lane; what cannot be scheduled is skipped"""
    s = fake_search([90, 91, 'full', 92, 93, 94, 95, 96, 97, 100])
    s.found = [(100, frozenset(), 9), (80, frozenset(range(16)), 9), (85, frozenset({1}), 1), (82, frozenset({1, 2}), 1), (81, frozenset(range(16)), 1)]
    s.without_lane = lambda: 'plain'
    best = types.SimpleNamespace(instructions=set(range(16)))
    got = list(s.from_best(best))
    assert got[0] is best and got[-1] == 'plain'
    assert s.asked == [(2, 1), (1, 1), (14, 9), (12, 9), (10, 9), (8, 9), (6, 9), (4, 9), (2, 9)], s.asked
    assert [c.vcpl for c in got[1:-1]] == [90, 91, 92, 93, 94, 95, 96, 97]


def test_many_inputs_that_are_outputs():
    """an input word that no core reads goes out from any core: 300 do not fit in the 256 places of one, and all in one core would be slow"""
    def build(f, n):
        x, y = f.ingresso('x', 16 * n), f.ingresso('y', 16)
        q = f.registro('q', 16, 1)
        f.prossimo(q, f.op('add', 16, [q, y]))
        for name, v in (('q', q), ('y', y), ('x', x), ('again', x)):
            f.uscita(name, v)
    for n, NX in ((300, 2), (40, 4)):
        f = chip(lambda f: build(f, n))
        p = C.compile_chip(f, NX, 1, lane=False, options=proofs.SHORT)
        plan, words = p.candidate.graph.plan, {d['nome']: d['parole'] for d in p.W.ingressi.values()}
        cores = proofs.collections.Counter(plan.posto_uscita[x] for x in words['x'])
        assert sorted(cores) == list(range(NX)) and max(cores.values()) - min(cores.values()) <= 3, cores
        proofs.run_both(f, p.machine, 1, proofs.collections.Counter(), slow=False)


def test_constants_that_are_outputs():
    """constant output words go out from many cores, and a core keeps a constant only for its own readers"""
    def build(f):
        q = f.registro('q', 16, 1)
        f.prossimo(q, f.op('add', 16, [q, f.op('const', 16, [], [777])]))
        f.uscita('q', q)
        f.uscita('k', f.op('const', 16 * 40, [], [sum((777 + j) << 16 * j for j in range(40))]))
    for lane in (False, True):
        p = C.compile_chip(chip(build), 2, 2, lane=lane, options=proofs.SHORT)
        kept = [v for x in p.doc['core'] + p.doc.get('corsie', []) for _r, v in x['init'] if 777 <= v < 817]
        cores = proofs.collections.Counter(z.core for z in p.candidate.graph.nodes if z.tipo == 'xinvio')
        assert max(cores.values()) <= 12 and set(kept) == set(range(777, 817)) and len(kept) <= 41, (cores, kept)
        proofs.run_both(chip(build), p.machine, 1, proofs.collections.Counter())


def test_a_core_that_reads_more_inputs_than_its_places():
    """a carry chain stays in one core: the input words that have no place there arrive in other cores, which send them on"""
    def build(f):
        a, b = f.ingresso('a', 16 * 140), f.ingresso('b', 16 * 140)
        f.uscita('less', f.op('ult', 1, [a, b]))
        f.uscita('sum', f.op('add', 16 * 140, [a, b]))
        for name, x in (('a', a), ('again', a)):
            f.uscita(name, x)
    for lane in (False, True):
        p = C.compile_chip(chip(build), 3, 1, lane=lane, options=proofs.SHORT)
        graph = p.candidate.graph
        assert sorted({x for xs in graph.cassette.values() for x in xs}) == sorted(x for d in p.W.ingressi.values() for x in d['parole'])
        assert max(map(len, graph.cassette.values())) <= 256 and p.doc['isa'] == 4 + lane
        assert lane or any(z.tipo == 'invio' and z.dest < 3 for z in graph.nodes)
        proofs.run_both(chip(build), p.machine, 1, proofs.collections.Counter())


def test_home_of_an_input_word():
    """with banks of 3 places: near its readers while there is room, by work, and where the least work is for a word that goes out"""
    count = proofs.collections.Counter
    with changed(G, CASSETTE=3):
        def place(near, sent=(), work=(), fast=(), cores=3):
            work = count(dict(enumerate(work)))
            return list(G.homes(near, fast, count(dict(sent)), work, cores).values()), [work[c] for c in range(cores)]
        assert place({1: [2], 2: [1, 2], 3: [1, 2], 4: []}, work=(0, 1, 1)) == ([2, 1, 1, 0], [1, 3, 2])
        assert place({x: [1] for x in range(5)}, work=(5, 0, 5)) == ([1, 1, 1, 0, 2], [6, 3, 6])               # core 1 has 3 places
        assert place({x: [] for x in range(9)}, work=(9, 0, 0)) == ([1, 2, 1, 2, 1, 2, 0, 0, 0], [12, 3, 3])
        assert place({1: [], 2: [], 3: []}, fast={1}, work=(0, 1, 9)) == ([0, 1, 0], [3, 2, 9])                 # the SEND to the lane is work too
        assert place({1: [1], 2: [1]}, sent={1: 4}, work=(2, 2, 2)) == ([1, 1], [2, 8, 2])                     # equal work: a core that reads it
        assert place({1: [1], 2: [], 3: []}, sent={1: 4, 2: 1}, work=(2, 4, 2)) == ([0, 2, 1], [7, 5, 4])      # less work elsewhere, one node more
        assert place({1: [1]}, sent={1: 1}, work=(2, 3, 9)) == ([0], [4, 3, 9])                                # as much in both: the lowest number


def test_input_words_that_many_cores_read():
    """copies of an input word do not take the places of the words that have none yet"""
    def build(f):
        d = f.ingresso('d', 16 * 300)
        for i in range(2):
            q = x = f.registro(f'q{i}', 16, i)
            for j in range(300):
                x = f.op(('sub', 'add')[i % 2], 16, [x, f.op('extract', 16, [d], [16 * j])])
            f.prossimo(q, x)
            f.uscita(f'o{i}', q)
        f.uscita('d', d)                                     # every word also goes out, from the core where it always arrives
    p = C.compile_chip(chip(build), 2, 1, lane=False, options=proofs.SHORT)
    graph = p.candidate.graph
    cassette = graph.cassette
    assert all(x in cassette[graph.plan.posto_uscita[x]] for d in p.W.ingressi.values() for x in d['parole'])
    assert all(x in cassette[z.core] for z in graph.nodes if z.tipo == 'invio' for x in [z.x] if any(x in xs for xs in cassette.values()))
    assert len({x for xs in cassette.values() for x in xs}) == 300 < sum(map(len, cassette.values())) and max(map(len, cassette.values())) <= 256
    proofs.run_both(chip(build), p.machine, 1, proofs.collections.Counter(), slow=False)


def test_the_shortest_that_fits():
    """it stops at the first good program; it goes on when a program waits for the collector, or is not shorter than the way without lane"""
    def made(enough, *some):
        asked = []

        def finish(candidate, every, depth):
            asked.append(candidate.vcpl)
            if candidate.program is None:
                raise C.CompileError('no')
            return dict(vcpl=candidate.program), None, None
        some = [types.SimpleNamespace(vcpl=v, program=w, instructions=set(range(n)), graph=types.SimpleNamespace(W=None)) for v, w, n in some]
        refused = []
        with changed(C, finish=finish, check=lambda *_a: (None, None)):
            return {n: (p.doc['vcpl'], p.candidate.vcpl) for n, p in C.shortest_that_fit(iter(some), 1, 256, enough, refused).items()}, asked, refused
    assert made(11, (10, 10, 2), (5, 5, 2)) == ({True: (10, 10)}, [10], [])
    assert made(10, (10, 10, 2), (5, 5, 1), (4, 4, 0)) == ({True: (5, 5)}, [10, 5], [])
    assert made(9, (10, 30, 2), (12, 31, 2), (13, 20, 2), (25, 25, 1), (20, 20, 3), (14, 14, 1), (9, 9, 0)) == ({True: (14, 14), False: (9, 9)}, [10, 12, 13, 14, 9], [])
    assert made(9, (10, 30, 2), (11, 30, 1), (30, 30, 1)) == ({True: (30, 10)}, [10, 11], []), 'of two alike the first, and nothing as long is tried'
    assert made(50, (10, None, 2), (12, None, 0), (13, 13, 0)) == ({False: (13, 13)}, [10, 12, 13], [[10, 2, 'no'], [12, 0, 'no']])


def test_too_long_only_for_the_other_program():
    """the core has no room for the program without lane: the one with the lane is written all the same, and the report says why the other is missing"""
    f = circuits.circuit(49)
    p = C.compile_chip(f, 3, 2, options=proofs.SHORT)
    longest = max(len(w) for w in p.words.values())
    plain = C.compile_chip(f, 3, 2, lane=False, options=proofs.SHORT)
    limit = max(len(w) for w in plain.words.values()) - 1
    assert longest <= limit
    with changed(emit_v5, P=limit):
        report = C.compile_chip(f, 3, 2, options=proofs.SHORT).report
        assert report['vcpl'] == p.report['vcpl'] and report['vcpl_without_lane'] is None
        assert report['why_none'] == f'a program of {limit + 1} words, more than the {limit} of a core'
        raises(C.CompileError, f'a program of {limit + 1} words', C.compile_chip, f, 3, 2, lane=False, options=proofs.SHORT)


def test_too_big_for_the_built_core():
    """a program that does not enter the built core leaves the place to the next schedule of the same seed, and in the end to the next seed"""
    f, real, asked = circuits.circuit(33), C.check, []

    def picky(refuse):
        def check(doc, words, data, W, every):
            asked.append(doc['vcpl'])
            if refuse(len(asked), doc):
                raise C.CompileError('too big for the core we built: here')
            return real(doc, words, data, W, every)
        return check
    whole = C.compile_chip(f, 3, 2, 1, (1,), options=proofs.SHORT)
    with changed(C, check=picky(lambda n, doc: n == 1)):
        p = C.compile_chip(f, 3, 2, 1, (1,), options=proofs.SHORT)
    row = p.report['seeds'][0]
    second = sorted(set(row['steps']))[1]                    # the shortest but one of the schedules that the search had made
    assert row['do_not_fit'] == [[whole.report['vcpl'], len(whole.candidate.instructions), 'too big for the core we built: here']], row
    assert p.report['vcpl'] == p.report['vcpl_with_lane'] == second > whole.report['vcpl'] and p.report['vcpl_without_lane'] == whole.report['vcpl_without_lane'], (row, whole)
    asked.clear()
    with changed(C, check=picky(lambda n, doc: doc['isa'] == 4)):          # no program without lane fits: the report does not say how long it is
        report = C.compile_chip(f, 3, 2, 1, (1,), options=proofs.SHORT).report
        assert report['vcpl_without_lane'] is None and report['vcpl_with_lane'] == report['vcpl'] == whole.report['vcpl']
        assert report['why_none'] == 'too big for the core we built: here'
        raises(C.CompileError, 'seed 1: too big for the core we built: here; seed 2: too big', C.compile_chip, f, 3, 2, 1, (1, 2), lane=False, options=proofs.SHORT)

    def no_room(where):
        error = type('Refusal', (where.NonAdatto,), {})

        def refuses(*_a):
            raise error('no room')
        return refuses
    with changed(V5, Limiti=no_room(V5)):                    # the core with the lane refuses: what is left is the program without
        p = C.compile_chip(chip(counter), 1, 1)
        assert p.doc['isa'] == 4 and p.report['vcpl_with_lane'] is None and p.report['seeds'][0]['do_not_fit'][0][2] == 'too big for the core we built: no room'
        with changed(paths.LOADER4, Caricatore=no_room(paths.LOADER4)):
            for lane in (True, False):
                raises(C.CompileError, 'seed 1: too big for the core we built: no room', C.compile_chip, chip(counter), 1, 1, lane=lane)
    p = C.compile_chip(chip(counter), 1, 1)
    longest = max(len(x) for x in [*p.words.values(), *V5.K.leggi_corsie(p.doc['corsie'], p.data, p.doc['corsia_sha256'], 1)[0]['posti']])
    with changed(emit_v5, P=longest):
        C.compile_chip(chip(counter), 1, 1)
    with changed(emit_v5, P=longest - 1):
        raises(C.CompileError, f'a program of {longest} words', C.compile_chip, chip(counter), 1, 1)


# ---------------------------------------------------------------------------------------------------------------- latencies of the contract
def test_latencies():
    """input to the lane 33 cycles, normal core to lane 19, lane to normal core 9, a lane XSEND done after L cycles"""
    W, _removed = C.front_end(chip(straight))
    div = dividi4.dividi(W, {}, 1, 1, 1, 1, 2)
    everything = {k for k, d in enumerate(W.istr) if d['nome'] != 'SET'}
    g = G.Graph(W, G.with_lane(div, everything), 14, 4, 4)
    result = S.schedule(g)
    by = {}
    for z in g.nodes:
        by.setdefault('xrcv' if g.is_xrcv(z) else z.tipo, []).append(z)
    first = min(z.t for z in by['op'] if z.core == g.lane)
    assert min(z.t for z in by['xrcv']) == 0 and first == 34, first          # two inputs: the second XRCV leaves a cycle later
    assert {g.duration(z) for z in by['invio']} == {19} and {g.duration(z) for z in by['xinvio']} == {14}
    assert result.vcpl == max(z.t for z in by['xinvio']) + 14 and result.history == [result.vcpl]
    mul = next(k for k in everything if W.istr[k]['nome'] == 'MUL')
    g = G.Graph(W, G.with_lane(div, {mul}), 14, 4, 4)
    S.schedule(g)
    back = [z for z in g.nodes if z.tipo == 'invio' and z.core == g.lane]
    assert [g.duration(z) for z in back] == [9]
    made, used = next(z for z in g.nodes if z.k == mul), next(z for z in g.nodes if z.tipo == 'op' and z.k is not None and z.k != mul)
    assert (back[0].t, used.t) == (made.t + 4, made.t + 13)


def test_input_reaches_the_lane_through_a_core_that_has_it():
    """a word read by the lane and by a core enters once; a word read only by the lane enters where there is less work"""
    def build(f):
        x, y = f.ingresso('x', 16), f.ingresso('y', 16)
        f.uscita('both', f.op('mul', 16, [x, x]))
        f.uscita('lane', f.op('add', 16, [f.op('mul', 16, [y, y]), f.op('sub', 16, [x, y])]))
    W, _removed = C.front_end(chip(build))
    div = dividi4.dividi(W, {}, 2, 1, 1, 1, 2)
    x, y = (W.ingressi[i]['parole'][0] for i in sorted(W.ingressi, key=lambda i: W.ingressi[i]['nome']))
    for core in (0, 1):
        keep = next(k for k, d in enumerate(W.istr) if d['nome'] == 'MUL' and d['a'] == x)
        div.core[keep] = core
        g = G.Graph(W, G.with_lane(div, {k for k, d in enumerate(W.istr) if d['nome'] != 'SET' and k != keep}), 14, 4, 4)
        proofs.check_nodes(g)
        assert g.cassette[core] == [x] and g.cassette[1 - core] == [y], dict(g.cassette)


def test_inputs_of_the_lane_share_the_work():
    """each word costs its core one XRCV and one SEND; the next word goes where there is less to do, counting them"""
    def build(f):
        a, b = f.ingresso('a', 16), f.ingresso('b', 16)
        f.uscita('slow', f.op('mul', 16, [f.op('mul', 16, [a, a]), f.op('mul', 16, [f.op('mul', 16, [b, b]), b])]))
        x = f.op('xor', 16, [f.ingresso('x0', 16), f.ingresso('x1', 16)])
        for j in range(2, 9):
            x = f.op('sub', 16, [x, f.ingresso(f'x{j}', 16)])
        f.uscita('fast', x)
    W, _removed = C.front_end(chip(build))
    div = dividi4.dividi(W, {}, 2, 1, 1, 1, 2)
    slow = [k for k, d in enumerate(W.istr) if d['nome'] == 'MUL']
    assert len(slow) == 4
    for k in slow:
        div.core[k] = 0
    g = G.Graph(W, G.with_lane(div, {k for k, d in enumerate(W.istr) if d['nome'] not in ('SET', 'MUL')}), 14, 4, 4)
    # core 0 has 4 MUL, 1 XSEND, 2 XRCV = 7 nodes, core 1 none: words go to core 1 while 0, 2, 4, 6 < 7, then in turn
    ins = {d['parole'][0]: d['nome'] for d in W.ingressi.values()}
    words = [ins[z.x] for z in g.nodes if z.tipo == 'invio' and z.dest == g.lane]
    where = [z.core for z in g.nodes if z.tipo == 'invio' and z.dest == g.lane]
    assert len(words) == 9 and where == [1, 1, 1, 1, 0, 1, 0, 1, 0], (words, where)


def test_memory_only_where_the_circuit_has_it():
    f = chip(lambda f: (lambda m, i: (f.scrivi(m, f.ingresso('w', 1), i, f.ingresso('d', 16)), f.uscita('o', f.op('memr', 16, [m, i]))))(f.memoria('m', 16, 8, 'm'), f.ingresso('i', 3)))
    p = C.compile_chip(f, 4, 4, 4)
    assert p.doc['memorie']['m']['core'] in (0, 6, 8, 14)
    with changed(dividi4, posti_memoria=lambda NX, NY, N: [1, 7, 9, 15]):
        raises(C.CheckFailed, 'memory in a core without memory', C.compile_chip, f, 4, 4, 4)


def test_memory_and_xrcv_never_in_the_lane():
    for seed in (0, 4, 8, 16):
        x = proofs.prepare(seed)
        if type(x) is str:
            continue
        _f, o, W, div, _r = x
        g = G.Graph(W, div, 14, 4, 4)
        for z in g.nodes:
            want = z.tipo == 'op' and not g.is_xrcv(z) and W.istr[z.k]['nome'] not in ('LLD', 'LST')
            assert g.movable(z) == want
        s = search.Search(W, div, 14, 4, 4, 256, proofs.SHORT)
        best = s.with_lane(s.without_lane())
        assert not {W.istr[k]['nome'] for k in best.instructions} & {'LLD', 'LST', 'SET'}


# ---------------------------------------------------------------------------------------------------------------- the check of the program
def two_memories(f):
    """a register of two words, two inputs, a memory of one word and one of two words for each entry"""
    x, on = f.ingresso('x', 16), f.ingresso('on', 1)
    n = f.registro('n', 32, 0x70005)
    f.prossimo(n, f.op('add', 32, [n, f.op('concat', 32, [f.op('const', 16, [], [1]), x])]))
    at, one, two = f.op('extract', 2, [n], [0]), f.memoria('one', 16, 4, 'one'), f.memoria('two', 32, 4, 'two')
    f.scrivi(one, on, at, x)
    f.scrivi(one, f.op('const', 1, [], [1]), f.op('extract', 2, [x], [0]), f.op('extract', 16, [n], [16]))
    f.scrivi(two, on, at, n)
    f.uscita('a', f.op('memr', 16, [one, at]))
    f.uscita('b', f.op('memr', 32, [two, at]))
    f.uscita('n', n)


# The program of `two_memories` on two cores, sums in the lane, 73 cycles. Core 0 has `two` in its memory, core 1 has `one`. Cycles:
#   core 0: 0 XRCV r0 (on); 44, 45 LLD r1, r2; 46, 47 LST; 58, 59 XSEND slots 1, 2. r1792, r1793: copy of n. r1794: address, from core 1
#   core 1: 0 SLICE r0 (address); 1, 2 XRCV r1 (x), r2 (on); 3, 4 OR r3, r4 (output n); 14 SHL r5; 15 SEND x to the lane; 16 SLICE r6;
#           17 LLD r7; 18 LST; 19, 20 XSEND slots 3, 4; 28 SEND address to core 0; 30 LST; 31 XSEND slot 0. r8: constant 1
#   lane:   34 ADD r2816; 38 ADDC r3072; 39, 42 OR to n (r2048, r2304); 38, 42 SEND to core 1; 47, 48 SEND to core 0
def _at(streams, core, t):
    return next(x for x in streams[core, None] if x[0] == t)


def _in_lane(streams, t, op):
    return next(x for (c, _s), rows in streams.items() if c == 'lane' for x in rows if x[:2] == [t, op])


def _move(streams, core, t, to):
    _at(streams, core, t)[0] = to


def _copy(streams, core, t, rd, a):
    """one more instruction, rd = a"""
    streams.setdefault((core, None), []).append([t, 'OR', dict(rd=rd, a=a, b=a, u=0)])


def _send(streams, core, t, to, rd, a):
    streams[core, None].append([t, 'SEND', dict(core=to, rd=rd, a=a, u=0)])


def _carry(streams, core, t, a):
    streams[core, None].append([t, 'GETC', dict(rd=99, a=a, u=0)])


def _other_base(d, s):
    """the memory of core 0 four words further on"""
    d['memorie']['two'].update(base=4)
    for t in (44, 45, 46, 47):
        _at(s, 0, t)[2]['base'] += 4


DOCUMENT = ' of the document are not those of the chip'
MISSING, EARLY, NOBODY = 'cassette place read before its value, or never filled', 'read while a write is on its way', 'read of a register that nobody has written in this Vcycle'
END, STORES, LONG = 'effect after the end of the Vcycle', 'memory writes that are different or in another order', 'program longer than the Vcycle, or in a core that is not in the document'
SLOT, OUTPUT, STATE = 'slot with the value of another output', 'output register without its value', 'state register without its next value'
CARRY = 'carry read where no sum has left one'
SETS, WORDS, OVER = 'slots written and slots in the batches are different', 'register with a wrong number of words', 'write over a constant'
OUTSIDE, TWO, ONCE = 'memory access that starts outside entry 0 of a memory', 'two writes on their way to the same register', 'output words not sent exactly once'

# (what is spoiled, how: it can give back how many cores there are for each one with a memory, the errors and their places)
def _sent(d, slot):
    """the word of the output batch that goes out in this slot"""
    return next(x for x in d['lotti'][1]['voci'] if x['casella'] == slot)


SPOILED = [
    ('nothing', lambda d, s: None, {}),
    ('two FPGAs', lambda d, s: d.update(F=2), {'not one FPGA': [(2,)]}),
    ('width of a register', lambda d, s: d['registri']['n'].update(w=31), {'registers' + DOCUMENT: [(('n', 31), ('n', 32))]}),
    ('width of an output', lambda d, s: d['uscite']['a'].update(w=17), {'outputs' + DOCUMENT: [(('a', 16), ('a', 17))]}),
    ('width of an input', lambda d, s: d['ingressi']['x'].update(w=15), {'inputs' + DOCUMENT: [(('x', 15), ('x', 16))]}),
    ('depth of a memory', lambda d, s: d['memorie']['one'].update(profondita=5), {'memories' + DOCUMENT: [(('one', (16, 1, 4)), ('one', (16, 1, 5)))]}),
    ('one memory too many', lambda d, s: d['memorie'].update(three=dict(d['memorie']['one'], base=3, profondita=2)),
     {'memories' + DOCUMENT: [(('three', (16, 1, 2)),)], 'two memories in the same words': [('three', 'one')]}),
    ('memory only in one core out of two', lambda d, s: 2, {'memory in a core without memory': [('one', 1)]}),
    ('memory just large enough', lambda d, s: d.update(W=8), {}),
    ('memory too small', lambda d, s: d.update(W=7), {'memory outside its core': [('two',)]}),
    ('short copy', lambda d, s: d['registri']['n']['copie'][0].pop() and None, {WORDS: [('n',)], OVER: [(48, 0, 1793)], STORES: [('two',)]}),
    ('33 bits in two words', lambda d, s: d['registri']['n'].update(w=33), {'registers' + DOCUMENT: [(('n', 32), ('n', 33))], WORDS: [('n',)]}),
    ('a place for two words', lambda d, s: d['registri']['n']['copie'][0].__setitem__(1, [0, 0, 1792]),
     {'two state words in the same register': [(0, 1792)], 'wrong first value': [('n', 1, 0, 1792)], OVER: [(48, 0, 1793)], STORES: [('two',)]}),
    ('first value', lambda d, s: d['core'][1]['init'][1].__setitem__(1, 4), {'wrong first value': [('n', 0, 1, 1792)]}),
    ('state word lost', lambda d, s: [x.pop() for x in (d['registri']['n']['padrone'], *d['registri']['n']['copie'])] and None,
     {WORDS: [('n',)], OVER: [(42, 1, 1793), (42, 2, 2304), (48, 0, 1793)], 'state words without a register': [(('n', 1),)], OUTPUT: [('n', 1)],
      SLOT: [(4, 'n', 1)], STORES: [('one',), ('two',)]}),
    ('state that the chip does not have', lambda d, s: d['registri'].update(ghost=dict(w=17, padrone=[[0, 0, 900]], copie=[])),
     {'registers' + DOCUMENT: [(('ghost', 17),)], STATE: [('ghost', 0, 0, 900)], 'state words without a register': [(('ghost', 0),)]}),
    ('cassette place filled twice', lambda d, s: d['lotti'][0]['voci'][0]['posti'].append([0, 0]), {'cassette place filled twice': [(0, 0)]}),
    ('inputs a cycle later', lambda d, s: d['lotti'][0].update(scadenza=1), {MISSING: [(0, 0, 0)]}),
    ('inputs a cycle later, and their XRCV', lambda d, s: d['lotti'][0].update(scadenza=1) or _move(s, 0, 0, 1), {}),
    ('output word not sent', lambda d, s: d['lotti'][1]['voci'].remove(_sent(d, 4)), {ONCE: [(('n', 1),)], SETS: [(4,)]}),
    ('output word sent twice', lambda d, s: d['lotti'][1]['voci'].append(dict(casella=5, uscita=['a', 0])), {ONCE: [(('a', 0),)], SETS: [(5,)]}),
    ('outputs swapped', lambda d, s: [x.update(casella=7 - x['casella']) for x in (_sent(d, 3), _sent(d, 4))] and None, {SLOT: [(3, 'n', 1), (4, 'n', 0)]}),
    ('slot written twice', lambda d, s: _at(s, 0, 59)[2].update(slot=1), {'slot written twice': [(59, 0, 1)], SETS: [(2,)], SLOT: [(1, 'b', 0)]}),
    ('read a cycle early', lambda d, s: _move(s, 1, 16, 13), {EARLY: [(13, 1, 1)]}),
    ('read of an arrival in time', lambda d, s: _copy(s, 0, 57, 50, 1793), {}),
    ('read of an arrival a cycle early', lambda d, s: _copy(s, 0, 56, 50, 1793), {EARLY: [(56, 0, 1793)]}),
    ('read in the cycle of the rewrite', lambda d, s: _copy(s, 0, 48, 50, 1793), {}),
    ('read in the cycle after the rewrite', lambda d, s: _copy(s, 0, 49, 50, 1793), {EARLY: [(49, 0, 1793)]}),
    ('read of nothing', lambda d, s: _at(s, 1, 14)[2].update(a=20), {NOBODY: [(14, 1, 20)], OUTPUT: [('b', 0), ('b', 1)], SLOT: [(1, 'b', 0), (2, 'b', 1)], STORES: [('two',)]}),
    ('eight instructions read nothing', lambda d, s: [_copy(s, 0, t, 50 + t, 40) for t in range(2, 10)] and None, {NOBODY: [(t, 0, 40) for t in (2, 2, 3, 3, 4, 4)]}),
    ('carry of a copy', lambda d, s: _in_lane(s, 38, 'ADDC')[2].update(c=2304),
     {CARRY: [(38, 2, 2304)], STATE: [('n', 1, 2, 2304), ('n', 1, 0, 1793), ('n', 1, 1, 1793)]}),
    ('carry of an input', lambda d, s: _carry(s, 1, 40, 1), {CARRY: [(40, 1, 1)]}),
    ('carry of a word from memory', lambda d, s: _carry(s, 1, 40, 7), {CARRY: [(40, 1, 7)]}),
    ('carry of an arrival', lambda d, s: _carry(s, 0, 57, 1793), {CARRY: [(57, 0, 1793)]}),
    ('word from memory a cycle early', lambda d, s: _copy(s, 0, 57, 50, 1), {EARLY: [(57, 0, 1)]}),
    ('rewrite by an earlier core, read in the same cycle', lambda d, s: _send(s, 0, 2, 1, 100, 1792) or _send(s, 0, 22, 1, 100, 1792) or _copy(s, 1, 22, 50, 100), {}),
    ('rewrite by an earlier core, read a cycle later', lambda d, s: _send(s, 0, 2, 1, 100, 1792) or _send(s, 0, 22, 1, 100, 1792) or _copy(s, 1, 23, 50, 100),
     {EARLY: [(23, 1, 100)]}),
    ('OR of two values is not a copy', lambda d, s: _at(s, 1, 3)[2].update(b=1793), {OUTPUT: [('n', 0)], SLOT: [(3, 'n', 0)]}),
    ('memory at another base', _other_base, {}),
    ('second write in time', lambda d, s: _copy(s, 0, 2, 30, 1792) or _copy(s, 0, 16, 30, 1792), {}),
    ('second write a cycle early', lambda d, s: _copy(s, 0, 2, 30, 1792) or _copy(s, 0, 15, 30, 1792), {TWO: [(15, 0, 30)]}),
    ('write over a constant', lambda d, s: _copy(s, 1, 40, 8, 2), {OVER: [(40, 1, 8)]}),
    ('last write', lambda d, s: _copy(s, 1, 59, 30, 2), {}),
    ('write too late', lambda d, s: _copy(s, 1, 60, 30, 2), {END: [(60, 1, 30)]}),
    ('XSEND too late', lambda d, s: _move(s, 0, 59, 60), {END: [(60, 0, 'XSEND')]}),
    ('last LST', lambda d, s: d.update(vcpl=74) or _copy(s, 0, 20, 60, 1793) or _at(s, 0, 47)[2].update(b=60) or _move(s, 0, 47, 60), {}),
    ('LST too late', lambda d, s: d.update(vcpl=74) or _copy(s, 0, 20, 60, 1793) or _at(s, 0, 47)[2].update(b=60) or _move(s, 0, 47, 61), {END: [(61, 0, 'LST')]}),
    ('instruction in the last cycle', lambda d, s: _copy(s, 1, 72, 30, 2), {END: [(72, 1, 30)]}),
    ('instruction after the last cycle', lambda d, s: _copy(s, 1, 73, 30, 2), {LONG: [(1, 74)], END: [(73, 1, 30)]}),
    ('program in no core', lambda d, s: s.update({(5, None): [[0, 'XRCV', dict(rd=0, posto=0)]]}), {LONG: [(5, 1)], MISSING: [(0, 5, 0)]}),
    ('SEND to no core', lambda d, s: _in_lane(s, 48, 'SEND')[2].update(core=3), {'SEND to a core that is not in the document': [(48, 2, 3)], STATE: [('n', 1, 0, 1793)]}),
    ('LLD from the second entry', lambda d, s: _at(s, 0, 45)[2].update(base=2), {OUTSIDE: [(45, 0, 2)], OUTPUT: [('b', 1)], SLOT: [(2, 'b', 1)]}),
    ('LLD outside every memory', lambda d, s: _at(s, 1, 17)[2].update(base=4), {OUTSIDE: [(17, 1, 4)], OUTPUT: [('a', 0)], SLOT: [(0, 'a', 0)]}),
    ('LLD after an LST', lambda d, s: d.update(vcpl=80) or _move(s, 0, 45, 48) or _move(s, 0, 59, 62), {'memory read after it has been written': [(48, 'two')]}),
    ('LST in another order', lambda d, s: _move(s, 0, 46, 90) or _move(s, 0, 47, 46) or _move(s, 0, 90, 47), {STORES: [('two',)]}),
    ('no LST', lambda d, s: [s[1, None].remove(_at(s, 1, t)) for t in (18, 30)] and None, {STORES: [('one',)]}),
    ('old state again', lambda d, s: _in_lane(s, 38, 'SEND')[2].update(a=2048), {STATE: [('n', 0, 1, 1792)]}),
    ('output in another register', lambda d, s: d['uscite']['a']['parole'].__setitem__(0, [0, 1, 6]), {OUTPUT: [('a', 0)]}),
    ('output without words', lambda d, s: d['uscite']['b'].update(parole=[]), {OUTPUT: [('b', 0), ('b', 1)]}),
]


def test_every_rule_of_the_check():
    """one program, one thing spoiled at a time, and the whole answer: what is wrong and where"""
    W, _removed = C.front_end(chip(two_memories))
    s = search.Search(W, dividi4.dividi(W, {}, 2, 1, 1, 1, 2), 14, 4, 4, 256, proofs.SHORT)
    c = s.attempt(s.chains.close({k for k, d in enumerate(W.istr) if d['nome'] in ('ADD', 'ADDC')}), 0)
    doc, words, data, _p = proofs.program(c, types.SimpleNamespace(N=1, depth=256))
    good = proofs.unpack(doc, words, data)
    for name, spoil, want in SPOILED:
        d, streams = proofs.copy.deepcopy(doc), proofs.copy.deepcopy(good)
        every = spoil(d, streams) or 1
        errors, counts = verify_program.check(*proofs.pack(d, streams), W, every)
        assert errors == want, f'{name}: {errors}'
        if not want:
            assert (counts['instructions'], counts['carries']) == (sum(map(len, streams.values())), 1), (name, counts)
    for a in range(13):                                      # the distance around the torus, and the lane
        for b in range(13):
            torus = verify_program.Check(dict(doc, NX=4, NY=3, Sc=7), {}, b'', W, 1)
            assert torus.distance(a, b) == (7 if 12 in (a, b) else G.dividi.salti(a, b, 4, 3)), (a, b)


# ---------------------------------------------------------------------------------------------------------------- the search
def fake_search(vcpls, chains=None, options=None):
    """a search whose schedules have the given VCPL, one after the other; 'full' stands for a lane that overflows"""
    values = iter(vcpls)
    s = search.Search.__new__(search.Search)
    s.o = options or types.SimpleNamespace(rounds=9, step_rounds=1, steps=10, patience=3)
    s.steps, s.chains, s.asked = [], types.SimpleNamespace(close=set), []

    def attempt(instructions, rounds):
        s.asked.append((len(instructions), rounds))
        v = next(values)
        if v == 'full':
            raise S.ScheduleStuck('full')
        nodes = [types.SimpleNamespace(n=0, k=len(instructions) + 100)]
        graph = types.SimpleNamespace(nodes=nodes, movable=lambda z: True)
        return search.Candidate(graph, types.SimpleNamespace(vcpl=v, chain=[0]), set(instructions))
    s.attempt = attempt
    s.first_choice = lambda base: {1, 2}
    return s


def test_search_keeps_the_best_and_stops():
    s = fake_search([90, 95, 80, 82, 81, 85])
    best = s.with_lane(types.SimpleNamespace(vcpl=100))
    assert best.vcpl == 80 and s.steps == [90, 95, 80, 82, 81, 85], s.steps           # three steps without a better one
    assert s.asked == [(2, 9), (2, 1), (3, 1), (4, 1), (5, 1), (6, 1)], s.asked
    s = fake_search([90, 95, 94, 94, 93, 94, 94, 94])                                  # patience looks at schedules made with the same rounds
    assert s.with_lane(types.SimpleNamespace(vcpl=100)).vcpl == 90 and s.steps == [90, 95, 94, 94, 93, 94, 94, 94]
    s = fake_search([90, 95, 95, 95, 95, 1])                                           # the same VCPL again is not a better one
    assert s.with_lane(types.SimpleNamespace(vcpl=100)).vcpl == 90 and s.steps == [90, 95, 95, 95, 95]
    assert vars(search.DEFAULTS) == dict(rounds=10, step_rounds=2, steps=30, patience=8)    # the numbers written in the plan
    s = fake_search([90, 95, 88, 'full'])
    assert s.with_lane(types.SimpleNamespace(vcpl=100)).vcpl == 88 and s.steps == [90, 95, 88, 'full']
    base = types.SimpleNamespace(vcpl=100)
    s = fake_search(['full', 120, 110, 'full'])                                        # the first choice does not fit: from an empty lane
    assert s.with_lane(base) is base and s.asked[1] == (0, 1)
    s = fake_search([90, 95] + [94 - i for i in range(10)])
    assert s.with_lane(base).vcpl == 85 and len(s.steps) == 12                          # at most `steps` steps


def test_first_choice_with_no_work_in_the_cores():
    def nothing(*_a):
        raise ValueError('max() iterable argument is empty')
    W, _removed = C.front_end(chip(straight))
    s = search.Search(W, dividi4.dividi(W, {}, 1, 1, 1, 1, 2), 14, 4, 4, 256, proofs.SHORT)
    with changed(search.calendario_corsia, insieme_veloce=nothing):
        base = s.without_lane()
        assert s.first_choice(base) == set() and s.with_lane(base).vcpl <= base.vcpl


def test_broken_carry_stops():
    W, _removed = C.front_end(chip(counter))
    div, chains = dividi4.dividi(W, {}, 2, 1, 1, 1, 2), G.Chains(W)
    assert len(chains.links) == 2 and not chains.broken(div.core)
    sums = [k for k, d in enumerate(W.istr) if d['nome'] in G.SUMS]
    assert chains.close(sums[:1]) == set(sums) == chains.close(sums[1:2])
    s = search.Search(W, div, 14, 4, 4, 256, proofs.SHORT, chains)
    raises(search.BrokenCarry, '1 carry links between two places', s.attempt, sums[:1], 0)
    assert s.links_checked == 2
    with tempfile.TemporaryDirectory() as d, changed(G.Chains, close=lambda self, x: set(list(x)[:1])):
        out = os.path.join(d, 'p')
        code, _o, err = run_cli([write(d, chip(counter)), '--torus', '1x1', '--out', out])
        assert code == 1 and 'BrokenCarry' in err and not glob.glob(out + '*'), err
    W.istr[sums[1]]['c'] = W.istr[sums[1]]['a']                                         # a carry that nobody makes
    assert G.Chains(W).broken(div.core)


def test_carry_of_something_that_is_not_a_sum():
    sums, core = [dict(nome='ADD', rd=1, a=8, b=9), dict(nome='AND', rd=2, a=8, b=9)], {0: 0, 1: 0, 2: 0}
    for read, broken in ((1, []), (2, [(2, None)]), (7, [(2, None)])):
        for reader in (dict(nome='GETC', rd=3, a=read), dict(nome='ADDC', rd=3, a=8, b=9, c=read)):
            assert G.Chains(types.SimpleNamespace(istr=[*sums, reader])).broken(core) == broken, (read, reader)


def test_inputs_that_are_outputs_and_the_lane_reads():
    """an input word that is also an output goes out from a normal core that reads it, also when the lane is the only place with work"""
    def build(f, n):
        words = [f.ingresso(f'i{j}', 16) for j in range(n)]
        x = words[0]
        for j, y in enumerate(words[1:]):
            x = f.op(('add', 'xor', 'mul', 'sub')[j % 4], 16, [x, y])
        f.uscita('z', x)
        for j in (0, 1, 2, 5):
            f.uscita(f'same{j}', words[j])
    for n in (12, 24, 36):
        f = chip(lambda f, n=n: build(f, n))
        W, _removed = C.front_end(f)
        s = search.Search(W, dividi4.dividi(W, {}, 1, 2, 1, 1, 2), 14, 4, 4, 256, proofs.SHORT)
        c = s.attempt(s.chains.close({k for k, d in enumerate(W.istr) if d['nome'] != 'SET'}), 0)
        both = [core for x, core in c.graph.plan.posto_uscita.items() if any(z.tipo == 'invio' and z.x == x and z.dest == c.graph.lane for z in c.graph.nodes)]
        assert len(both) == 4 and c.graph.lane not in both, both
        p = proofs.program(c, types.SimpleNamespace(N=1, depth=256))[3]
        proofs.run_both(f, p, 1, proofs.collections.Counter())


def test_registers_of_a_full_bank():
    f, o, W, div, r = proofs.prepare(7)
    c = proofs.build(7, W, types.SimpleNamespace(**{**vars(o), 'L': 14, 'Lf': 4, 'Sc': 4, 'depth': 256}), div, r)
    reg = lane_registers.allocate(c.graph, c.result)
    used = max(sum(x // 256 == b for x in set(reg.values())) for b in range(16))
    lane_registers.allocate(c.graph, c.result, used)
    raises(lane_registers.LaneFull, f'{used} registers, more than {used - 1}', lane_registers.allocate, c.graph, c.result, used - 1)


def test_schedule_says_why_it_stops():
    W, _removed = C.front_end(chip(counter))
    div = dividi4.dividi(W, {}, 1, 1, 1, 1, 2)
    g = G.Graph(W, G.with_lane(div, {k for k, d in enumerate(W.istr) if d['nome'] != 'SET'}), 14, 4, 4)
    raises(S.ScheduleStuck, 'banks are full', S.schedule, g, 0, 0)
    g = G.Graph(W, div, 14, 4, 4)
    n = g.nodes[-1].n
    g.succ[n].append((g.nodes[0].n, 1))
    g.succ[g.nodes[0].n].append((n, 1))
    raises(S.ScheduleStuck, 'loop', S.schedule, g)
    g.nodes, g.succ = [], []                                 # nothing to do
    assert vars(S.schedule(g)) == dict(history=[], chain=[], slot=[], port=[], bank={}, vcpl=1)


def test_wait_as_long_as_the_torus():
    """2,046 cores send a word to core 0 and take its arrivals for as many cycles in a row; the second word of the nearest core waits for all of them"""
    NX, L = 2047, 14
    nodes = [types.SimpleNamespace(tipo='invio', core=c, dest=0, legge=[i], scrive=None, x=i, t=None) for i, c in enumerate([*range(1, NX), NX - 1])]
    plan = types.SimpleNamespace(posto_uscita={}, copie={}, padrone={}, cost={})
    g = types.SimpleNamespace(nodes=nodes, succ=[[] for _ in nodes], plan=plan, NX=NX, NY=1, lane=NX, L=L, Lf=4, Sc=4, duration=lambda z: L + NX - z.core + 1)
    assert S.schedule(g).vcpl == L + NX + 1 and nodes[-1].t == NX - 1


def test_more_outputs_than_cycles():
    """the collector takes a cycle for each word of a core: a program shorter than that waits for it, instead of being refused"""
    def many(f):
        """550 registers with an output each, and one chain of operations: with the lane the program is short"""
        d, qs = f.ingresso('d', 16), [f.registro(f'r{i}', 16, i) for i in range(550)]
        x = qs[0]
        for i in range(6):
            x = f.op('mul' if i % 2 else 'add', 16, [x, qs[i]])
        for i, q in enumerate(qs):
            f.prossimo(q, f.op('xor', 16, [qs[i - 1], d]) if i else x)
            f.uscita(f'o{i}', q)

    def straight(f):
        q = f.registro('q', 16, 0)
        f.prossimo(q, f.op('add', 16, [q, q]))
        f.uscita('q', q)
        f.uscita('x', f.ingresso('x', 16 * 600))
    for build, lane, torus in ((many, True, (12, 12)), (straight, False, (8, 8))):
        f = chip(build)
        p = C.compile_chip(f, *torus, lane=lane, options=proofs.SHORT)
        steps = len(C.load(p.doc, p.words, p.data)[1].raccolta[0])
        assert p.doc['isa'] == (5 if lane else 4) and p.report['vcpl'] == p.doc['vcpl'] == steps > p.candidate.vcpl, (steps, p.candidate.vcpl, p.report)
        assert 'do_not_fit' not in p.report['seeds'][0]
        proofs.run_both(f, p.machine, 1, proofs.collections.Counter(), slow=False)
        batch = p.doc['lotti'][-1]['voci']                   # in the order in which the words leave, so that they are collected as they come
        sent = {z.dest: z.t for z in p.candidate.graph.nodes if z.tipo == 'xinvio'}
        assert [sent[x['casella']] for x in batch] == sorted(sent.values()) and sorted(x['casella'] for x in batch) == sorted(sent)


def test_the_same_corrections_without_lane():
    """the program without lane is the fair comparison only with as many corrections of the priorities as the one with it"""
    f, o, W, div, _r = proofs.prepare(7)
    s = search.Search(W, div, 14, 4, 4, 256)
    assert s.without_lane().result.history == S.schedule(G.Graph(W, div, 14, 4, 4), 10).history and len(s.found) == 1


def test_program_too_long():
    p = C.compile_chip(chip(counter), 1, 1).candidate
    for vcpl in (65535, 65536):
        p.vcpl = vcpl
        if vcpl == 65535:
            C.finish(p, 1, 256)
        else:
            raises(C.CompileError, '65536 cycles, more than the 65535', C.finish, p, 1, 256)


def test_a_state_copy_that_is_ready_at_once():
    """registers that load constants: their copies leave at cycle 0, before anything else is done, and take the links first"""
    def build(f):
        z, a, y, m = [f.registro(f'z{i}', 16, i) for i in range(3)], f.registro('a', 4, 1), f.registro('y', 16, 2), f.memoria('m', 16, 16, 'm')
        const = lambda w, v: f.op('const', w, [], [v])
        f.uscita('q', f.op('memr', 16, [m, a]))
        for _ in range(3):
            f.scrivi(m, const(1, 1), a, y)
        x = f.op('xor', 16, [f.op('and', 16, [y, z[0]]), f.op('or', 16, [z[1], z[2]])])
        for i in range(3):
            f.uscita(f'p{i}', f.op('mul', 16, [z[i], x]))
            f.uscita(f's{i}', f.op('add', 16, [z[i], x]))
        for i, r in enumerate((*z, a, y)):
            f.prossimo(r, const(4 if r == a else 16, 5 + i))
    W, _removed = C.front_end(chip(build), keep_dead_state=True)
    div = dividi4.dividi(W, {}, 2, 2, 1, 1, 2)
    for k, d in enumerate(W.istr):
        div.core[k] = 2 if 'mem' in d else 1 if d['nome'] in ('MUL', 'ADD') else 3
    for m in div.mem_core:
        div.mem_core[m] = 2
    proofs.compare_schedule(G.Graph, W, div, types.SimpleNamespace(L=14, Lf=4, Sc=4, depth=256), 0, proofs.collections.Counter())


def test_schedule_too_long():
    """a wait of a million cycles is still a schedule, one more is not"""
    W, _removed = C.front_end(chip(straight))
    div = dividi4.dividi(W, {}, 1, 1, 1, 1, 2)
    for wait in (1 << 20, (1 << 20) + 1):
        g = G.Graph(W, div, 14, 4, 4)
        first = next(z.n for z in g.nodes if g.is_xrcv(z))
        g.succ[first] = [(n, wait) for n, _c in g.succ[first]]
        if wait > 1 << 20:
            g.succ[first] = g.succ[first][:1]
            raises(S.ScheduleStuck, 'more than a million cycles', S.schedule, g)
        else:
            g.succ[first] = [(next(z.n for z in g.nodes if z.tipo == 'xinvio'), wait)]
            assert max(z.t for z in g.nodes if S.schedule(g)) == wait


def test_small_lanes_against_the_reference():
    """tiny chips with everything in the lane and banks of one, two or three registers: the first value, the first node, the first bank count too"""
    seen = proofs.collections.Counter()
    for seed in range(60):
        r = proofs.random.Random(f'small lane {seed}')

        def build(f, r=r):
            values = [f.ingresso(f'i{j}', 16) for j in range(r.randint(8, 24))]
            for x in r.sample(values, len(values)):         # a long chain: most inputs wait for their turn in the lane
                values.append(f.op(r.choice(['add', 'xor', 'mul', 'and']), 16, [values[-1], x]))
            for _ in range(r.randint(0, 9)):
                values.append(f.op('sub', 16, [r.choice(values), r.choice(values)]))
            for j, x in enumerate([values[-1], *r.sample(values, r.choice([0, 1, 6]))]):
                f.uscita(f'o{j}', x)
        W, _removed = C.front_end(chip(build))
        o = types.SimpleNamespace(NX=r.choice([1, 2]), NY=1, L=r.choice([5, 14]), Lf=r.choice([2, 4]), Sc=r.choice([1, 4]), depth=r.choice([1, 1, 2, 3]))
        chains = G.Chains(W)
        lane = chains.close({k for k, d in enumerate(W.istr) if d['nome'] != 'SET' and r.random() < .9})
        div = G.with_lane(dividi4.dividi(W, {}, o.NX, o.NY, 1, 1, 2), lane)
        proofs.compare_schedule(G.Graph, W, div, o, r.choice([0, 2]), seen)
        g = G.Graph(W, div, o.L, o.Lf, o.Sc)
        try:
            result = S.schedule(g, 0, o.depth)
        except S.ScheduleStuck:
            continue
        lane_registers.allocate(g, result, o.depth)          # the registers that the schedule has counted are enough: `LaneFull` never comes
    assert seen['full banks change the schedule'] > 5 and seen['stuck'] > 5 and seen['schedules'] > 20, dict(seen)


def test_rare_schedules():
    """random circuits, picked because only they show some faults: two XSEND of the lane in one cycle with something in between (135, 179, 339), a
    correction of the priorities that gets stuck after good schedules (5290, 8189); and the smallest graphs"""
    for seed in (135, 179, 339, 5290, 8189):
        _f, o, W, div, r = proofs.prepare(seed)
        div, rounds, seen = G.with_lane(div, proofs.random_lane(W, G.Chains(W), r)), r.choice([0, 1, 4]), proofs.collections.Counter()
        proofs.compare_schedule(G.Graph, W, div, o, rounds, seen)
        if seed > 5000:
            made = S.schedule(G.Graph(W, div, o.L, o.Lf, o.Sc), rounds, o.depth)
            good = [v for v in made.history if v > 0]
            assert min(made.history) < 0 and made.vcpl == min(good), made.history
        else:
            assert seen['schedules'] == 1
    o = types.SimpleNamespace(L=14, Lf=4, Sc=4, depth=256)
    for n in (1, 2, 3):
        W, _removed = C.front_end(chip(lambda f, n=n: [f.uscita(f'o{i}', f.op('const', 16, [], [i])) for i in range(n)]))
        proofs.compare_schedule(G.Graph, W, dividi4.dividi(W, {}, 1, 1, 1, 1, 2), o, 0, proofs.collections.Counter())


def test_nothing_loaded_from_a_folder_that_others_can_write():
    with tempfile.TemporaryDirectory() as root, changed(S, BUILT=os.path.join(root, 'new'), _library={}):
        d = S.BUILT
        S.library()
        assert len(glob.glob(d + '/*')) == 1 == len(glob.glob(d + '/*.so')) and os.stat(d).st_mode & 0o777 == 0o700
        S._library.clear()
        os.chmod(d, 0o755)                                   # others can read
        S.library()
        S._library.clear()
        with changed(S.os, getuid=lambda uid=os.getuid(): uid + 1):
            raises(OSError, 'other users can write here', S.library)
        for mode in (0o720, 0o702):
            os.chmod(d, mode)
            raises(OSError, 'other users can write here', S.library)


def test_fast_run_counts_the_carries():
    """40 bits in three words, plus one: a word of all ones gives a carry to the next one"""
    for lane in (True, False):
        m = fast_run.Machine(C.compile_chip(chip(counter), 1, 1, lane=lane).machine)
        total = 0
        for value, carries in ((0xFFFF, 1), (0xFFFFFFFF, 2), (0xFFFE, 0), (0xFFFF0000, 0)):
            m.load({'count': value}, {})
            m.vcycle({'enable': 1})
            total += carries
            assert m.register('count') == value + 1 and m.carries.tolist() == ([0, total] if lane else [total, 0]), (lane, hex(value), m.carries)


def test_fast_run_wants_the_whole_state():
    m = fast_run.Machine(C.compile_chip(chip(dead), 2, 1, keep_dead_state=True).machine)
    raises(ValueError, "registers missing: ['nobody']", m.load, {'count': 1}, {})
    m.load({'count': 1, 'nobody': 2}, {})
    assert m.register('count') == 1 and m.register('nobody') == 2


def test_fast_run_does_one_fpga_and_one_vcycle():
    for f, v in ((2, 1), (1, 2)):
        raises(AssertionError, 'one FPGA, one Vcycle at a time', fast_run.Machine, types.SimpleNamespace(F=f, voli=v))


def main():
    tests = {n[5:]: f for n, f in globals().items() if n.startswith('test_')}
    failed = 0
    for n in sys.argv[1:] or tests:
        try:
            tests[n]()
            print(f'{n}: passes', flush=True)
        except Exception as e:
            failed += 1
            line = traceback.extract_tb(e.__traceback__)[-1]
            print(f'{n}: DOES NOT PASS, line {line.lineno}: {type(e).__name__}: {str(e)[:500]}', flush=True)
    print(f'{len(sys.argv[1:] or tests)} tests, {failed} failed')
    return int(bool(failed))


if __name__ == '__main__':
    sys.exit(main())
