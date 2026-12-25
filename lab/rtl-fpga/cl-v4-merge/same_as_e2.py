#!/usr/bin/env python3
"""The four files of the circuit in their real folders are those that E2 proved (`cl-v4-exchange/rtl/` at commit b1b6b9a1), comments aside.
   same_as_e2.py [--at COMMIT]      rc 1 if they differ. --at: the real files as they were at that commit. After K1, which changes the core and the
                                    top on purpose, the commit is the one of the carry-back
What is compared is the text of the code, word by word: spaces, line ends and comments do not count, everything else does.
It also says that the frozen copies in `cl-v4-exchange/frozen/` are still the ones of that commit, byte by byte, and tries itself on a changed text."""
import argparse
import os
import re
import subprocess
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.normpath(os.path.join(HERE, '..', '..', '..'))
LAB, E2 = 'lab/rtl-fpga', 'b1b6b9a1'
REAL = {'fnx4_core.sv': 'core-v4/rtl', 'fnx4_per_cl.sv': 'core-v4-shell/rtl', 'fnx4_cl.sv': 'core-v4-shell/rtl', 'fnx_cl_f2.sv': 'core-v4-shell/rtl'}
BEFORE = ('fnx4_core.sv', 'fnx4_per_cl.sv', 'fnx4_cl.sv')
STRING = r'"(?:\\.|[^"\\\n])*"'
OPERATORS = ('<<<=', '>>>=', '===', '!==', '==?', '!=?', '<<<', '>>>', '<<=', '>>=', '<->', '|->', '|=>', '&&&', '->>', '==', '!=', '<=', '>=', '&&', '||', '<<', '>>', '->', '+:', '-:', '+=', '-=',
             '*=', '/=', '%=', '&=', '|=', '^=', '**', '++', '--', '::', '~&', '~|', '~^', '^~', '##', '.*', "'{", '(*', '*)')
WORD = re.compile('|'.join((STRING, r"[\w$`]+(?:'[sS]?[bodhBODH][\w?]+)?", r"'[sS]?[bodhBODH]?[\w?]+", *map(re.escape, OPERATORS), r'\S')))


def code(text):
    """without comments"""
    return re.sub(rf'({STRING})|//[^\n]*|/\*.*?\*/', lambda m: m[1] or ' ', text, flags=re.S)


def words(text):
    return WORD.findall(code(text))


def at(commit, path):
    return subprocess.run(['git', '-C', ROOT, 'show', f'{commit}:{path}'], capture_output=True, check=True).stdout


def here(path):
    with open(os.path.join(ROOT, path), 'rb') as f:
        return f.read()


def first_difference(a, b):
    """None, or a few words around the first place where they differ"""
    if a == b:
        return None
    i = next((i for i, (x, y) in enumerate(zip(a, b)) if x != y), min(len(a), len(b)))
    return f'E2 has "{" ".join(a[max(0, i - 6):i + 6])}", the real file "{" ".join(b[max(0, i - 6):i + 6])}"'


def main():
    a = argparse.ArgumentParser()
    a.add_argument('--at', metavar='COMMIT')
    a = a.parse_args()
    bad = 0
    for name, folder in REAL.items():
        proved = words(at(E2, f'{LAB}/cl-v4-exchange/rtl/{name}').decode())
        path = f'{LAB}/{folder}/{name}'
        text = (at(a.at, path) if a.at else here(path)).decode()
        why = first_difference(proved, words(text))
        print(f'{"DIFFERENT" if why else "same     "} {path}: ' + (why or f'{len(proved)} words of code'))
        bad += bool(why)
        # would it notice? a comment more is nothing, one character of code is something
        if not why:
            text = code(text)
            i = text.rindex('endmodule')
            for change, seen in ((text[:i] + '// a comment\n/* another; */ ' + text[i:], False), (text[:i] + ' ; ' + text[i:], True), (text.replace('<=', '=', 1), True), (text.replace('[', '[1+', 1), True)):
                assert bool(first_difference(proved, words(change))) == seen, f'{name}: this program would not notice a change'
    for name in REAL:
        if here(f'{LAB}/cl-v4-exchange/frozen/e2/{name}') != at(E2, f'{LAB}/cl-v4-exchange/rtl/{name}'):
            bad += 1
            print(f'CHANGED   frozen/e2/{name}')
    for name in BEFORE:
        if here(f'{LAB}/cl-v4-exchange/frozen/before/{name}') != at(E2, f'{LAB}/{REAL[name]}/{name}'):
            bad += 1
            print(f'CHANGED   frozen/before/{name}')
    print('NOT THE CIRCUIT OF E2' if bad else 'the real files are the circuit that E2 proved, and the frozen copies have not changed')
    sys.exit(bool(bad))


if __name__ == '__main__':
    main()
