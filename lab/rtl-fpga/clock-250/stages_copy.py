#!/usr/bin/env python3
"""A copy of the repository where every core of the tests has 5 stages, and, with --rtl, other files of the circuit. The real files are not changed.

   stages_copy.py FOLDER [--keep-stages] [--rtl DIR]
       FOLDER          new, or one that this program has made
       --keep-stages   the stages stay those of the tests of today (3, 4, 7 and 14): for the new files of the circuit
       --rtl DIR       the files of DIR take the place of those of the circuit with the same name

The tests write the number of stages inside their code, and they start other programs that write it again: from outside, some would stay at 4 or 14 without a word. Here every
place is changed by hand, a text that is not there once is an error, and the core of the copy cannot be built with another number (GUARD): a test that was forgotten stops."""
import argparse
import os
import re
import shutil
import subprocess
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import graft  # noqa: E402
LAB = os.path.normpath(os.path.join(HERE, '..'))
ROOT = os.path.normpath(os.path.join(LAB, '..', '..'))
MARK = '.made_by_stages_copy'
S = 5
OTHER = S + 1                                                        # the group `sizes` wants a machine where every size is another one: also the stages. No test of today has 6
RTL = {'fnx4_raccolta.sv': 'core-v4/rtl', 'fnx4_consegna.sv': 'core-v4/rtl', 'fnx_nodo.sv': 'fase3/rtl', 'fnx4_cl.sv': 'core-v4-shell/rtl'}

# a module that is not there: with some of the options that the tests give to Verilator, $fatal is only a warning
GUARD = f'  if (L != {S} && L != {OTHER}) begin : g_guard  clock_250_wrong_number_of_stages u_guard ();  end\n'
# the programs of `circuits` that do not compile at 5 stages (they keep the results of random tests waiting for less than the core needs): no other may be skipped
SKIPPED = {0, 2, 4, 7, 9, 13, 14, 16, 18, 19, 20, 24, 25, 26, 27, 28, 29, 32, 34, 35, 36, 37, 38, 39, 40, 43, 44, 45, 48, 50, 54, 55, 56, 59}
DEFAULT = ('parameter int L = 14,', f'parameter int L = {S},')
BENCH = ('parameter int L = 4,', f'parameter int L = {S},')

CHANGES = {
    'core-v4/rtl/fnx4_core.sv': [DEFAULT, ('  localparam int U = ', GUARD + '  localparam int U = ')],
    'core-v4/rtl/fnx4_macchina.sv': [DEFAULT], 'core-v4/rtl/fnx4_passo.sv': [DEFAULT],
    'core-v4-shell/rtl/fnx4_per_cl.sv': [DEFAULT], 'core-v4-shell/rtl/fnx4_cl.sv': [DEFAULT],
    'core-v4-shell/rtl/fnx4_sizes.vh': [('`define FNX4_L 14', f'`define FNX4_L {S}')],
    'cl-v4-exchange/bench/cl_top.sv': [BENCH], 'exchange-shell/tests/cores_top.sv': [BENCH], 'scambio-pcim/bench/real_cores_top.sv': [BENCH],
    'core-v4/prove4.py': [
        ('CONF = [dict(NX=2, NY=2, L=4, DP=2), dict(NX=3, NY=2, L=3, DP=12, DT=3), dict(NX=1, NY=1, L=3, DP=1,',
         f'CONF = [dict(NX=2, NY=2, L={S}, DP=2), dict(NX=3, NY=2, L={S}, DP={S + 8}, DT=3), dict(NX=1, NY=1, L={S}, DP=1,'),      # the second one keeps DP >= L + 8
        ('dict(NX=4, NY=3, L=14, DP=2), dict(NX=2, NY=3, L=7, DP=3, CN=2)', f'dict(NX=4, NY=3, L={S}, DP=2), dict(NX=2, NY=3, L={S}, DP=3, CN=2)'),
        ('LONTANI = dict(NX=2, NY=1, L=3,', f'LONTANI = dict(NX=2, NY=1, L={S},'), ('LENTI = dict(NX=2, NY=1, L=3,', f'LENTI = dict(NX=2, NY=1, L={S},'),
        ('SENZA = dict(NX=2, NY=2, L=4,', f'SENZA = dict(NX=2, NY=2, L={S},'), ('GRANDE = dict(NX=12, NY=8, L=14,', f'GRANDE = dict(NX=12, NY=8, L={S},'),
        ('[(caso_attimo_avvio, (3, LONTANI))]', '[(caso_attimo_avvio, (s, LONTANI)) for s in (3, 0, 1, 2)]'),
        ("(3, 'ADD', dict(rd=11, a=10, b=1)), (17, 'XSEND', dict(slot=0, a=11))]", f"({S}, 'ADD', dict(rd=11, a=10, b=1)), (17, 'XSEND', dict(slot=0, a=11))]"),
        ("voci=[dict(casella=0, uscita=['o', 0])])], Q=4, vcpl=20,", f"voci=[dict(casella=0, uscita=['o', 0])])], Q=4, vcpl={17 + S},"),       # the last value still on its way, as with 3 stages and 20
        ('F=8, NX=2, NY=2, L=4, registri=10', f'F=8, NX=2, NY=2, L={S}, registri=10')],
    # whether a stop that does not wait for the delivery is seen depends on the instant, so on the seed: with 3 stages the seed 3 sees it, with 5 the seeds 0, 1 and 2 (11 of the first 30)
    'core-v4/guasti4.py': [('PROVE += [(P.caso_attimo_avvio, (3, P.LONTANI), {})]', 'PROVE += [(P.caso_attimo_avvio, (s, P.LONTANI), {}) for s in (3, 0, 1, 2)]')],
    'core-v4-shell/prove_cl4.py': [('CONF = [dict(NX=2, NY=2, L=4), dict(NX=3, NY=2, L=14)]', f'CONF = [dict(NX=2, NY=2, L={S}), dict(NX=3, NY=2, L={S})]'),
                                   ('GRANDE = dict(NX=8, NY=8, L=14,', f'GRANDE = dict(NX=8, NY=8, L={S},')],
    'core-v4-shell/banco/cl4.py': [("'-GL=4'", f"'-GL={S}'")],
    'cl-v4-exchange/bench/bridge.py': [("'-GL=4'", f"'-GL={S}'")],
    # the three more of caso_attimo_avvio, above. And `e_piena`, a full queue: before the first start the pointers are the garbage of the power-on, and 256 places are "full" with other
    # garbage than 512. Like the pointers, it is compared from the first start on. It can happen at every number of stages: here it did, in one program of 2,045
    'cl-v4-exchange/bench/core_alone.py': [('PROGRAMS = 2022 ', 'PROGRAMS = 2025 '), ("           (' || xf[row % XF] != u_before.xf[row % XF]', '')]",
        "           ('    if (e_piena != b_e_piena) ', '    if (started && e_piena != b_e_piena) '),\n           (' || xf[row % XF] != u_before.xf[row % XF]', '')]")],
    'cl-v4-clock/run_tests.py': [("('circuits', 0), ('circuits', 1),", "('circuits', 3), ('circuits', 1),")],                    # the 0 is one of SKIPPED
    'cl-v4-exchange/bench/mailbox_net.py': [('fnx4_core_before #(.P(64)', f'fnx4_core_before #(.L({S}), .P(64)')],       # the frozen core next to ours: it would keep its 14
    'cl-v4-exchange/bench/cl_cores.py': [
        ('SIZES = [dict(NX=2, NY=2, L=4, DP=3, DT=2), dict(NX=3, NY=2, L=14,', f'SIZES = [dict(NX=2, NY=2, L={S}, DP=3, DT=2), dict(NX=3, NY=2, L={S},'),
        ('LARGE = dict(NX=8, NY=8, L=14,', f'LARGE = dict(NX=8, NY=8, L={S},'), ('TODAY = dict(L=14,', f'TODAY = dict(L={S},'),
        ('MASKED = dict(NX=4, NY=2, L=14,', f'MASKED = dict(NX=4, NY=2, L={S},'), ('NX=4, NY=2, L=14, W=32768)', f'NX=4, NY=2, L={S}, W=32768)', 2),
        ('want = dict(NX=2, NY=1, L=5,', f'want = dict(NX=2, NY=1, L={OTHER},'), (re.compile(r'^SKIPPED = \{.*\}$', re.M), f'SKIPPED = {sorted(SKIPPED)}'.replace('[', '{').replace(']', '}'))],
}


def change(text, changes, name):
    for old, new, *times in changes:
        n = len(old.findall(text)) if isinstance(old, re.Pattern) else text.count(old)
        if n != (times or [1])[0]:
            raise SystemExit(f'{name}: this text is there {n} times, not {(times or [1])[0]}: {old}')
        text = old.sub(lambda _m: new, text) if isinstance(old, re.Pattern) else text.replace(old, new)
    return text


def main():
    a = argparse.ArgumentParser()
    a.add_argument('folder')
    a.add_argument('--keep-stages', action='store_true')
    a.add_argument('--rtl')
    a = a.parse_args()
    to = os.path.abspath(a.folder)
    if os.path.exists(to):
        if os.listdir(to) and not os.path.exists(os.path.join(to, MARK)):
            sys.exit(f'{to} is there and is not a copy made by this program')
        shutil.rmtree(to)
    os.makedirs(to)
    open(os.path.join(to, MARK), 'w').close()
    # the files that git knows, as they are now, also those not committed yet
    names = [x for x in subprocess.run(['git', '-C', ROOT, 'ls-files', '-z'], capture_output=True, check=True).stdout.split(b'\0') if x and os.path.exists(os.path.join(os.fsencode(ROOT), x))]
    tar = subprocess.run(['tar', '-C', ROOT, '-c', '--null', '-T', '-', '-f', '-'], input=b'\0'.join(names), stdout=subprocess.PIPE, check=True).stdout
    subprocess.run(['tar', '-C', to, '-xf', '-'], input=tar, check=True)
    lab = os.path.join(to, 'lab', 'rtl-fpga')
    if a.rtl:
        new = sorted(x for x in os.listdir(a.rtl) if x.endswith('.sv'))
        if not new or set(new) - set(RTL):
            sys.exit(f'{a.rtl}: {new}; the files that can take the place of a real one are {sorted(RTL)}')
        if os.path.abspath(a.rtl) == os.path.join(HERE, 'rtl'):      # the new files: the whole graft, with the faults that look for their lines
            graft.graft(lab)
        for f in new:
            shutil.copy(os.path.join(a.rtl, f), os.path.join(lab, RTL[f], f))
    if not a.keep_stages:
        for name, changes in CHANGES.items():
            path = os.path.join(lab, name)
            with open(path, encoding='utf-8') as f:
                text = f.read()
            with open(path, 'w', encoding='utf-8') as f:
                f.write(change(text, changes, name))
    # the tests of the exchange check that the circuit is the one of their list: in the copy it is another one, on purpose
    subprocess.run([sys.executable, os.path.join(lab, 'cl-v4-exchange', 'make_rtl.py')], check=True, stdout=subprocess.DEVNULL)
    print(f'{to}: {len(names)} files, ' + ('the stages of today' if a.keep_stages else f'{S} stages everywhere') + (f', with {", ".join(new)} from {a.rtl}' if a.rtl else ''))


if __name__ == '__main__':
    main()
