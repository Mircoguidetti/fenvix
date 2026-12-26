#!/usr/bin/env python3
"""The whole machine of cores with DT = 2 and more than one group of 16, the last one not full: 6 x 6 = 36 cores, 5 stages (today no test of core-v4/prove4.py has groups).

   whole.py COPY [--processes 3]       COPY: made by stages_copy.py --rtl clock-250/rtl

The same programs and the same comparison with the model as core-v4/prove4.py: dense exchange, random XSEND, random circuits, a start with everything full, the stop at a random moment. Then each
fault of FAULTS, that acts only where there are groups, must be seen."""
import argparse
import multiprocessing
import os
import re
import sys
import time

FAULTS = {
    'collection: the first core of the group takes the place of all': ('fnx4_raccolta.sv', "chi[i] <= pu[34 + 18*i +: GB];", "chi[i] <= '0;"),
    'collection: the last group never gives its value': ('fnx4_raccolta.sv', "+ GB +: 11 - GB] == (11-GB)'(g);\n          del_gruppo", "+ GB +: 11 - GB] == (11-GB)'(g) && g != NG - 1;\n          del_gruppo"),
    'delivery: the last group never written': ('fnx4_consegna.sv', "e3_core[i][10:GB] == (11-GB)'(g);", "e3_core[i][10:GB] == (11-GB)'(g) && g != NG - 1;"),
    'delivery: every group takes the word': ('fnx4_consegna.sv', "v[i] <= !rst && e3_cv[i] && e3_core[i][10:GB] == (11-GB)'(g);", "v[i] <= !rst && e3_cv[i];"),
}
CONF = dict(NX=6, NY=6, L=5, DP=3, DT=2)


def cases(P):
    return [(P.caso_denso, (7000 + s, CONF, 3), dict(F=1 + s % 2)) for s in range(8)] + [(P.caso_xsend, (s, CONF), {}) for s in range(24)] + \
        [(P.caso_circuito, (s, CONF), {}) for s in range(24)] + [(P.caso_partenza_piena, (s, CONF), {}) for s in range(4)] + [(P.caso_attimo_avvio, (s, CONF), {}) for s in range(2)]


def job(x):
    name, copy = x
    lab = os.path.join(copy, 'lab', 'rtl-fpga', 'core-v4')
    sys.path[:0] = [lab, os.path.join(lab, 'modello'), os.path.join(lab, 'banco')]
    import tempfile
    import shutil
    import prove4 as P
    import rtl4
    t0, ran, skipped = time.time(), 0, 0
    with tempfile.TemporaryDirectory() as d:
        rtl = os.path.join(d, 'rtl')
        shutil.copytree(rtl4.RTL, rtl)
        if name:
            file, old, new = FAULTS[name]
            with open(os.path.join(rtl, file), encoding='utf-8') as f:
                text = f.read()
            assert text.count(old) == 1, f'{name}: the text is there {text.count(old)} times'
            with open(os.path.join(rtl, file), 'w', encoding='utf-8') as f:
                f.write(text.replace(old, new))
        rtl4.RTL, rtl4.motore4.CARTELLA = rtl, os.path.join(d, 'built')
        for f, arg, kw in cases(P):
            try:
                skipped += f(*arg, **kw).get('saltati', 0)
                ran += 1
            except (rtl4.DifferenzaRTL, AssertionError) as e:
                return name, f'{f.__name__} {arg[0]}: {re.sub(chr(10), " ", str(e))[:150]}', ran, skipped, time.time() - t0
    return name, None, ran, skipped, time.time() - t0


def main():
    a = argparse.ArgumentParser()
    a.add_argument('copy')
    a.add_argument('--processes', type=int, default=3)
    a = a.parse_args()
    good = True
    with multiprocessing.get_context('fork').Pool(a.processes, maxtasksperchild=1) as pool:
        for name, said, ran, skipped, s in pool.imap(job, [(n, os.path.abspath(a.copy)) for n in (None, *FAULTS)], chunksize=1):
            fine = bool(said) == bool(name)
            good &= fine
            print(f'{"ok   " if fine else "WRONG"} {"fault, " + name if name else "6 x 6 cores, DT 2, 3 groups"}: {said or f"{ran - skipped} cases, 0 differences; {skipped} more do not compile for this machine"}, {s:.0f} s', flush=True)
    print('ALL AS IT SHOULD BE' if good else 'NOT AS IT SHOULD BE')
    return not good


if __name__ == '__main__':
    sys.exit(main())
