#!/usr/bin/env python3
"""How many functions the table of the LUTs (32 entries) must hold, with and without `rich.normal`.     lut_table.py part0.pkl ...    (files of `measure.py --work`)
A LUT with a step gives the place of source d to the bits of the step: its function has to be written in an order where d does not count."""
import gc
import pickle
import sys

import rich  # first: the folders
import work_folder  # noqa: F401  (the classes inside the files)


def functions(W):
    out = set()
    for d in W.istr:
        if d['nome'] == 'LUT':
            t = W.tabella[d['f']]
            move = 'fld' in d and (d['fld'][0] == 'd' or not rich.d_is_free(t))
            out.add(min(rich.lut.permuta(t, p) for p in rich.orders(t)) if move else t)
    return len(out)


if __name__ == '__main__':
    gc.disable()
    for name in sys.argv[1:]:
        with open(name, 'rb') as f:
            W = pickle.load(f).W
        print(name.rsplit('/', 1)[-1], 'today', functions(W), 'fused as it is', functions(rich.F.fuse(W)[0]), 'fused after `normal`', functions(rich.fused(W)[0]), flush=True)
