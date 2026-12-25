// ============================================================================
// Amazon FPGA Hardware Development Kit
//
// Copyright 2024 Amazon.com, Inc. or its affiliates. All Rights Reserved.
//
// Licensed under the Amazon Software License (the "License"). You may not use
// this file except in compliance with the License. A copy of the License is
// located at
//
//    http://aws.amazon.com/asl/
//
// or in the "license" file accompanying this file. This file is distributed on
// an "AS IS" BASIS, WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, express or
// implied. See the License for the specific language governing permissions and
// limitations under the License.
// ============================================================================


//====================================================================================
// Top della CL per la shell F2 (fase 3, P9; docs/rtl-fpga/fase3/P9-shell-F2-piano.md §3.2).
// Fatto da CL_TEMPLATE.sv di aws/aws-fpga, commit c0671419 (sha256 in lab/rtl-fpga/fase3/f2/prendi_aws_cl.sh) con
// fai_top.py: le righe 36-98 (GLOBALS, PCIM) e 150-308 (SDA, DDR, interrupt, JTAG, HBM, C2C) sono copiate così come
// sono; le righe 99-149 (PCIS e OCL spenti) sono sostituite dalla CL della fase 3 (rtl/fnx_cl.sv). Il file del
// template non è cambiato.
// This is the top of the v4 machine, changed by hand from then on (the one of phase 3 is still fase3/f2/fnx_cl_f2.sv). The PCIM section
// (all zeros) gave way to exchange_shell, the OCL goes through it, and the sizes of the v4 machine are parameters: the four that a synthesis chooses come from fnx4_sizes.vh.
//====================================================================================

`include "fnx4_sizes.vh"

module fnx_cl_f2
    #(
      parameter EN_DDR = 0,
      parameter EN_HBM = 0,
      parameter int NX = `FNX4_NX, parameter int NY = `FNX4_NY,
      parameter int L = 14,
      parameter int W = `FNX4_W,
      parameter logic [2047:0] MEM_MASK = `FNX4_MEM_MASK,
      parameter int DP = 3, parameter int DT = 2,
      parameter int CP = 256, parameter int XF = 512, parameter int CN = 8, parameter int NLOT = 64, parameter int NAG = 256,
      parameter int NRAC = 4096, parameter int NCON = 4096, parameter int NRIGHE = 1024, parameter int P = 4096
    )
    (
      `include "cl_ports.vh"
    );

`include "cl_id_defines.vh" // CL ID defines required for all examples
`include "fnx_cl_f2_defines.vh"

//=============================================================================
// GLOBALS
//=============================================================================

  always_comb begin
     cl_sh_flr_done    = 'b1;
     cl_sh_status0     = 'b0;
     cl_sh_status1     = 'b0;
     cl_sh_status2     = 'b0;
     cl_sh_id0         = `CL_SH_ID0;
     cl_sh_id1         = `CL_SH_ID1;
     cl_sh_status_vled = 'b0;
     cl_sh_dma_wr_full = 'b0;
     cl_sh_dma_rd_full = 'b0;
  end


//=============================================================================
// PCIS e OCL: la CL della fase 3
//=============================================================================

  // reset della shell passato da due flop (rst_main_n è sincrono a clk_main_a0, spec r. 210)
  logic rst_n_q, rst_n_qq;
  always_ff @(posedge clk_main_a0) begin
    rst_n_q <= rst_main_n;
    rst_n_qq <= rst_n_q;
  end

//=============================================================================
// PCIM, and the OCL on its way to the CL: the exchange. Its reset is the shell's: register 0x30 resets the cores, not the exchange
//=============================================================================
  logic [31:0]  ocl_awaddr, ocl_wdata, ocl_araddr, ocl_rdata;
  logic [3:0]   ocl_wstrb;                     // not used by the bridge: it writes whole words
  logic [1:0]   ocl_bresp, ocl_rresp;
  logic         ocl_awvalid, ocl_awready, ocl_wvalid, ocl_wready, ocl_bvalid, ocl_bready, ocl_arvalid, ocl_arready, ocl_rvalid, ocl_rready;
  logic         tx_v, tx_pronto, tx_ultima, rx_v, rx_ultima, cr_v, cr_pronto, cred_v;
  logic [7:0]   tx_a, tx_riga, rx_riga, cr_a;
  logic [15:0]  tx_lotto, tx_corsa, rx_lotto, rx_corsa, cr_lotto, cred_lotto;
  logic [31:0]  tx_k, rx_k;
  logic [511:0] tx_d, rx_d;
  exchange_shell u_exchange (.clk(clk_main_a0), .rst_n(rst_n_qq), .rx_pronto(1'b1), .*);

  fnx_cl #(.NX(NX), .NY(NY), .L(L), .W(W), .MEM_MASK(MEM_MASK),
           .DP(DP), .DT(DT), .CP(CP), .XF(XF), .CN(CN), .NLOT(NLOT), .NAG(NAG), .NRAC(NRAC), .NCON(NCON), .NRIGHE(NRIGHE), .P(P)) u_fnx (
    .tx_v(tx_v), .tx_pronto(tx_pronto), .tx_a(tx_a), .tx_lotto(tx_lotto), .tx_corsa(tx_corsa), .tx_k(tx_k), .tx_riga(tx_riga), .tx_ultima(tx_ultima),
    .tx_d(tx_d), .rx_v(rx_v), .rx_lotto(rx_lotto), .rx_corsa(rx_corsa), .rx_k(rx_k), .rx_riga(rx_riga), .rx_ultima(rx_ultima), .rx_d(rx_d),
    .cr_v(cr_v), .cr_pronto(cr_pronto), .cr_a(cr_a), .cr_lotto(cr_lotto), .cred_v(cred_v), .cred_lotto(cred_lotto),
    .clk(clk_main_a0), .rst_n(rst_n_qq),
    .ocl_awaddr(ocl_awaddr), .ocl_awvalid(ocl_awvalid), .ocl_awready(ocl_awready),
    .ocl_wdata(ocl_wdata), .ocl_wvalid(ocl_wvalid), .ocl_wready(ocl_wready),
    .ocl_bresp(ocl_bresp), .ocl_bvalid(ocl_bvalid), .ocl_bready(ocl_bready),
    .ocl_araddr(ocl_araddr), .ocl_arvalid(ocl_arvalid), .ocl_arready(ocl_arready),
    .ocl_rdata(ocl_rdata), .ocl_rresp(ocl_rresp), .ocl_rvalid(ocl_rvalid), .ocl_rready(ocl_rready),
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

//=============================================================================
// SDA
//=============================================================================

  // Cause Protocol Violations
  always_comb begin
    cl_sda_bresp   = 'b0;
    cl_sda_rresp   = 'b0;
    cl_sda_rvalid  = 'b0;
  end

  // Remaining CL Output Ports
  always_comb begin
    cl_sda_awready = 'b0;
    cl_sda_wready  = 'b0;

    cl_sda_bvalid = 'b0;

    cl_sda_arready = 'b0;

    cl_sda_rdata   = 'b0;
  end

//=============================================================================
// SH_DDR
//=============================================================================

   sh_ddr
     #(
       .DDR_PRESENT (EN_DDR)
       )
   SH_DDR
     (
      .clk                       (clk_main_a0 ),
      .rst_n                     (            ),
      .stat_clk                  (clk_main_a0 ),
      .stat_rst_n                (            ),
      .CLK_DIMM_DP               (CLK_DIMM_DP ),
      .CLK_DIMM_DN               (CLK_DIMM_DN ),
      .M_ACT_N                   (M_ACT_N     ),
      .M_MA                      (M_MA        ),
      .M_BA                      (M_BA        ),
      .M_BG                      (M_BG        ),
      .M_CKE                     (M_CKE       ),
      .M_ODT                     (M_ODT       ),
      .M_CS_N                    (M_CS_N      ),
      .M_CLK_DN                  (M_CLK_DN    ),
      .M_CLK_DP                  (M_CLK_DP    ),
      .M_PAR                     (M_PAR       ),
      .M_DQ                      (M_DQ        ),
      .M_ECC                     (M_ECC       ),
      .M_DQS_DP                  (M_DQS_DP    ),
      .M_DQS_DN                  (M_DQS_DN    ),
      .cl_RST_DIMM_N             (RST_DIMM_N  ),
      .cl_sh_ddr_axi_awid        (            ),
      .cl_sh_ddr_axi_awaddr      (            ),
      .cl_sh_ddr_axi_awlen       (            ),
      .cl_sh_ddr_axi_awsize      (            ),
      .cl_sh_ddr_axi_awvalid     (            ),
      .cl_sh_ddr_axi_awburst     (            ),
      .cl_sh_ddr_axi_awuser      (            ),
      .cl_sh_ddr_axi_awready     (            ),
      .cl_sh_ddr_axi_wdata       (            ),
      .cl_sh_ddr_axi_wstrb       (            ),
      .cl_sh_ddr_axi_wlast       (            ),
      .cl_sh_ddr_axi_wvalid      (            ),
      .cl_sh_ddr_axi_wready      (            ),
      .cl_sh_ddr_axi_bid         (            ),
      .cl_sh_ddr_axi_bresp       (            ),
      .cl_sh_ddr_axi_bvalid      (            ),
      .cl_sh_ddr_axi_bready      (            ),
      .cl_sh_ddr_axi_arid        (            ),
      .cl_sh_ddr_axi_araddr      (            ),
      .cl_sh_ddr_axi_arlen       (            ),
      .cl_sh_ddr_axi_arsize      (            ),
      .cl_sh_ddr_axi_arvalid     (            ),
      .cl_sh_ddr_axi_arburst     (            ),
      .cl_sh_ddr_axi_aruser      (            ),
      .cl_sh_ddr_axi_arready     (            ),
      .cl_sh_ddr_axi_rid         (            ),
      .cl_sh_ddr_axi_rdata       (            ),
      .cl_sh_ddr_axi_rresp       (            ),
      .cl_sh_ddr_axi_rlast       (            ),
      .cl_sh_ddr_axi_rvalid      (            ),
      .cl_sh_ddr_axi_rready      (            ),
      .sh_ddr_stat_bus_addr      (            ),
      .sh_ddr_stat_bus_wdata     (            ),
      .sh_ddr_stat_bus_wr        (            ),
      .sh_ddr_stat_bus_rd        (            ),
      .sh_ddr_stat_bus_ack       (            ),
      .sh_ddr_stat_bus_rdata     (            ),
      .ddr_sh_stat_int           (            ),
      .sh_cl_ddr_is_ready        (            )
      );

  always_comb begin
    cl_sh_ddr_stat_ack   = 'b0;
    cl_sh_ddr_stat_rdata = 'b0;
    cl_sh_ddr_stat_int   = 'b0;
  end

//=============================================================================
// USER-DEFIEND INTERRUPTS
//=============================================================================

  always_comb begin
    cl_sh_apppf_irq_req = 'b0;
  end

//=============================================================================
// VIRTUAL JTAG
//=============================================================================

  always_comb begin
    tdo = 'b0;
  end

//=============================================================================
// HBM MONITOR IO
//=============================================================================

  always_comb begin
    hbm_apb_paddr_1   = 'b0;
    hbm_apb_pprot_1   = 'b0;
    hbm_apb_psel_1    = 'b0;
    hbm_apb_penable_1 = 'b0;
    hbm_apb_pwrite_1  = 'b0;
    hbm_apb_pwdata_1  = 'b0;
    hbm_apb_pstrb_1   = 'b0;
    hbm_apb_pready_1  = 'b0;
    hbm_apb_prdata_1  = 'b0;
    hbm_apb_pslverr_1 = 'b0;

    hbm_apb_paddr_0   = 'b0;
    hbm_apb_pprot_0   = 'b0;
    hbm_apb_psel_0    = 'b0;
    hbm_apb_penable_0 = 'b0;
    hbm_apb_pwrite_0  = 'b0;
    hbm_apb_pwdata_0  = 'b0;
    hbm_apb_pstrb_0   = 'b0;
    hbm_apb_pready_0  = 'b0;
    hbm_apb_prdata_0  = 'b0;
    hbm_apb_pslverr_0 = 'b0;
  end

//=============================================================================
//
//=============================================================================

  always_comb begin
    PCIE_EP_TXP    = 'b0;
    PCIE_EP_TXN    = 'b0;

    PCIE_RP_PERSTN = 'b0;
    PCIE_RP_TXP    = 'b0;
    PCIE_RP_TXN    = 'b0;
  end

endmodule // fnx_cl_f2
