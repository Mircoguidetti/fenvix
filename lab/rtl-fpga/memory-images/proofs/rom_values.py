"""The four words of memory_check/rom_reg.sv, printed: 68, 51, 34, 17 with the image of the source, 1, 2, 3, 4 with the second one.

    python3 -I rom_values.py TREE WORK F       after prove_circuits.py TREE WORK rom_reg

0, 51, 34, 17 means that an early register does not start from the contents; 0, 0, 0, 0 that the contents have been lost.
Three compilers: the one of today, and by themselves the two of before that change 2 opens too: `phase2` is compila_fpga.py, `phase3` is compila_v2.py (1 FPGA only)."""
import os
import random
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path[:0] = [HERE]
import common  # noqa: E402

F = int(sys.argv[3])
sys.path.insert(0, os.path.join(os.path.abspath(sys.argv[1]), 'lab', 'rtl-fpga', 'compilatore-v4'))
import percorsi  # noqa: E402, F401
import compila4 as C  # noqa: E402
import compila_fpga  # noqa: E402
import dividi_fpga as DF  # noqa: E402
import fnx  # noqa: E402
import modello_rif as M  # noqa: E402
import veloce  # noqa: E402
sys.path.append(os.path.join(os.path.abspath(sys.argv[1]), 'lab', 'rtl-fpga', 'fase3', 'programmi'))
import compila_v2  # noqa: E402


def values(p, Machine):
    m, out = Machine(p), []
    for _ in range(4):
        m.scrivi_ingressi({n: 0 for n in p.ingressi})
        out.append(m.vcycle()['uscite']['q'])
    return out


def show(road, p, here):
    """the words with the image of the source and with the second one; True if they are wrong"""
    wrong = False
    for name, q in ('source', p), ('second', p.load_image('rom_reg.mem', os.path.join(here, 'B', 'four_b.hex')) if p.memories_with_images()[1].images else p):
        for machine in M.Macchina, veloce.Macchina:
            got = values(q, machine)
            wrong |= got != {'source': [68, 51, 34, 17], 'second': [1, 2, 3, 4]}[name]
            print(road + name, F, *got)
    return wrong


def main():
    here = os.path.join(os.path.abspath(sys.argv[2]), 'rom_reg')
    with open(os.path.join(here, 'v0.fnx'), encoding='utf-8') as h:
        f = fnx.leggi_testo(h.read(), images=True)
    for seed in range(40):
        doc, prog, _i = C.compila(f, F, C.Opzioni(2, 2, 1, (1,), (1,)), divisione=(lambda g: DF.dividi_fpga(g, F, a_caso=random.Random(seed))) if F > 1 else None)     # noqa: B023
        if F == 1 or any(n.startswith('anticipa/') for n in doc['registri']):
            break
    wrong = show('', M.Programma(doc, prog, images=True), here)
    for road, build in [('phase2 ', lambda: compila_fpga.compila_fpga(f, F, k=2))] + [('phase3 ', lambda: compila_v2.compila(f, k=2))] * (F == 1):
        doc, prog, _i = build()
        wrong |= show(road, M.Programma(doc, prog, images=True), here)
    common.loaded_from(sys.argv[1])
    return wrong


if __name__ == '__main__':
    sys.exit(main())
