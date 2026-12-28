#!/usr/bin/env python3
"""Every bit of every register of the real circuit held at 0, one at a time: do the replays see it? The answer is written by the machine in not_seen.txt, and is what the replays do not test.
A counter or an address with fewer bits than it should have is a register with a bit at 0. The registers are found in the text of the
circuit: each `x <= value;` becomes `x <= value & mask;`, and the mask, all ones, is chosen when the simulation starts. A memory is a register with many places: the bit is held in all of them.
An entry of the list is a way of writing a register: `x[]` is a register written one place, or one bit, at a time, and it too is held in all its places at once.
A bit is seen if replay_many stops with at least one program and one FPGA in the place of the real one, as in circuit_faults.py. Not said here: a bit held at 1, two bits together, one alone of many copies (cores, lanes, places of a table: the fault is in all of them), a comparison that ignores
some bits, a wire or an input that no register holds, and the few registers that are not held (they are in the list).
Usage: stuck.py [--part 0/1] [--processes 4] [--programs 24] [words of a name ...]        prints `N| name: bits` for those not seen; not 0 if not_seen.txt says something else.
                                        The list is made with 12 parts: the groups held together, and so a few bits, depend on it. The one of 27/12/2026 has 0/12 done as 0/24 and 12/24
       stuck.py --check                 two minutes: cuts whose answer is known, and that --merge takes only whole lists
       stuck.py --merge file ... [--write]       the printed lines of all the parts, against not_seen.txt (or written there). 0 if they are the same"""
import argparse
import collections
import concurrent.futures
import math
import os
import re
import subprocess
import sys
import tempfile
import time

HERE = os.path.dirname(os.path.abspath(__file__))
LIST = os.path.join(HERE, 'not_seen.txt')
sys.path.insert(0, HERE)
LEFT = r'(?:\{[^{};]*\}|[A-Za-z_][\w.]*(?:\s*\[(?:[^\[\]]|\[(?:[^\[\]]|\[[^\[\]]*\])*\])*\])*(?:\.\w+)*)'
OTHERS = ('bench_top.sv', 'cores_top.sv')                        # ours, to hold the circuit in the simulation
# whole arrays, which have no bits to mask: ca and cd are held where they are first written. The others that are not held are in the list as such
WHOLE = ('x_testa', 'testa[d-1]', 'ca[d-1]', 'cd[d-1]')
SKID = 'exchange_skid.sv'                                         # one text for five channels that are not alike: each one gets its own
PACKAGE = """package f2x_stuck;
  import "DPI-C" function int f2x_tell(input int id, input int width, input bit [1023:0] value);
  logic [1023:0] held [1024] /*verilator public_flat_rw*/;    // for each register, the bits held at 0
  logic          tell /*verilator public_flat_rw*/;           // every register that is written says how wide it is, and which bits it is given
endpackage
"""


def blanked(text):
    """the text without comments, the same length"""
    return re.sub(r'//[^\n]*|/\*.*?\*/|"[^"\n]*"', lambda m: re.sub(r'[^\n]', ' ', m[0]), text, flags=re.S)


def assignments(text):
    """[(start and end of the left side, start and end of the value, name)]: the statements `x <= value;`. Any other `<=` must be a comparison: in brackets, or on the right of a `=`"""
    plain, out, at = blanked(text), [], 0
    for m in re.finditer('<=', plain):
        if m.start() < at:                                                         # in the value of the one before
            continue
        start = max(plain.rfind(x, 0, m.start()) for x in ';') + 1
        left = re.search(r'(?<![\w.\])}\'])(' + LEFT + r')\s*$', plain[start:m.start()])
        depth = plain.count('(', 0, m.start()) - plain.count(')', 0, m.start())
        before = plain[:start + left.start(1)].rstrip() if left else ''
        if not depth and re.search(r'(?:[;):]|\bbegin|\belse|\bend|\bendcase)$', before) and not re.search(r'(?<![<>=!])=(?!=)[^()]*$', plain[start:start + left.start(1)]):
            end = plain.index(';', m.end())
            name = re.sub(r'\s+', '', left[1])
            if name[0] != '{':
                # `x[]`: one place of a table, or one bit of x, written by its number. A half with fixed limits is another register
                name = re.sub(r'\[(?:[^\[\]]|\[(?:[^\[\]]|\[[^\[\]]*\])*\])*\]', lambda m: m[0] if re.fullmatch(r'\[\d+:\d+\]', m[0]) else '[]', name)
                # two blocks of a file can each have a register of this name: `x (2)` is the second one
                word = re.match(r'\w+', name)[0]
                nth = len(re.findall(r'\b(?:logic|reg)\b[^;()=]*\b' + word + r'\b', plain[:start + left.start(1)]))
                name += f' ({nth})' if nth > 1 else ''
            out.append((start + left.start(1), start + left.end(1), m.end(), end, name))
            at = end
        elif not depth and not re.search(r'(?<![<>=!])=(?!=)', plain[start:m.start()]):
            raise SystemExit(f'neither an assignment nor a comparison: {plain[start:m.end() + 40].strip()}')
    return out


def instrumented(sources):
    """({basename: new text}, {'file name': id}, ['file name' of the registers that are not held])"""
    ids, new, free = {}, {}, set()
    zero = re.compile(r"(?:\w+)?'(?:[bdh])?0+|0")

    def one(text, label):
        found = assignments(text)
        word = lambda name: re.sub(r'\[.*?\]', '', name)                           # noqa: E731
        moves = {word(name) for *_, c, d, name in found if not zero.fullmatch(text[c:d].strip())}
        for a, b, c, d, name in reversed(found):
            left, value = text[a:b], text[c:d].strip()
            if zero.fullmatch(value) and word(name) in moves:                      # cleared here, and given its values elsewhere: there is nothing to hold at 0, and as an entry of its own it would never be seen
                continue
            if value.startswith("'{") or value in WHOLE:
                if value not in WHOLE[2:]:
                    free.add(f'{label}{left}')
                continue
            i = ids.setdefault(f'{label}{name}', len(ids) + 1)
            text = text[:c] + f" (({value}) & ~(f2x_stuck::tell ? $bits({left})'(f2x_stuck::f2x_tell({i}, $bits({left}), 1024'({value}))) : f2x_stuck::held[{i}][$bits({left})-1:0]))" + text[d:]
        return text
    texts = {os.path.basename(p): open(p, encoding='utf-8').read() for p in sources if p.endswith(('.sv', '.v')) and os.path.basename(p) not in OTHERS}
    for base, text in texts.items():
        if base != SKID:
            new[base] = one(text, base + ' ')
    use = re.compile(r'\bexchange_skid(\s*#\([^;]*?\)\)\s*)(\w+)(?=\s*\()')
    channels = [m[2] for m in use.finditer(blanked(new['exchange_shell.sv']))]
    if len(channels) != 5 or texts[SKID].count('module exchange_skid ') != 1:
        raise SystemExit(f'exchange_skid is not used as expected: {channels}')
    new['exchange_shell.sv'] = use.sub(r'exchange_skid_\2\1\2', new['exchange_shell.sv'])
    new[SKID] = '\n'.join(one(texts[SKID].replace('module exchange_skid ', f'module exchange_skid_{x} '), f'{SKID} {x}.') for x in channels)
    if len(ids) >= 1024:
        raise SystemExit('more registers than places in f2x_stuck')
    return new, ids, sorted(free)


ROUNDS = 1, 6                              # first one round, for most bits; then, for those not seen, 6: fewer than circuit_faults.py, and only the first and the last FPGA in the place of the real one. What is seen only with more is in the list, though it could stay out


def worker(i):
    """program i. A line `n rounds register.bit ...` for each question (n: which FPGA is the real one; the bits are held together), a line `seen` or `not seen` for each answer. `n rounds right`: nothing held; it says how wide the
    registers that are written are, and which bits are ever given a 1"""
    import circuit_faults as cf
    import record_replay as rr
    kind, seed, n = cf.PROGRAMS[i]
    with tempfile.TemporaryDirectory() as d:
        rec = rr.Recorded(d, kind, seed, n, cf.VCYCLES)
        v = rr.library(rec.conf, rec.m.p.W, rec.car.lim, 'held')
        reals = [rec.busy[0], *rec.busy[1:][-1:]]

        def stopped(real, rounds):
            rounds = min(rounds, cf.ROUNDS.get(kind, rounds))
            p = rr.Replay(rec, real, 100 * seed + 2 * real, every=1, broken='held', turn_on=False)       # an error here is ours, not of the circuit: it ends the tool
            p.how('no referee', 0, 0, 1)
            try:
                p.start()
                return p.many(rounds, 65527)[0] < rounds
            except rr.Difference:
                return True
        print('reals', len(reals), flush=True)
        for line in sys.stdin:
            real, rounds, *bits = line.split()
            real, rounds = reals[int(real)], int(rounds)
            v.r_hold(-1, 0)                                                      # none
            if bits != ['right']:
                for x in bits:
                    v.r_hold(*map(int, x.split('.')))
                print('seen' if stopped(real, rounds) else 'not seen', flush=True)
                continue
            v.r_tell(1)
            if stopped(real, rounds):
                raise SystemExit(f'the right circuit is stopped: {kind} {seed} {n}, real {real}')
            for k in range(1024):
                if v.r_wide(k) < 0:
                    raise SystemExit(f'register {k} has two widths: two different registers have the same name')
                if v.r_wide(k):
                    print('wide', k, v.r_wide(k), *(b for b in range(v.r_wide(k)) if v.r_one(k, b)), flush=True)


def run(i, lines):
    r = subprocess.run([sys.executable, os.path.abspath(__file__), '--worker', str(i)], input=''.join(x + '\n' for x in lines), capture_output=True, text=True, env=dict(os.environ, F2X_SILENT='1'))
    if r.returncode > 0:
        raise SystemExit(f'program {i}: {(r.stdout[-300:] + r.stderr)[-2500:]}')
    return r.returncode, r.stdout.splitlines()


def ask(i, real, rounds, groups):
    """[seen] for groups of bits held together. A circuit that ends the simulation itself takes its worker with it: that is not an answer of the replay, and the groups after it go to a new worker"""
    out = []
    while len(out) < len(groups):
        _code, lines = run(i, [f'{real} {rounds} ' + ' '.join(f'{r}.{b}' for r, b in g) for g in groups[len(out):]])
        out += [x == 'seen' for x in lines if x in ('seen', 'not seen')]
        if len(out) < len(groups):
            out.append(None)
    return out


def search(pool, processes, i, real, rounds, bits, size):
    """the bits that program i sees. Groups of `size` bits are held together; one that is seen is cut in two, down to one bit. If a group is not seen none of its bits is taken as seen: two bits could
    hide each other, and then the list is longer than it could be"""
    seen, groups = set(), [bits[k:k + size] for k in range(0, len(bits), size)]
    while groups:
        n = max(1, min(25, -(-len(groups) // processes)))
        answers = [x for part in pool.map(lambda g: ask(i, real, rounds, g), [groups[k:k + n] for k in range(0, len(groups), n)]) for x in part]
        again = []
        for g, x in zip(groups, answers):
            if len(g) == 1:
                seen |= set(g) if x else set()
            elif x is not False:                                                   # seen, or the simulation has ended
                again += [g[:len(g) // 2], g[len(g) // 2:]]
        groups = again
    return seen


def names():
    import record_replay as rr
    r4 = rr.rtl4
    source = [*r4.FUORI, *(os.path.join(r4.RTL, n) for n in r4.NOSTRI), *(os.path.join(rr.real_cores.RTL, n) for n in ('fnxs_exchange.sv', 'fnxs_send.sv', 'fnxs_receive.sv')), *(os.path.join(rr.cores.RTL, n) for n in rr.cores.OURS)]
    new, ids, free = instrumented(source)
    return {i: name for name, i in ids.items()}, free


def right(i):
    """(width of each register, [the bits given a 1, for each FPGA in the place of the real one]) of program i with the right circuit"""
    wide, ones = collections.Counter(), []
    reals = next(int(x.split()[1]) for x in run(i, [])[1] if x.startswith('reals'))
    for real in range(reals):
        code, lines = run(i, [f'{real} {ROUNDS[-1]} right'])
        if code:
            raise SystemExit(f'program {i}: the right circuit ends the simulation')
        ones.append(set())
        for x in lines:
            if x.startswith('wide'):
                k, w, *bits = map(int, x.split()[1:])
                wide[k] = max(wide[k], w)
                ones[-1] |= {(k, b) for b in bits}
    return wide, ones


def runs(bits):
    """'0-3 7'"""
    out = []
    for b in sorted(bits):
        if out and b == out[-1][1] + 1:
            out[-1][1] = b
        else:
            out.append([b, b])
    return ' '.join(f'{a}-{b}' if a != b else str(a) for a, b in out)


def main():
    if sys.argv[1:2] == ['--worker']:
        return worker(int(sys.argv[2]))
    import circuit_faults as cf
    p = argparse.ArgumentParser()
    p.add_argument('--part', default='0/1')
    p.add_argument('--processes', type=int, default=4)
    p.add_argument('--programs', type=int, default=len(cf.PROGRAMS))
    p.add_argument('--merge', nargs='+')
    p.add_argument('--check', action='store_true')
    p.add_argument('--write', action='store_true')
    p.add_argument('words', nargs='*')
    a = p.parse_args()
    if a.merge:
        return merge(a.merge, a.write)
    if a.check:
        return check()
    part, of = map(int, a.part.split('/'))
    (name, free), t0 = names(), time.time()
    with concurrent.futures.ThreadPoolExecutor(a.processes) as pool:
        wide, ones = collections.Counter(), []
        for w, o in pool.map(right, range(a.programs)):
            ones.append(o)
            for k in w:
                wide[k] = max(wide[k], w[k])
        chosen = [i for i in sorted(name) if not a.words or any(w in name[i] for w in a.words)]
        if not chosen:
            raise SystemExit(f'no register has these words in its name: {a.words}')
        never = [i for i in chosen if not wide[i]]
        left = [(i, b) for i in chosen for b in range(wide[i])][part::of]
        count = len(left)
        print(f'{len(chosen)} registers, {sum(wide[i] for i in chosen)} bits, {count} in part {a.part}, {sum(any(q in o for p in ones for o in p) for q in left)} of them given a 1; {len(never)} registers never written [{time.time() - t0:.0f} s]', flush=True)
        for rounds in ROUNDS:
            rate = 1 if rounds == 1 else 0
            for i in range(a.programs):
                for real, given in enumerate(ones[i]):                             # a bit that is never given a 1 is right at 0: nothing to ask
                    asked = [q for q in left if q in given]
                    size = 1 if rate > .2 else 8 if rate > .03 else 64             # rate: how many of those asked the last time were seen
                    seen = search(pool, a.processes, i, real, rounds, asked, size)
                    rate = len(seen) / max(1, len(asked))
                    left = [q for q in left if q not in seen]
                    print(' '.join(map(str, cf.PROGRAMS[i])), f'real {real}, {rounds} rounds: {len(asked)} asked in groups of {size}, {len(seen)} seen, {len(left)} not seen yet [{time.time() - t0:.0f} s]', flush=True)
    bits = collections.defaultdict(list)
    for i, b in left:
        bits[i].append(b)
    for i in never if part == 0 else ():
        print(f'N| {name[i]}: never written')
    for x in free if part == 0 else ():
        print(f'N| {x}: not held')
    for i in sorted(bits):
        print(f'N| {name[i]}: {runs(bits[i])}')
    print(f'part {a.part} done: {count} bits of {sum(wide[i] for i in chosen)}, {len(left)} not seen' + (', only some names or programs' if a.words or a.programs < len(cf.PROGRAMS) else ''))
    if not os.path.exists(LIST):
        print('there is no not_seen.txt')
        return 1
    known = parsed(open(LIST, encoding='utf-8').read().splitlines())
    mine = [(i, b) for i in chosen for b in range(wide[i])][part::of]
    unseen = set(left)
    wrong = [f'{name[i]}: {b} is {"not " * ((i, b) in unseen)}seen' for i, b in mine if ((i, b) in unseen) != (b in known.get(name[i], ()))]
    if part == 0:
        wrong += [f'{x}: {why}' for x, why in [*((name[i], 'never written') for i in never), *((x, 'not held') for x in free)] if known.get(x) != {why}]
        wrong += [f'{name[i]}: {b} is not one of its {wide[i]} bits' for i in chosen if wide[i] for b in known.get(name[i], ()) if not isinstance(b, int) or b >= wide[i]]
        wrong += [f'{x}: no such register' for x in known if x not in free and x not in name.values()]
    print('\n'.join(['not_seen.txt says something else:', *wrong]) if wrong else 'not_seen.txt is right for this part')
    return bool(wrong)


def parsed(lines):
    """{name: {bit}, or {'never written'} or {'not held'}} of the lines `name: bits`"""
    out = collections.defaultdict(set)
    for x in lines:
        m = re.search(r'^(?:.*?N\| )?([^#].*): (.*)$', x)
        if m:
            out[m[1]] |= {m[2]} if m[2] in ('never written', 'not held') else {b for r in m[2].split() for b in range(int(r.split('-')[0]), int(r.split('-')[-1]) + 1)}
    return out


KNOWN = [('code', 1, 'fnx4_passo.sv voce', 12, True, 24), ('code', 0, 'fnx4_core.sv plen', 11, True), ('host', 1, 'fnx4_raccolta.sv d_capo[]', 17, True), ('early', 0, 'fnx4_passo.sv n_corsa', 8, True),
         ('many', 0, 'fnxs_receive.sv tail[]', 3, True), ('long', 0, 'exchange_skid.sv w.m_data', 300, True), ('early', 0, 'fnx4_passo.sv n_corsa', 9, False), ('code', 0, 'fnx4_raccolta.sv d_capo[]', 17, False),
         ('early', 0, 'exchange_skid.sv r.s_ready', 0, True), ('early', 0, 'exchange_skid.sv b.s_ready', 0, True), ('early', 0, 'fnx4_macchina.sv {h_ack,b_ack,a_ack}', 2, True)]


def check():
    """the reviews found the first four by hand (in circuit_faults.py they are cuts written one by one); the two that are not seen can only be right; the last three stop the circuit at its first steps.
    The first is seen only when the lot before it comes late, by chance: within 6 rounds on the circuit before the graft of part B, and between 13 and 24 on the one of today"""
    import circuit_faults as cf
    at = {k: next(i for i, x in enumerate(cf.PROGRAMS) if x[0] == k) for k, *_ in KNOWN}
    number = {v: k for k, v in names()[0].items()}
    with concurrent.futures.ThreadPoolExecutor(4) as pool:
        answers = list(pool.map(lambda x: ask(at[x[0]], x[1], (*x, ROUNDS[-1])[5], [[(number[x[2]], x[3])]])[0], KNOWN))
        wide = pool.submit(right, at['host']).result()[0]
    bad = [f'{x}: {got}' for x, got in zip(KNOWN, answers) if got is not x[4]]
    bad += [f'{k}: {wide[number[k]]} bits, {n} wanted' for k, n in (('exchange_skid.sv w.m_data', 577), ('exchange_skid.sv b.m_data', 18), ('fnxs_exchange.sv ring_write[][63:32]', 32)) if wide[number[k]] != n]
    with tempfile.TemporaryDirectory() as d:
        ends = {'a': 'part 0/2 done: 5 bits of 10, 0 not seen', 'b': 'part 1/2 done: 5 bits of 10, 0 not seen', 'c': 'part 1/3 done: 5 bits of 10, 0 not seen', 'd': 'part 0/1 done: 10 bits of 10, 0 not seen, only some names or programs', 'e': 'part 1/2 done: 4 bits of 10, 0 not seen'}
        ends |= {'l': 'N| x: not held\npart 0/2 done: 5 bits of 10, 0 not seen'}
        ends |= {'h': 'N| x: 3 5\npart 0/2 done: 5 bits of 10, 2 not seen', 'i': 'N| x: 3\npart 0/2 done: 5 bits of 10, 2 not seen'}
        ends |= {'f': 'part 0/4 done: 3 bits of 10, 0 not seen', 'g': 'part 2/4 done: 2 bits of 10, 0 not seen'}
        ends = {k: '0 registers never written\n' + x for k, x in ends.items()}
        ends |= {'j': '1 registers never written\nN| x: never written\npart 0/2 done: 5 bits of 10, 0 not seen', 'k': '1 registers never written\npart 0/2 done: 5 bits of 10, 0 not seen'}
        ends |= {'m': '1 registers never written\npart 1/2 done: 5 bits of 10, 0 not seen', 'n': 'part 0/2 done: 5 bits of 10, 0 not seen', 'o': 'part 1/2 done: 5 bits of 10, 0 not seen'}
        for k, x in ends.items():
            open(os.path.join(d, k), 'w').write(x + '\n')
        for files, good in (('ab', True), ('a', False), ('ac', False), ('d', False), ('ae', False), ('abb', False), ('fgb', True), ('fb', False), ('fga', False), ('afb', False), ('hb', True), ('ib', False), ('jm', True), ('km', False), ('jb', False), ('nb', False), ('no', False), ('lb', True), ('LB', False)):      # in capitals: the line `not held` of another register
            try:
                held(together([os.path.join(d, k) for k in files.lower()])[0], ['y'] if files.isupper() else ['x'] if 'l' in files else [])
                right_so = good
            except SystemExit:
                right_so = not good
            bad += [] if right_so else [f'--merge {files}']
    print('\n'.join(bad) or f'ok: {len(KNOWN)} cuts, the widths, the lists')
    return bool(bad)


def together(paths):
    """(lines, bits not seen, all the bits) of the whole list, from the printed lines of every part"""
    text = [x for path in paths for x in open(path, encoding='utf-8').read().splitlines()]
    got, ends = parsed([x for x in text if 'N| ' in x]), []
    for x in text:
        m = re.search(r'part (\d+)/(\d+) done: (\d+) bits of (\d+), (\d+) not seen(.*)$', x)
        if m:
            ends.append((*map(int, m.groups()[:4]), m[6], int(m[5])))
    every = math.lcm(*(x[1] for x in ends))                                             # a part may also be done in smaller ones: 0/12 is 0/24 and 12/24
    if not ends or any(x[4] for x in ends) or len({x[3] for x in ends}) != 1 or sorted(i for x in ends for i in range(x[0], every, x[1])) != list(range(every)) or sum(x[2] for x in ends) != ends[0][3]:
        raise SystemExit(f'these are not all the parts of one whole list: {sorted(ends)}')
    never = [int(m[1]) for x in text if (m := re.search(r'(\d+) registers never written', x))]     # every part says it
    words = {k: next(iter(v)) for k, v in got.items() if isinstance(next(iter(v)), str)}
    unseen = sum(len(v) for k, v in got.items() if k not in words)
    if unseen != sum(x[5] for x in ends):
        raise SystemExit(f'lines are missing: {unseen} bits not seen in the lines, {sum(x[5] for x in ends)} counted by the parts')
    if never != [list(words.values()).count('never written')] * len(ends):
        raise SystemExit(f"lines are missing: {list(words.values()).count('never written')} registers never written in the lines, {never} counted by the {len(ends)} parts")
    return [f'{k}: ' + (words.get(k) or runs(v)) for k, v in sorted(got.items())], unseen, ends[0][3]


def held(lines, wanted):
    held_not = {x[:-len(': not held')] for x in lines if x.endswith(': not held')}
    if held_not != set(wanted):
        raise SystemExit(f'the registers that are not held are {sorted(wanted)}, the parts say {sorted(held_not)}: lines are missing, or it is another circuit')


def merge(paths, write):
    lines, count, total = together(paths)
    held(lines, names()[1])
    top = (f'# Written by stuck.py: {count} of the {total} bits of the registers of the circuit can stay at 0, in all their copies together, and every replay is right. What acts only through them is not\n'
           '# tested by the replays. What the list does not say (bits at 1, two faults together, one copy alone, comparisons that ignore some bits, wires) is at the top of stuck.py.\n')
    if write:
        open(LIST, 'w', encoding='utf-8').write(top + '\n'.join(lines) + '\n')
        return 0
    known = open(LIST, encoding='utf-8').read().splitlines()
    wrong = [f'only here: {x}' for x in lines if x not in known] + [f'only in not_seen.txt: {x}' for x in known if x[:1] != '#' and x not in lines]
    print('\n'.join(wrong) or f'not_seen.txt is right: {count} of {total} bits')
    return bool(wrong)


if __name__ == '__main__':
    raise SystemExit(main())
