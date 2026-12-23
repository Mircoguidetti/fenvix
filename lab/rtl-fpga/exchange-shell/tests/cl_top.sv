// The CL of phase 3 twice: alone (b_*), and with exchange_ocl_tap in front (a_*). The bench gives both the same accesses.
module cl_top (
  input  logic        clk, rst,
  input  logic [31:0] a_awaddr, input logic a_awvalid, output logic a_awready, input logic [31:0] a_wdata, input logic a_wvalid, output logic a_wready,
  output logic [1:0]  a_bresp, output logic a_bvalid, input logic [31:0] a_araddr, input logic a_arvalid, output logic a_arready,
  output logic [31:0] a_rdata, output logic [1:0] a_rresp, output logic a_rvalid,
  input  logic [31:0] b_awaddr, input logic b_awvalid, output logic b_awready, input logic [31:0] b_wdata, input logic b_wvalid, output logic b_wready,
  output logic [1:0]  b_bresp, output logic b_bvalid, input logic [31:0] b_araddr, input logic b_arvalid, output logic b_arready,
  output logic [31:0] b_rdata, output logic [1:0] b_rresp, output logic b_rvalid
);
  logic [31:0] awaddr, wdata, araddr, rdata, c_wd, c_rd;
  logic        awvalid, awready, wvalid, wready, bvalid, bready, arvalid, arready, rvalid, rready, c_req, c_we;
  logic [1:0]  bresp, rresp;
  logic [6:0]  c_addr;
  logic [31:0] bank [128];                      // in place of the exchange
  always_ff @(posedge clk) begin c_rd <= bank[c_addr]; if (c_req && c_we) bank[c_addr] <= c_wd; end
  exchange_ocl_tap tap (.clk, .rst,
    .s_awaddr(a_awaddr), .s_awvalid(a_awvalid), .s_awready(a_awready), .s_wdata(a_wdata), .s_wstrb(4'hF), .s_wvalid(a_wvalid), .s_wready(a_wready),
    .s_bresp(a_bresp), .s_bvalid(a_bvalid), .s_bready(1'b1), .s_araddr(a_araddr), .s_arvalid(a_arvalid), .s_arready(a_arready),
    .s_rdata(a_rdata), .s_rresp(a_rresp), .s_rvalid(a_rvalid), .s_rready(1'b1),
    .m_awaddr(awaddr), .m_awvalid(awvalid), .m_awready(awready), .m_wdata(wdata), .m_wstrb(), .m_wvalid(wvalid), .m_wready(wready),
    .m_bresp(bresp), .m_bvalid(bvalid), .m_bready(bready), .m_araddr(araddr), .m_arvalid(arvalid), .m_arready(arready),
    .m_rdata(rdata), .m_rresp(rresp), .m_rvalid(rvalid), .m_rready(rready), .c_req, .c_we, .c_addr, .c_wd, .c_rd);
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
