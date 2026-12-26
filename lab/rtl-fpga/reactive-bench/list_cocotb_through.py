"""Lists the cocotb components that may drive the chip through another class: name or base class of a driver, no signal write of their own.

usage: python -I list_cocotb_through.py CLONES REPO...   -> CSV on stdout: repo;file;class;extends
It leaves out what list_cocotb.py already lists, the folders of tests and sequences, and symbolic links.
The bench files are only parsed, never imported.
"""
import ast
import pathlib
import re
import sys

sys.path.insert(0, str(pathlib.Path(__file__).parent))      # python -I leaves it out
from list_cocotb import writes

NAME = re.compile(r'(Driver|Master|Slave|Ram|Bfm|BFM|Responder|Flash|Source|Sink|Target|Controller|Port|Device|Mac|MacRx|Endpoint|Host'
                  r'|MasterWrite|MasterRead|SlaveWrite|SlaveRead|RamWrite|RamRead)$')
TESTS = re.compile(r'(^|/)(tests?|seq_lib)/|(^|/)tb/([^/]*/)?test_')


def main(root, repos):
    print('repo;file;class;extends')
    for repo in repos:
        top = pathlib.Path(root) / repo
        for path in sorted(top.rglob('*.py')):
            name = str(path.relative_to(top))
            if path.is_symlink() or TESTS.search(name):
                continue
            try:
                text = path.read_text()
                tree = ast.parse(text)
            except (SyntaxError, UnicodeDecodeError) as e:
                print(f'not read: {path}: {e}', file=sys.stderr)
                continue
            if 'myhdl' in text.lower():
                continue
            for node in tree.body:
                if not isinstance(node, ast.ClassDef) or writes(node):
                    continue
                bases = ','.join(ast.unparse(b) for b in node.bases)
                if NAME.search(node.name) or 'river' in bases:
                    print(f'{repo};{name};{node.name};{bases}')


if __name__ == '__main__':
    main(sys.argv[1], sys.argv[2:])
