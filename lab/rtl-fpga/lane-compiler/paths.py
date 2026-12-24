"""Every module of other folders that the lane compiler uses, loaded from outside: none of those files is changed.

`percorsi` (compiler v4) goes first: two folders have a module called `isa`, and it makes sure that the right one is loaded.
"""
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
LAB = os.path.abspath(os.path.join(HERE, '..'))
DOCS = os.path.abspath(os.path.join(LAB, '..', '..', 'docs', 'rtl-fpga'))

sys.path.insert(0, os.path.join(LAB, 'compilatore-v4'))
import percorsi  # noqa: E402, F401

sys.path[1:1] = [os.path.join(LAB, *x) for x in (
    ('corsia-v4',), ('corsia-calendario',), ('corsia-calendario', 'registri'), ('corsia-lr10',), ('fase1', 'banco'), ('fase1',))]
if HERE in sys.path:
    sys.path.remove(HERE)
sys.path.insert(0, HERE)

import calendario  # noqa: E402, F401  (compiler phase 2: graph of nodes)
import calendario_corsia  # noqa: E402, F401  (first choice of the lane instructions)
import dividi  # noqa: E402, F401
import dividi4  # noqa: E402, F401
import fnx  # noqa: E402, F401
import fronte  # noqa: E402, F401
import interprete  # noqa: E402, F401
import modello_v5  # noqa: E402, F401  (contract checks and reference machine, isa = 5)
import morti  # noqa: E402, F401
import registri4  # noqa: E402, F401
import tempi  # noqa: E402, F401
from legalizza import CAMPI_REG as READ_FIELDS  # noqa: E402, F401

# the unchanged v4 model and loader: `modello_v5` replaces some classes inside its own private copies
MODEL4 = modello_v5.copia_privata(os.path.join(LAB, 'isa-v4', 'modello_v4.py'), 'modello_v4_plain')
LOADER4 = modello_v5.copia_privata(os.path.join(LAB, 'core-v4', 'modello', 'carica4.py'), 'carica4_plain')

ISA = modello_v5.ISA
LANE_ISA = modello_v5.K
TABLE4, LANE_TABLE = modello_v5.TAB4, modello_v5.TAB
