"""Fa fnx_cl_f2.sv da CL_TEMPLATE.sv di AWS (fase 3, P9 §3.2), senza cambiare il file di AWS.

Uso: python3 fai_top.py "$(bash prendi_aws_cl.sh)" [FILE]   (senza FILE: f2/fnx_cl_f2.sv)
Le righe 36-98 (GLOBALS, PCIM) e 150-308 (SDA e il resto) del template si copiano così come sono; le righe 99-149
(PCIS e OCL spenti) si sostituiscono con la CL della fase 3.
"""
import os
import sys

aws = sys.argv[1]
L = open(os.path.join(aws, 'hdk/cl/examples/CL_TEMPLATE/design/CL_TEMPLATE.sv')).read().split('\n')
assert L[22].startswith('module CL_TEMPLATE') and L[98].startswith('//====') and L[99].startswith('// PCIS')
assert L[127].startswith('// OCL') and L[149].startswith('//====') and L[150].startswith('// SDA')
testa = L[0:18]
corpo1 = L[35:98]
corpo2 = L[149:]
mio = r'''//====================================================================================
// Top della CL per la shell F2 (fase 3, P9; docs/rtl-fpga/fase3/P9-shell-F2-piano.md §3.2).
// Fatto da CL_TEMPLATE.sv di aws/aws-fpga, commit c0671419 (sha256 in lab/rtl-fpga/fase3/f2/prendi_aws_cl.sh) con
// fai_top.py: le righe 36-98 (GLOBALS, PCIM) e 150-308 (SDA, DDR, interrupt, JTAG, HBM, C2C) sono copiate così come
// sono; le righe 99-149 (PCIS e OCL spenti) sono sostituite dalla CL della fase 3 (rtl/fnx_cl.sv). Il file del
// template non è cambiato. Non si cambia a mano: si rifà con fai_top.py.
//====================================================================================

module fnx_cl_f2
    #(
      parameter EN_DDR = 0,
      parameter EN_HBM = 0,
      parameter int NX = 8, parameter int NY = 8,
      parameter int L = 14,
      parameter int W = 16384,
      parameter logic [2047:0] MEM_MASK = '1
    )
    (
      `include "cl_ports.vh"
    );

`include "cl_id_defines.vh" // CL ID defines required for all examples
`include "fnx_cl_f2_defines.vh"

'''
mio2 = r'''//=============================================================================
// PCIS e OCL: la CL della fase 3
//=============================================================================

  // reset della shell passato da due flop (rst_main_n è sincrono a clk_main_a0, spec r. 210)
  logic rst_n_q, rst_n_qq;
  always_ff @(posedge clk_main_a0) begin
    rst_n_q <= rst_main_n;
    rst_n_qq <= rst_n_q;
  end

  fnx_cl #(.NX(NX), .NY(NY), .L(L), .W(W), .MEM_MASK(MEM_MASK)) u_fnx (
    .clk(clk_main_a0), .rst_n(rst_n_qq),
    .ocl_awaddr(ocl_cl_awaddr), .ocl_awvalid(ocl_cl_awvalid), .ocl_awready(cl_ocl_awready),
    .ocl_wdata(ocl_cl_wdata), .ocl_wvalid(ocl_cl_wvalid), .ocl_wready(cl_ocl_wready),
    .ocl_bresp(cl_ocl_bresp), .ocl_bvalid(cl_ocl_bvalid), .ocl_bready(ocl_cl_bready),
    .ocl_araddr(ocl_cl_araddr), .ocl_arvalid(ocl_cl_arvalid), .ocl_arready(cl_ocl_arready),
    .ocl_rdata(cl_ocl_rdata), .ocl_rresp(cl_ocl_rresp), .ocl_rvalid(cl_ocl_rvalid), .ocl_rready(ocl_cl_rready),
    .pcis_awid(sh_cl_dma_pcis_awid), .pcis_awaddr(sh_cl_dma_pcis_awaddr), .pcis_awlen(sh_cl_dma_pcis_awlen),
    .pcis_awsize(sh_cl_dma_pcis_awsize), .pcis_awburst(sh_cl_dma_pcis_awburst), .pcis_awvalid(sh_cl_dma_pcis_awvalid),
    .pcis_awready(cl_sh_dma_pcis_awready),
    .pcis_wdata(sh_cl_dma_pcis_wdata), .pcis_wstrb(sh_cl_dma_pcis_wstrb), .pcis_wlast(sh_cl_dma_pcis_wlast),
    .pcis_wvalid(sh_cl_dma_pcis_wvalid), .pcis_wready(cl_sh_dma_pcis_wready),
    .pcis_bid(cl_sh_dma_pcis_bid), .pcis_bresp(cl_sh_dma_pcis_bresp), .pcis_bvalid(cl_sh_dma_pcis_bvalid),
    .pcis_bready(sh_cl_dma_pcis_bready),
    .pcis_arid(sh_cl_dma_pcis_arid), .pcis_araddr(sh_cl_dma_pcis_araddr), .pcis_arlen(sh_cl_dma_pcis_arlen),
    .pcis_arsize(sh_cl_dma_pcis_arsize), .pcis_arburst(sh_cl_dma_pcis_arburst), .pcis_arvalid(sh_cl_dma_pcis_arvalid),
    .pcis_arready(cl_sh_dma_pcis_arready),
    .pcis_rid(cl_sh_dma_pcis_rid), .pcis_rdata(cl_sh_dma_pcis_rdata), .pcis_rresp(cl_sh_dma_pcis_rresp),
    .pcis_rlast(cl_sh_dma_pcis_rlast), .pcis_rvalid(cl_sh_dma_pcis_rvalid), .pcis_rready(sh_cl_dma_pcis_rready),
    // la traccia serve solo al banco di prova
    .o_corre(), .o_stato(), .o_ciclo(), .t_wep(), .t_wen(), .t_mwe(), .t_xwe(), .t_wap(), .t_wan(), .t_wdp(), .t_wdn(),
    .t_mwa(), .t_mwd(), .t_xslot(), .t_xval());

  always_comb begin
    cl_sh_dma_pcis_ruser = 'b0;
  end

'''
out = '\n'.join(testa) + '\n' + mio + '\n'.join(corpo1) + '\n' + mio2 + '\n'.join(corpo2)
assert out.count('endmodule // CL_TEMPLATE') == 1
out = out.replace('endmodule // CL_TEMPLATE', 'endmodule // fnx_cl_f2')
# secondo argomento: dove scriverlo (lint_f2.sh lo fa in una cartella temporanea e lo confronta con quello del repo)
dove = sys.argv[2] if len(sys.argv) > 2 else os.path.join(os.path.dirname(os.path.abspath(__file__)), 'fnx_cl_f2.sv')
open(dove, 'w').write(out)
