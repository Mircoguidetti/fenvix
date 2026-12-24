"""Checks that the English version of cocotb-k0 (and what cocotb-k1 imports from it) does the same things as the Italian one.

  git worktree add /tmp/before 86e3ac6a      # the last commit with the Italian version
  python3 compare.py /tmp/before .           # from the root of the repository

- Python: same tree of the code, names one to one inside every function, same numbers in the texts under 200 characters (compare.py of runtime-host does it);
- awk and bash: the same lines, apart from the words of the table below, the comments and the messages (the pairs of messages are printed);
- the two series of measurements: same data under the translated names, and analysis.py and analysis.awk give the same numbers
  that analisi.py and analisi.awk gave.
- a text or keyword translated in one place is translated in the same way everywhere (KEEP has the exceptions, with the reason);
- the results of the new runs, saved in results/tests.txt (K0) and k1-6db27969.txt (K1, next to this file): the same rows as the ones of before.
  A file equal to the one of before is an error, a hand-translated copy is not noticed.
A name or a message left in Italian everywhere is not noticed: that is for the person who reads.
Then it prints the pairs of short texts, and the texts left as they were, to be read by a person. Exits with 1 if something differs."""
import os
import re
import subprocess
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.dont_write_bytecode = True
sys.path.insert(0, os.path.join(HERE, '..', '..', '..', 'runtime-host', 'gstack', '11-traduzione'))
import compare as C  # noqa: E402

LAB = 'lab/rtl-fpga'
PYTHON = {'cocotb-k0/banco.py': 'cocotb-k0/bench.py', 'cocotb-k0/test_pico.py': 'cocotb-k0/test_pico.py', 'cocotb-k0/k0.py': 'cocotb-k0/k0.py',
          'cocotb-k0/analisi.py': 'cocotb-k0/analysis.py', 'cocotb-k1/k1.py': 'cocotb-k1/k1.py', 'cocotb-k1/test_k1.py': 'cocotb-k1/test_k1.py'}
# whole words: variants of the measurements, tests, keys, names of awk and bash
WORDS = dict(line.split() for line in '''rtl-senza rtl-plain
rtl-banco_ts0 rtl-bench_ts0
rtl-banco rtl-bench
rtl-discesa rtl-falling
rtl-solo_clock rtl-clock_only
rtl-vuoto rtl-empty
puro pure
gus-base shell-base
gus-banco shell-bench
gus-solo_clock shell-clock_only
gus shell
variante variant
ripetizione repetition
secondi seconds
interno inside
carico load
fermo stop
riga row
nome name
vel speed
avvio startup
sc co
QUI HERE
PROGRAMMA PROGRAM
RAMO REPO
fissato pinned
lav work
costruisci build
prove test
prove.txt tests.txt
misura measure
senza-misura no-measure
misure.csv measures.csv
misure-prima.csv measures-first.csv
macchina.txt machine.txt
analisi.py analysis.py
analisi.awk analysis.awk
analisi.txt analysis.txt
analisi_awk.txt analysis_awk.txt'''.split('\n'))
# texts with more than one translation, each with its reason
KEEP = {}
# what the runs print
KEYS = dict(line.split(' = ') for line in '''cicli = cycles
accessi = accesses
scritture = writes
testo = text
fine = end
impronta = fingerprint
tutto = all_bits
vecchi = old
nuovi = new
fronti = edges
interno = inside
banco = bench
banco_discesa = bench_falling
traccia = trace
sonda = probe
sonda_tardi = probe_late
registra = record
conta_clock = count_clock
non_esiste = no_such_test
gus = shell
gus-base = shell-base
rotto = broken
sottile = subtle
istr = instr
atteso = expected
passato = passed
NessunTrap nessun trap in = NoTrap no trap in
K0 ERRORE = K0 ERROR
test eseguiti = tests run
chiesto = asked for
senza +FNXM = without +FNXM
si ferma = it stops
TUTTE LE PROVE TORNANO = ALL TESTS ARE AS EXPECTED'''.split('\n'))


def words(text, table):
    """every name of the table, whole, longest first, in one pass"""
    names = '|'.join(map(re.escape, sorted(table, key=len, reverse=True)))
    return re.sub(rf'(?<![\w/-])(?:{names})(?![\w-])', lambda m: table[m.group(0)], text)


def code(text, printed):
    """a script without comments and, for awk, with every printed text of more than one word blanked"""
    text = re.sub(r'(?m)(^|\s+)#(?!!).*$', '', text)
    if printed:
        text = re.sub(r'"[^"\n]*"', lambda m: m.group(0) if ' ' not in m.group(0) else '"' + ''.join(re.findall(r'[\d%.]+', m.group(0))) + '"', text)
    return [r for r in text.split('\n') if r.strip()]


def same(what, x, y):
    if x != y:
        C.problem(f'{what}: {[(p, q) for p, q in zip(x, y) if p != q][:4]}, {len(x)} and {len(y)} lines')
    print(f'{what}: {len(y)} lines compared')


def numbers(text):
    text = re.sub(r'modo|mode', '', text)
    return [re.findall(r'[-+]?\d[\d.]*%?', r) for r in text.split('\n')]


def output(*cmd):
    return subprocess.run(cmd, capture_output=True, text=True, check=True).stdout


def main():
    before, after = (os.path.join(os.path.abspath(p), LAB) for p in sys.argv[1:3])
    old, new = os.path.join(before, 'cocotb-k0'), os.path.join(after, 'cocotb-k0')
    read = C.read
    C.read = lambda folder, name: read(folder, name).replace('from banco import', 'from bench import')
    C.PY_FILES = PYTHON
    changed = C.compare_python(before, after)
    same('analysis.awk', code(words(read(old, 'analisi.awk').replace('^gus|', '^shell|'), WORDS), True), code(read(new, 'analysis.awk'), True))
    bash = [re.sub(r'echo "[^"]*"; exit|echo "(corse|scattered).*', 'echo', r) for f in ((old, 'rifai.sh'), (new, 'rerun.sh')) for r in ['\n'.join(code(read(*f), False))]]
    for a, b in ('analisi.awk', 'analysis.awk'), ('rifai.sh', 'rerun.sh'):
        x, y = ([m for r in code(read(d, f), False) if 'printf' not in r for m in re.findall(r'"[^"\n]*"', r) if ' ' in m] for d, f in ((old, a), (new, b)))
        if len(x) != len(y):
            C.problem(f'{b}: {len(y)} messages, before {len(x)}')
        print(f'messages of {b}:', *(f'  {p} -> {q}' for p, q in zip(x, y) if p != q), sep='\n')
    same('rerun.sh', [words(r.replace('/lav', '/work').replace('/fissato', '/pinned').replace('/misure-prima', '/measures-first').replace('/misure', '/measures').replace('/analisi', '/analysis')
                            .replace('/macchina', '/machine').replace('$QUI', '$HERE').replace('$PROGRAMMA', '$PROGRAM').replace('$RAMO', '$REPO'), WORDS)
                      for r in bash[0].split('\n')], bash[1].split('\n'))
    for n in '12':
        same(f'series {n}', words(read(old, f'risultati/misure-serie{n}.csv'), WORDS).split('\n'), read(new, f'results/measures-series{n}.csv').split('\n'))
        for tool, name, was in (['python3', '-I'], 'analysis.py', 'analisi'), (['awk', '-f'], 'analysis.awk', 'analisi_awk'):
            now = output(*tool, os.path.join(new, name), os.path.join(new, f'results/measures-series{n}.csv'))
            same(f'{name}, series {n}: numbers', numbers(read(old, f'risultati/{was}-serie{n}.txt')), numbers(now))
            same(f'{name}, series {n}: saved file', now.split('\n'), read(new, f'results/{name.replace(".py", "").replace(".", "_")}-series{n}.txt').split('\n'))
    for x, ys in C.texts.items():
        if len(ys) > 1 and ys != KEEP.get(x):
            C.problem(f'{x!r} has more than one translation: {sorted(map(str, ys))}')
    seconds = r"'inside': [\d.]+"
    for path, was in ((os.path.join(new, 'results/tests.txt'), os.path.join(old, 'risultati/prove.txt')),
                      (os.path.join(HERE, 'k1-6db27969.txt'), os.path.join(before, 'cocotb-k1/risultati/results-6db27969.txt'))):
        if not os.path.exists(path) or read('', path) == read('', was):
            C.problem(f'{path}: not redone with the new code')
            continue
        x, y = words(read('', was), KEYS), read('', path)
        if 'k1' in was:
            x = re.sub(r'(?<=\w\.)(\w+)', lambda m: KEYS.get(m.group(0), m.group(0)), x)
        same(path, re.sub(seconds, '', x).split('\n'), re.sub(seconds, '', y).split('\n'))
    print('left as they were:', sorted(x for x, ys in C.texts.items() if ys == {x} and isinstance(x, str) and re.search('[a-z]{3}', x) and len(x) < 60))
    for a, b in sorted((str(a), sorted(map(str, b))) for a, b in changed.items() if len(str(a)) < 60):
        print(f'  {a!r} -> {" / ".join(b)!r}')
    print(f'{len(C.problems)} differences')
    sys.exit(bool(C.problems))


if __name__ == '__main__':
    main()
