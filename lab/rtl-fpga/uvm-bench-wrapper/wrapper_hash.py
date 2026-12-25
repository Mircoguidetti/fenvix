"""Hashes of a generated wrapper, to say if two of them are the same. Usage: python3 -I wrapper_hash.py WRAPPER_DIR
The engine program as it is; the SystemVerilog without its comment lines (they hold the text of the random comparison and the list of
what was accepted) and without the folder of the program; the C++ without the folder."""
import hashlib
import re
import sys

d = sys.argv[1]
engine = open(f'{d}/FnxTop.fnxm', 'rb').read()
sv = open(f'{d}/guscio_FnxTop.sv').read()
cpp = open(f'{d}/guscio_FnxTop.cpp').read()
folder = re.compile(r'"[^"\n]*/FnxTop\.fnxm"')
if len(folder.findall(sv)) != 1:
    sys.exit('the wrapper does not name its program once')
sv = '\n'.join(x for x in folder.sub('"FnxTop.fnxm"', sv).split('\n') if not x.lstrip().startswith('//'))
print('wrapper', *(f'{n} {hashlib.sha256(x).hexdigest()[:16]}' for n, x in
                   (('engine-program', engine), ('systemverilog', sv.encode()), ('c++', folder.sub('', cpp).encode()))))
