#!/usr/bin/env python3
"""Test of the classes of fuzz_comb.py (same, order, unstable, stop_run, genera_stop): can they hide a defect? In the
wrapper of a seed a defect is put, and each run that is not that of the wrapper without it must be WRONG. Kinds of defect:
  SEED:VARIANT:NODE:REGISTER  one bit of a node of an output is wrong only when some bits of a register have the value N, for
                              N from 0 to 255
  SEED:VARIANT:early          the registers and the outputs change with `=` at the edge, not with `<=`: a bench that reads at
                              the edge can get the new value, and at the end of the instant every value is right
  SEED:VARIANT:stop           the wrapper stops at the ninth edge for no reason
  SEED:VARIANT:before:NODE    in a bench with a `force`, that makes the wrapper stop: a bit of a node of an output is wrong
                              until the stop; and the text of the right stop with another reason, and 11 units later
  SEED:VARIANT:right          no defect, a force that gives the value that the output has: the stop comes long after it, and
                              must be a stop_run
  SEED:VARIANT:swap           not in the wrapper but in its lines: the last two changes of an instant in the other order, so
                              that the instant ends with another value; one run for each instant that has two
The messages of genera.py are tried too (GENERA): its own proofs and Python errors must not be a genera_stop.
It exits with 1 if a run has another class, or if a defect is never seen.

Usage: prova_classi.py --work DIR [DEFECT ...]     (without defects, those of ALL; the seeds that DIR does not have are made
                                                    with fuzz_comb.py, about a minute each)
"""
import collections
import os
import re
import shutil
import subprocess
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import fuzz_comb as F  # noqa: E402
E = F.E
ALL = ['193:0:fnx_n_316:fnx_r_4', '334:0:fnx_n_442:fnx_r_7', '522:0:fnx_n_227:fnx_r_5', '193:0:early', '22:1:early', '554:2:early',
       '193:0:stop', '554:0:before:fnx_n_354', '522:2:before:fnx_n_227', '190:1:right', '193:0:swap', '522:1:swap', '554:1:swap']
FLAG = '  int fnx_bad; initial if (!$value$plusargs("BAD=%d", fnx_bad)) fnx_bad = -1;\n'


def lines(text):
    return '\n'.join(x for x in text.splitlines() if re.match(r'\d+ ', x))


GENERA = [      # (exit code, message, class)
    (1, 'genera.py: convertitore o FNX-IR: ErroreConversione: operazione sconosciuta llhd.prb alla riga MLIR 83 (J2)', 'genera_stop'),
    (1, "genera.py: output o0 is 96a2 in Verilator before the chip's `initial` blocks too, but it changes at time 0", 'genera_stop'),
    (1, "genera.py: convertitore o FNX-IR: ErroreConversione: Q5: controllo senza l'albero di Verilator (errore interno)", 'PROOF_STOP'),
    (1, 'genera.py: convertitore o FNX-IR: ErroreConversione: circt-opt è fallito (-11): Stack dump', 'PROOF_STOP'),
    (1, 'genera.py: confronto con Verilator a ingressi a caso: il chip in Verilator e il suo FNX-IR danno valori diversi', 'PROOF_STOP'),
    (1, 'genera.py: output o1 has 1 in Verilator at the end of time 0, 0 in the engine', 'PROOF_STOP'),
    (1, "genera.py: compilatore del motore: KeyError: 'n17'", 'GENERA_ERROR'),
    (1, 'genera.py: convertitore o FNX-IR: FileNotFoundError: isa.csv', 'GENERA_ERROR'),
    (1, 'Traceback (most recent call last):\nValueError: x', 'GENERA_ERROR'),
    (139, '', 'GENERA_ERROR')]


def swaps(text):
    """the text with the last two `change` lines of one instant in the other order, once for each instant that has two"""
    rows = text.splitlines()
    for i, x in enumerate(rows):
        a = x.split(' ', 2)
        before = [j for j in range(i) if rows[j].split(' ', 2)[:2] == a[:2]]
        if a[1:2] == ['change'] and before and rows[before[-1]] != x and not any(y.split(' ', 2)[:2] == a[:2] for y in rows[i + 1:]):
            yield '\n'.join([*rows[:before[-1]], x, *rows[before[-1] + 1:i], rows[before[-1]], *rows[i + 1:]])


def with_defect(text, where):
    if where in (['swap'], ['right']):
        return text, []
    if where == ['stop']:
        a = '  always @(posedge clk) begin\n    if (fnx_g == null)'
        assert text.count(a) == 1
        return text.replace(a, FLAG + '  int fnx_n = 0; always @(posedge clk) begin fnx_n = fnx_n + 1; if (fnx_n == 9 && fnx_bad == 0) $fatal(1, "guscio fz: no reason"); end\n' + a), range(1)
    if where != ['early']:
        node, wrong = (where[1], 'fnx_bad == 0') if where[0] == 'before' else (where[0], f'{where[1]}[7:0] == fnx_bad')
        text, n = re.subn(rf'(?m)^(  wire \[\d+:0\] {node} = )(.*);$', lambda m: f'{FLAG}{m[1]}({m[2]}) ^ ({wrong});', text)
        assert n == 1
        return text, range(1 if where[0] == 'before' else 256)
    i = text.index('  always @(posedge clk) begin\n    if (fnx_g == null)')
    j = text.index('\n  end\n', i)
    block, n = re.subn(r'(?m)^    ((?:if \(\w+\) )?)(\w+(?:\[\w+\])?) <= (fnx_t_\w+);$', r'    \1if (fnx_bad < 0) \2 <= \3; else \2 = \3;', text[i:j])
    assert n
    return text[:i] + FLAG + block + text[j:], range(1)


def one(work, name):
    seed, v, *where = name.split(':')
    if not os.path.exists(os.path.join(work, f's{seed}', 'gen', 'guscio_fz.sv')):
        # its exit code is 1 too when no variant is `same`; a wrapper that is not there stops the copy below
        subprocess.run([sys.executable, '-I', F.__file__, '--genera', os.path.join(E.HERE, 'genera.py'), '--work', work, '--seeds', f'{seed}:{seed}'])
    d = os.path.join(work, 'classes-' + name.replace(':', '-'))
    shutil.rmtree(d, ignore_errors=True)
    shutil.copytree(os.path.join(work, f's{seed}'), d)
    path = os.path.join(d, 'gen', 'guscio_fz.sv')
    text, values = with_defect(open(path).read(), where)
    open(path, 'w').write(text)
    lib = os.path.join(work, 'lib')
    b = subprocess.run(E.VL + ['-Mdir', 'obj', 'gen/guscio_fz.sv', 'gen/guscio_fz.cpp', *(os.path.join(E.HERE, x) for x in ('guscio_comune.cpp', 'nomi.cpp')),
                               f'tb{v}.sv', '-CFLAGS', f'-I{E.HERE}', '-CFLAGS', '-std=c++17', '-LDFLAGS', f'-L{lib}', '-LDFLAGS', '-lmotore',
                               '-LDFLAGS', f'-Wl,-rpath,{lib}'], capture_output=True, text=True, cwd=d)
    assert b.returncode == 0, b.stderr[-800:]
    real, known = E.build_run, {}

    def build_run(folder, what, *a):        # the runs of the chip are the same for each N
        if what not in known:
            kind, out = real(folder, what, *a)
            known[what] = kind, lines(out)
        return known[what]
    E.build_run = build_run
    chip, count = E.build_run(d, f'chip{v}', ['fz.v', f'tb{v}.sv'], [])[1], collections.Counter()
    for bad in range(-1, len(values)):
        x = subprocess.run([os.path.join(d, 'obj', 'Vtb'), f'+BAD={bad}'], capture_output=True, text=True, cwd=d)
        out = lines(x.stdout) if x.returncode == 0 else x.stdout + x.stderr
        got = lines(out), x.returncode
        kind = F.classify(d, int(v), chip, 'run' if x.returncode else 'ok', out)
        if where[0] == 'before' and bad < 0:    # the right stop, with another reason or later: not a stop_run
            for text in (re.sub(r'guscio fz: .*', 'guscio fz: no reason', out), re.sub(r'(?m)^\[(\d+)\] %Fatal', lambda m: f'[{int(m[1]) + 11}] %Fatal', out)):
                assert text != out
                count[F.classify(d, int(v), chip, 'run', text)] += 1
        if bad < 0:
            right, right_class = got, kind
        else:
            count['as without the defect' if got == right else kind] += 1
    for text in swaps(right[0]) if where == ['swap'] else []:
        count[F.classify(d, int(v), chip, 'ok', text)] += 1
    E.build_run = real
    print(f'{name}: without a defect {right_class}; runs with a defect {dict(count)}', flush=True)
    if where == ['right']:
        return right_class == 'stop_run'
    return right_class != 'WRONG' and set(count) <= {'as without the defect', 'WRONG'} and count['WRONG'] > 0


if __name__ == '__main__':
    assert sys.argv[1:2] == ['--work'] and len(sys.argv) > 2, __doc__
    os.makedirs(sys.argv[2], exist_ok=True)
    for code, message, cls in GENERA:
        assert F.genera_class(code, message) == cls, message
    ok = [one(os.path.abspath(sys.argv[2]), x) for x in sys.argv[3:] or ALL]
    print('every run that differs is WRONG' if all(ok) else 'NOT AS EXPECTED')
    sys.exit(not all(ok))
