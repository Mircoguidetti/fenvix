#!/usr/bin/env python3
"""Verilog of the two chips that come as FIRRTL (Rocket with 64 cores and Gemmini), with the firtool options of the converter.
Run after installa-rocket.sh, rocket_generate.sh, gemmini/installa-gemmini.sh and gemmini_generate.sh.  Usage: python3 -I generate.py [CHIPS folder]"""
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path[:0] = [os.path.join(HERE, "..", "fase1", "fnxir"), os.path.join(HERE, "..", "fase1", "banco"), os.path.join(HERE, "..", "gemmini")]
import converti  # noqa: E402

CHIPS = sys.argv[1] if len(sys.argv) > 1 else "/home/claude/chips"
TOOLS = os.environ.get("DEST", "/home/claude/strumenti")
for name, fir, notes in (("rocket64", "src-rocket/gen-campaign/FnxRocketTop.fir", "src-rocket/gen-campaign/FnxRocketTop.anno.json"),
                         ("gemmini", "src-gemmini/gen-campaign/p.fir", "src-gemmini/gen-campaign/p.anno.json")):
    os.makedirs(os.path.join(CHIPS, name), exist_ok=True); out = os.path.join(CHIPS, name, "top.sv")
    converti._esegui(converti.comando_firtool(os.path.join(TOOLS, fir), os.path.join(TOOLS, notes), True, "-o", out))
    print(name, os.path.getsize(out), "bytes")
