"""Random actions on the library with the fake machine underneath, and the same ones on the reference: after each one everything must be the same."""
import os
import random
import tempfile

import fake
import lib
from lib import EARGUMENT, EBENCH, ESTATE, OK

HELD, STREAMING, REACTIVE = range(3)


class Bench:
    """A test bench with a memory: every call consumes random numbers, so a group lost or asked for twice shows up."""

    def __init__(self, chip, seed):
        self.c, self.r = chip, random.Random(seed)
        self.given, self.failed = {}, {}        # cycle -> inputs given; cycle -> which error, as long as the last answer is an error
        self.err_in, self.err_out, self.too_wide = set(), set(), set()  # cycles in which it goes wrong, once only
        self.next_cycle = 0                     # the cycle that the library must ask for
        self.next_outputs = 0                   # that of the next outputs
        self.delivered, self.reactive, self.mode = [], False, HELD
        self.inside = None                      # function called from inside the bench
        self.errors = []
        self.use_outputs = True
        self.F = (lib.F_GROUP(self.guarded(self.inputs)), lib.F_BENCH_OUTPUTS(self.guarded(self.outputs)))

    def guarded(self, fn):
        def f(_x, *a):
            try:
                return fn(*a)
            except BaseException as e:          # as in the fake machine
                self.errors.append(repr(e))
                return 1
        return f

    def memory(self):
        return self.r.getstate(), dict(self.given), dict(self.failed), self.next_cycle

    def put_back(self, m):
        self.r.setstate(m[0])
        self.given, self.next_cycle = dict(m[1]), m[3]
        self.failed = dict.fromkeys(m[2], "the error was in the snapshot")

    def structure(self, mode):
        self.mode, self.delivered = mode, []
        b = lib.Bench(x=None, reactive=mode == REACTIVE)
        if mode != HELD:
            b.inputs = self.F[0]
        if self.use_outputs:
            b.outputs = self.F[1]
        self.next_outputs = None
        return b

    def inputs(self, k, val):
        assert k == self.next_cycle, f'asked for cycle {k}, it should have been {self.next_cycle}'
        if self.mode == REACTIVE and self.use_outputs and self.next_outputs is not None:
            assert self.next_outputs == k, f'asked for {k} before the outputs of {k - 1}'
        if self.inside:
            self.inside()
        n = sum(lib.words(w) for w in self.c.inputs.values())
        assert not any(val[:n]), 'the place does not arrive as 0'
        p, v = 0, {}
        for name, w in self.c.inputs.items():
            v[name] = self.r.choice([0, (1 << w) - 1, self.r.getrandbits(w), self.r.getrandbits(w)])
            lib.put(val, p, v[name], lib.words(w))
            p += lib.words(w)
        if k in self.err_in:
            self.err_in.discard(k)
            self.failed[k] = 'the inputs function returned an error'
            return 7
        if k in self.too_wide and any(w % 32 for w in self.c.inputs.values()):
            self.too_wide.discard(k)
            name, w = self.r.choice([(n, w) for n, w in self.c.inputs.items() if w % 32])
            p = sum(lib.words(x) for x in list(self.c.inputs.values())[:list(self.c.inputs).index(name) + 1]) - 1
            val[p] |= 1 << self.r.randint(w % 32, 31)
            self.failed[k] = f'input {name}: bits set above the width {w}'
            return 0
        self.failed.pop(k, None)
        self.given[k] = v
        self.next_cycle = k + 1
        return 0

    def outputs(self, k, val):
        if self.next_outputs is not None:
            assert k == self.next_outputs, f'outputs of {k}, they should have been of {self.next_outputs}'
        self.next_outputs = k + 1
        if self.inside:
            self.inside()
        v, p = {}, 0
        for (n, x), s in zip(self.c.outputs.items(), self.c.arrives):
            if s:
                v[n] = lib.from_words(val, lib.words(x['w']), p)
                p += lib.words(x['w'])
        self.delivered.append((k, v))
        return 5 if k in self.err_out else 0


def expected_run(ref, bench, n, mask, chunk):
    """What a run must give, cycle by cycle, without a queue and without lookahead: (code, done, stopped, word, deliveries, broken)"""
    done, word, delivered = 0, -1, []
    while done < n:
        k = ref.j
        if bench.mode != HELD and k in bench.failed:
            return EBENCH, done, int(done > 0 and word & mask != 0), word if ref.c.conditions else -1, delivered, done % chunk != 0
        word = ref.cycle((ref.held or {}) if bench.mode == HELD else bench.given[k])
        done += 1
        if bench.use_outputs:
            delivered.append((k, {n: ref.outputs[n] for (n, _x), s in zip(ref.c.outputs.items(), ref.c.arrives) if s}))
            if k in bench.err_out:
                return EBENCH, done, int(word & mask != 0), word if ref.c.conditions else -1, delivered, True
        if word & mask:
            return OK, done, 1, word, delivered, False
    return OK, done, 0, word if ref.c.conditions and done else -1, delivered, False


class Scenario:
    def __init__(self, seed, alternating, folder, warning='', images=False):
        self.r = r = random.Random(seed)
        self.c = fake.Chip(r, alternating)
        while images and not self.c.memories:
            self.c = fake.Chip(r, alternating)
        if images:
            self.c.add_images(r)
        self.name = os.path.join(folder, 'p')
        self.c.write(self.name)
        self.f = fake.FakeMachine(self.c, random.Random(seed + 1), warning)
        self.rt = lib.Rt(self.name, self.f.backend)
        self.check_opening()
        self.ref = fake.Reference(self.c)
        self.b = Bench(self.c, seed + 2)
        self.broken, self.ref.held, self.chunk, self.snaps = False, None, 65536, []
        self.tally = {}
        self.folder = folder
        try:
            self.rt.load()
        except lib.LibError:
            self.rt.close()
            raise

    def check_opening(self):
        self.f.check()
        assert self.f.calls == 1 and self.f.opened, 'the backend must receive the program, and nothing else'

    def close(self):
        for f in self.snaps:
            lib.L.fnxrt_snap_free(f[0])
        self.rt.close()

    # ------------------------------------------------------------------ comparison of everything
    def check_same(self):
        self.check_clean()
        rt, ref, c = self.rt, self.ref, self.c
        assert rt.cycle() == ref.j, f'cycle {rt.cycle()}, it should have been {ref.j}'
        for n in c.registers:
            assert (v := rt.read(lib.STATE, n)) == ref.register(n), f'register {n}: {v:#x}, it should have been {ref.register(n):#x}'
        for n in c.packs:
            assert rt.read(lib.STATE, n) == ref.register(n), f'part {n}'
        for n, x in c.memories.items():
            assert rt.read(lib.STATE, n, 0, x['profondita']) == ref.it.M[ref.id_mem[n]], f'memory {n}'
        for n in c.outputs:
            if ref.j:
                assert (v := rt.read(lib.OUTPUT, n)) == ref.outputs[n], f'output {n}: {v:#x}, it should have been {ref.outputs[n]:#x}'
            else:
                self.must_fail(ESTATE, lambda: rt.read(lib.OUTPUT, n))
        self.check_clean()

    def check_clean(self):
        self.f.check()
        assert not self.b.errors, self.b.errors[0]

    def must_fail(self, code, fn, text=''):
        before = self.f.calls
        try:
            fn()
        except lib.LibError as e:
            assert e.code == code, f'code {e}, it should have been {code}'
            assert e.text and text in e.text, f'text of the error: "{e.text}"'
        else:
            raise AssertionError(f'succeeded, it should have given {code}')
        assert self.f.calls == before, 'an error of the caller touched the machine'

    # ------------------------------------------------------------------ actions
    def value_of(self, w):
        r = self.r
        return r.choice([0, 1, (1 << w) - 1, 1 << (w - 1), r.getrandbits(w), r.getrandbits(w)])

    def deposit(self):
        r, c, items = self.r, self.c, []
        names = [n for n in c.registers if n not in c.derived_names.values()] + list(c.packs) + c.loadable
        for _ in range(r.choice([1, 1, 2, 4, 8])):
            n = r.choice(names)
            if n in c.memories:
                x = c.memories[n]
                start = r.randrange(x['profondita'])
                items.append((n, start, [self.value_of(x['w']) for _ in range(r.randint(0, x['profondita'] - start))]))
            elif n in c.registers:
                v = self.value_of(c.registers[n]['w'])
                inside = [x for x in c.packs.values() if x['registro'] == n]
                if inside:                      # the bits of a pack that belong to nobody stay at 0
                    v &= sum((1 << x['w']) - 1 << x['bit'] for x in inside)
                items.append((n, 0, [v]))
            else:
                x = c.packs[n]
                items.append((n, 0, [self.value_of(x['w'])]))
                siblings = [m for m, y in c.packs.items() if y['registro'] == x['registro'] and m != n]
                if siblings and r.random() < .6:                    # two parts of the same register in the same group
                    m = r.choice(siblings)
                    items.append((m, 0, [self.value_of(c.packs[m]['w'])]))
        self.rt.deposit(items)
        self.ref.deposit(items)

    def held_inputs(self, everything=True):
        names = list(self.c.inputs)
        new_values = dict(self.ref.held or {})
        for n in names:
            if everything or n not in new_values or self.r.random() < .5:
                new_values[n] = self.value_of(self.c.inputs[n])
                self.rt.set_input(n, new_values[n])
        self.ref.held = new_values

    def run(self, n=None, mode=None, mask=None):
        r, rt, b = self.r, self.rt, self.b
        mode = r.choice([HELD, STREAMING, STREAMING, REACTIVE]) if mode is None else mode
        n = r.choice([0, 1, 1, 2, 3, 5, 9, 20]) if n is None else n
        all_bits = (1 << len(self.c.conditions)) - 1
        mask = r.choice([0, all_bits, r.getrandbits(16) & all_bits]) if mask is None else mask
        b.use_outputs = r.random() < .8
        if r.random() < .1:
            self.chunk = r.randint(1, 6)
            rt.set(self.chunk)
        if mode == HELD and n:
            if rt.queued():
                if r.random() < .5:
                    assert rt.run(n, mask)[:2] == (ESTATE, 0), 'a run with held inputs started with groups in the queue'
                    self.check_clean()
                rt.drop()
                b.failed.clear()                # the bench starts again from the machine's cycle
                b.next_cycle = self.ref.j
            if self.ref.held is None and self.c.inputs:
                if r.random() < .5:             # all but one: not enough
                    missing = r.choice(list(self.c.inputs))
                    for m in self.c.inputs:
                        if m != missing:
                            rt.set_input(m, self.value_of(self.c.inputs[m]))
                    e = rt.run(n, mask)
                    assert e[:2] == (ESTATE, 0) and f'input {missing}: ' in lib.L.fnxrt_error(rt.r).decode(), f'without {missing} it started: {e}'
                if r.random() < .3:
                    assert rt.run(n, mask)[:2] == (ESTATE, 0), 'a run with held inputs started without inputs'
                self.held_inputs()
            elif r.random() < .5:
                self.held_inputs(False)
            b.next_cycle = max(b.next_cycle, self.ref.j)
        # without a bench, or with the outputs function only
        s = None if mode == HELD and not b.use_outputs else b.structure(mode)
        b.mode = mode
        self.f.lengths.clear()
        got = rt.run(n, mask, s)
        self.check_clean()
        if mode != HELD and got[1]:
            self.ref.held = None
        j0, started = self.ref.j, sum(self.f.lengths)
        *wanted, delivered, broken = expected_run(self.ref, b, n, mask, self.chunk)
        assert got == tuple(wanted), f'run: code, cycles, stop, word = {got}, it should have been {tuple(wanted)}: {lib.L.fnxrt_error(rt.r)}'
        if got[0]:
            k = j0 + got[1] - 1
            if got[1] and b.use_outputs and k in b.err_out:
                where = f'bench, outputs of cycle {k}: its function returned an error'
            else:
                where = f'bench, inputs of cycle {k + 1}: ' + b.failed[k + 1]
            assert where in (text := lib.L.fnxrt_error(rt.r).decode()), text
        if s is not None and b.use_outputs:
            assert b.delivered == delivered, f'outputs delivered: {b.delivered}, they should have been {delivered}'
        assert all(1 <= x <= self.chunk for x in self.f.lengths) and started <= n
        assert not (n and got[0] == OK) or started >= got[1]
        if mode == REACTIVE and not wanted[0]:  # the bench was called only for the cycles done and for those already in the queue
            assert b.next_cycle >= self.ref.j
        self.tally[('run', mode, got[0], broken)] = self.tally.get(('run', mode, got[0], broken), 0) + 1
        if mode == HELD and n:
            b.next_cycle = self.ref.j
        if wanted[0]:
            if broken:
                self.broken = True
            else:
                b.failed.pop(self.ref.j)        # the error was given: that cycle is asked for again
        elif mode != HELD:
            assert rt.queued() == b.next_cycle - self.ref.j + (b.next_cycle in b.failed), 'queued groups'
        self.ref_j0 = j0
        return got

    def snapshot(self):
        if len(self.snaps) == 4:
            lib.L.fnxrt_snap_free(self.snaps.pop(self.r.randrange(4))[0])
        f = self.rt.snapshot()
        assert lib.L.fnxrt_snap_cycle(f) == self.ref.j
        if self.r.random() < .4:
            file = os.path.join(self.folder, 'snap')
            self.rt.save(f, file)
            lib.L.fnxrt_snap_free(f)
            f = self.rt.snap_from(file)
        self.snaps.append((f, self.ref.snap(), self.b.memory(), self.rt.queued()))
        self.tally['snapshots with a queue'] = self.tally.get('snapshots with a queue', 0) + (self.rt.queued() > 0)

    def restore(self):
        if not self.snaps:
            return
        f, state, bench, queue = self.r.choice(self.snaps)
        self.rt.restore(f)
        self.ref.put_back(state)
        self.ref.held = None
        self.b.put_back(bench)
        self.broken = False
        assert self.rt.queued() == queue

    def load(self):
        self.rt.load()
        self.ref.load()
        self.ref.held = None
        self.b.next_cycle, self.broken = 0, False
        self.b.failed.clear()

    def other_image(self):
        """other first contents for a memory: from the next load on, and until then nothing can be done"""
        r, rt, c = self.r, self.rt, self.c
        n = r.choice(list(c.memories))
        x = c.memories[n]
        new = c.some_contents(r, n)[:r.choice([0, 1, x['profondita'], x['profondita']])]
        if n not in c.loadable or n not in c.images:
            return self.must_fail(EARGUMENT, lambda: rt.image(n, new), 'does not say that its image can be changed')
        self.must_fail(EARGUMENT, lambda: rt.image(n, [0] * (x['profondita'] + 1)), 'but it has')
        if x['w'] % 32:
            self.must_fail(EARGUMENT, lambda: rt.image(n, [0] * (x['profondita'] - 1) + [1 << x['w']]), 'above the width')
        for h in [-1, len(rt.info)] + [i for i, y in enumerate(rt.info) if y['type'] != lib.MEMORY]:
            assert lib.L.fnxrt_image(rt.r, h, 1, (lib.u32 * 8)()) == EARGUMENT
        assert lib.L.fnxrt_image(rt.r, rt.h[lib.STATE, n], 1, None) == EARGUMENT, 'image without values'
        self.check_same()                       # a refused image changes nothing, not even the condition
        calls = self.f.calls
        rt.image(n, new)
        assert self.f.calls == calls, 'the image is written at the load, not before'
        c.images[n] = new + [0] * (x['profondita'] - len(new))
        for fn in (rt.snapshot, lambda: rt.deposit([]), rt.drop, lambda: rt.read(lib.STATE, n)):
            self.must_fail(ESTATE, fn, 'fnxrt_load is needed first')
        assert rt.run(1)[0] == ESTATE
        self.load()
        self.tally['images'] = self.tally.get('images', 0) + 1

    def wrong_calls(self):
        """calls that must give an error and touch nothing"""
        r, rt, c = self.r, self.rt, self.c
        n = r.choice(list(c.registers))
        w = c.registers[n]['w']
        if n in c.derived_names.values():
            self.must_fail(EARGUMENT, lambda: rt.deposit([(n, 0, [0])]))
        elif w % 32:
            self.must_fail(EARGUMENT, lambda: rt.deposit([(n, 0, [1 << w])]))
        self.must_fail(EARGUMENT, lambda: rt.deposit([(n, 0, [0, 0])]))
        self.must_fail(EARGUMENT, lambda: rt.read(lib.STATE, n, 1))
        assert lib.L.fnxrt_deposit(rt.r, lib.Dep(rt.h[lib.STATE, n], 0, 1, None), 1) == EARGUMENT, 'deposit without values'
        assert rt.run(1, 0, lib.Bench(x=None, reactive=1))[0] == EARGUMENT, 'reactive without the inputs function'
        val = (lib.u32 * 4)()
        for h in [-1, len(rt.info)] + [rt.h[lib.INPUT, m] for m in c.inputs]:              # numbers that do not exist, or that belong to something else
            assert lib.L.fnxrt_read(rt.r, h, 0, 1, val) == EARGUMENT
            assert lib.L.fnxrt_deposit(rt.r, lib.Dep(h, 0, 1, val), 1) == EARGUMENT
        for h in [-1, len(rt.info), rt.h[lib.STATE, n]] + [rt.h[lib.OUTPUT, m] for m in c.outputs]:
            assert lib.L.fnxrt_set_input(rt.r, h, val) == EARGUMENT
        for m in c.outputs:
            assert lib.L.fnxrt_deposit(rt.r, lib.Dep(rt.h[lib.OUTPUT, m], 0, 1, val), 1) == EARGUMENT
        assert rt.run(1, 1 << len(c.conditions))[0] == (EARGUMENT if len(c.conditions) < 16 else OK)
        for m, x in c.memories.items():
            if m not in c.loadable:
                self.must_fail(EARGUMENT, lambda: rt.deposit([(m, 0, [0])]), 'does not say that its contents can be changed')
            self.must_fail(EARGUMENT, lambda: rt.read(lib.STATE, m, 1, x['profondita']))
            self.must_fail(EARGUMENT, lambda: rt.deposit([(m, x['profondita'], [0])]))
            if x['w'] % 32:
                self.must_fail(EARGUMENT, lambda: rt.deposit([(m, 0, [0] * (x['profondita'] - 1) + [1 << x['w']])]))
        for m, x in c.inputs.items():
            if x % 32:
                self.must_fail(EARGUMENT, lambda: rt.set_input(m, 1 << x))
        self.check_clean()

    def step(self):
        if self.broken:                         # only a load or a restore
            n = self.r.choice(list(self.c.registers))
            self.must_fail(ESTATE, self.rt.snapshot, 'after a bench error fnxrt_load or fnxrt_restore is needed')
            for fn in (lambda: self.rt.read(lib.STATE, n), lambda: self.rt.deposit([]), self.rt.snapshot, self.rt.drop):
                self.must_fail(ESTATE, fn)
            assert self.rt.run(1)[0] == ESTATE and self.rt.queued() == 0
            for m, w in self.c.inputs.items():
                self.must_fail(ESTATE, lambda: self.rt.set_input(m, 0))
            if self.snaps:                      # these on the other hand work in every condition
                file = os.path.join(self.folder, 'broken')
                self.rt.save(self.snaps[0][0], file)
                lib.L.fnxrt_snap_free(self.rt.snap_from(file))
            self.r.choice([self.load, self.restore] if self.snaps else [self.load])()
        elif self.c.images and self.r.random() < .1:
            self.other_image()
        else:
            weights = [10, 5, 12 if self.rt.queued() else 2, 3, .5, 1, 1]
            self.r.choices([self.run, self.deposit, self.snapshot, self.restore, self.load, self.wrong_calls, self.held_inputs_if_any],
                           weights)[0]()
        if not self.broken:
            self.check_same()

    def held_inputs_if_any(self):
        if self.c.inputs:
            self.held_inputs()

    def bench_errors(self):
        """sows bench errors in the next cycles"""
        r, b, j = self.r, self.b, self.ref.j
        for group in (b.err_in, b.too_wide, b.err_out):
            group.clear()
            if r.random() < .5:
                group.update(j + r.randint(0, 25) for _ in range(r.randint(1, 3)))


def sequence(seed, steps, errors=False, images=False):
    with tempfile.TemporaryDirectory() as t:
        p = Scenario(seed, seed % 2 == 1, t, 'a warning\nanother one' if seed % 3 == 0 else '', images)
        try:
            assert lib.L.fnxrt_warnings(p.rt.r) == (b'a warning\nanother one' if seed % 3 == 0 else b'')
            p.check_same()
            for i in range(steps):
                if errors and i % 4 == 0:
                    p.bench_errors()
                p.step()
            return p.tally, len(p.c.derived_names)
        except BaseException as e:
            raise AssertionError(f'seed {seed}, step {locals().get("i")}: {e}') from e
        finally:
            p.close()
