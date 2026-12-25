#!/usr/bin/env python3
"""The files of the CL that the tests here use, and whether they are the ones the tests were run on.

They are the real ones, in core-v4/, core-v4-shell/, exchange-shell/, scambio-pcim/ and fase3/: nothing is generated here any more, and frozen/ is
not used for the CL. sources.txt lists every file of the CL and every file of the others that the tests use, with its sha256.

   make_rtl.py            writes the hashes of sources.txt
   make_rtl.py --check    rc 1 if a file is not the one of sources.txt, or if the list of the CL is not the one of the AWS commands (core-v4-shell/sorgenti.txt)"""
import hashlib
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
LAB = os.path.normpath(os.path.join(HERE, '..'))
SOURCES = os.path.join(HERE, 'sources.txt')
SHELL = 'core-v4-shell'
TOP = f'{SHELL}/rtl/fnx_cl_f2.sv'
SIZES, CLOCK = 'fnx4_sizes.vh', 'fnxk_clock_cfg.vh'                    # the two headers that say what a synthesis builds
HEADERS = (SIZES, CLOCK)
NOT_OF_AWS = {'core-v4/rtl/fnx4.vlt'}                                # for Verilator only

LIMITS = ('CP', 'XF', 'CN', 'NLOT', 'NAG', 'NRAC', 'NCON', 'NRIGHE', 'P')
EXCHANGE_NAMES = ('tx_v', 'tx_pronto', 'tx_a', 'tx_lotto', 'tx_corsa', 'tx_k', 'tx_riga', 'tx_ultima', 'tx_d', 'rx_v', 'rx_lotto', 'rx_corsa',
                  'rx_k', 'rx_riga', 'rx_ultima', 'rx_d', 'cr_v', 'cr_pronto', 'cr_a', 'cr_lotto', 'cred_v', 'cred_lotto')


def change(text, changes, name):
    """every text of `changes` must be there exactly once"""
    for old, new in changes:
        if text.count(old) != 1:
            raise SystemExit(f'{name}: this text is there {text.count(old)} times, not once:\n{old}')
        text = text.replace(old, new)
    return text


def sources():
    """[(path from lab/rtl-fpga, sha256, kind)], in the order of sources.txt"""
    return [(path, sha, kind) for kind, path, sha in (line.split() for line in open(SOURCES, encoding='utf-8') if line.strip() and line[0] != '#')]


def file(name, faulty=None):
    """the file of the CL with this name, one that it includes too; the one in the folder `faulty`, if it is there"""
    if faulty and not os.path.isdir(faulty):
        raise SystemExit(f'XCL_RTL: {faulty} is not a folder')         # or the tests would pass on the real circuit, without a word
    unknown = {*(os.listdir(faulty) if faulty else ())} - {os.path.basename(p) for p, _s, kind in sources() if kind != 'bench'}
    if unknown or faulty and not os.listdir(faulty):
        raise SystemExit(f'XCL_RTL: {sorted(unknown) or "nothing"} in {faulty}: no file of the CL that can be replaced has this name')
    path = os.path.join(faulty, name) if faulty else ''
    return path if path and os.path.exists(path) else next(os.path.join(LAB, p) for p, _s, kind in sources() if kind != 'bench' and os.path.basename(p) == name)


def cl_files(faulty=None):
    """the files of the CL in order, with full paths. `faulty`: a folder whose files take the place of the real ones with the same name, for the faults"""
    return [file(os.path.basename(p), faulty) for p, _s, kind in sources() if kind == 'cl']


def sha(path):
    return hashlib.sha256(open(os.path.join(LAB, path), 'rb').read()).hexdigest()


def check():
    """the list of what is not as it should be"""
    bad = [f'{p} has changed since these tests' for p, s, _k in sources() if sha(p) != s]
    ours = [p for p, _s, k in sources() if k == 'cl' and p not in NOT_OF_AWS]
    aws = [x.strip().removeprefix('lab/rtl-fpga/') for x in open(os.path.join(LAB, SHELL, 'sorgenti.txt'), encoding='utf-8') if x.strip() and x[0] != '#']
    if ours != [*(x for x in aws if not x.endswith('.svh')), TOP]:
        bad.append(f'the CL of sources.txt is not the one of {SHELL}/sorgenti.txt and {TOP}: {sorted(set(ours) ^ {*aws, TOP})}')
    return bad


if __name__ == '__main__':
    if sys.argv[1:] != ['--check']:
        lines = open(SOURCES, encoding='utf-8').read().splitlines()
        with open(SOURCES, 'w', encoding='utf-8') as f:
            for line in lines:
                if line.strip() and line[0] != '#':
                    line = ' '.join([*line.split()[:2], sha(line.split()[1])])
                f.write(line + '\n')
    wrong = check()
    print('\n'.join(wrong) or 'the files of the CL and of the tests: as they should be')
    sys.exit(bool(wrong))
