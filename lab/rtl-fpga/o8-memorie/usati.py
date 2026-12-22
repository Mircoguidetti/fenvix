"""Core usati davvero per FPGA dai programmi scritti da `misura.py`: il toro NX x NY può avere qualche posto in più di k, e il
riparto dei registri e lo spostamento di alberi (`registri.py`, `sposta.py`) possono usare anche quei posti.
In più, gli `XSEND` del core che ne ha di più: dicono quanto deve essere grande il buffer degli `XSEND` nel core (4.096 voci
nella versione di oggi, `fase3/rtl/fnx_core.sv` r. 31 e 289).
Uso: python3 -I usati.py CHIP CARTELLA_PROGRAMMI >> risultati/usati.tsv   (chip, forma, posti del toro, core con istruzioni:
massimo e minimo fra le FPGA, XSEND massimi in un core)"""
import collections
import glob
import json
import os
import struct
import sys

sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'fase2', 'motore'))
import isa as ISA  # noqa: E402

TAB = ISA.leggi_tabella()
for p in sorted(glob.glob(os.path.join(sys.argv[2], 'k*.fnxp.json'))):
    d = json.load(open(p))
    n = collections.Counter(c['fpga'] for c in d['core'] if c['lunghezza'])
    dati = open(p[:-len('json')] + 'bin', 'rb').read()
    parole = struct.unpack(f'<{len(dati) // 8}Q', dati)
    x = max(sum(ISA.decodifica(TAB, w)[0] == 'XSEND' for w in parole[c['inizio']:c['inizio'] + c['lunghezza']])
            for c in d['core'])
    print(sys.argv[1], os.path.basename(p)[:-len('.fnxp.json')], d['NX'] * d['NY'], max(n.values()), min(n.values()), x, sep='\t')
