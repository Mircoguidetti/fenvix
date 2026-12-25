// The whole crossing by itself (crossing_alone.cpp). Ports of fnxk_crossing, plus what its queues are doing: the program needs to know when they
// are closed to say which rows may be lost. The rules that do not depend on this are checked apart: see the head of the program.
module crossing_alone (
  input  logic          clk_f, rst_f_n,
  input  logic          clk_c, output logic rst_c_n,
  input  logic          locked, output logic mmcm_rst,
  // OCL, from exchange_ocl_tap
  input  logic [31:0]   f_ocl_awaddr, input logic f_ocl_awvalid, output logic f_ocl_awready,
  input  logic [31:0]   f_ocl_wdata, input logic f_ocl_wvalid, output logic f_ocl_wready,
  output logic [1:0]    f_ocl_bresp, output logic f_ocl_bvalid, input logic f_ocl_bready,
  input  logic [31:0]   f_ocl_araddr, input logic f_ocl_arvalid, output logic f_ocl_arready,
  output logic [31:0]   f_ocl_rdata, output logic [1:0] f_ocl_rresp, output logic f_ocl_rvalid, input logic f_ocl_rready,
  output logic [31:0]   c_ocl_awaddr, output logic c_ocl_awvalid, input logic c_ocl_awready,
  output logic [31:0]   c_ocl_wdata, output logic c_ocl_wvalid, input logic c_ocl_wready,
  input  logic [1:0]    c_ocl_bresp, input logic c_ocl_bvalid, output logic c_ocl_bready,
  output logic [31:0]   c_ocl_araddr, output logic c_ocl_arvalid, input logic c_ocl_arready,
  input  logic [31:0]   c_ocl_rdata, input logic [1:0] c_ocl_rresp, input logic c_ocl_rvalid, output logic c_ocl_rready,
  output logic          c_write_ahead,         // with the OCL request in progress: a PCIS write was waiting or not finished
  // PCIS, from the shell
  input  logic [15:0]   f_awid, input logic [63:0] f_awaddr, input logic [7:0] f_awlen, input logic [2:0] f_awsize, input logic [1:0] f_awburst,
  input  logic          f_awvalid, output logic f_awready,
  input  logic [511:0]  f_wdata, input logic [63:0] f_wstrb, input logic f_wlast, input logic f_wvalid, output logic f_wready,
  output logic [15:0]   f_bid, output logic [1:0] f_bresp, output logic f_bvalid, input logic f_bready,
  input  logic [15:0]   f_arid, input logic [63:0] f_araddr, input logic [7:0] f_arlen, input logic [2:0] f_arsize, input logic [1:0] f_arburst,
  input  logic          f_arvalid, output logic f_arready,
  output logic [15:0]   f_rid, output logic [511:0] f_rdata, output logic [1:0] f_rresp, output logic f_rlast, f_rvalid, input logic f_rready,
  output logic [15:0]   c_awid, output logic [63:0] c_awaddr, output logic [7:0] c_awlen, output logic [2:0] c_awsize, output logic [1:0] c_awburst,
  output logic          c_awvalid, input logic c_awready,
  output logic [511:0]  c_wdata, output logic [63:0] c_wstrb, output logic c_wlast, output logic c_wvalid, input logic c_wready,
  input  logic [15:0]   c_bid, input logic [1:0] c_bresp, input logic c_bvalid, output logic c_bready,
  output logic [15:0]   c_arid, output logic [63:0] c_araddr, output logic [7:0] c_arlen, output logic [2:0] c_arsize, output logic [1:0] c_arburst,
  output logic          c_arvalid, input logic c_arready,
  input  logic [15:0]   c_rid, input logic [511:0] c_rdata, input logic [1:0] c_rresp, input logic c_rlast, c_rvalid, output logic c_rready,
  // machine and exchange
  input  logic          c_rst_core,            // register 0x30, bit 0
  input  logic          c_tx_v, output logic c_tx_pronto, input logic [7:0] c_tx_a, input logic [15:0] c_tx_lotto, c_tx_corsa,
  input  logic [31:0]   c_tx_k, input logic [7:0] c_tx_riga, input logic c_tx_ultima, input logic [511:0] c_tx_d,
  output logic          f_tx_v, input logic f_tx_pronto, output logic [7:0] f_tx_a, output logic [15:0] f_tx_lotto, f_tx_corsa,
  output logic [31:0]   f_tx_k, output logic [7:0] f_tx_riga, output logic f_tx_ultima, output logic [511:0] f_tx_d,
  input  logic          c_cr_v, output logic c_cr_pronto, input logic [7:0] c_cr_a, input logic [15:0] c_cr_lotto,
  output logic          f_cr_v, input logic f_cr_pronto, output logic [7:0] f_cr_a, output logic [15:0] f_cr_lotto,
  input  logic          f_rx_v, output logic f_rx_pronto, input logic [15:0] f_rx_lotto, f_rx_corsa, input logic [31:0] f_rx_k,
  input  logic [7:0]    f_rx_riga, input logic f_rx_ultima, input logic [511:0] f_rx_d,
  output logic          c_rx_v, output logic [15:0] c_rx_lotto, c_rx_corsa, output logic [31:0] c_rx_k,
  output logic [7:0]    c_rx_riga, output logic c_rx_ultima, output logic [511:0] c_rx_d,
  input  logic          f_cred_v, input logic [15:0] f_cred_lotto,
  output logic          c_cred_v, output logic [15:0] c_cred_lotto,
  output logic          s_open, s_dead, s_lost, s_closed_f, s_closed_c, s_waits
);
  fnxk_crossing #(.CROSSING(1), .MHZ10(2000), .NLOT(64), .RETRY(12)) dut          /* the generator of the bench is quicker too */ (.*);
  assign s_open = dut.g_queues.open;
  assign s_dead = dut.g_queues.dead;
  assign s_lost = dut.g_queues.lost;
  assign s_closed_f = dut.g_queues.closed_f;
  assign s_closed_c = dut.g_queues.closed_c;
  assign s_waits = !dut.g_queues.tx_room;      // the machine has found the queue full
endmodule
