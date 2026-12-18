"""Luce giro 4: scrive FnxTop, involucro di DigitalTop (chipyard) con UN clock e UN reset.

Nel DigitalTop di Parendi gli ingressi `clock` e `auto_..._uncore_clock` (e i due reset) sono lo stesso clock nel
chip vero (ChipTop li collega allo stesso generatore). Qui tutti gli ingressi il cui nome finisce in `clock` vanno a
`clock`, quelli che finiscono in `reset` a `reset`; le uscite di clock e reset restano scollegate, le altre porte
passano uguali. Uso: python3 involucro.py DigitalTop.sv > fnx_top.sv
"""
import re
import sys

testo = open(sys.argv[1]).read()
testa = re.search(r'module DigitalTop\((.*?)\);', testo, re.S).group(1)
porte, verso, largo = [], None, ''
for riga in testa.split('\n'):
    riga = riga.split('//')[0].strip().rstrip(',')
    if not riga:
        continue
    m = re.match(r'(input|output)\s*(\[[^\]]+\])?\s*(\w+)$', riga)
    if m:
        verso, largo, nome = m.group(1), m.group(2) or '', m.group(3)
    else:
        nome = re.match(r'(\w+)$', riga).group(1)
    porte.append((verso, largo, nome))
fuori, coll = ['  input clock,', '  input reset'], []
for verso, largo, nome in porte:
    if verso == 'input' and nome.endswith('clock'):
        coll.append(f'    .{nome}(clock)')
    elif verso == 'input' and nome.endswith('reset'):
        coll.append(f'    .{nome}(reset)')
    elif verso == 'output' and (nome.endswith('_clock') or nome.endswith('_reset')):
        coll.append(f'    .{nome}()')
    else:
        fuori[-1] += ','
        fuori.append(f'  {verso} {largo} {nome}'.replace('  ', ' ', 1) if largo else f'  {verso} {nome}')
        coll.append(f'    .{nome}({nome})')
print('module FnxTop(\n' + '\n'.join(fuori) + '\n);\n  DigitalTop dut (\n' + ',\n'.join(coll) + '\n  );\nendmodule')
