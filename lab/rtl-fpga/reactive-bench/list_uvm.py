"""Lists every UVM driver of a bench: each class that extends a class with `driver` or `drv` in its name.

usage: python -I list_uvm.py CLONES REPO...   -> CSV on stdout: repo;file;class;extends
Comments are blanked first. The files are only read, never compiled.
"""
import pathlib
import re
import sys

CLASS = re.compile(r'\bclass\s+(?:automatic\s+)?(\w+)\s*(?:#\s*\((?:[^()]|\([^()]*\))*\))?\s*extends\s+(?:\w+::)?(\w*(?:driver|drv)\w*)')


def main(root, repos):
    print('repo;file;class;extends')
    for repo in repos:
        top = pathlib.Path(root) / repo
        for path in sorted(p for p in top.rglob('*') if p.suffix in ('.sv', '.svh') and p.is_file()):
            text = re.sub(r'/\*.*?\*/|//[^\n]*', ' ', path.read_text(errors='replace'), flags=re.S)
            for m in CLASS.finditer(text):
                print(f'{repo};{path.relative_to(top)};{m[1]};{m[2]}')


if __name__ == '__main__':
    main(sys.argv[1], sys.argv[2:])
