"""Test 9, P0 and P1 on the wrappers with an asynchronous reset or several clocks, with and without --backdoor. P0: slang (a second reader)
finds no error in the wrapper. P1: its C side needs from outside only svdpi.h (g4/prova_simboli.sh). uvm-registers/prova_p0_p1.sh does the same
for the wrappers with one clock, that export three functions; here they are four. Usage: python3 -I prova_p0_p1.py NEW_FOLDER [WRAPPER...]"""
import os
import re
import subprocess
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import common as K  # noqa: E402

G4 = os.path.join(K.HERE, '..', 'g4')
SLANG = os.environ.get('FNX_SLANG', '/home/claude/venv-slang/bin/python')
N5 = os.path.join(K.N5, 'fnxir2', 'chip')
CHIPS = [('due', os.path.join(N5, 'due.v'), ['clka=2', 'clkb=6@1']), ('tre', os.path.join(N5, 'tre.v'), ['clka=2', 'clkb=6@1', 'clkc=10@2']),
         ('mix', os.path.join(K.HERE, 'chips', 'mix.v'), ['clk=2']), ('both', os.path.join(K.HERE, 'chips', 'both.v'), ['clk=2'])]


def main(folder, *wrappers):
    bad, asked, made = 0, {}, [os.path.abspath(x) for x in wrappers]
    for top, file, clocks in CHIPS:
        for more in ([], ['--backdoor']):
            d = os.path.join(folder, top + ('-names' if more else ''))
            rc, out = K.generate(d, top, [file], clocks, ['--senza-confronto', *more])
            if rc:
                print(f'WRONG {top}: {out[-400:]}')
                return 1
            made.append(d)
            asked[d] = more
    stubs = []
    for d in made:
        name = os.path.basename(d)
        sv = next(x for x in os.listdir(d) if re.fullmatch(r'guscio_.*\.sv', x))
        top = sv[7:-3]
        r = subprocess.run([SLANG, '-I', os.path.join(G4, 'prova_slang.py'), top, os.path.join(d, sv)], capture_output=True, text=True)
        bad += r.returncode != 0
        print(f'{"WRONG" if r.returncode else "ok"} P0 {name}: {(r.stdout.strip() or r.stderr).splitlines()[-1]}')
        text = open(os.path.join(d, sv[:-3] + '.cpp')).read()
        # the functions that the wrapper exports to the C are given here, empty: with the declarations of the C side itself
        exported = re.findall(r'export "DPI-C" function (\w+);', open(os.path.join(d, sv)).read())
        if len(exported) != (4 if '--backdoor' in asked.get(d, ()) else 0) and d in asked:     # else a wrapper without the access by name would pass
            print(f'WRONG {name}: {len(exported)} functions exported')
            bad += 1
        for f in exported:
            m = re.search(rf'\b(int|void) {f}\(([^)]*)\);', text)
            text += f'\nextern "C" {m[1]} {f}({m[2]}) {{ {"return 0;" if m[1] == "int" else ""} }}\n'
        if exported:
            text += '#include "uvm_hdl_fnx.cpp"\nextern "C" void m__uvm_report_dpi(int, const char *, const char *, int, const char *, int) {}\n'
        stubs.append(os.path.join(folder, 'c', name, 'gen'))
        os.makedirs(stubs[-1])
        with open(os.path.join(stubs[-1], f'guscio_{top}.cpp'), 'w') as fh:
            fh.write(text)
    r = subprocess.run(['bash', os.path.join(G4, 'prova_simboli.sh'), os.path.join(folder, 'p1'), *stubs], capture_output=True, text=True)
    print(r.stdout[-3000:] + r.stderr[-500:])
    print(f'P0: {len(made)} wrappers, {bad} wrong; P1: exit {r.returncode}')
    return int(bad > 0 or r.returncode != 0)


if __name__ == '__main__':
    K.main(main)
