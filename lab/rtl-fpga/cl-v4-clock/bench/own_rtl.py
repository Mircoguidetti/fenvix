"""make_rtl.py of this folder, under its own name: cl-v4-exchange has one too, and the modules of its bench import that one"""
import importlib.util
import os
import re

_path = os.path.normpath(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'make_rtl.py'))
_spec = importlib.util.spec_from_file_location('clock_make_rtl', _path)
make_rtl = importlib.util.module_from_spec(_spec)
_spec.loader.exec_module(make_rtl)


def frequency(rtl):
    """MHz, from the header the top reads"""
    return int(re.search(r'^`define FNXK_MHZ10 (\d+)$', open(os.path.join(rtl, 'fnxk_clock_cfg.vh'), encoding='utf-8').read(), re.M)[1]) / 10
