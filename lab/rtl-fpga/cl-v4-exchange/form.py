#!/usr/bin/env python3
"""Where the mailbox of a core is and how long its queue is, on the circuit that a tool reads and not in the text. The two are chosen in fnx4_sizes.vh and
nowhere else: from there they go down four levels, and a value lost on the way changes nothing in a simulation (the mailbox does the same in LUTs
and in a block RAM; a queue of 512 is only longer than one of 256).
   form.py          the CL 2 x 2 with each of the four forms: rc 1 if a core has not the one of fnx4_sizes.vh. About 1 minute
XCL_RTL: a folder whose files take the place of the real ones, for the faults. The circuit is read as before a synthesis (core-v4-shell/aws/prova_design.py)."""
import concurrent.futures
import itertools
import os
import re
import shutil
import sys
import tempfile

HERE = os.path.dirname(os.path.abspath(__file__))
sys.dont_write_bytecode = True
sys.path[:0] = [HERE, os.path.join(HERE, '..', 'core-v4-shell', 'aws')]
import make_rtl  # noqa: E402
import prova_design  # noqa: E402

FORMS = list(itertools.product((256, 512), ('distributed', 'block')))


def built(places, style):
    """{core: (places in its queue, attribute of its queue, attribute of its mailbox, words of its mailbox)}"""
    with tempfile.TemporaryDirectory(prefix='form-') as d:
        for f in [*(f for f in make_rtl.cl_files(os.environ.get('XCL_RTL')) if not f.endswith('.vlt')), *(make_rtl.file(os.path.basename(p), os.environ.get('XCL_RTL')) for p, _sha, kind in make_rtl.sources() if kind == 'inc')]:
            shutil.copy(f, d)
        shutil.copy(os.path.join(prova_design.AWS, 'hdk/cl/examples/CL_TEMPLATE/design/cl_id_defines.vh'), d)
        path = os.path.join(d, make_rtl.SIZES)
        with open(path, encoding='utf-8') as f:
            text = f.read()
        for name, value in (('NX', 2), ('NY', 2), ('XF', places), ('CAS_STYLE', f'"{style}"')):
            text, n = re.subn(rf'^(`define FNX4_{name}) .*$', rf'\1 {value}', text, flags=re.M)
            assert n == 1, f'FNX4_{name} is in {make_rtl.SIZES} {n} times'
        with open(path, 'w', encoding='utf-8') as f:
            f.write(text)
        cores = prova_design.memorie(prova_design.rete(d))
    of = lambda y, name: prova_design.testo(y[name]['attributes'].get('ram_style')) if name in y else 'not there'
    return {n: (y.get('xf', {}).get('size'), of(y, 'xf'), of(y, 'cas'), y.get('cas', {}).get('size')) for n, y in cores.items()}


def main():
    with concurrent.futures.ThreadPoolExecutor(2) as pool:
        got = list(pool.map(lambda x: built(*x), FORMS))
    bad = [f'asked {places} places and a mailbox "{style}", built {cores}' for (places, style), cores in zip(FORMS, got) if cores != {n: (places, 'distributed', style, 512) for n in range(4)}]
    print('WRONG form: ' + '; '.join(bad) if bad else f'the {len(FORMS)} forms of queue and mailbox reach the 4 cores of a CL 2 x 2')
    sys.exit(bool(bad))


if __name__ == '__main__':
    main()
