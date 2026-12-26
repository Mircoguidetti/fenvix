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
// (all zeros) gave way to exchange_shell, the OCL goes through it, and the sizes of the v4 machine are parameters: those that a synthesis chooses come from fnx4_sizes.vh.
// Bridge and machine run on clk_core, whose frequency comes from fnxk_clock_cfg.vh; shell ports and exchange on clk_main_a0 (docs/rtl-fpga/cl-v4-clock/).
//====================================================================================

`include "fnx4_sizes.vh"
`include "fnxk_clock_cfg.vh"

module fnx_cl_f2
    #(
      parameter EN_DDR = 0,
      parameter EN_HBM = 0,
      parameter int NX = `FNX4_NX, parameter int NY = `FNX4_NY,
      parameter int L = `FNX4_L,
      parameter int W = `FNX4_W,
      parameter logic [2047:0] MEM_MASK = `FNX4_MEM_MASK,
      parameter int DP = 3, parameter int DT = 2,
      parameter int CP = 256, parameter int XF = `FNX4_XF, parameter int CN = 8, parameter int NLOT = 64, parameter int NAG = 256,
      parameter int NRAC = 4096, parameter int NCON = 4096, parameter int NRIGHE = 1024, parameter int P = 4096,
      parameter CAS_STYLE = `FNX4_CAS_STYLE,
      parameter int LANE = `FNX4_LANE, parameter int LF = 4, parameter int SC = 4, parameter int LPC = 4096,
      parameter int CROSSING = `FNXK_CROSSING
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
//=============================================================================
// The clock of the cores, and the passage between it and clk_main_a0. Exchange and shell ports stay on clk_main_a0;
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
    .f_ocl_awaddr(x_ocl_awaddr), .f_ocl_awvalid(x_ocl_awvalid), .f_ocl_awready(x_ocl_awready), .f_ocl_wdata(x_ocl_wdata), .f_ocl_wvalid(x_ocl_wvalid),
    .f_ocl_wready(x_ocl_wready), .f_ocl_bresp(x_ocl_bresp), .f_ocl_bvalid(x_ocl_bvalid), .f_ocl_bready(x_ocl_bready), .f_ocl_araddr(x_ocl_araddr),
    .f_ocl_arvalid(x_ocl_arvalid), .f_ocl_arready(x_ocl_arready), .f_ocl_rdata(x_ocl_rdata), .f_ocl_rresp(x_ocl_rresp), .f_ocl_rvalid(x_ocl_rvalid),
    .f_ocl_rready(x_ocl_rready),
    .c_ocl_awaddr(ocl_awaddr), .c_ocl_awvalid(ocl_awvalid), .c_ocl_awready(ocl_awready), .c_ocl_wdata(ocl_wdata), .c_ocl_wvalid(ocl_wvalid),
    .c_ocl_wready(ocl_wready), .c_ocl_bresp(ocl_bresp), .c_ocl_bvalid(ocl_bvalid), .c_ocl_bready(ocl_bready), .c_ocl_araddr(ocl_araddr),
    .c_ocl_arvalid(ocl_arvalid), .c_ocl_arready(ocl_arready), .c_ocl_rdata(ocl_rdata), .c_ocl_rresp(ocl_rresp), .c_ocl_rvalid(ocl_rvalid),
    .c_ocl_rready(ocl_rready),
    .c_write_ahead(write_ahead), .c_rst_core(rst_core),
    .f_awid(sh_cl_dma_pcis_awid), .f_awaddr(sh_cl_dma_pcis_awaddr), .f_awlen(sh_cl_dma_pcis_awlen), .f_awsize(sh_cl_dma_pcis_awsize),
    .f_awburst(sh_cl_dma_pcis_awburst), .f_awvalid(sh_cl_dma_pcis_awvalid), .f_awready(cl_sh_dma_pcis_awready), .f_wdata(sh_cl_dma_pcis_wdata),
    .f_wstrb(sh_cl_dma_pcis_wstrb), .f_wlast(sh_cl_dma_pcis_wlast), .f_wvalid(sh_cl_dma_pcis_wvalid), .f_wready(cl_sh_dma_pcis_wready),
    .f_bid(cl_sh_dma_pcis_bid), .f_bresp(cl_sh_dma_pcis_bresp), .f_bvalid(cl_sh_dma_pcis_bvalid), .f_bready(sh_cl_dma_pcis_bready),
    .f_arid(sh_cl_dma_pcis_arid), .f_araddr(sh_cl_dma_pcis_araddr), .f_arlen(sh_cl_dma_pcis_arlen), .f_arsize(sh_cl_dma_pcis_arsize),
    .f_arburst(sh_cl_dma_pcis_arburst), .f_arvalid(sh_cl_dma_pcis_arvalid), .f_arready(cl_sh_dma_pcis_arready), .f_rid(cl_sh_dma_pcis_rid),
    .f_rdata(cl_sh_dma_pcis_rdata), .f_rresp(cl_sh_dma_pcis_rresp), .f_rlast(cl_sh_dma_pcis_rlast), .f_rvalid(cl_sh_dma_pcis_rvalid),
    .f_rready(sh_cl_dma_pcis_rready),
    .c_awid(c_awid), .c_awaddr(c_awaddr), .c_awlen(c_awlen), .c_awsize(c_awsize), .c_awburst(c_awburst), .c_awvalid(c_awvalid),
    .c_awready(c_awready), .c_wdata(c_wdata), .c_wstrb(c_wstrb), .c_wlast(c_wlast), .c_wvalid(c_wvalid), .c_wready(c_wready),
    .c_bid(c_bid), .c_bresp(c_bresp), .c_bvalid(c_bvalid), .c_bready(c_bready), .c_arid(c_arid), .c_araddr(c_araddr),
    .c_arlen(c_arlen), .c_arsize(c_arsize), .c_arburst(c_arburst), .c_arvalid(c_arvalid), .c_arready(c_arready), .c_rid(c_rid),
    .c_rdata(c_rdata), .c_rresp(c_rresp), .c_rlast(c_rlast), .c_rvalid(c_rvalid), .c_rready(c_rready),
    .f_rx_pronto(x_rx_pronto),
    .f_tx_v(x_tx_v), .f_tx_pronto(x_tx_pronto), .f_tx_a(x_tx_a), .f_tx_lotto(x_tx_lotto), .f_tx_corsa(x_tx_corsa), .f_tx_k(x_tx_k),
    .f_tx_riga(x_tx_riga), .f_tx_ultima(x_tx_ultima), .f_tx_d(x_tx_d), .f_cr_v(x_cr_v), .f_cr_pronto(x_cr_pronto), .f_cr_a(x_cr_a),
    .f_cr_lotto(x_cr_lotto), .f_rx_v(x_rx_v), .f_rx_lotto(x_rx_lotto), .f_rx_corsa(x_rx_corsa), .f_rx_k(x_rx_k), .f_rx_riga(x_rx_riga),
    .f_rx_ultima(x_rx_ultima), .f_rx_d(x_rx_d), .f_cred_v(x_cred_v), .f_cred_lotto(x_cred_lotto),
    .c_tx_v(tx_v), .c_tx_pronto(tx_pronto), .c_tx_a(tx_a), .c_tx_lotto(tx_lotto), .c_tx_corsa(tx_corsa), .c_tx_k(tx_k),
    .c_tx_riga(tx_riga), .c_tx_ultima(tx_ultima), .c_tx_d(tx_d), .c_cr_v(cr_v), .c_cr_pronto(cr_pronto), .c_cr_a(cr_a),
    .c_cr_lotto(cr_lotto), .c_rx_v(rx_v), .c_rx_lotto(rx_lotto), .c_rx_corsa(rx_corsa), .c_rx_k(rx_k), .c_rx_riga(rx_riga),
    .c_rx_ultima(rx_ultima), .c_rx_d(rx_d), .c_cred_v(cred_v), .c_cred_lotto(cred_lotto));

  exchange_shell u_exchange (.clk(clk_main_a0), .rst_n(rst_n_qq), .rx_pronto(x_rx_pronto),
    .tx_v(x_tx_v), .tx_pronto(x_tx_pronto), .tx_a(x_tx_a), .tx_lotto(x_tx_lotto), .tx_corsa(x_tx_corsa), .tx_k(x_tx_k),
    .tx_riga(x_tx_riga), .tx_ultima(x_tx_ultima), .tx_d(x_tx_d), .cr_v(x_cr_v), .cr_pronto(x_cr_pronto), .cr_a(x_cr_a),
    .cr_lotto(x_cr_lotto), .rx_v(x_rx_v), .rx_lotto(x_rx_lotto), .rx_corsa(x_rx_corsa), .rx_k(x_rx_k), .rx_riga(x_rx_riga),
    .rx_ultima(x_rx_ultima), .rx_d(x_rx_d), .cred_v(x_cred_v), .cred_lotto(x_cred_lotto),
    .ocl_awaddr(x_ocl_awaddr), .ocl_awvalid(x_ocl_awvalid), .ocl_awready(x_ocl_awready), .ocl_wdata(x_ocl_wdata), .ocl_wvalid(x_ocl_wvalid),
    .ocl_wready(x_ocl_wready), .ocl_bresp(x_ocl_bresp), .ocl_bvalid(x_ocl_bvalid), .ocl_bready(x_ocl_bready), .ocl_araddr(x_ocl_araddr),
    .ocl_arvalid(x_ocl_arvalid), .ocl_arready(x_ocl_arready), .ocl_rdata(x_ocl_rdata), .ocl_rresp(x_ocl_rresp), .ocl_rvalid(x_ocl_rvalid),
    .ocl_rready(x_ocl_rready), .*);

  fnx_cl #(.NX(NX), .NY(NY), .L(L), .W(W), .MEM_MASK(MEM_MASK),
           .DP(DP), .DT(DT), .CP(CP), .XF(XF), .CN(CN), .NLOT(NLOT), .NAG(NAG), .NRAC(NRAC), .NCON(NCON), .NRIGHE(NRIGHE), .P(P), .CAS_STYLE(CAS_STYLE),
           .LANE(LANE), .LF(LF), .SC(SC), .LPC(LPC)) u_fnx (
    .tx_v(tx_v), .tx_pronto(tx_pronto), .tx_a(tx_a), .tx_lotto(tx_lotto), .tx_corsa(tx_corsa), .tx_k(tx_k), .tx_riga(tx_riga), .tx_ultima(tx_ultima),
    .tx_d(tx_d), .rx_v(rx_v), .rx_lotto(rx_lotto), .rx_corsa(rx_corsa), .rx_k(rx_k), .rx_riga(rx_riga), .rx_ultima(rx_ultima), .rx_d(rx_d),
    .cr_v(cr_v), .cr_pronto(cr_pronto), .cr_a(cr_a), .cr_lotto(cr_lotto), .cred_v(cred_v), .cred_lotto(cred_lotto),
    .o_rst_core(rst_core), .write_ahead(write_ahead),
    .clk(clk_core), .rst_n(rst_n_core),
    .ocl_awaddr(ocl_awaddr), .ocl_awvalid(ocl_awvalid), .ocl_awready(ocl_awready),
    .ocl_wdata(ocl_wdata), .ocl_wvalid(ocl_wvalid), .ocl_wready(ocl_wready),
    .ocl_bresp(ocl_bresp), .ocl_bvalid(ocl_bvalid), .ocl_bready(ocl_bready),
    .ocl_araddr(ocl_araddr), .ocl_arvalid(ocl_arvalid), .ocl_arready(ocl_arready),
    .ocl_rdata(ocl_rdata), .ocl_rresp(ocl_rresp), .ocl_rvalid(ocl_rvalid), .ocl_rready(ocl_rready),
    .pcis_awid(c_awid), .pcis_awaddr(c_awaddr), .pcis_awlen(c_awlen), .pcis_awsize(c_awsize), .pcis_awburst(c_awburst),
    .pcis_awvalid(c_awvalid), .pcis_awready(c_awready), .pcis_wdata(c_wdata), .pcis_wstrb(c_wstrb), .pcis_wlast(c_wlast),
    .pcis_wvalid(c_wvalid), .pcis_wready(c_wready), .pcis_bid(c_bid), .pcis_bresp(c_bresp), .pcis_bvalid(c_bvalid),
    .pcis_bready(c_bready), .pcis_arid(c_arid), .pcis_araddr(c_araddr), .pcis_arlen(c_arlen), .pcis_arsize(c_arsize),
    .pcis_arburst(c_arburst), .pcis_arvalid(c_arvalid), .pcis_arready(c_arready), .pcis_rid(c_rid), .pcis_rdata(c_rdata),
    .pcis_rresp(c_rresp), .pcis_rlast(c_rlast), .pcis_rvalid(c_rvalid), .pcis_rready(c_rready),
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
