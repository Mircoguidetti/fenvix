"""Compiler v4 as it is, with another seed of the split among the FPGAs and, with SPLIT_WEIGHT=words, a split that balances an estimate of the
16-bit instructions instead of the count of operations (the default, SPLIT_WEIGHT=ops, is the weight of the compiler).

Nothing of the compiler is changed on disk: `dividi_fpga.py` is read, the weight of an operation inside its vertex (1 today) is replaced in
memory (four small replacements: the weight, where it is computed, the default epsilon, the default seed of KaHyPar) and the module is
run again. Every other step is the compiler's own. With SPLIT_WEIGHT=ops the weight stays 1: the run must
then give the same split as the compiler alone (control).

Usage: [SPLIT_WEIGHT=ops|words] [SPLIT_EPSILON=0.03] [SPLIT_SEED=1] python weighted_split.py V4_ROOT <arguments of compila4.py>
  V4_ROOT: lab/rtl-fpga of the commit to use (run.sh takes it from git).
Weight `words`: 0 for a constant, otherwise the 16-bit words of the widest value the operation touches (result or arguments).
"""
import os
import sys

MODE = os.environ.get('SPLIT_WEIGHT', 'ops')
if len(sys.argv) < 3 or MODE not in ('ops', 'words'):
    sys.exit(__doc__)
V4 = os.path.abspath(sys.argv.pop(1))
sys.path.insert(0, os.path.join(V4, 'compilatore-v4'))
import compila4  # noqa: E402  (puts the other folders of the compiler in the path)
import dividi_fpga as DF  # noqa: E402

ONE = '            peso[v] += 1.0 / conta[j]\n'
LIST = '    lista = list(ops)\n'
EPS = 'epsilon=0.03'
SEED = 'seme=1, '


def words(g, lista):
    """estimated instructions of each operation, in the order of `lista`."""
    out = []
    for x in lista:
        name, width, args = g.nodi[x][:3]
        if name == 'const':
            out.append(0.0)
            continue
        widest = max([width] + [g.larghezze.get(a, 0) for a in args if not (name == 'memr' and a == args[0])])
        out.append(float(-(-widest // 16)))
    return out


def install():
    text = open(DF.__file__).read()
    assert text.count(ONE) == 1 and text.count(LIST) == 1 and text.count(EPS) == 1 and text.count(SEED) == 1, 'dividi_fpga.py is not the one this script knows'
    text = text.replace(ONE, '            peso[v] += OP_WEIGHT[j] / conta[j]\n').replace(LIST, LIST + '    OP_WEIGHT = WEIGHT(g, lista)\n')
    text = text.replace(EPS, 'epsilon=' + os.environ.get('SPLIT_EPSILON', '0.03'))
    text = text.replace(SEED, 'seme=' + str(int(os.environ.get('SPLIT_SEED', '1'))) + ', ')
    DF.WEIGHT = {'ops': lambda g, lista: [1.0] * len(lista), 'words': words}[MODE]
    exec(compile(text, DF.__file__, 'exec'), DF.__dict__)


if __name__ == '__main__':
    install()
    print(f'weighted_split: weight {MODE}, epsilon {os.environ.get("SPLIT_EPSILON", "0.03")}, seed of the split {os.environ.get("SPLIT_SEED", "1")}', flush=True)
    compila4.main()
