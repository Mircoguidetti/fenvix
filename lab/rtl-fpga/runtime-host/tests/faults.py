"""The faults: one line of the sources is broken at a time and the tests must notice.

  python3 tests/faults.py [--processes N] [--round R] [file.c ...]

For every line with code it picks one change among the possible ones (shifted comparison, and/or swapped, condition negated, statement
removed, 1 in place of 0): `--round` picks another one. In round 0 the pick is the one recorded in fault-choices.txt; a line that
is not there, because it is new or was changed (even only a name or a comment), gets a random pick. First the normal tests; if they notice nothing, the same ones with
AddressSanitizer and UBSan. A fault that is not caught, or that keeps the tests from finishing, is printed; those that change nothing are in
known-faults.txt, with the reason. Exits with 1 if there is one that is neither caught nor known."""
import argparse
import concurrent.futures as cf
import os
import random
import re
import resource
import signal
import subprocess
import sys
import tempfile
import time
import zlib

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.join(HERE, '..')
CC = ['gcc', '-std=c11', '-O0', '-w', '-fPIC']
WRAP = ['-Wl,--wrap=malloc,--wrap=calloc,--wrap=realloc,--wrap=free,--wrap=fwrite']
ASAN = ['-g', '-fsanitize=address,undefined', '-fno-sanitize-recover=all']
KNOWN = os.path.join(HERE, 'known-faults.txt')
CHOICES = os.path.join(HERE, 'fault-choices.txt')
# the tests, starting from the best suited to the broken file; few seeds, in a single process
TARGETED_TESTS = ['programs', 'bounds', 'bench_errors', 'dirty', 'broken_backend', 'from_bench', 'conditions', 'backend_faults', 'memory', 'snap_file', 'accesses', 'limits', 'images']
ORDER = {'json.c': ['json', 'programs', 'memory'], 'sha256.c': ['sha256', 'conditions'], 'derived.c': ['operations', 'sequences'] + TARGETED_TESTS}
# plausible mistakes that the automatic changes do not make: (file, as it is, as it becomes)
TARGETED = [
    ('run.c', 'n < chunk ? (uint32_t)n : chunk', '(uint32_t)n < chunk ? (uint32_t)n : chunk'),
    ('run.c', '.end = rt->j + N', '.end = (uint32_t)rt->j + N'),
    ('state.c', 'for (uint32_t c = 0; c < x->copies; c++)', 'for (uint32_t c = 0; c < 1; c++)'),
    ('state.c', 'for (uint32_t c = 0; c < x->copies; c++)', 'for (uint32_t c = 1; c < x->copies; c++)'),
    ('state.c', 'rt->s.outside && q < x->np', 'rt->s.outside && q < 1'),
    ('state.c', 'u ? rt->j - 1 : rt->j)', 'rt->j)'),
    ('state.c', 'f->j = rt->j;', 'f->j = (uint32_t)rt->j;'),
    ('derived.c', 'for (uint32_t k = z->nargs; k--;) {', 'for (uint32_t k = z->nargs < 8 ? z->nargs : 8; k--;) {'),
    ('state.c', 'f->error = rt->queue.error == FNXRT_EBENCH', 'f->error = 0'),
    ('state.c', '(rt->group[l->x[z].a - l->x[i].a] & 0xffff)', 'rt->group[l->x[z].a - l->x[i].a]'),
    ('derived.c', 'compare(addr, words32(x->addr.w), &m->entries, 1) < 0', 'addr[0] < m->entries'),
    ('derived.c', 'fill = op == SHRS && sign(a, w) ? UINT32_MAX : 0', 'fill = 0'),
    ('derived.c', 'if (b[i]) k = w;', ''),
    ('state.c', 'memset(v, 0, 4 * (size_t)n * p);', 'memset(v, 0, 4 * p);'),
    ('state.c', '(r = owner(rt, d)) && r->derived', '(r = owner(rt, d)) && r->derived && x->type == FNXRT_REGISTER'),
    ('run.c', 'o = outcome ? outcome : &local', 'o = outcome'),
    ('run.c', 'n > UINT64_MAX - rt->j', 'n >= UINT64_MAX - rt->j'),
    ('state.c', 'f->error = rt->queue.error == FNXRT_EBENCH', 'f->error = rt->queue.error != 0'),
    ('state.c', 'ok = write_snap(o, f);', 'write_snap(o, f);'),
    ('derived.c', 'm->a + addr[0] * m->wpe + q', 'm->a + (addr[0] & 0xfff) * m->wpe + q'),
    ('program.c', 'x->a = FNX_ADDRESS(core, FNX_SP_MEM, base);', 'x->a = FNX_ADDRESS(core & 1023, FNX_SP_MEM, base);'),
    ('program.c', 'i >= r->np && p->fpga == q->fpga && p->addr', 'i >= r->np && p->addr'),
    ('program.c', 'if (!v) return fnx_no_memory(rt), -1;', 'if (!v) return -1;'),
    ('state.c', 'rt->nwin && g < f->nqueue', 'g < f->nqueue'),
    ('program.c', 'r->derived && r->cache == SIZE_MAX', 'y->type == FNXRT_REGISTER && r->derived && r->cache == SIZE_MAX'),
    ('program.c', 'o->derived = rt->reg[rt->parts[n->i].reg].derived', 'o->derived = 0'),
    ('program.c', 'if (rt->cond != BROKEN) rt->cond = MUST_LOAD;', 'rt->cond = MUST_LOAD;'),
    ('program.c', 'rt->outs[i].bench = rt->s.arrives && !rt->s.arrives(rt->s.x, i) ? FNXRT_NO_PLACE : rt->nwout', 'rt->outs[i].bench = rt->nwout'),
    ('state.c', 'if (!r && !rt->mem[x->i].loadable) return', 'if (0) return'),
    ('state.c', 'if (!m->loadable || !m->image) return', 'if (!m->image) return'),
    ('state.c', 'rt->cond = MUST_LOAD;                         /* the machine still has', '/* the machine still has'),
    ('state.c', 'memset(m->image, 0, 4 * (size_t)m->entries * p);', ''),
    ('state.c', 'if (rt->mem[i].image) e = write_memory(', 'if (0) e = write_memory('),
    ('run.c', '!(e = fnx_write_images(rt))) e = fnx_recompute(rt, &read, &write);', '1) e = fnx_write_images(rt);'),
]
RUN_SCRIPT = """
import sys
sys.path.insert(0, %r)
import run_tests
for name in %r:
    for n, f, a in run_tests.jobs(%d):
        if n == name:
            run_tests.execute(f, a)
"""


def closing(s, i):
    """the position of the bracket that closes the one at i, or -1 if it is on another line"""
    n = 0
    for k in range(i, len(s)):
        n += (s[k] == '(') - (s[k] == ')')
        if not n:
            return k
    return -1


def changes(line):
    """all the broken lines that can be made from this one"""
    code = re.sub(r'"(\\.|[^"\\])*"|\'(\\.|[^\'\\])+\'', lambda m: '_' * len(m[0]), line)     # no changes inside a text
    code = re.sub(r'/\*.*?(\*/|$)', lambda m: ' ' * len(m[0]), code)
    if not code.strip() or re.match(r'\s*(#|\*|/\*|static const|enum|struct \w+ \{|typedef|case .*:$)', code):
        return
    put = lambda a, b, new: line[:a] + new + line[b:]
    for start, a in ((' <= ', ' < '), (' < ', ' <= '), (' >= ', ' > '), (' > ', ' >= '), (' == ', ' != '), (' != ', ' == '), (' && ', ' || '), (' || ', ' && '),
                  (' + 1', ' + 0'), (' - 1', ' - 0'), (' + ', ' - '), (' - ', ' + '), (' * ', ' + '), (' << ', ' >> '), (' >> ', ' << '), (' & ', ' | '), (' | ', ' & '),
                  (' % ', ' / '), (' / ', ' % '), ('++', '--'), (' = 0;', ' = 1;'), (' = 1;', ' = 0;'), (', 0,', ', 1,'), (', 1,', ', 0,'), ('!', ''), ('return 0;', 'return -1;'),
                  ('return 1;', 'return 0;')):
        for m in re.finditer(re.escape(start), code):
            if start == '!' and code[m.end():m.end() + 1] == '=':
                continue
            yield put(m.start(), m.end(), a)
    for m in re.finditer(r'\b(if|while) \(', code):
        end = closing(code, m.end() - 1)
        if end > 0:
            yield put(m.end(), end, '!(' + line[m.end():end] + ')')
            if m[1] == 'if':
                yield put(m.end(), end, '0')
    if re.match(r'\s+(?!return|break|continue|goto|else|case|default|char|int|u?int\d*_t|size_t|const|struct|FILE|long|fnx\w*_\w+ \*?\w+( =|;))[\w*(+-].*;\s*$', code) and code.count('(') == code.count(')') \
            and not re.match(r'\s+\w+ \**\w+( =|;|,)', code):
        yield re.match(r'\s*', line)[0] + ';'


def recorded():
    """fault-choices.txt: (file, checksum of the line) -> position of the change in the list of `changes`"""
    with open(CHOICES, encoding='utf-8') as f:
        return {(r[0], r[1]): int(r[2]) for r in (line.rstrip('\n').split('\t') for line in f) if len(r) == 3}


def choose(file, round_no):
    picks = recorded() if not round_no else {}
    with open(os.path.join(ROOT, 'src', file), encoding='utf-8') as f:
        lines = f.read().split('\n')
    for i, line in enumerate(lines):
        c = list(dict.fromkeys(changes(line)))
        random.Random(f'{file} {line} {round_no}').shuffle(c)
        k = picks.get((file, f'{zlib.crc32(line.encode()):08x}'))
        if k is not None:
            c.insert(0, c.pop(c.index(list(dict.fromkeys(changes(line)))[k])))
        if c:
            yield file, i, line, c, lines


def which(lines, i):
    """'1' for the first line written like this in the file, '2' for the second..."""
    return str(sum(x.strip() == lines[i].strip() for x in lines[:i + 1]))


def targeted():
    for file, start, a in TARGETED:
        with open(os.path.join(ROOT, 'src', file), encoding='utf-8') as f:
            lines = f.read().split('\n')
        (i,) = [i for i, line in enumerate(lines) if start in line]
        yield file, i, lines[i], [lines[i].replace(start, a)], lines


def link(t, file, objects, options):
    """the test library with the broken file that sits in t"""
    o = os.path.join(t, 'x.so')
    return o, not subprocess.run(CC + options + ['-I', os.path.join(ROOT, 'src'), '-shared', '-o', o, os.path.join(t, file)] + [x for x in objects if not x.endswith('/' + file + '.o')] + WRAP,
                                 capture_output=True).returncode


def run(o, tests, seeds, left, asan):
    """'' if the tests pass, 'caught' if one fails, 'does not finish' after `left` seconds, 'KILLED' if the system stopped them (memory
    of the machine exhausted: it says nothing about the fault)"""
    environment = dict(os.environ, FNXRT_LIB=o)
    if asan:
        environment.update(LD_PRELOAD=asan, PYTHONMALLOC='malloc', ASAN_OPTIONS='detect_leaks=0')
    limit = None if asan else lambda: resource.setrlimit(resource.RLIMIT_AS, (3 << 30, 3 << 30))
    try:
        e = subprocess.run([sys.executable, '-B', '-c', RUN_SCRIPT % (HERE, tests, seeds)], env=environment, capture_output=True, timeout=left, preexec_fn=limit).returncode
        return '' if not e else 'KILLED' if e == -signal.SIGKILL else 'caught'
    except subprocess.TimeoutExpired:
        return 'does not finish'


def try_fault(file, i, line, c, lines, objects, objects_asan, asan):
    """breaks line i and runs the tests. Returns (outcome, broken line)"""
    tests = ORDER.get(file, TARGETED_TESTS + ['sequences'])
    with tempfile.TemporaryDirectory() as t:
        for broken in c:
            if broken is None:                  # without a fault
                with open(os.path.join(ROOT, 'src', file), encoding='utf-8') as f:
                    text = f.read()
            else:
                text = '\n'.join(lines[:i] + [broken] + lines[i + 1:])
            with open(os.path.join(t, file), 'w', encoding='utf-8') as f:
                f.write(text.replace('"../include/', f'"{ROOT}/include/').replace('#include "internal.h"', f'#include "{ROOT}/src/internal.h"'))
            o, linked = link(t, file, objects, [])
            if linked:
                break
        else:
            return 'does not compile', c[0]
        if outcome := run(o, tests, 400, 90, None):
            return outcome, broken
        o, linked = link(t, file, objects_asan, ASAN)
        outcome = run(o, tests, 200, 240, asan) if linked else 'caught'
        return outcome + ' with AddressSanitizer' if outcome else 'NOT CAUGHT', broken


def main():
    p = argparse.ArgumentParser()
    p.add_argument('--processes', type=int, default=os.cpu_count())
    p.add_argument('--round', type=int, default=0)
    p.add_argument('--part', default='1/1', help='k/n: only one fault in every n')
    p.add_argument('file', nargs='*', default=sorted(x for x in os.listdir(os.path.join(ROOT, 'src')) if x.endswith('.c')))
    a = p.parse_args()
    k, n = map(int, a.part.split('/'))
    known = set()
    if os.path.exists(KNOWN):
        with open(KNOWN, encoding='utf-8') as f:
            known = {tuple(r.rstrip('\n').split('\t')[:4]) for r in f if '\t' in r}
    began, tally, bad = time.time(), {}, 0
    with tempfile.TemporaryDirectory() as t:
        intact = {}
        for kind, options in ('normal', []), ('asan', ASAN):
            os.mkdir(os.path.join(t, kind))
            intact[kind] = [os.path.join(t, kind, x + '.o') for x in sorted(os.listdir(os.path.join(ROOT, 'src'))) + ['memory.c'] if x.endswith('.c')]
            for o in intact[kind]:
                x = os.path.basename(o)[:-2]
                subprocess.run(CC + options + ['-c', '-o', o, os.path.join(HERE if x == 'memory.c' else os.path.join(ROOT, 'src'), x)], check=True)
        asan = subprocess.run(['gcc', '-print-file-name=libasan.so'], capture_output=True, text=True, check=True).stdout.strip()
        mutants = [*(x for x in targeted() if x[0] in a.file), *(x for f in a.file for x in choose(f, a.round))][k - 1::n]
        with cf.ThreadPoolExecutor(a.processes) as e:
            # first, without faults, with the same tests and the same times: if they do not pass, every fault would look caught
            healthy = [e.submit(try_fault, f, 0, '', [None], None, intact['normal'], intact['asan'], asan) for f in sorted({x[0] for x in mutants})]
            if any(s.result()[0] != 'NOT CAUGHT' for s in healthy):
                sys.exit('the tests do not pass on the library without faults')
            for (file, i, line, _c, _r), (outcome, broken) in zip(mutants, e.map(lambda x: try_fault(*x, intact['normal'], intact['asan'], asan), mutants)):
                is_known = outcome == 'NOT CAUGHT' and (file, which(_r, i), line.strip(), broken.strip()) in known
                tally['known' if is_known else outcome] = tally.get('known' if is_known else outcome, 0) + 1
                if outcome[:3] in ('NOT', 'KIL', 'doe') and not is_known:  # those that do not finish are to be looked at by hand: the machine may just be slow
                    bad += outcome[:3] in ('NOT', 'KIL')
                    print(f'{outcome} {file}:{i + 1} ({which(_r, i)})\n    was  {line.strip()}\n    now  {broken.strip()}', flush=True)
    print(f'round {a.round}, part {a.part}: {tally} in {time.time() - began:.0f} s')
    sys.exit(bad > 0)


if __name__ == '__main__':
    main()
