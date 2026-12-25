"""The tests of core v4 (core-v4/prove4.py, used from outside) with every configuration, the 12 x 8 grid included, at L stages.
prove4.py itself uses 3, 4, 7 and 14, and its big grid only 14.  Usage: core_stages.py L [options and names of prove4.py: --veloce, --processi N]"""
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, '..', '..', 'core-v4'))
import prove4 as P  # noqa: E402

lat = int(sys.argv.pop(1))
for conf in P.CONF + [P.LONTANI, P.LENTI, P.SENZA, P.GRANDE]:      # the same dicts are used everywhere: changed in place
    deep = conf['DP'] >= conf['L'] + 8
    conf['L'] = lat
    if deep:
        conf['DP'] = max(conf['DP'], lat + 8)                      # that test needs an opening later than the pipeline
by_hand = P.a_mano


def a_mano(conf, istr, lotti, **k):
    """`limite_ritorno` is written by hand for 3 stages: an ADD at 3 that reads the one at 0, an XSEND at 17, a period of 20"""
    if k.get('vcpl') == 20:
        istr, k = {c: [(lat if t == 3 else t, n, d) for t, n, d in x] for c, x in istr.items()}, dict(k, vcpl=17 + lat)
    return by_hand(conf, istr, lotti, **k)


P.a_mano = a_mano
fast, names = '--veloce' in sys.argv, [x for x in sys.argv[1:] if not x.startswith('--') and not x.isdigit()]
jobs = int(sys.argv[sys.argv.index('--processi') + 1]) if '--processi' in sys.argv else 4
counts, errors = P.corri(names, .1 if fast else 1.0, jobs)
for n, c in counts.items():
    print(f'{n}: ' + ', '.join(f'{k} {v}' for k, v in c.items() if not k.startswith('i ')))
for n, arg, e in errors[:8]:
    print(f'ERROR in {n} {arg}: {e}')
print(f'L {lat}: {sum(c["casi"] for c in counts.values())} cases, {len(errors)} errors')
sys.exit(bool(errors))
