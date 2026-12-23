"""Writes the F2 top with the exchange in it, from the phase 3 top (fase3/f2/fnx_cl_f2.sv, not touched): the PCIM section of the AWS template
gives way to exchange_shell, and the OCL of fnx_cl hangs from it. Only for the lint of ports and widths; the core side is tied off.
   integration_top.py <output.sv>"""
import os
import re
import sys

import patches

SHELL = '''//=============================================================================
// PCIM and OCL: the exchange
//=============================================================================
  logic [31:0] ocl_awaddr, ocl_wdata, ocl_araddr, ocl_rdata;
  logic [3:0]  ocl_wstrb;
  logic [1:0]  ocl_bresp, ocl_rresp;
  logic        ocl_awvalid, ocl_awready, ocl_wvalid, ocl_wready, ocl_bvalid, ocl_bready, ocl_arvalid, ocl_arready, ocl_rvalid, ocl_rready;
  exchange_shell exchange (.clk(clk_main_a0), .rst_n(rst_n_qq),
    .tx_v(1'b0), .tx_pronto(), .tx_a('0), .tx_lotto('0), .tx_corsa('0), .tx_k('0), .tx_riga('0), .tx_ultima(1'b0), .tx_d('0),
    .cr_v(1'b0), .cr_pronto(), .cr_a('0), .cr_lotto('0),
    .rx_v(), .rx_pronto(1'b1), .rx_lotto(), .rx_corsa(), .rx_k(), .rx_riga(), .rx_ultima(), .rx_d(), .cred_v(), .cred_lotto(), .*);

'''
OCL = '''    .ocl_awaddr, .ocl_awvalid, .ocl_awready, .ocl_wdata, .ocl_wvalid, .ocl_wready, .ocl_bresp, .ocl_bvalid, .ocl_bready,
    .ocl_araddr, .ocl_arvalid, .ocl_arready, .ocl_rdata, .ocl_rresp, .ocl_rvalid, .ocl_rready,
'''


def once(pattern, text, new):
    text, n = re.subn(pattern, lambda _m: new, text, flags=re.S)
    if n != 1:
        raise SystemExit(f'fnx_cl_f2.sv: {pattern!r} found {n} times, not once')
    return text


text = open(os.path.join(patches.LAB, 'fase3', 'f2', 'fnx_cl_f2.sv'), encoding='utf-8').read()
text = once(r'//=+\n// PCIM\n//=+\n.*?(?=//=+\n// PCIS e OCL)', text, '')
text = once(r'    \.ocl_awaddr\(.*?\.ocl_rready\(ocl_cl_rready\),\n', text, OCL)
text = once(r'(?=  fnx_cl #\()', text, SHELL)
patches.write(sys.argv[1], text)
