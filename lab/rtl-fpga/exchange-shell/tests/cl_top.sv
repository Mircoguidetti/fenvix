// The CL of phase 3 twice: alone (b_*), and behind exchange_shell (a_*), whose PCIM and core side are at rest.
// The CL always answers OKAY: on the way to the shell its codes are changed, SLVERR for writes and EXOKAY for reads, to see them arrive.
// Not seen here: AWREADY and WREADY of the CL exchanged, because the CLs we have always raise them together. The bench gives both the same accesses.
module cl_top (
  input  logic        clk, rst,
  input  logic [31:0] a_awaddr, input logic a_awvalid, output logic a_awready, input logic [31:0] a_wdata, input logic [3:0] a_wstrb, input logic a_wvalid, output logic a_wready,
  output logic [1:0]  a_bresp, output logic a_bvalid, input logic a_bready, a_rready, input logic [31:0] a_araddr, input logic a_arvalid, output logic a_arready,
  output logic [31:0] a_rdata, output logic [1:0] a_rresp, output logic a_rvalid,
  output logic        a_cl_wvalid, output logic [3:0] a_cl_wstrb,         // WSTRB towards the CL, which has no such port
  input  logic [31:0] b_awaddr, input logic b_awvalid, output logic b_awready, input logic [31:0] b_wdata, input logic b_wvalid, output logic b_wready,
  output logic [1:0]  b_bresp, output logic b_bvalid, input logic [31:0] b_araddr, input logic b_arvalid, output logic b_arready,
  output logic [31:0] b_rdata, output logic [1:0] b_rresp, output logic b_rvalid
);
  logic [31:0] awaddr, wdata, araddr, rdata;
  logic        awvalid, awready, wvalid, wready, bvalid, bready, arvalid, arready, rvalid, rready;
  logic [1:0]  bresp, rresp;
  assign a_cl_wvalid = wvalid;
  exchange_shell shell (.clk, .rst_n(!rst),
    .ocl_cl_awaddr(a_awaddr), .ocl_cl_awvalid(a_awvalid), .cl_ocl_awready(a_awready), .ocl_cl_wdata(a_wdata), .ocl_cl_wstrb(a_wstrb),
    .ocl_cl_wvalid(a_wvalid), .cl_ocl_wready(a_wready), .cl_ocl_bresp(a_bresp), .cl_ocl_bvalid(a_bvalid), .ocl_cl_bready(a_bready),
    .ocl_cl_araddr(a_araddr), .ocl_cl_arvalid(a_arvalid), .cl_ocl_arready(a_arready), .cl_ocl_rdata(a_rdata), .cl_ocl_rresp(a_rresp),
    .cl_ocl_rvalid(a_rvalid), .ocl_cl_rready(a_rready),
    .ocl_awaddr(awaddr), .ocl_awvalid(awvalid), .ocl_awready(awready), .ocl_wdata(wdata), .ocl_wstrb(a_cl_wstrb), .ocl_wvalid(wvalid), .ocl_wready(wready),
    .ocl_bresp(bresp ^ 2'b10), .ocl_bvalid(bvalid), .ocl_bready(bready), .ocl_araddr(araddr), .ocl_arvalid(arvalid), .ocl_arready(arready),
    .ocl_rdata(rdata), .ocl_rresp(rresp ^ 2'b01), .ocl_rvalid(rvalid), .ocl_rready(rready),
    .tx_v(1'b0), .tx_pronto(), .tx_a('0), .tx_lotto('0), .tx_corsa('0), .tx_k('0), .tx_riga('0), .tx_ultima(1'b0), .tx_d('0),
    .cr_v(1'b0), .cr_pronto(), .cr_a('0), .cr_lotto('0),
    .rx_v(), .rx_pronto(1'b1), .rx_lotto(), .rx_corsa(), .rx_k(), .rx_riga(), .rx_ultima(), .rx_d(), .cred_v(), .cred_lotto(),
    .cl_sh_pcim_awid(), .cl_sh_pcim_awaddr(), .cl_sh_pcim_awlen(), .cl_sh_pcim_awsize(), .cl_sh_pcim_awburst(), .cl_sh_pcim_awcache(),
    .cl_sh_pcim_awlock(), .cl_sh_pcim_awprot(), .cl_sh_pcim_awqos(), .cl_sh_pcim_awuser(), .cl_sh_pcim_awvalid(), .sh_cl_pcim_awready('0),
    .cl_sh_pcim_wid(), .cl_sh_pcim_wdata(), .cl_sh_pcim_wstrb(), .cl_sh_pcim_wlast(), .cl_sh_pcim_wuser(), .cl_sh_pcim_wvalid(),
    .sh_cl_pcim_wready('0), .sh_cl_pcim_bid('0), .sh_cl_pcim_bresp('0), .sh_cl_pcim_bvalid('0), .cl_sh_pcim_bready(), .cl_sh_pcim_arid(),
    .cl_sh_pcim_araddr(), .cl_sh_pcim_arlen(), .cl_sh_pcim_arsize(), .cl_sh_pcim_arburst(), .cl_sh_pcim_arcache(), .cl_sh_pcim_arlock(),
    .cl_sh_pcim_arprot(), .cl_sh_pcim_arqos(), .cl_sh_pcim_aruser(), .cl_sh_pcim_arvalid(), .sh_cl_pcim_arready('0), .sh_cl_pcim_rid('0),
    .sh_cl_pcim_rdata('0), .sh_cl_pcim_rresp('0), .sh_cl_pcim_rlast('0), .sh_cl_pcim_rvalid('0), .cl_sh_pcim_rready());
`define CL(name, AWA, AWV, AWR, WD, WV, WR, BR, BV, BRD, ARA, ARV, ARR, RD, RR, RV, RRD) \
  fnx_cl #(.NX(2), .NY(2)) name (.clk, .rst_n(!rst), .ocl_awaddr(AWA), .ocl_awvalid(AWV), .ocl_awready(AWR), .ocl_wdata(WD), .ocl_wvalid(WV), \
    .ocl_wready(WR), .ocl_bresp(BR), .ocl_bvalid(BV), .ocl_bready(BRD), .ocl_araddr(ARA), .ocl_arvalid(ARV), .ocl_arready(ARR), .ocl_rdata(RD), \
    .ocl_rresp(RR), .ocl_rvalid(RV), .ocl_rready(RRD), .pcis_awid('0), .pcis_awaddr('0), .pcis_awlen('0), .pcis_awsize('0), .pcis_awburst('0), \
    .pcis_awvalid(1'b0), .pcis_awready(), .pcis_wdata('0), .pcis_wstrb('0), .pcis_wlast(1'b0), .pcis_wvalid(1'b0), .pcis_wready(), .pcis_bid(), \
    .pcis_bresp(), .pcis_bvalid(), .pcis_bready(1'b1), .pcis_arid('0), .pcis_araddr('0), .pcis_arlen('0), .pcis_arsize('0), .pcis_arburst('0), \
    .pcis_arvalid(1'b0), .pcis_arready(), .pcis_rid(), .pcis_rdata(), .pcis_rresp(), .pcis_rlast(), .pcis_rvalid(), .pcis_rready(1'b1), \
    .o_corre(), .o_stato(), .o_ciclo(), .t_wep(), .t_wen(), .t_mwe(), .t_xwe(), .t_wap(), .t_wan(), .t_wdp(), .t_wdn(), .t_mwa(), .t_mwd(), .t_xslot(), .t_xval());
  `CL(behind, awaddr, awvalid, awready, wdata, wvalid, wready, bresp, bvalid, bready, araddr, arvalid, arready, rdata, rresp, rvalid, rready)
  `CL(alone, b_awaddr, b_awvalid, b_awready, b_wdata, b_wvalid, b_wready, b_bresp, b_bvalid, 1'b1, b_araddr, b_arvalid, b_arready, b_rdata, b_rresp, b_rvalid, 1'b1)
endmodule
