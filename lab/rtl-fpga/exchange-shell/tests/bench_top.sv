// exchange_shell for the bench of scambio-pcim: the shell side of the PCIM keeps the names of fnxs_scambio (m_*), so the memory and the
// bus referee of that bench plug in unchanged. The OCL to the CL answers with a constant. `probe` is register 3, seen every cycle.
module bench_top #(
  parameter logic [23:0] POS0 = '0
) (
  input  logic         clk, rst,
  input  logic         tx_v, output logic tx_pronto,
  input  logic [7:0]   tx_a, input logic [15:0] tx_lotto, tx_corsa, input logic [31:0] tx_k,
  input  logic [7:0]   tx_riga, input logic tx_ultima, input logic [511:0] tx_d,
  input  logic         cr_v, output logic cr_pronto, input logic [7:0] cr_a, input logic [15:0] cr_lotto,
  output logic         rx_v, input logic rx_pronto,
  output logic [15:0]  rx_lotto, rx_corsa, output logic [31:0] rx_k,
  output logic [7:0]   rx_riga, output logic rx_ultima, output logic [511:0] rx_d,
  output logic         cred_v, output logic [15:0] cred_lotto,
  input  logic [31:0]  ocl_cl_awaddr, input logic ocl_cl_awvalid, output logic cl_ocl_awready,
  input  logic [31:0]  ocl_cl_wdata, input logic [3:0] ocl_cl_wstrb, input logic ocl_cl_wvalid, output logic cl_ocl_wready,
  output logic [1:0]   cl_ocl_bresp, output logic cl_ocl_bvalid, input logic ocl_cl_bready,
  input  logic [31:0]  ocl_cl_araddr, input logic ocl_cl_arvalid, output logic cl_ocl_arready,
  output logic [31:0]  cl_ocl_rdata, output logic [1:0] cl_ocl_rresp, output logic cl_ocl_rvalid, input logic ocl_cl_rready,
  output logic         m_awvalid, input logic m_awready, output logic [15:0] m_awid,
  output logic [63:0]  m_awaddr, output logic [7:0] m_awlen, output logic [2:0] m_awsize, output logic [1:0] m_awburst,
  output logic         m_wvalid, input logic m_wready, output logic [511:0] m_wdata, output logic [63:0] m_wstrb, output logic m_wlast,
  input  logic         m_bvalid, output logic m_bready, input logic [15:0] m_bid, input logic [1:0] m_bresp,
  output logic         m_arvalid, input logic m_arready, output logic [15:0] m_arid,
  output logic [63:0]  m_araddr, output logic [7:0] m_arlen, output logic [2:0] m_arsize, output logic [1:0] m_arburst,
  input  logic         m_rvalid, output logic m_rready, input logic [15:0] m_rid, input logic [511:0] m_rdata, input logic [1:0] m_rresp,
  input  logic         m_rlast,
  output logic [2:0]   probe, output logic i_awvalid, i_awready, output logic fixed_bad
);
  logic [3:0]  awcache, awqos, arcache, arqos;
  logic [2:0]  awprot, arprot;
  logic        awlock, arlock;
  logic [54:0] awuser, aruser;
  logic [15:0] wid;
  logic [63:0] wuser;
  exchange_shell #(.POS0(POS0)) dut (
    .rst_n(!rst),
    .ocl_awaddr(), .ocl_awvalid(), .ocl_awready(1'b1), .ocl_wdata(), .ocl_wstrb(), .ocl_wvalid(), .ocl_wready(1'b1),
    .ocl_bresp(2'b00), .ocl_bvalid(1'b1), .ocl_bready(), .ocl_araddr(), .ocl_arvalid(), .ocl_arready(1'b1),
    .ocl_rdata(32'h0BADC1C1), .ocl_rresp(2'b00), .ocl_rvalid(1'b1), .ocl_rready(),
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
    .sh_cl_pcim_rvalid(m_rvalid), .cl_sh_pcim_rready(m_rready), .*);
  always_ff @(posedge clk) probe <= {dut.scambio.niente, dut.scambio.fermo, dut.scambio.acceso};
  assign i_awvalid = dut.m_awvalid;
  assign i_awready = dut.m_awready;
  assign fixed_bad = |{awcache, awqos, arcache, arqos, awprot, arprot, awlock, arlock, awuser, aruser, wid, wuser};
endmodule
