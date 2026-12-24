"""Lists every identifier of the exchange sources with the files that use it: python3 names.py lab/rtl-fpga/scambio-pcim"""
import collections, os, sys, lex
S = sys.argv[1].rstrip('/') + '/'      # lab/rtl-fpga/scambio-pcim
F=['rtl/fnxs_scambio.sv','rtl/fnxs_manda.sv','rtl/fnxs_ricevi.sv','rtl/fnxs_crc.svh','banco/vera_top.sv','host/fnxs_host.h','banco/memoria.h','banco/banco.cpp','banco/durata.h','banco/dirette.h','banco/vera.cpp','banco/vera.py','prove.py','guasti.py','rtl/genera_crc.py']
where=collections.defaultdict(set)
for f in F:
    for k,t in lex.lex(f,open(S+f).read()):
        if k=='name': where[t].add(os.path.basename(f)[:14])
g=collections.defaultdict(list)
for n in sorted(where): g[','.join(sorted(where[n]))].append(n)
for w in sorted(g): print(f'[{w}]',' '.join(g[w]))
