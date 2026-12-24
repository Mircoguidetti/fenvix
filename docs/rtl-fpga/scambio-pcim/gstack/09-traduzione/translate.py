"""Writes the English C, C++ and SystemVerilog files of the exchange from the Italian ones, piece by piece: names from tables.py, comments and texts from texts_*.txt.
   translate.py <folder of the Italian lab/rtl-fpga> <output lab/rtl-fpga>
The code between a name and the next is never rewritten. faults.py, patches.py and run_faults.py quote pieces of code: snippet() translates those with the same tables."""
import os
import re
import sys

import lex
import tables

HERE = os.path.dirname(os.path.abspath(__file__))


def texts():
    out, f = {}, None
    for n in ('texts_rtl_host.txt', 'texts_bench.txt'):
        for x in open(os.path.join(HERE, n), encoding='utf-8').read().split('\n'):
            if x.startswith('## '):
                f = x[3:]
                out[f] = {}
            elif x:
                i, t = x.split(' ', 1)
                assert int(i) not in out[f], x
                out[f][int(i)] = t.replace('\\n', '\n') if t.startswith('/*') else t
    return out


def names(path):
    return dict(tables.ALL, **tables.FILE.get(path, {}))


def once(path, line, name):
    for (text, old), new in tables.ONCE.get(path, {}).items():
        if old == name and text in line:
            return new


def translate(path, text, table):
    """a whole file; `table`: index of the comment or text -> English"""
    nm, out, i, used = names(path), [], 0, set()
    pieces, pos = lex.lex(path, text), 0
    for k, t in pieces:
        if k in ('comment', 'text'):
            if i in table:
                assert t.count('\n') == table[i].count('\n') and t[:2] == table[i][:2] or k == 'text' and t[0] == table[i][0] == '"', (path, i, t, table[i])
                used.add(i)
            out.append(table.get(i, t))
            i += 1
        elif k == 'name':
            a = text.rfind('\n', 0, pos) + 1
            e = text.find('\n', pos)
            out.append(once(path, text[a:e], t) or nm.get(t, t))
        else:
            out.append(t)
        pos += len(t)
    assert used == set(table), (path, set(table) - used)
    return ''.join(out)


INCLUDES = {'"Vfnxs_scambio.h"': '"Vfnxs_exchange.h"', '"Vvera_top.h"': '"Vreal_cores_top.h"'}


def snippet(path, code, nm=None):
    """a piece of code of `path`, as written inside a Python text (backslash n is a new line)"""
    nm = nm or names(path)
    out = []
    for part in re.split(r'(\\n)', code):
        for k, t in lex.lex(path, part) if part and part != '\\n' else [('other', part)]:
            out.append(once(path, code, t) or nm.get(t, t) if k == 'name' else INCLUDES.get(t, t))
    return ''.join(out)


SHELL_COMMENTS = [('banco/vera_top.sv', 'bench/real_cores_top.sv'), ('vera.cpp', 'real_cores.cpp'), ('host.tutte', 'host.all')]


def shell(path, text):
    """a file of exchange-shell, already in English"""
    out = []
    for k, t in lex.lex(path, text):
        if k == 'name':
            t = tables.SHELL.get(t, t)
        elif k == 'comment':
            for a, b in SHELL_COMMENTS:
                t = t.replace(a, b)
            t = re.sub(r'\b(?:fnxs_|FNXS_)\w+', lambda m: tables.HOST.get(m[0], m[0]), t)
        out.append(t)
    return ''.join(out)


SHELL_FILES = ['host/exchange_platform.c', 'host/exchange_platform.h', 'rtl/exchange_shell.sv', 'rtl/exchange_ocl_tap.sv', 'tests/bench_top.sv', 'tests/cores_top.sv', 'tests/cores_sdk.h', 'tests/host_test.c',
               'tests/huge_pages_test.c']


# the only code that is added: the seed of a random run came from the Italian name of its family (trap 2 of the plan), and must stay the same
SEED = '''// The seed of a random run also comes from the name of its family. The families had other names: the seeds, and so the runs, are still those.
static std::string seed_name(const std::string &family) {
  static const std::map<std::string, std::string> before{%s};
  auto i = before.find(family); return i == before.end() ? family : i->second;
}
'''


def add_seed(text):
    """bench.cpp"""
    head, call = 'static Conf random_conf(', 'std::hash<std::string>{}(family)'
    assert text.count(head) == text.count(call) == 1
    pairs = ', '.join('{"%s", "%s"}' % (b, a) for a, b in tables.WORDS.items() if a not in ('dirette', 'durata'))
    return text.replace(call, 'std::hash<std::string>{}(seed_name(family))').replace(head, SEED % pairs + head)


def main():
    src, dst = sys.argv[1:3]
    table = texts()
    for a, b in tables.FILES.items():
        if a.endswith(('.sv', '.h', '.cpp')):
            t = open(os.path.join(src, 'scambio-pcim', a), encoding='utf-8').read()
            for old, new in tables.BEFORE.get(a, []):
                t, n = re.subn(old, new, t)
                assert n, old
            t = translate(a, t, table[a])
            if a == 'banco/banco.cpp':
                t = add_seed(t)
            p = os.path.join(dst, 'scambio-pcim', b)
            os.makedirs(os.path.dirname(p), exist_ok=True)
            open(p, 'w', encoding='utf-8').write(t)
    for f in SHELL_FILES:
        t = open(os.path.join(src, 'exchange-shell', f), encoding='utf-8').read()
        open(os.path.join(dst, 'exchange-shell', f), 'w', encoding='utf-8').write(shell(f, t))


if __name__ == '__main__':
    main()
