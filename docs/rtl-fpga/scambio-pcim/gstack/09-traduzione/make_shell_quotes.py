"""The pieces of code quoted in tests/patches.py and run_faults.py of exchange-shell, through the same tables of names. Everything else of the two files stays as it is.
   make_shell_quotes.py <old exchange-shell folder> <new exchange-shell folder>"""
import io
import os
import sys
import tokenize

import tables
import translate

BENCH = dict(BENCH='banco/banco.cpp', MEMORY='banco/memoria.h', DIRECT='banco/dirette.h', CORES_HR='banco/vera.cpp', CORES_TOP_HR='banco/vera_top.sv', CORES_SHELL='banco/vera.cpp')
FAULT = dict(T='rtl/exchange_ocl_tap.sv', S='rtl/exchange_skid.sv', W='rtl/exchange_shell.sv', C='host/exchange_platform.c')


def inner(t, f):
    q = t[:3] if t[:3] in ("'''", '"""') else t[0]
    return q + f(t[len(q):-len(q)]) + q


def patches(tokens):
    lst = None
    for i, t in enumerate(tokens):
        if t.type == tokenize.NAME and t.start[1] == 0:
            lst = t.string
        if lst in BENCH and t.type == tokenize.STRING:
            yield i, inner(t.string, lambda x, p=BENCH[lst]: translate.snippet(p, x))


def faults(tokens):
    kind = n = None
    for i, t in enumerate(tokens):
        if t.type == tokenize.NAME and t.string in FAULT and tokens[i - 1].string == '(':
            kind, n = t.string, 0
        elif kind and t.type == tokenize.STRING:
            n += 1
            if n in (2, 3):
                yield i, inner(t.string, lambda x: translate.snippet(FAULT[kind], x, tables.SHELL))
            if n == 4:
                kind = None


def main():
    for name, f in (('tests/patches.py', patches), ('run_faults.py', faults)):
        text = open(os.path.join(sys.argv[1], name), encoding='utf-8').read()
        tokens = list(tokenize.generate_tokens(io.StringIO(text).readline))
        start = [0]
        for x in text.split('\n'):
            start.append(start[-1] + len(x) + 1)
        for i, new in reversed(list(f(tokens))):
            a, b = (start[y - 1] + x for y, x in (tokens[i].start, tokens[i].end))
            text = text[:a] + new + text[b:]
        open(os.path.join(sys.argv[2], name), 'w', encoding='utf-8').write(text)


main()
