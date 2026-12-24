"""Writes a compiled program (NAME.fnxp.json/.bin) in the text form the C++ model reads. Usage: python export_program.py V4 NAME OUT.fnxm
V4: lab/rtl-fpga of the commit the program was compiled with."""
import sys
import os

sys.path.insert(0, os.path.join(sys.argv[1], 'fase3', 'modello'))
import esporta  # noqa: E402
import modello_rif  # noqa: E402

with open(sys.argv[3], 'w', encoding='utf-8') as h:
    h.write(esporta.testo(modello_rif.Programma.da_file(sys.argv[2])))
