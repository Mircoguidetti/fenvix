#!/usr/bin/env python3
"""Writes rtl/fnx4_cl.sv and rtl/fnx_cl_f2.sv from the real ones of core-v4-shell/rtl/, which are never touched, and sources.txt.

Every change is a text of today, which must be there exactly once, and the new one. These lists are also what has to be carried into the
common files (docs/rtl-fpga/cl-v4-clock/).

   make_rtl.py            writes rtl/ and the hashes of sources.txt
   make_rtl.py --check    rc 1 if rtl/ is not what comes out, or if a file of another folder is not the one these tests were run on"""
import hashlib
import importlib.util
import os
import sys

sys.dont_write_bytecode = True
HERE = os.path.dirname(os.path.abspath(__file__))
LAB = os.path.normpath(os.path.join(HERE, '..'))
SOURCES = os.path.join(HERE, 'sources.txt')
_spec = importlib.util.spec_from_file_location('exchange_make_rtl', os.path.join(LAB, 'cl-v4-exchange', 'make_rtl.py'))
base = importlib.util.module_from_spec(_spec)
_spec.loader.exec_module(base)


class Between:
    """all the text from `start` (included) to `end` (excluded)"""

    def __init__(self, start, end):
        self.start, self.end = start, end


def change(text, changes, name):
    for old, new in changes:
        if isinstance(old, Between):
            if text.count(old.start) != 1:
                raise SystemExit(f'{name}: this text is there {text.count(old.start)} times, not once:\n{old.start}')
            i = text.index(old.start)
            old = text[i:text.index(old.end, i)]
        text = base.change(text, [(old, new)], name)
    return text


BRIDGE = [
    ('// Fatto da fai_ponte.py da fase3/rtl/fnx_cl.sv: non si cambia a mano.',
     '// Written by cl-v4-clock/make_rtl.py from core-v4-shell/rtl/fnx4_cl.sv: do not change it by hand. New: register 0x30 goes out, and\n'
     '// `write_ahead` comes in.\n// Fatto da fai_ponte.py da fase3/rtl/fnx_cl.sv.'),
    ('  input  logic          cred_v, input logic [15:0] cred_lotto,\n', '''  input  logic          cred_v, input logic [15:0] cred_lotto,
  output logic          o_rst_core,            // register 0x30, bit 0: who carries the lots must forget the ones of before
  input  logic          write_ahead,           // with the OCL write in progress: before it a PCIS write was waiting or not finished, out of our sight
'''),
    ('  logic rst_core;\n', '  logic rst_core;\n  assign o_rst_core = rst_core;\n'),
    ('  wire p_scrittura_in_corso = (ps == P_LIBERO && pcis_awvalid) || ps == P_WDATO || ps == P_WCORSIE || ps == P_BRESP;\n',
     '  wire p_scrittura_in_corso = (ps == P_LIBERO && pcis_awvalid) || ps == P_WDATO || ps == P_WCORSIE || ps == P_BRESP || write_ahead;\n'),
]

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


def shell(n):
    return f'cl_sh_dma_pcis_{n}' if n in FROM_CL else f'sh_cl_dma_pcis_{n}'


def rows(items, width, indent):
    return (',\n' + indent).join(', '.join(items[i:i + width]) for i in range(0, len(items), width))


PCIS = [n for _g, names in GROUPS for n in names]
CROSSING = f'''//=============================================================================
// The clock of the cores, and the passage between it and clk_main_a0 (cl-v4-clock/). Exchange and shell ports stay on clk_main_a0;
// names with x_ are the exchange's side, c_ the PCIS on the bridge's side, the ones without prefix the bridge's side
//=============================================================================
  logic         clk_core, clk_core_locked, mmcm_rst, rst_n_core, rst_core, write_ahead;
  fnxk_clock #(.CROSSING(CROSSING), .MULT(`FNXK_MULT), .DIV(`FNXK_DIV)) u_clock (
    .clk_main_a0(clk_main_a0), .clk_hbm_ref(clk_hbm_ref), .mmcm_rst(mmcm_rst), .clk_core(clk_core), .locked(clk_core_locked));

  logic [31:0]  x_ocl_awaddr, x_ocl_wdata, x_ocl_araddr, x_ocl_rdata;
  logic [1:0]   x_ocl_bresp, x_ocl_rresp;
  logic         x_ocl_awvalid, x_ocl_awready, x_ocl_wvalid, x_ocl_wready, x_ocl_bvalid, x_ocl_bready, x_ocl_arvalid, x_ocl_arready, x_ocl_rvalid, x_ocl_rready;
  logic         x_tx_v, x_tx_pronto, x_tx_ultima, x_rx_v, x_rx_pronto, x_rx_ultima, x_cr_v, x_cr_pronto, x_cred_v;
  logic [7:0]   x_tx_a, x_tx_riga, x_rx_riga, x_cr_a;
  logic [15:0]  x_tx_lotto, x_tx_corsa, x_rx_lotto, x_rx_corsa, x_cr_lotto, x_cred_lotto;
  logic [31:0]  x_tx_k, x_rx_k;
  logic [511:0] x_tx_d, x_rx_d;
  logic [15:0]  c_awid, c_bid, c_arid, c_rid;
  logic [63:0]  c_awaddr, c_araddr, c_wstrb;
  logic [7:0]   c_awlen, c_arlen;
  logic [2:0]   c_awsize, c_arsize;
  logic [1:0]   c_awburst, c_arburst, c_bresp, c_rresp;
  logic [511:0] c_wdata, c_rdata;
  logic         c_awvalid, c_awready, c_wlast, c_wvalid, c_wready, c_bvalid, c_bready, c_arvalid, c_arready, c_rlast, c_rvalid, c_rready;

  fnxk_crossing #(.CROSSING(CROSSING), .MHZ10(`FNXK_MHZ10), .NLOT(NLOT)) u_crossing (
    .clk_f(clk_main_a0), .rst_f_n(rst_n_qq), .clk_c(clk_core), .rst_c_n(rst_n_core), .locked(clk_core_locked), .mmcm_rst(mmcm_rst),
    {rows([f'.f_ocl_{n}(x_ocl_{n})' for n in OCL], 5, '    ')},
    {rows([f'.c_ocl_{n}(ocl_{n})' for n in OCL], 5, '    ')},
    .c_write_ahead(write_ahead), .c_rst_core(rst_core),
    {rows([f'.f_{n}({shell(n)})' for n in PCIS], 4, '    ')},
    {rows([f'.c_{n}(c_{n})' for n in PCIS], 6, '    ')},
    .f_rx_pronto(x_rx_pronto),
    {rows([f'.f_{n}(x_{n})' for n in LINKS], 6, '    ')},
    {rows([f'.c_{n}({n})' for n in LINKS], 6, '    ')});
'''

TOP = [
    ('// This is the top of the v4 machine, changed by hand from then on',
     '// Then cl-v4-clock/make_rtl.py, from core-v4-shell/rtl/fnx_cl_f2.sv: do not change it by hand. The bridge and the machine run on clk_core.\n'
     '// This is the top of the v4 machine, changed by hand from then on'),
    ('module fnx_cl_f2\n', '`include "fnxk_clock_cfg.vh"\nmodule fnx_cl_f2\n'),
    ('parameter int NRIGHE = 1024, parameter int P = 4096\n', 'parameter int NRIGHE = 1024, parameter int P = 4096,\n      parameter int CROSSING = `FNXK_CROSSING\n'),
    ('  exchange_shell u_exchange (.clk(clk_main_a0), .rst_n(rst_n_qq), .rx_pronto(1\'b1), .*);\n',
     CROSSING + '\n  exchange_shell u_exchange (.clk(clk_main_a0), .rst_n(rst_n_qq), .rx_pronto(x_rx_pronto),\n    '
     + rows([f'.{n}(x_{n})' for n in LINKS], 6, '    ') + ',\n    ' + rows([f'.ocl_{n}(x_ocl_{n})' for n in OCL], 5, '    ') + ', .*);\n'),
    ('    .clk(clk_main_a0), .rst_n(rst_n_qq),\n    .ocl_awaddr', '    .o_rst_core(rst_core), .write_ahead(write_ahead),\n    .clk(clk_core), .rst_n(rst_n_core),\n    .ocl_awaddr'),
    (Between('    .pcis_awid(', '    // la traccia serve solo'), '    ' + rows([f'.pcis_{n}(c_{n})' for n in PCIS], 5, '    ') + ',\n'),
]

GENERATED = {'fnx4_cl.sv': BRIDGE, 'fnx_cl_f2.sv': TOP}
OURS = ('fnxk_cross.sv', 'fnxk_control.sv', 'fnxk_flush.sv', 'fnxk_crossing.sv', 'fnxk_clock.sv')      # after the exchange, before the bridge
HEAD = '''# Every file of the CL with the clock of the cores apart, in the order in which the tools read them. From lab/rtl-fpga.
#   cl  goes to the tools      inc  included by a file of the CL      from  starting point of a generated file
# Written by make_rtl.py; `make_rtl.py --check` stops if a file of another folder changes.
'''


def generate(name):
    path = f'core-v4-shell/rtl/{name}'
    return change(open(os.path.join(LAB, path), encoding='utf-8').read(), GENERATED[name], path)


def listing():
    """[(kind, path from lab/rtl-fpga)] of sources.txt"""
    out = []
    for path, _sha, kind in base.sources():
        if kind not in ('cl', 'inc'):
            continue
        name = os.path.basename(path)
        if name == 'fnx4_cl.sv':
            out += [('cl', f'cl-v4-clock/rtl/{n}') for n in OURS]
        if name == 'fnx_cl_f2.sv':
            out.append(('inc', 'cl-v4-clock/rtl/fnxk_clock_cfg.vh'))
        out.append((kind, f'cl-v4-clock/rtl/{name}' if name in GENERATED else path))
    return out + [('from', f'core-v4-shell/rtl/{n}') for n in GENERATED]


def text_of_sources():
    return HEAD + ''.join(f'{k} {p}{"" if p.startswith("cl-v4-clock/") else " " + sha(p)}\n' for k, p in listing())


def cl_files(rtl=os.path.join(HERE, 'rtl')):
    """the files of the CL in order, with full paths; `rtl`: another folder with the files of ours, for the faults"""
    return [os.path.join(rtl, os.path.basename(p)) if p.startswith('cl-v4-clock/') else os.path.join(LAB, p) for k, p in listing() if k == 'cl']


def sha(path):
    return hashlib.sha256(open(os.path.join(LAB, path), 'rb').read()).hexdigest()


def check():
    bad = [f'rtl/{n} is not what make_rtl.py writes' for n in GENERATED if open(os.path.join(HERE, 'rtl', n), encoding='utf-8').read() != generate(n)]
    if open(SOURCES, encoding='utf-8').read() != text_of_sources():
        there, now = ([x for x in t.splitlines() if x[:1] != '#'] for t in (open(SOURCES, encoding='utf-8').read(), text_of_sources()))
        bad.append('sources.txt: a file of another folder has changed since these tests, or the list is another one: ' + (', '.join(dict.fromkeys(x.split()[1] for x in [*there, *now] if (x in there) != (x in now))) or 'its order, or its first lines'))
    return bad


if __name__ == '__main__':
    if sys.argv[1:] == ['--check']:
        wrong = check()
        print('\n'.join(wrong) or 'rtl/ and sources.txt: as they should be')
        sys.exit(bool(wrong))
    for n in GENERATED:
        with open(os.path.join(HERE, 'rtl', n), 'w', encoding='utf-8') as f:
            f.write(generate(n))
    with open(SOURCES, 'w', encoding='utf-8') as f:
        f.write(text_of_sources())
