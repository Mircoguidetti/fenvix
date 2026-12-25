"""Does the converter still fill the memory if it reads only the first printed text? No file of the converter changes.

`converti.py` asks circt-verilog for the text before EVERY pass and keeps the first one. `luce-giro4/rocket/
converti_leggero.py` has a reader that stops circt-verilog at the second text. Here only that reader is used, without
the extra passes that converti_leggero.py adds, under converti.py (one clock) or converti2.py (--clock, reset
active low).

Usage: python3 -I light_convert.py 1|2 ARGUMENTS OF converti.py OR converti2.py
Prints the peak memory of this process and of the largest child.
"""
import os
import resource
import sys

LAB = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..')
sys.path[:0] = [os.path.join(LAB, d) for d in ('fase1/fnxir', 'n5-clock/fnxir2', 'luce-giro4/rocket')]
import converti  # noqa: E402

PASSES = list(converti.PASSI_CIRCT_OPT)
import converti_leggero  # noqa: E402,F401  (puts its reader in converti._esegui, and its passes: taken out below)

converti.PASSI_CIRCT_OPT = PASSES

if __name__ == '__main__':
    if sys.argv[1] == '2':
        import converti2 as chosen
    else:
        chosen = converti
    code = chosen.main(sys.argv[2:])
    for who, what in ((resource.RUSAGE_SELF, 'converter'), (resource.RUSAGE_CHILDREN, 'largest tool')):
        print(f'peak memory, {what}: {resource.getrusage(who).ru_maxrss / 1e6:.2f} GB')
    sys.exit(code)
