// The whole CL as the shell sees it: fnx_cl_f2 with the real port list of AWS (cl_ports.vh), under the names that the benches of the other
// folders already use: ocl_* and pcis_* for the fake shell of phase 3 (fase3/banco/piattaforma_cl.cpp), m_* for the fake host memory and
// referee of the bus (scambio-pcim/bench/memory.h). Only names change here: no logic but `fixed_bad`.
// With -DDEFAULTS the top is built with its own sizes: they are the ones the synthesis uses, and nothing here may cover them.
// Here one clock only, CROSSING(0). The same programs with two clocks, the circuit as it is built: cl-v4-clock/, which changes the marked lines.
module cl_top
`ifndef DEFAULTS
#(
  parameter int NX = 2, parameter int NY = 2, parameter int L = 4, parameter int W = 64, parameter int DP = 2, parameter int DT = 1,
  parameter int CP = 256, parameter int XF = 512, parameter int CN = 8, parameter int NLOT = 64, parameter int NAG = 256,
  parameter int NRAC = 4096, parameter int NCON = 4096, parameter int NRIGHE = 1024, parameter int P = 4096,
  parameter logic [2047:0] SENZA_MEM = '0
)
`endif
(
  input  logic         clk, rst_n,
  input  logic [31:0]  ocl_awaddr, input logic ocl_awvalid, output logic ocl_awready,
  input  logic [31:0]  ocl_wdata, input logic ocl_wvalid, output logic ocl_wready,
  output logic [1:0]   ocl_bresp, output logic ocl_bvalid, input logic ocl_bready,
  input  logic [31:0]  ocl_araddr, input logic ocl_arvalid, output logic ocl_arready,
  output logic [31:0]  ocl_rdata, output logic [1:0] ocl_rresp, output logic ocl_rvalid, input logic ocl_rready,
  input  logic [15:0]  pcis_awid, input logic [63:0] pcis_awaddr, input logic [7:0] pcis_awlen, input logic [2:0] pcis_awsize,
  input  logic [1:0]   pcis_awburst, input logic pcis_awvalid, output logic pcis_awready,
  input  logic [511:0] pcis_wdata, input logic [63:0] pcis_wstrb, input logic pcis_wlast, input logic pcis_wvalid, output logic pcis_wready,
  output logic [15:0]  pcis_bid, output logic [1:0] pcis_bresp, output logic pcis_bvalid, input logic pcis_bready,
  input  logic [15:0]  pcis_arid, input logic [63:0] pcis_araddr, input logic [7:0] pcis_arlen, input logic [2:0] pcis_arsize,
  input  logic [1:0]   pcis_arburst, input logic pcis_arvalid, output logic pcis_arready,
  output logic [15:0]  pcis_rid, output logic [511:0] pcis_rdata, output logic [1:0] pcis_rresp, output logic pcis_rlast,
  output logic         pcis_rvalid, input logic pcis_rready,
  output logic         m_awvalid, input logic m_awready, output logic [15:0] m_awid,
  output logic [63:0]  m_awaddr, output logic [7:0] m_awlen, output logic [2:0] m_awsize, output logic [1:0] m_awburst,
  output logic         m_wvalid, input logic m_wready, output logic [511:0] m_wdata, output logic [63:0] m_wstrb, output logic m_wlast,
  input  logic         m_bvalid, output logic m_bready, input logic [15:0] m_bid, input logic [1:0] m_bresp,
  output logic         m_arvalid, input logic m_arready, output logic [15:0] m_arid,
  output logic [63:0]  m_araddr, output logic [7:0] m_arlen, output logic [2:0] m_arsize, output logic [1:0] m_arburst,
  input  logic         m_rvalid, output logic m_rready, input logic [15:0] m_rid, input logic [511:0] m_rdata, input logic [1:0] m_rresp,
  input  logic         m_rlast,
  output logic         fixed_bad,                            // a signal of the PCIM that must always be 0 is not
  output logic         held                                  // the machine has a line for the exchange, which has no room
);
  logic [3:0]  awcache, awqos, arcache, arqos;
  logic [2:0]  awprot, arprot;
  logic        awlock, arlock;
  logic [54:0] awuser, aruser;
  logic [15:0] wid;
  logic [63:0] wuser;
  assign held = top.tx_v && !top.tx_pronto;
  assign fixed_bad = |{awcache, awqos, arcache, arqos, awprot, arprot, awlock, arlock, awuser, aruser, wid, wuser};

  fnx_cl_f2
`ifdef DEFAULTS
    #(.CROSSING(0))
`else
    #(.CROSSING(0), .NX(NX), .NY(NY), .L(L), .W(W), .MEM_MASK(~SENZA_MEM), .DP(DP), .DT(DT), .CP(CP), .XF(XF), .CN(CN), .NLOT(NLOT), .NAG(NAG), .NRAC(NRAC),
      .NCON(NCON), .NRIGHE(NRIGHE), .P(P))
`endif
  top (
    .clk_main_a0(clk), .rst_main_n(rst_n),
    .ocl_cl_awaddr(ocl_awaddr), .ocl_cl_awuser('0), .ocl_cl_awvalid(ocl_awvalid), .cl_ocl_awready(ocl_awready),
    .ocl_cl_wdata(ocl_wdata), .ocl_cl_wstrb(4'hF), .ocl_cl_wvalid(ocl_wvalid), .cl_ocl_wready(ocl_wready),
    .cl_ocl_bresp(ocl_bresp), .cl_ocl_bvalid(ocl_bvalid), .ocl_cl_bready(ocl_bready),
    .ocl_cl_araddr(ocl_araddr), .ocl_cl_aruser('0), .ocl_cl_arvalid(ocl_arvalid), .cl_ocl_arready(ocl_arready),
    .cl_ocl_rdata(ocl_rdata), .cl_ocl_rresp(ocl_rresp), .cl_ocl_rvalid(ocl_rvalid), .ocl_cl_rready(ocl_rready),
    .sh_cl_dma_pcis_awid(pcis_awid), .sh_cl_dma_pcis_awaddr(pcis_awaddr), .sh_cl_dma_pcis_awlen(pcis_awlen),
    .sh_cl_dma_pcis_awsize(pcis_awsize), .sh_cl_dma_pcis_awburst(pcis_awburst), .sh_cl_dma_pcis_awvalid(pcis_awvalid),
    .cl_sh_dma_pcis_awready(pcis_awready),
    .sh_cl_dma_pcis_wdata(pcis_wdata), .sh_cl_dma_pcis_wstrb(pcis_wstrb), .sh_cl_dma_pcis_wlast(pcis_wlast),
    .sh_cl_dma_pcis_wvalid(pcis_wvalid), .cl_sh_dma_pcis_wready(pcis_wready),
    .cl_sh_dma_pcis_bid(pcis_bid), .cl_sh_dma_pcis_bresp(pcis_bresp), .cl_sh_dma_pcis_bvalid(pcis_bvalid), .sh_cl_dma_pcis_bready(pcis_bready),
    .sh_cl_dma_pcis_arid(pcis_arid), .sh_cl_dma_pcis_araddr(pcis_araddr), .sh_cl_dma_pcis_arlen(pcis_arlen),
    .sh_cl_dma_pcis_arsize(pcis_arsize), .sh_cl_dma_pcis_arburst(pcis_arburst), .sh_cl_dma_pcis_arvalid(pcis_arvalid),
    .cl_sh_dma_pcis_arready(pcis_arready),
    .cl_sh_dma_pcis_rid(pcis_rid), .cl_sh_dma_pcis_rdata(pcis_rdata), .cl_sh_dma_pcis_rresp(pcis_rresp), .cl_sh_dma_pcis_rlast(pcis_rlast),
    .cl_sh_dma_pcis_rvalid(pcis_rvalid), .sh_cl_dma_pcis_rready(pcis_rready),
    .cl_sh_pcim_awid(m_awid), .cl_sh_pcim_awaddr(m_awaddr), .cl_sh_pcim_awlen(m_awlen), .cl_sh_pcim_awsize(m_awsize),
    .cl_sh_pcim_awburst(m_awburst), .cl_sh_pcim_awcache(awcache), .cl_sh_pcim_awlock(awlock), .cl_sh_pcim_awprot(awprot),
    .cl_sh_pcim_awqos(awqos), .cl_sh_pcim_awuser(awuser), .cl_sh_pcim_awvalid(m_awvalid), .sh_cl_pcim_awready(m_awready),
    .cl_sh_pcim_wid(wid), .cl_sh_pcim_wdata(m_wdata), .cl_sh_pcim_wstrb(m_wstrb), .cl_sh_pcim_wlast(m_wlast), .cl_sh_pcim_wuser(wuser),
    .cl_sh_pcim_wvalid(m_wvalid), .sh_cl_pcim_wready(m_wready),
    .sh_cl_pcim_bid(m_bid), .sh_cl_pcim_bresp(m_bresp), .sh_cl_pcim_bvalid(m_bvalid), .cl_sh_pcim_bready(m_bready),
    .cl_sh_pcim_arid(m_arid), .cl_sh_pcim_araddr(m_araddr), .cl_sh_pcim_arlen(m_arlen), .cl_sh_pcim_arsize(m_arsize),
    .cl_sh_pcim_arburst(m_arburst), .cl_sh_pcim_arcache(arcache), .cl_sh_pcim_arlock(arlock), .cl_sh_pcim_arprot(arprot),
    .cl_sh_pcim_arqos(arqos), .cl_sh_pcim_aruser(aruser), .cl_sh_pcim_arvalid(m_arvalid), .sh_cl_pcim_arready(m_arready),
    .sh_cl_pcim_rid(m_rid), .sh_cl_pcim_rdata(m_rdata), .sh_cl_pcim_rresp(m_rresp), .sh_cl_pcim_rlast(m_rlast),
    .sh_cl_pcim_rvalid(m_rvalid), .cl_sh_pcim_rready(m_rready));
endmodule
