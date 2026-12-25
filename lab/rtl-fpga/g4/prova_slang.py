#!/usr/bin/env python3
"""P0 (PIANO-v4.md, phase 5): slang reads a wrapper as the simulator of a customer would, with the chip's module as the top
(mercato/guscio-slang/prova.py takes every module that nobody uses as a top, so the wrapper's placeholders too, which stop
there by design). The macro FNX_OTHER_SIMULATOR is defined: the user of a simulator that is not Verilator has to define it
(genera.py, OTHER) and to name the top. It passes only with 0 errors and 0 system functions that the standard does not
have (`$c`).
Usage: /home/claude/venv-slang/bin/python -I prova_slang.py TOP FILE.sv ...      (pyslang==9.1.0)
"""
import sys
import pyslang


def check(top, files):
    """-> (errors, unknown system functions, text)"""
    options = pyslang.CompilationOptions()
    options.topModules = {top}
    macros = pyslang.PreprocessorOptions()
    macros.predefines = ['FNX_OTHER_SIMULATOR=1']
    manager = pyslang.SourceManager()       # one for all: the messages read the text from it
    c = pyslang.Compilation(pyslang.Bag([options]))
    for f in files:
        c.addSyntaxTree(pyslang.SyntaxTree.fromFile(f, manager, pyslang.Bag([macros])))
    d = c.getAllDiagnostics()
    text = pyslang.DiagnosticEngine.reportAll(manager, d)
    return sum(x.isError() for x in d), text.count('[-Wunknown-sys-name]'), text


if __name__ == '__main__':
    if len(sys.argv) < 3:
        sys.exit('usage: prova_slang.py TOP FILE.sv ...')
    errors, unknown, text = check(sys.argv[1], sys.argv[2:])
    if errors or unknown:
        print(text[:4000])
    print(f'{sys.argv[1]}: errors {errors}, unknown system functions {unknown} -> {"NOT STANDARD" if errors or unknown else "ok"}')
    sys.exit(bool(errors or unknown))
