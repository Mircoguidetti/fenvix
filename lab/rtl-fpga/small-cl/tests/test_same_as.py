#!/usr/bin/env python3
"""shaped.same_as(): the parts of stuck that are done on GitHub are put together with what is here today, and must be of the same circuit, programs and questions. In a clone, a file of
every kind is changed after the commit of the logs, one at a time: which changes must stop `shaped.py stuck --new`, and which must not.
Usage: test_same_as.py      seconds; shaped.py is the one of this folder, also if it is not committed"""
import os
import shutil
import subprocess
import sys
import tempfile

HERE = os.path.dirname(os.path.abspath(__file__))


def in_clone():
    sys.path.insert(0, HERE)
    import shaped                                                              # it knows where shape.py is
    import shape
    commit = subprocess.run(['git', 'rev-parse', 'HEAD'], capture_output=True, text=True, check=True, cwd=HERE).stdout.strip()

    def refused(file, edit):
        path = os.path.join(shape.LAB, file)
        old = open(path, encoding='utf-8').read() if os.path.exists(path) else None
        new = edit(old)
        assert new != old, f'{file}: nothing to change'
        os.makedirs(os.path.dirname(path), exist_ok=True)
        try:
            open(path, 'w', encoding='utf-8').write(new)
            return bool(shaped.same_as(commit))
        finally:
            os.remove(path) if old is None else open(path, 'w', encoding='utf-8').write(old)
    more, new, by = lambda s: s + '\n# x\n', lambda s: 'x\n', lambda a, b: lambda s: s.replace(a, b)
    stuck, programs = 'f2-exchange-prep/tests/stuck.py', 'small-cl/tests/shape_programs.py'
    stop = [('fase3/rtl/fnx_nodo.sv', more), ('n4-memoria/banco-diviso/rf_diviso_rete256_lutram.v', more), ('core-v4/rtl/fnx4_passo.sv', more), ('scambio-pcim/rtl/fnxs_send.sv', more), ('core-v4/rtl/another.sv', new),
            ('core-v4/prove4.py', more), ('core-v4/modello/carica4.py', more), ('fase2/motore/isa.py', more), ('f2-exchange-prep/tests/programs.py', more), ('f2-exchange-prep/tests/record_replay.py', more),
            ('small-cl/shape.json', by('210', '211')), (stuck, by('if q not in seen]', 'if q not in asked]')), (stuck, by('worker(int(sys.argv[2]))', 'worker(int(sys.argv[2]) ^ 1)')), (programs, by('V=415', 'V=400')), (programs, by('N=384', 'N=96'))]
    go = [('core-v4-shell/aws/make_clock.py', more), (stuck, more), ('small-cl/tests/collect.py', more), (programs, lambda s: s + '\n\ndef another(programs, c):\n    return programs.long_lots(c)\n'), ('clock-250/results/another.txt', new)]
    wrong = [f'accepted: {f}' for f, edit in stop if not refused(f, edit)] + [f'refused: {f}' for f, edit in go if refused(f, edit)]
    why = shaped.same_as(commit)
    wrong += [f'refused as it is: {why}'] if why else []
    wrong += [] if shaped.same_as('0' * 40) else ['accepted: a commit that does not exist']
    print('\n'.join(wrong) or f'ok: {len(stop)} changes refused, {len(go)} accepted')
    return bool(wrong)


def main():
    if sys.argv[1:] == ['--in-clone']:
        return in_clone()
    root = subprocess.run(['git', 'rev-parse', '--show-toplevel'], capture_output=True, text=True, check=True, cwd=HERE).stdout.strip()
    with tempfile.TemporaryDirectory() as d:
        subprocess.run(['git', 'clone', '-q', '--shared', root, d], check=True)
        there = os.path.join(d, os.path.relpath(HERE, root))
        for x in ('shaped.py', 'test_same_as.py'):
            shutil.copy(os.path.join(HERE, x), there)
        return subprocess.run([sys.executable, os.path.join(there, 'test_same_as.py'), '--in-clone']).returncode


if __name__ == '__main__':
    sys.exit(main())
