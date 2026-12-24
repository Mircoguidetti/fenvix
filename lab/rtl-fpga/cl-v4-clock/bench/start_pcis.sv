// The path of the host's accesses on two clocks: register tap of the exchange, fnxk_crossing, bridge, and the false machine of
// core-v4-shell/banco/macchina_finta.sv, which shows what it is asked. For start_pcis.cpp; the exchange is off.
module start_pcis (
  input  logic         clk_f, rst_f_n, clk_c, locked,
  input  logic [31:0]  ocl_awaddr, input logic ocl_awvalid, output logic ocl_awready,
  input  logic [31:0]  ocl_wdata, input logic ocl_wvalid, output logic ocl_wready, output logic ocl_bvalid, input logic ocl_bready,
  input  logic [31:0]  ocl_araddr, input logic ocl_arvalid, output logic ocl_arready, output logic [31:0] ocl_rdata, output logic ocl_rvalid, input logic ocl_rready,
  input  logic [63:0]  awaddr, input logic [7:0] awlen, input logic awvalid, output logic awready,
  input  logic         wvalid, wlast, output logic wready, output logic bvalid, input logic bready,
  output logic         h_req, h_we, output logic [31:0] h_addr
);
  logic [31:0] ma, md, mr, mrd, ca, cd, cr, crd;
  logic [1:0]  mb, mrr, cb, crr;
  logic mav, mar, mwv, mwr, mbv, mbr, mrv, mrar, mrdv, mrdr, cav, car, cwv, cwr, cbv, cbr, crv, crar, crdv, crdr;
  logic rst_c_n, rst_core, ahead, rst_m;
  exchange_ocl_tap tap (.clk(clk_f), .rst(!rst_f_n), .s_awaddr(ocl_awaddr), .s_awvalid(ocl_awvalid), .s_awready(ocl_awready), .s_wdata(ocl_wdata), .s_wstrb(4'hF),
    .s_wvalid(ocl_wvalid), .s_wready(ocl_wready), .s_bresp(), .s_bvalid(ocl_bvalid), .s_bready(ocl_bready), .s_araddr(ocl_araddr), .s_arvalid(ocl_arvalid),
    .s_arready(ocl_arready), .s_rdata(ocl_rdata), .s_rresp(), .s_rvalid(ocl_rvalid), .s_rready(ocl_rready),
    .m_awaddr(ma), .m_awvalid(mav), .m_awready(mar), .m_wdata(md), .m_wstrb(), .m_wvalid(mwv), .m_wready(mwr), .m_bresp(mb), .m_bvalid(mbv), .m_bready(mbr),
    .m_araddr(mr), .m_arvalid(mrv), .m_arready(mrar), .m_rdata(mrd), .m_rresp(mrr), .m_rvalid(mrdv), .m_rready(mrdr), .c_req(), .c_we(), .c_addr(), .c_wd(), .c_rd('0));
  logic [15:0] c_awid, c_bid, c_arid, c_rid;
  logic [63:0] c_awaddr, c_araddr, c_wstrb;
  logic [7:0]  c_awlen, c_arlen;
  logic [2:0]  c_awsize, c_arsize;
  logic [1:0]  c_awburst, c_arburst, c_bresp, c_rresp;
  logic [511:0] c_wdata, c_rdata;
  logic c_awvalid, c_awready, c_wlast, c_wvalid, c_wready, c_bvalid, c_bready, c_arvalid, c_arready, c_rlast, c_rvalid, c_rready;
  fnxk_crossing u_crossing (.clk_f(clk_f), .rst_f_n(rst_f_n), .clk_c(clk_c), .rst_c_n(rst_c_n), .locked(locked), .mmcm_rst(),
    .f_ocl_awaddr(ma), .f_ocl_awvalid(mav), .f_ocl_awready(mar), .f_ocl_wdata(md), .f_ocl_wvalid(mwv), .f_ocl_wready(mwr), .f_ocl_bresp(mb), .f_ocl_bvalid(mbv), .f_ocl_bready(mbr),
    .f_ocl_araddr(mr), .f_ocl_arvalid(mrv), .f_ocl_arready(mrar), .f_ocl_rdata(mrd), .f_ocl_rresp(mrr), .f_ocl_rvalid(mrdv), .f_ocl_rready(mrdr),
    .c_ocl_awaddr(ca), .c_ocl_awvalid(cav), .c_ocl_awready(car), .c_ocl_wdata(cd), .c_ocl_wvalid(cwv), .c_ocl_wready(cwr), .c_ocl_bresp(cb), .c_ocl_bvalid(cbv), .c_ocl_bready(cbr),
    .c_ocl_araddr(cr), .c_ocl_arvalid(crv), .c_ocl_arready(crar), .c_ocl_rdata(crd), .c_ocl_rresp(crr), .c_ocl_rvalid(crdv), .c_ocl_rready(crdr),
    .c_write_ahead(ahead), .c_rst_core(rst_core),
    .f_awid('0), .f_awaddr(awaddr), .f_awlen(awlen), .f_awsize(3'd6), .f_awburst(2'b01), .f_awvalid(awvalid), .f_awready(awready),
    .f_wdata('0), .f_wstrb('1), .f_wlast(wlast), .f_wvalid(wvalid), .f_wready(wready), .f_bid(), .f_bresp(), .f_bvalid(bvalid), .f_bready(bready),
    .f_arid('0), .f_araddr('0), .f_arlen('0), .f_arsize(3'd6), .f_arburst(2'b01), .f_arvalid(1'b0), .f_arready(), .f_rid(), .f_rdata(), .f_rresp(), .f_rlast(), .f_rvalid(), .f_rready(1'b1),
    .c_tx_v(1'b0), .c_tx_pronto(), .c_tx_a('0), .c_tx_lotto('0), .c_tx_corsa('0), .c_tx_k('0), .c_tx_riga('0), .c_tx_ultima('0), .c_tx_d('0),
    .f_tx_v(), .f_tx_pronto(1'b1), .f_tx_a(), .f_tx_lotto(), .f_tx_corsa(), .f_tx_k(), .f_tx_riga(), .f_tx_ultima(), .f_tx_d(),
    .c_cr_v(1'b0), .c_cr_pronto(), .c_cr_a('0), .c_cr_lotto('0), .f_cr_v(), .f_cr_pronto(1'b1), .f_cr_a(), .f_cr_lotto(),
    .f_rx_v(1'b0), .f_rx_pronto(), .f_rx_lotto('0), .f_rx_corsa('0), .f_rx_k('0), .f_rx_riga('0), .f_rx_ultima('0), .f_rx_d('0),
    .c_rx_v(), .c_rx_lotto(), .c_rx_corsa(), .c_rx_k(), .c_rx_riga(), .c_rx_ultima(), .c_rx_d(), .f_cred_v(1'b0), .f_cred_lotto('0), .c_cred_v(), .c_cred_lotto(), .*);
  fnx_cl #(.NX(1), .NY(1)) u_fnx (.clk(clk_c), .rst_n(rst_c_n), .o_rst_core(rst_core), .write_ahead(ahead),
    .ocl_awaddr(ca), .ocl_awvalid(cav), .ocl_awready(car), .ocl_wdata(cd), .ocl_wvalid(cwv), .ocl_wready(cwr), .ocl_bresp(cb), .ocl_bvalid(cbv), .ocl_bready(cbr),
    .ocl_araddr(cr), .ocl_arvalid(crv), .ocl_arready(crar), .ocl_rdata(crd), .ocl_rresp(crr), .ocl_rvalid(crdv), .ocl_rready(crdr),
    .pcis_awid(c_awid), .pcis_awaddr(c_awaddr), .pcis_awlen(c_awlen), .pcis_awsize(c_awsize), .pcis_awburst(c_awburst), .pcis_awvalid(c_awvalid), .pcis_awready(c_awready),
    .pcis_wdata(c_wdata), .pcis_wstrb(c_wstrb), .pcis_wlast(c_wlast), .pcis_wvalid(c_wvalid), .pcis_wready(c_wready), .pcis_bid(c_bid), .pcis_bresp(c_bresp), .pcis_bvalid(c_bvalid), .pcis_bready(c_bready),
    .pcis_arid(c_arid), .pcis_araddr(c_araddr), .pcis_arlen(c_arlen), .pcis_arsize(c_arsize), .pcis_arburst(c_arburst), .pcis_arvalid(c_arvalid), .pcis_arready(c_arready),
    .pcis_rid(c_rid), .pcis_rdata(c_rdata), .pcis_rresp(c_rresp), .pcis_rlast(c_rlast), .pcis_rvalid(c_rvalid), .pcis_rready(c_rready),
    .tx_v(), .tx_pronto(1'b1), .tx_a(), .tx_lotto(), .tx_corsa(), .tx_k(), .tx_riga(), .tx_ultima(), .tx_d(), .rx_v(1'b0), .rx_lotto('0), .rx_corsa('0), .rx_k('0), .rx_riga('0),
    .rx_ultima('0), .rx_d('0), .cr_v(), .cr_pronto(1'b1), .cr_a(), .cr_lotto(), .cred_v(1'b0), .cred_lotto('0),
    .o_corre(h_req), .o_stato({h_we, rst_m}), .o_ciclo(h_addr), .t_wep(), .t_wen(), .t_mwe(), .t_xwe(), .t_wap(), .t_wan(), .t_wdp(), .t_wdn(), .t_mwa(), .t_mwd(), .t_xslot(), .t_xval());
endmodule
