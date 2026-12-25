#!/usr/bin/env python3
"""The files of the CL for the tests of this folder, and the names of the signals of the crossing.

The circuit is the real one, in core-v4-shell/rtl/ and in the folders of ../cl-v4-exchange/sources.txt: nothing is generated here. Whether the files
are the ones the tests were run on is said by ../cl-v4-exchange/make_rtl.py; here, whether frozen/ is still the circuit before the graft.
   make_rtl.py --check      rc 1 if something has changed"""
import hashlib
import importlib.util
import os
import sys

sys.dont_write_bytecode = True
HERE = os.path.dirname(os.path.abspath(__file__))
LAB = os.path.normpath(os.path.join(HERE, '..'))
SHELL = os.path.join(LAB, 'core-v4-shell')
RTL = os.path.join(SHELL, 'rtl')                                     # the crossing, the bridge and the top
FROZEN = {'fnx4_cl.sv': '63e5444724a72a8b29177f2dcaa11fa39d4bc2c7e1cb49f16213dfd0d5473ffd', 'fnx_cl_f2.sv': '85feef37495105cc234c8122c35e508a3ecceabae7c62473e55187dfb1a059d0'}
_spec = importlib.util.spec_from_file_location('exchange_make_rtl', os.path.join(LAB, 'cl-v4-exchange', 'make_rtl.py'))
base = importlib.util.module_from_spec(_spec)
_spec.loader.exec_module(base)

GROUPS = (                                     # signals of the crossing: (prefix of the port, names of the channel)
    ('aw', ('awid', 'awaddr', 'awlen', 'awsize', 'awburst', 'awvalid', 'awready')),
    ('w', ('wdata', 'wstrb', 'wlast', 'wvalid', 'wready')),
    ('b', ('bid', 'bresp', 'bvalid', 'bready')),
    ('ar', ('arid', 'araddr', 'arlen', 'arsize', 'arburst', 'arvalid', 'arready')),
    ('r', ('rid', 'rdata', 'rresp', 'rlast', 'rvalid', 'rready')))
FROM_CL = ('awready', 'wready', 'bid', 'bresp', 'bvalid', 'arready', 'rid', 'rdata', 'rresp', 'rlast', 'rvalid')
OCL = ('awaddr', 'awvalid', 'awready', 'wdata', 'wvalid', 'wready', 'bresp', 'bvalid', 'bready', 'araddr', 'arvalid', 'arready', 'rdata', 'rresp', 'rvalid', 'rready')
LINKS = ('tx_v', 'tx_pronto', 'tx_a', 'tx_lotto', 'tx_corsa', 'tx_k', 'tx_riga', 'tx_ultima', 'tx_d', 'cr_v', 'cr_pronto', 'cr_a', 'cr_lotto',
         'rx_v', 'rx_lotto', 'rx_corsa', 'rx_k', 'rx_riga', 'rx_ultima', 'rx_d', 'cred_v', 'cred_lotto')
PCIS = [n for _g, names in GROUPS for n in names]


def shell(n):
    return f'cl_sh_dma_pcis_{n}' if n in FROM_CL else f'sh_cl_dma_pcis_{n}'


def cl_files(rtl=RTL):
    """the files of the CL in order, with full paths; `rtl`: a copy of core-v4-shell/rtl/ in place of the real one, for the faults"""
    ours = 'core-v4-shell/rtl/'
    return [os.path.join(rtl, p.removeprefix(ours)) if p.startswith(ours) else os.path.join(LAB, p) for p, _s, kind in base.sources() if kind == 'cl']


def before_files():
    """the CL before the graft: the two files of frozen/ and none of the crossing"""
    return [os.path.join(HERE, 'frozen', n) if (n := os.path.basename(p)) in FROZEN else p for p in cl_files() if not os.path.basename(p).startswith('fnxk_')]


def check():
    return base.check() + [f'frozen/{n} is not the circuit before the graft' for n, sha in FROZEN.items()
                           if hashlib.sha256(open(os.path.join(HERE, 'frozen', n), 'rb').read()).hexdigest() != sha]


if __name__ == '__main__':
    wrong = check()
    print('\n'.join(wrong) or 'the files of the CL, of the tests and of frozen/: as they should be')
    sys.exit(bool(wrong))
