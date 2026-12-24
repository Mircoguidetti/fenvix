"""Writes corrupted copies of a recording as patch files (+PATCH of tb/replay.cpp): the same wrong chip for every bench.
Usage: python3 -I corrupt.py RECORDING CORES OUT_DIR RANDOM_COUNT [SEED]
Directed ones, for each check of the protocol of uvm-reference-bench (numbers of rtl/pk_tile.sv, rtl/pk_slave.sv): a field changed in a
real message, a message added where the channel is idle, or a message taken away. Then RANDOM_COUNT random ones: 1-3 fields of messages
in flight, one bit each or a whole new value. OUT_DIR/list.txt: name, plusargs, what the patch is meant to trigger."""
import os
import random
import struct
import sys

A = [('valid', 1), ('ready', 1), ('opcode', 3), ('param', 3), ('size', 4), ('source', 2), ('address', 32), ('mask', 8), ('data', 64), ('corrupt', 1)]
B = [('valid', 1), ('ready', 1), ('opcode', 3), ('param', 2), ('size', 4), ('source', 2), ('address', 32), ('mask', 8), ('data', 64), ('corrupt', 1)]
C = [('valid', 1), ('ready', 1), ('opcode', 3), ('param', 3), ('size', 4), ('source', 2), ('address', 32), ('data', 64), ('corrupt', 1)]
D = [('valid', 1), ('ready', 1), ('opcode', 3), ('param', 2), ('size', 4), ('source', 2), ('sink', 3), ('denied', 1), ('data', 64), ('corrupt', 1)]
E = [('valid', 1), ('ready', 1), ('sink', 3)]
TILE = {}
bit = 435
for ch, fields in zip('abcde', (A, B, C, D, E)):
    for name, w in fields:
        bit -= w
        TILE[ch, name] = (bit, w)
assert bit == 0
BUS, bit = {}, 0
for name, w in [('valid', 1), ('opcode', 3), ('param', 3), ('size', 3), ('source', 4), ('address', 32), ('mask', 8), ('data', 64), ('corrupt', 1), ('dready', 1)]:
    BUS[name] = (bit, w)
    bit += w
assert bit == 120
IN = {'reset': (0, 1), 'a_ready0': (1, 1), 'd_valid0': (2, 1), 'd_opcode0': (3, 3), 'd_size0': (6, 3), 'd_source0': (9, 4),
      'a_ready1': (13, 1), 'd_valid1': (14, 1), 'd_opcode1': (15, 3), 'd_size1': (18, 3), 'd_source1': (21, 4)}


class Recording:
    def __init__(self, path, cores):
        self.data = open(path, 'rb').read()
        magic, self.o, self.i, _ = struct.unpack('<4I', self.data[:16])
        assert magic == 0x504B5231 and self.o == (240 + 435 * cores + 31) // 32
        self.cores, self.row = cores, 4 * (self.o + self.i)
        self.n = (len(self.data) - 16) // self.row

    def out(self, k):
        p = 16 + k * self.row
        return int.from_bytes(self.data[p:p + 4 * self.o], 'little')

    def inp(self, k):
        p = 16 + k * self.row + 4 * self.o
        return int.from_bytes(self.data[p:p + 4 * self.i], 'little')


def get(v, f):
    return v >> f[0] & (1 << f[1]) - 1


def beats(size):
    return 1 if size <= 3 else 1 << size - 3


def scan(r):
    """Every accepted beat: (cycle, place, channel, beat number, fields). place: core number, or 'mem', 'mmio'."""
    out = []
    pos = {}
    for k in range(r.n):
        v = r.out(k)
        i = r.inp(k)
        if get(i, IN['reset']):
            continue
        for t in range(r.cores):
            w = v >> 240 + 435 * t & (1 << 435) - 1
            for ch, fields in zip('abcde', (A, B, C, D, E)):
                if not (get(w, TILE[ch, 'valid']) and get(w, TILE[ch, 'ready'])):
                    continue
                m = {n: get(w, TILE[ch, n]) for n, _ in fields}
                b = pos.get((t, ch), 0)
                many = {'a': m.get('opcode', 9) < 4, 'c': m.get('opcode') in (5, 7), 'd': m.get('opcode') in (1, 5)}.get(ch, False)
                last = b + 1 >= (beats(m['size']) if many else 1)
                pos[t, ch] = 0 if last else b + 1
                out.append((k, t, ch, b, m))
        for x, name in enumerate(('mem', 'mmio')):
            w = v >> 120 * x
            if get(w, BUS['valid']) and get(i, IN[f'a_ready{x}']):
                m = {n: get(w, f) for n, f in BUS.items()}
                b = pos.get(name, 0)
                pos[name] = 0 if b + 1 >= (beats(m['size']) if m['opcode'] < 2 else 1) else b + 1
                out.append((k, name, 'a', b, m))
            if get(i, IN[f'd_valid{x}']) and get(w, BUS['dready']):
                out.append((k, name, 'd', 0, {'opcode': get(i, IN[f'd_opcode{x}']), 'source': get(i, IN[f'd_source{x}'])}))
    return out


def main(path, cores, outdir, randoms, seed=1):
    r = Recording(path, cores)
    ev = scan(r)
    rnd = random.Random(seed)
    os.makedirs(outdir, exist_ok=True)
    names = open(f'{outdir}/list.txt', 'w')
    lo, hi = r.n // 4, r.n * 3 // 4

    def line(k, place, ch, field, value):
        f = (120 * (place == 'mmio') + BUS[field][0], BUS[field][1]) if isinstance(place, str) else (240 + 435 * place + TILE[ch, field][0], TILE[ch, field][1])
        return f'{k} {f[0]} {f[1]} {value & (1 << f[1]) - 1:x}'

    def write(name, lines, plus='', why=''):
        with open(f'{outdir}/{name}.patch', 'w') as f:
            f.write('\n'.join(lines) + '\n')
        names.write(f'{name}|{plus}|{why}\n')

    inside = set()                            # cycles between two beats of one message
    for t in range(cores):
        for ch in 'acd':
            last = 0
            for k, p, c, b, _ in ev:
                if p == t and c == ch:
                    if b:
                        inside.update((x, t, ch) for x in range(last, k))
                    last = k

    def busy(k, t, ch):
        return (k, t, ch) in inside or get(r.out(k) >> 240 + 435 * t, TILE[ch, 'valid']) or not get(r.inp(k), (0, 1)) == 0

    def inject(k, t, ch, **m):
        full = {n: 0 for n, _ in dict(a=A, b=B, c=C, d=D, e=E)[ch]}
        full.update(valid=1, ready=1, **m)
        return [line(k, t, ch, n, v) for n, v in full.items()]

    def pick(place, ch, test, start=lo, end=hi):
        """A beat like this, the first after a random cycle, else the first of the whole run."""
        s = rnd.randrange(start, end)
        c = [e for e in ev if e[2] == ch and (e[1] == place if isinstance(place, str) else not isinstance(e[1], str)) and test(e[3], e[4])]
        if not c:
            return None
        return next((e for e in c if e[0] >= s), c[0])

    def change(name, place, ch, test, why, plus='', **new):
        e = pick(place, ch, test)
        if e is None:
            names.write(f'{name}||NO MESSAGE IN THE RECORDING: {why}\n')
            return
        write(name, [line(e[0], e[1], ch, f, v(e[4]) if callable(v) else v) for f, v in new.items()], plus, why)

    def free(t, ch, k, n=1):
        while any(busy(k + i, t, ch) for i in range(n)):
            k += 1
        return k

    first = lambda b, m: b == 0
    acq = lambda b, m: m['opcode'] in (6, 7)
    # ---- channel B
    change('t00', 0, 'b', first, 'B: opcode', opcode=3)
    change('t01', 0, 'b', first, 'B: param', param=3)
    change('t02a', 0, 'b', first, 'B: address', address=lambda m: m['address'] | 8)
    change('t02s', 0, 'b', first, 'B: size', size=5)
    k, t, _, _, m = pick(0, 'b', first)
    write('t03', inject(free(t, 'b', k + 1), t, 'b', opcode=6, param=m['param'], size=6, address=m['address']), why='B: second Probe')
    # ---- channel A
    change('t04a', 0, 'a', first, 'A: address', address=lambda m: m['address'] | 1 if m['size'] else m['address'])
    change('t04s', 0, 'a', first, 'A: size', size=7)
    k, t, _, _, m = pick(0, 'a', acq)
    write('t05', inject(free(t, 'a', k + 1), t, 'a', opcode=4, size=3, source=m['source'], address=0x80000000, mask=255), why='A: source used again')
    change('t06', 0, 'a', acq, 'A: Acquire param', param=5)
    change('t07', 0, 'a', acq, 'A: Acquire size', size=5)
    k = free(t, 'a', k + 3000, 2)
    write('t08', inject(k, t, 'a', opcode=0, size=4, source=3, address=0x80000100, mask=255)
          + inject(k + 1, t, 'a', opcode=0, size=4, source=3, address=0x80000140, mask=255), why='A: control changed')
    change('t09', 0, 'a', first, 'A: corrupt', corrupt=1)
    # ---- channel C
    change('t10', 0, 'c', first, 'C: opcode', opcode=2)
    change('t11', 0, 'c', first, 'C: param', param=6)
    change('t12a', 0, 'c', first, 'C: address', address=lambda m: m['address'] | 4)
    change('t12s', 0, 'c', first, 'C: size', size=4)
    k, t, _, _, m = pick(0, 'c', first)
    write('t13', inject(free(t, 'c', k + 20), t, 'c', opcode=4, param=5, size=6, address=0x8001ff40), why='C: ProbeAck without a Probe')
    e = pick(0, 'c', lambda b, m: b == 0 and m['opcode'] in (6, 7))
    if e:
        k, t, _, _, m = e
        write('t14', inject(free(t, 'c', k + 1), t, 'c', opcode=6, param=5, size=6, source=m['source'], address=0x8001ff40), why='C: source used again')
    change('t15', 0, 'c', lambda b, m: b == 3, 'C: control changed', param=lambda m: m['param'] ^ 1)
    change('t16', 0, 'c', lambda b, m: b == 5, 'C: corrupt', corrupt=1)
    change('t17', 0, 'c', lambda b, m: b == 0 and m['opcode'] == 4, 'C: core keeps more', param=3)
    # ---- channel D
    k = free(0, 'd', lo + 777)
    write('t18', inject(k, 0, 'd', opcode=6, size=6, source=3), why='D: ReleaseAck without a Release')
    change('t19', 0, 'd', lambda b, m: m['opcode'] == 6, 'D: ReleaseAck size', size=5)
    write('t20', inject(k, 0, 'd', opcode=1, size=3, source=3), why='D: without a request')
    change('t21', 0, 'd', lambda b, m: b == 0 and m['opcode'] == 1, 'D: another size', size=2)
    change('t22', 0, 'd', lambda b, m: m['opcode'] == 0, 'D: a write needs AccessAck', opcode=2)
    k = free(t, 'a', lo + 5000)
    k2 = free(t, 'd', k + 9)
    write('t23', inject(k, t, 'a', opcode=4, size=3, source=3, address=0x80000000, mask=255) + inject(k2, t, 'd', opcode=0, size=3, source=3), why='D: a read needs AccessAckData')
    write('t24', inject(k, t, 'a', opcode=5, size=6, source=3, address=0x80000000, mask=255) + inject(k2, t, 'd', opcode=0, size=6, source=3), why='D: a hint needs HintAck')
    write('t24ok', inject(k, t, 'a', opcode=5, size=6, source=3, address=0x80000000, mask=255) + inject(k2, t, 'd', opcode=2, size=6, source=3), why='hint answered well: no error')
    change('t25', 0, 'd', lambda b, m: b == 0 and m['opcode'] in (4, 5), 'D: an Acquire needs Grant', opcode=1)
    change('t26', 0, 'd', lambda b, m: b == 0 and m['opcode'] in (4, 5), 'D: Grant param', param=2)
    change('t27', 0, 'd', lambda b, m: b == 0 and m['opcode'] in (4, 5) and m['param'] == 0, 'D: write permission', param=1)
    change('t28', 0, 'd', lambda b, m: b == 0 and m['opcode'] == 5, 'D: Grant without data', opcode=4)
    e = pick(0, 'e', first)
    k, t, _, _, m = e
    write('t29', [line(k, t, 'e', 'valid', 0)], why='GrantAck taken away: D sink used again, or open at the end')
    change('t30', 0, 'd', first, 'D: denied', denied=1)
    change('t31', 0, 'd', lambda b, m: b == 2, 'D: control changed', source=lambda m: m['source'] ^ 1)
    change('t32', 0, 'd', lambda b, m: b == 4, 'D: corrupt', corrupt=1)
    write('t33', inject(free(t, 'e', k + 40), t, 'e', sink=7), why='E: without a Grant')
    # the Grant of an Acquire that asked for more than reading, and an answer whose sink is not used again for the longest time
    asked = {}
    for k, t, ch, b, m in ev:
        if isinstance(t, str):
            continue
        if ch == 'a' and b == 0:
            asked[t, m['source']] = m
        if ch == 'd' and b == 0 and m['opcode'] in (4, 5) and m['param'] == 0 and k >= lo and asked.get((t, m['source']), {}).get('param'):
            write('t27w', [line(k + i, t, 'd', 'param', 1) for i in range(beats(m['size']) if m['opcode'] == 5 else 1)], why='D: write permission asked, not given')
            break
    else:
        names.write('t27w||NO MESSAGE IN THE RECORDING: D: write permission asked, not given\n')
    gaps, last_e = [], {}
    for k, t, ch, b, m in ev:
        if isinstance(t, str) or k < lo:
            continue
        if ch == 'd' and b == 0 and m['opcode'] in (4, 5) and (t, m['sink']) in last_e:
            gaps.append((k - last_e[t, m['sink']], last_e[t, m['sink']], t))
            del last_e[t, m['sink']]
        if ch == 'e':
            last_e[t, m['sink']] = k
    gaps.sort(reverse=True)
    for i, (gap, k, t) in enumerate(gaps[:3]):
        write(f't38_long{i}', [line(k, t, 'e', 'valid', 0)], f'+MAX_OPEN={max(1, min(gap - 600, 9000))}', f'GrantAck taken away, sink free for {gap} cycles: age of D')
    # ---- traffic windows and ages; messages taken away
    for w in (700, 5000, 20000):
        write(f't34_{w}', [line(1, 0, 'a', 'corrupt', 0)], f'+WINDOW={w}', 'traffic windows')

    def burst(place, ch, k, m):               # the cycles of the message that starts at k
        n = beats(m['size']) if m['opcode'] in ((5, 7) if ch == 'c' else (1, 5)) else 1
        return [e[0] for e in ev if e[0] >= k and e[1] == place and e[2] == ch][:n]
    drops = {'t35': ('d', lambda b, m: b == 0 and m['opcode'] in (4, 5), 'A'), 't36': ('c', lambda b, m: b == 0 and m['opcode'] in (4, 5), 'B'),
             't37': ('d', lambda b, m: m['opcode'] == 6, 'C'), 't38': ('e', first, 'D')}
    for name, (ch, test, what) in drops.items():
        for tag, start, end, plus in (('age', lo, hi, '+MAX_OPEN=9000'), ('end', r.n - 3000, r.n - 800, '')):
            e = pick(0, ch, test, start, end)
            if e is None:
                names.write(f'{name}_{tag}||NO MESSAGE IN THE RECORDING: age of {what}\n')
                continue
            k, t, _, _, m = e
            ks = burst(t, ch, k, m) if ch != 'e' else [k]
            write(f'{name}_{tag}', [line(x, t, ch, 'valid', 0) for x in ks], plus, f'request on {what} never closed')
    # two Probes too old together: the lowest address is named
    for tag, a in (('up', (0x80004000, 0x80002000)), ('down', (0x80002000, 0x80004000))):
        k = lo + 1000
        ls = []
        for x in a:
            k = free(1, 'b', k + 3)
            ls += inject(k, 1, 'b', opcode=6, param=2, size=6, address=x)
        write(f't36_two_{tag}', ls, '+MAX_OPEN=9000', 'two old Probes')
    # ---- the buses
    for bus in ('mem', 'mmio'):
        start = lambda b, m: b == 0
        change(f'{bus}0', bus, 'a', start, 'opcode', opcode=5)
        change(f'{bus}1', bus, 'a', start, 'size', size=7)
        change(f'{bus}2', bus, 'a', start, 'address', address=lambda m: m['address'] | 1 if m['size'] else m['address'])
        change(f'{bus}5', bus, 'a', start, 'corrupt', corrupt=1)
        change(f'{bus}6', bus, 'a', start, 'mask', mask=lambda m: m['mask'] ^ 0x10)
        if bus == 'mem':
            change('mem4', bus, 'a', lambda b, m: b == 2, 'control changed', address=lambda m: m['address'] ^ 0x40)
        else:                                 # no burst on this bus: a write of 8 words added, with another address half way
            k = next(e[0] for e in ev if e[1] == bus) - 900
            write('mmio4', [line(k + i, bus, 'a', f, v) for i in range(12) for f, v in dict(valid=1, opcode=0, size=6, source=0, address=0x60000100 + 64 * (i > 3), mask=255).items()], '', 'control changed')
        a = [e for e in ev if e[1] == bus and e[2] == 'a']
        d = [e for e in ev if e[1] == bus and e[2] == 'd']
        # a second request with the source of an open one: the next request while the first waits
        done = False
        for i, (k, _, _, b, m) in enumerate(a):
            if bus == 'mem' and k < lo or b != 0 or m['opcode'] != 4:
                continue
            z = next((x[0] for x in d if x[0] > k and x[4]['source'] == m['source']), r.n)
            n = next((x for x in a[i + 1:] if x[3] == 0 and x[0] < z), None)
            if n and n[4]['source'] != m['source']:
                write(f'{bus}3', [line(n[0], bus, 'a', 'source', m['source'])], '', 'source used again')
                done = True
                break
        if not done:                          # one request at a time on this bus: the same request twice in a row
            k, _, _, b, m = pick(bus, 'a', start)
            write(f'{bus}3', [line(k + i, bus, 'a', f, v) for i in range(1, 5) for f, v in m.items() if f != 'dready'], '', 'source used again')
        k, _, _, b, m = pick(bus, 'a', start)
        write(f'{bus}10', [line(x, bus, 'a', 'dready', 0) for x in range(k, r.n)], '+MAX_OPEN=9000', 'answers never taken: ages, windows, open at the end')
        write(f'{bus}11', [line(k, bus, 'a', 'param', m['param'])], '+MAX_OPEN=' + ('5' if bus == 'mem' else '1'), 'ages with a very short limit')
        write(f'{bus}valid', [line(k, bus, 'a', 'valid', 0)], '', 'request lost')
    # ---- requests not aligned: the memory still answers word by word, also across blocks and at its end
    mem_a = [e for e in ev if e[1] == 'mem' and e[2] == 'a']
    lines = {}                                # the last data written to each block
    for k, _, _, b, m in mem_a:
        if m['opcode'] < 2:
            lines.setdefault(m['address'] & ~63, []).append((k, m['data']))
    full = lambda b, m: b == 0 and m['opcode'] == 4 and m['size'] == 6
    gets = [e for e in mem_a if full(e[3], e[4])]
    good = [e for e in gets if any(k < e[0] and d for k, d in lines.get(e[4]['address'], []))] or gets
    for i, off in enumerate((8, 24, 56)):
        e = good[len(good) * (i + 1) // 4]
        write(f'get_off{off}', [line(e[0], 'mem', 'a', 'address', e[4]['address'] | off)], '', 'read not aligned')
    e = good[len(good) // 3]
    write('get_end', [line(e[0], 'mem', 'a', 'address', 0x8001FFC8)], '', 'read past the end of the memory')
    write('get_before', [line(e[0], 'mem', 'a', 'address', 0x7FFFFFC8)], '', 'read that enters the memory')
    puts = [i for i, e in enumerate(mem_a) if e[3] == 0 and e[4]['opcode'] == 0 and e[4]['size'] == 6]
    for name, i, f in (('put_off8', puts[len(puts) // 3], lambda a: a | 8), ('put_off40', puts[len(puts) // 2], lambda a: a | 40), ('put_end', puts[-1], lambda a: 0x8001FFD0)):
        write(name, [line(x[0], 'mem', 'a', 'address', f(x[4]['address'])) for x in mem_a[i:i + 8]], '', 'write not aligned')
    # ---- a result in the cycle in which a window of silence ends: the memory looks before the scoreboard, a core after it
    mmio_a = [e for e in ev if e[1] == 'mmio' and e[2] == 'a']
    mmio_d = [e for e in ev if e[1] == 'mmio' and e[2] == 'd']
    if mmio_a:
        done = mmio_d[0][0]
        core = (mmio_a[0][4]['address'] - 0x60000000) // 8 - 1
        for who in ('mem', core) if 0 <= core < cores else ('mem',):
            mine = [e for e in ev if e[1] == who and e[2] == 'a']
            drop = [line(e[0], who, 'a', 'valid', 0) for e in mine[1:] if e[0] <= done + 2]
            for j in (-1, 0, 1):
                tag = 'mem' if who == 'mem' else 'core'
                write(f'window_{tag}{j:+d}', drop, f'+WINDOW={done - mine[0][0] + j}', 'silence that ends with the first result')
    # ---- answers without a request, in each cycle near the end of a window, and near the check of the ages
    pairs = []
    mem_d = [e for e in ev if e[1] == 'mem' and e[2] == 'd']
    ends, starts = {}, [e for e in mem_a if e[3] == 0]
    for e in mem_d:
        ends.setdefault(e[4]['source'], []).append(e[0])
    for x, y in zip(starts, starts[1:]):
        if x[0] > lo and y[0] < next((k for k in ends[x[4]['source']] if k > x[0]), 0) and x[4]['source'] != y[4]['source'] and y[4]['opcode'] == 4:
            pairs.append((y[0], x[4]['source']))
    if pairs:
        k, src = pairs[0]
        for j in range(2, 42):
            write(f'lost_window{j:02d}', [line(k, 'mem', 'a', 'source', src)], f'+WINDOW={k - starts[0][0] + j}', 'answer without a request when a window ends')
        for n, (k, src) in enumerate([x for x in pairs if (x[0] + 1) % 256 > 215][:12]):
            write(f'lost_age{n:02d}', [line(k, 'mem', 'a', 'source', src)], '+MAX_OPEN=1', 'answer without a request near the check of the ages')
    # ---- random ones
    fields = {ch: [n for n, _ in f if n != 'data'] for ch, f in zip('abcde', (A, B, C, D, E))}
    fields['bus'] = ['valid', 'opcode', 'param', 'size', 'source', 'address', 'mask', 'corrupt', 'dready']
    groups = {}
    for e in ev:
        if not (isinstance(e[1], str) and e[2] == 'd'):
            groups.setdefault((isinstance(e[1], str), e[2]), []).append(e)
    for n in range(randoms):
        ls = []
        for _ in range(rnd.choice((1, 1, 2, 3))):
            g = rnd.choice(sorted(groups))
            k, place, ch, b, m = rnd.choice(groups[g])
            f = rnd.choice(fields['bus' if g[0] else ch])
            w = (BUS[f] if g[0] else TILE[ch, f])[1]
            old = m[f]
            new = old ^ 1 << rnd.randrange(w) if rnd.random() < .6 else rnd.randrange(1 << w)
            ls.append(line(k, place, ch, f, new))
        write(f'r{n:03d}', ls, rnd.choice(('', '', '+MAX_OPEN=9000', '+WINDOW=9000')), 'random')
    names.close()


main(sys.argv[1], int(sys.argv[2]), sys.argv[3], int(sys.argv[4]), int(sys.argv[5]) if len(sys.argv) > 5 else 1)
