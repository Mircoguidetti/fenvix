#!/usr/bin/env python3
"""The FNX-IR and the Verilog of a chip from its FIRRTL, as phase 1 does for Rocket (fase1/prova_rocket.py): the same firtool
options for both. genera.py takes the two (--fnx, --verilog); from the Verilog alone the converter needs more than 14 GB for
the small Rocket, because it reads the text of the whole circuit before each pass (converti.py, --mlir-print-ir-before-all).
The Verilog has SYNTHESIS defined in its first line, as in phase 1: the prints and the random first values go away, the
assertions do not (75 `assert` in the small Rocket, 370 in the large one). The FNX-IR has none: rapporto.json, the report of
the converter, goes to genera.py with --rapporto, which also counts them in the Verilog.
chip_sync.sv is the same chip with its few asynchronous resets read at the edge, as the FNX-IR v0 does (genera.py stops on the
other: that is FNX-IR v2, N5). The bench runs the two chips and the wrapper.
Usage: python -I fnx_da_firrtl.py FILE.fir FILE.anno.json OUT_FOLDER
"""
import json
import os
import re
import sys
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, '..', 'fase1', 'fnxir'))
import converti  # noqa: E402

fir, notes, out = sys.argv[1:]
os.makedirs(out, exist_ok=True)
sv = os.path.join(out, 'chip.sv')
converti._esegui(converti.comando_firtool(fir, notes, True, '-o', sv))
text = open(sv).read()
open(sv, 'w').write('`define SYNTHESIS\n' + text)
text, n = re.subn(r'always @\(posedge clock or posedge reset\)', 'always @(posedge clock)', text)
open(os.path.join(out, 'chip_sync.sv'), 'w').write('`define SYNTHESIS\n' + text)
mlir, info = converti.mlir_da_firrtl(fir, notes, ignora_sconosciute=True)
fnx, report = converti.converti_testo(mlir, 'firrtl')
open(os.path.join(out, 'chip.fnx'), 'w').write(fnx.testo())
json.dump(report, open(os.path.join(out, 'rapporto.json'), 'w'))
print(f'{fnx.nome}: {len(fnx.nodi)} operations, {len(fnx.regs)} registers, {len(fnx.mems)} memories; {info}')
print(f'chip_sync.sv: {n} blocks with the asynchronous reset made synchronous')
print(f'dropped: {report["scartate"]}; warnings: {report["avvisi"]}')
