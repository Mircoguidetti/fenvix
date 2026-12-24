// One FPGA of the tests: the real v4 machine (core-v4, used from outside) attached to the exchange, as it will be in the CL. The two `rst`
// are separate (contract, rule 7).
module real_cores_top #(
  parameter int NX = 2, parameter int NY = 2, parameter int L = 4, parameter int W = 64, parameter int DP = 2, parameter int DT = 1,
  parameter int CP = 256, parameter int XF = 512, parameter int CN = 8, parameter int NLOT = 64, parameter int NAG = 256,
  parameter int NRAC = 4096, parameter int NCON = 4096, parameter int NRIGHE = 1024, parameter logic [2047:0] SENZA_MEM = '0
) (
  input  logic         clk, rst, rst_core,
  input  logic         h_req, h_we, input logic [31:0] h_addr, input logic [63:0] h_wd, output logic h_ack, output logic [63:0] h_rd,
  output logic [1:0]   o_stato, output logic o_errore, output logic [31:0] o_j,
  input  logic         c_req, c_we, input logic [6:0] c_addr, input logic [31:0] c_wd, output logic [31:0] c_rd,
  output logic         m_awvalid, input logic m_awready, output logic [15:0] m_awid,
  output logic [63:0]  m_awaddr, output logic [7:0] m_awlen, output logic [2:0] m_awsize, output logic [1:0] m_awburst,
  output logic         m_wvalid, input logic m_wready, output logic [511:0] m_wdata, output logic [63:0] m_wstrb, output logic m_wlast,
  input  logic         m_bvalid, output logic m_bready, input logic [15:0] m_bid, input logic [1:0] m_bresp,
  output logic         m_arvalid, input logic m_arready, output logic [15:0] m_arid,
  output logic [63:0]  m_araddr, output logic [7:0] m_arlen, output logic [2:0] m_arsize, output logic [1:0] m_arburst,
  input  logic         m_rvalid, output logic m_rready, input logic [15:0] m_rid, input logic [511:0] m_rdata, input logic [1:0] m_rresp,
  input  logic         m_rlast
);
  logic tx_v, tx_pronto, tx_ultima, rx_v, rx_ultima, cr_v, cr_pronto, cred_v;
  logic [7:0] tx_a, tx_riga, rx_riga, cr_a;
  logic [15:0] tx_lotto, tx_corsa, rx_lotto, rx_corsa, cr_lotto, cred_lotto;
  logic [31:0] tx_k, rx_k;
  logic [511:0] tx_d, rx_d;
  fnx4_macchina #(.NX(NX), .NY(NY), .L(L), .W(W), .DP(DP), .DT(DT), .CP(CP), .XF(XF), .CN(CN), .NLOT(NLOT), .NAG(NAG), .NRAC(NRAC),
                  .NCON(NCON), .NRIGHE(NRIGHE), .SENZA_MEM(SENZA_MEM)) machine (
    .clk, .rst(rst_core), .h_req, .h_we, .h_addr, .h_wd, .h_ack, .h_rd,
    .tx_v, .tx_pronto, .tx_a, .tx_lotto, .tx_corsa, .tx_k, .tx_riga, .tx_ultima, .tx_d,
    .rx_v, .rx_lotto, .rx_corsa, .rx_k, .rx_riga, .rx_ultima, .rx_d,
    .cr_v, .cr_pronto, .cr_a, .cr_lotto, .cred_v, .cred_lotto, .o_stato, .o_errore, .o_j,
    .o_av(), .o_fine(), .t_wep(), .t_wen(), .t_mwe(), .t_xwe(), .t_wap(), .t_wan(), .t_wdp(), .t_wdn(), .t_mwa(), .t_mwd(), .t_xval());
  fnxs_exchange exchange (.rx_pronto(1'b1), .*);
endmodule
