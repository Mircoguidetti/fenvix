"""G1: the reader of the chip's directives (directives.py) with a mistake put in on purpose.

directives.py promises that a mistake of its reader stops genera.py: the text of the chip comes from `verilator -E`, and
chip and wrapper are compared with the preprocessor in many bench contexts. Here each piece the reader finds is read
wrong, one at a time and in every way of LEAVES and CONDS, on small chips with many forms of directives and macros; genera.py's
own chain (`chip_directives`) must stop, or write the same wrapper as without the mistake. A mistake that gives another
wrapper and does not stop is tried again with many more bench contexts (`deep`: every two macros together, defined with
a value, with no value and with -D): the wrapper must still stop, or be right, in each of them (`safe`: it only stops in more
benches than it needs, or the directive counts for nothing here). If those contexts find a difference, the contexts of
every day are too few: `missed`, and this test exits with 1. It does so also for a `safe` mistake that is not in
cases/lettore_safe.txt (which also names three `missed` ones no context can find; each one there was looked at: round 36, MEDIUM, a `prove` that says nothing left this test green)
and for a mistake that breaks the program.
Usage: python -I prova_lettore.py [-j N] [CHIP ...]   (CHIP: TOP:FILE[:FILE...]; without, the list CHIPS)"""
import collections
import concurrent.futures as cf
import itertools
import os
import re
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import directives as D  # noqa: E402
import genera as G  # noqa: E402

R, S = 'cases/round35', 'cases/round36'
CHIPS = [f'chip:{R}/{d}/chip.v' for d in ('timescale_in_header', 'header_undef', 'header_in_header', 'guard_else',
                                          'directive_before_guard', 'comment_before_guard', 'macro_of_other_header',
                                          'escaped_used')]
CHIPS += [f'str:{R}/string_macro/str.v', f'pkw:{R}/package_macro/pkw.sv', f'sel:{R}/ifdef_argument/sel.v',
          f'tin:{R}/directive_in_module/tin.v', f'core_top:{R}/module_macro/modmac.v',
          f'core_top:{R}/begin_keywords/kwchip.v', f'chip_a:{R}/assert_macro/chipp.sv', f'bs:{R}/backslash_macro/bs.v',
          f'c1:{R}/two_package_header/c1.sv', 'hmc:chip/header_macros/hmc.v', 'gst:chip/guard_state/gst.v',
          'pa:chip/undefineall_ramo.v', 'md:chip/macro_dentro.v', 'hh:chip/header_untaken_branch/hh.v',
          'prec:chip/tempo_defs/defs.v:chip/tempo_defs/top.v', 'cs:chip/eredita/sub.sv:chip/eredita/top.v']

CHIPS += [f'chip:{S}/bench_macro/chip.v', f'pk:{S}/bench_macro_package/pk.sv', f'pb:{S}/package_between/pb.sv',
          f'o1:{S}/escaped_twice/o1.v', f'lm:{S}/line_in_package/lm.sv', f'n1:{S}/argument_lines/n1.v',
          f't5:{S}/string_of_argument/t5.v']


def _as_text(x):
    """The reader does not see that the piece is a directive or a macro."""
    if x.kind in ('use', 'dir', 'position'):
        x.raw, x.kind, x.name = f'\n{x.raw}\n' if x.kind == 'dir' else x.raw, 'text', ''
        return True


def _lost(x):
    """The reader skips the piece."""
    if x.raw.strip():
        x.kind, x.raw, x.name = 'text', ' ', ''
        return True


def _other_name(x):
    """The reader takes another name for the macro that a directive changes."""
    if x.kind == 'dir' and x.name in ('define', 'undef'):
        x.arg += '_OTHER'
        return True


def _short(x):
    """The reader ends the piece too early."""
    if x.kind in ('use', 'dir', 'text') and len(x.raw.split()) > 2:
        x.raw = re.sub(r'\s*\S+\s*\Z', ' ', x.raw)
        return True


def _branch_lost(c):
    """The reader does not see what is in the branches after the first."""
    if any(ns for _h, ns in c.branches[1:]):
        c.branches[1:] = [(h, []) for h, _ns in c.branches[1:]]
        return True


def _first_lost(c):
    if c.branches[0][1]:
        c.branches[0] = (c.branches[0][0], [])
        return True


def _other_condition(c):
    """The reader takes another name for the one an `ifdef tests."""
    c.branches[0] = (re.sub(r'(\w+)\W*\Z', r'\1_OTHER', c.branches[0][0]), c.branches[0][1])
    return True


def _outside(c):
    """The reader takes what is in the first branch out of the `ifdef: here, a second time after it."""
    if c.branches[0][1]:
        c.branches[-1] = (c.branches[-1][0], c.branches[-1][1] + c.branches[0][1])
        return True


LEAVES, CONDS = (_as_text, _lost, _other_name, _short), (_branch_lost, _first_lost, _other_condition, _outside)
def wrapper(files, top, mistake=None, deep=False):
    """-> the wrapper's file without the modules, or the message of the stop."""
    class Reader(D.Reader):
        def __init__(self, *a):
            super().__init__(*a)
            if mistake:
                kind, k, how = mistake
                self.valid = how((self.leaves if kind == 'leaf' else self.conds)[k])
                if not self.valid:
                    raise KeyError

    class Skeleton(D.Skeleton):
        def prove(self, *a):
            # the folder of a header the chip does not find: a bench can find it (round 37, LOW)
            found = [os.path.join(os.path.dirname(f), 'inc') for f in files]
            found = [x for x in found if os.path.isdir(x)]
            self.reader.folders = self.reader.folders + found
            self.more = sorted({n for x in found for h in os.listdir(x) for n in re.findall(
                r'`(?:ifn?def|elsif)\s+(\w+)', open(os.path.join(x, h)).read())})
            return super().prove(*a)

        def contexts(self, words, builtin):
            out = super().contexts(words, builtin)
            if deep:
                ways = [lambda n: (f"`define {n} 8'd77\n", []), lambda n: (f'`define {n}\n', []), lambda n: ('', [f"-D{n}=8'd77"])]
                names = [x.split()[0] for x, _t, _a in out if x.endswith(' defined') and x.count(' ') == 1 and x != 'all defined'] + self.more
                for x, y in itertools.combinations(names, 2):
                    out += [(f'{x} {y} {i} {j}', f(x)[0] + g(y)[0], f(x)[1] + g(y)[1])
                            for i, f in enumerate(ways) for j, g in enumerate(ways)]
            return out
    old = D.Reader, D.Skeleton
    D.Reader, D.Skeleton = Reader, Skeleton
    try:
        s = G.chip_directives(files, top)
        return 'file', s.render(s.items, mark=str), (len(s.reader.leaves), len(s.reader.conds))
    except D.ErroreGuscio as e:
        return 'stop', str(e), None
    except KeyError:
        return 'none', '', None
    except (IndexError, RecursionError, ValueError, TypeError, AttributeError) as e:
        return 'broken', f'{type(e).__name__}: {e}', None
    finally:
        D.Reader, D.Skeleton = old


def job_name(job):
    _top, files, (kind, k, how), _base = job
    return f'{os.path.relpath(files[-1], HERE)} {how.__name__} {kind} {k}'


def one(job):
    top, files, mistake, base = job
    kind, text, _n = wrapper(files, top, mistake)
    what = ''
    if kind == 'file':
        kind = 'same file' if text == base else 'safe'
    if kind == 'safe':
        found, text, _n = wrapper(files, top, mistake, True)
        kind = 'safe' if found == 'file' else 'missed'
        r = D.Reader(files, [x[2:] for x in G._cartelle(files)])
        x = (r.leaves if mistake[0] == 'leaf' else r.conds)[mistake[1]]
        what = f'{x.kind} {x.name} {x.raw[:60]!r}' if mistake[0] == 'leaf' else f'{x.branches[0][0]}'
    return kind, f'{job_name(job)}: {top} {os.path.basename(files[-1])}: {mistake[2].__name__} {mistake[0]} {mistake[1]} {what} ' \
                 f'{text[:200] if kind in ("broken", "missed") else ""}'


def main():
    args, n = sys.argv[1:], os.cpu_count() or 1
    if args[:1] == ['-j']:
        n, args = int(args[1]), args[2:]
    jobs = []
    with cf.ProcessPoolExecutor(n) as pool:
        chips = [(x.split(':')[0], [os.path.join(HERE, f) for f in x.split(':')[1:]]) for x in args or CHIPS]
        for (top, files), (kind, text, count) in zip(chips, pool.map(wrapper, [f for _t, f in chips], [t for t, _f in chips])):
            if kind != 'file':
                raise SystemExit(f'{top} {files}: without a mistake too: {text}')
            jobs += [(top, files, ('leaf', k, how), text) for k in range(count[0]) for how in LEAVES]
            jobs += [(top, files, ('cond', k, how), text) for k in range(count[1]) for how in CONDS]
        results = [x for x in pool.map(one, jobs, chunksize=4) if x[0] != 'none']
    count = collections.Counter(k for k, _t in results)
    for k, t in results:
        if k in ('missed', 'broken', 'safe'):
            print(k, t)
    print(f'{len(results)} mistakes on {len(chips)} chips:', ', '.join(f'{v} {k}' for k, v in sorted(count.items())))
    known = {x.strip() for x in open(os.path.join(HERE, 'cases', 'lettore_safe.txt')) if x[0] != '#'}
    new = [t for k, t in results if k in ('safe', 'missed') and t.split(':')[0] not in known]
    for t in new:
        print('NOT IN cases/lettore_safe.txt', t)
    raise SystemExit(1 if new or count['broken'] or not count['stop'] else 0)


if __name__ == '__main__':
    main()
