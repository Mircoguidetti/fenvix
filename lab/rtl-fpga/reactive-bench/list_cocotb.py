"""Lists every place of a cocotb bench that writes a signal of the chip: the class, or the function outside classes.

usage: python -I list_cocotb.py CLONES REPO...   -> CSV on stdout: repo;file;unit;writes;waits
A write is `x.value = ...`, `x.value <= ...`, `x <= ...` as a statement, or a call of `.setimmediatevalue(...)`.
The bench files are only parsed, never imported.
"""
import ast
import pathlib
import sys

CALLS = {'setimmediatevalue'}
WAITS = {'RisingEdge', 'FallingEdge', 'Edge', 'ValueChange', 'ReadOnly', 'ReadWrite', 'Timer', 'ClockCycles', 'First', 'NextTimeStep'}


def writes(node):
    n = 0
    for x in ast.walk(node):
        if isinstance(x, (ast.Assign, ast.AugAssign)):
            targets = x.targets if isinstance(x, ast.Assign) else [x.target]
            n += sum(isinstance(t, ast.Attribute) and t.attr == 'value' for t in targets)
        elif isinstance(x, ast.Expr) and isinstance(x.value, ast.Compare) and isinstance(x.value.ops[0], ast.LtE):
            n += 1
        elif isinstance(x, ast.Call) and isinstance(x.func, ast.Attribute) and x.func.attr in CALLS:
            n += 1
    return n


def waits(node):
    return sum(isinstance(x, ast.Call) and getattr(x.func, 'id', getattr(x.func, 'attr', None)) in WAITS for x in ast.walk(node))


def main(root, repos):
    print('repo;file;unit;writes;waits')
    for repo in repos:
        top = pathlib.Path(root) / repo
        for path in sorted(top.rglob('*.py')):
            try:
                text = path.read_text()
                if 'myhdl' in text.lower():  # the old MyHDL benches of corundum
                    continue
                tree = ast.parse(text)
            except (SyntaxError, UnicodeDecodeError) as e:
                print(f'not read: {path}: {e}', file=sys.stderr)
                continue
            for node in tree.body:
                if isinstance(node, (ast.ClassDef, ast.FunctionDef, ast.AsyncFunctionDef)) and writes(node):
                    kind = 'class' if isinstance(node, ast.ClassDef) else 'def'
                    print(f'{repo};{path.relative_to(top)};{kind} {node.name};{writes(node)};{waits(node)}')


if __name__ == '__main__':
    main(sys.argv[1], sys.argv[2:])
