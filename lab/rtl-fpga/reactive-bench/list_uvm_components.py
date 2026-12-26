"""Lists the UVM components that write signals without extending a driver class: list_uvm.py does not find them.

usage: python -I list_uvm_components.py CLONES REPO...   -> CSV on stdout: repo;file;class;extends
A class counts when it extends `uvm_component`, `uvm_agent` or a base called `..._component_base`, and assigns through a
virtual interface (a name with `vif` in it). Symbolic links are left out. The files are only read, never compiled.
"""
import pathlib
import re
import sys

COMMENT = re.compile(r'/\*.*?\*/|//[^\n]*', re.S)
CLASS = re.compile(r'\bclass\s+(?:automatic\s+)?(\w+)\b([^;]*);(.*?)\bendclass\b', re.S)
BASE = re.compile(r'\bextends\s+(?:\w+::)?(uvm_component|uvm_agent|\w+_component_base)\b')
WRITE = re.compile(r'^\s*(?:\w+\.)*\w*vif\w*(?:\.\w+|\[[^\]]*\])+\s*<?=[^=]', re.M)


def main(root, repos):
    print('repo;file;class;extends')
    for repo in repos:
        top = pathlib.Path(root) / repo
        for path in sorted(p for p in top.rglob('*.sv*') if p.suffix in ('.sv', '.svh') and p.is_file() and not p.is_symlink()):
            text = path.read_text(errors='replace')
            if '_component' not in text and 'uvm_agent' not in text:
                continue
            for name, head, body in CLASS.findall(COMMENT.sub(' ', text)):
                base = BASE.search(head)
                if base and WRITE.search(body):
                    print(f'{repo};{path.relative_to(top)};{name};{base[1]}')


if __name__ == '__main__':
    main(sys.argv[1], sys.argv[2:])
