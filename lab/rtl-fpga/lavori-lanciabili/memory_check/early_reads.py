"""Early memory reads (fase2/compilatore/anticipa.py) with a memory that does not start at 0.

Usage: python3 -I early_reads.py ROOT_OF_THE_REPOSITORY CHIP.fnx   (rom_reg.sv translated by fase1/fnxir/converti.py)
The interpreter runs the chip as written and after the early reads, with the memory at 0 and with four words in it.
"""
import sys

ROOT = sys.argv[1] + '/lab/rtl-fpga/'
sys.path[:0] = [ROOT + 'fase1/fnxir', ROOT + 'fase2/compilatore']
import anticipa  # noqa: E402
import fnx  # noqa: E402
import interprete  # noqa: E402

chip = fnx.leggi_testo(open(sys.argv[2]).read())
early, _names = anticipa.anticipa(chip)
for name, circuit in (('as written ', chip), ('early reads', early)):
    for words in ([0, 0, 0, 0], [0x11, 0x22, 0x33, 0x44]):
        s = interprete.Interprete(circuit)
        s.M[next(iter(s.M))] = list(words)
        out = []
        for _cycle in range(4):
            s.imposta({'we': 0, 'd': 0})
            out.append(s.valuta()['q'])
            s.fronte()
        print(name, 'memory', words, 'output', out)
