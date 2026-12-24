"""Writes the table of the 137 faults of faults.py from the Italian guasti.py: the pieces of code through the tables of names (translate.snippet), the descriptions from texts_faults.txt.
   make_faults.py <Italian guasti.py>     prints the entries, comments included"""
import os
import sys

import tables
import translate

HERE = os.path.dirname(os.path.abspath(__file__))


def quoted(t):
    if '"' in t and "'" not in t:
        return "'" + t.replace('\\', '\\\\').replace('\n', '\\n') + "'"
    return '"' + t.replace('\\', '\\\\').replace('\n', '\\n').replace('"', '\\"') + '"'


def main():
    text = open(sys.argv[1], encoding='utf-8').read()
    ns = {'__file__': sys.argv[1], '__name__': 'x'}
    exec(compile(text, sys.argv[1], 'exec'), ns)
    var = {ns[k]: k for k in ('M', 'R', 'S', 'HO')}
    new = open(os.path.join(HERE, 'texts_faults.txt'), encoding='utf-8').read().splitlines()
    body = text[text.index('G = [\n') + 6:text.index('\n]\n')].split('\n')
    assert len(body) == len(new) == len(ns['G']) + 11
    g = iter(ns['G'])
    for old, line in zip(body, new):
        assert (old.strip()[0] == '#') == (line[0] == '#')
        if line[0] == '#':
            print('    ' + line)
            continue
        e = next(g)
        path = e[0]
        code = [translate.snippet(path, x) for x in (e[1], e[2], *e[4:])]
        c = [quoted(x) for x in code]
        d = "'" + line + "'" if "'" not in line else '"' + line + '"'
        print(f'    ({var[path]}, {c[0]}, {c[1]}, {d}' + ''.join(', ' + x for x in c[2:]) + '),')


main()
