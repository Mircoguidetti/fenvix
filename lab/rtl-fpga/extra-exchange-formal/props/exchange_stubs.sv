// fnxs_send and fnxs_receive seen from fnxs_exchange: same names, same ports, nothing inside. Every output is free at every cycle, so what is proved about
// fnxs_exchange with these holds with the real ones. exchange_ind.sv assumes only what is proved in send_ind.sv and recv_ind.sv.
/* verilator lint_off */
module fnxs_send #(parameter int BB = 9, parameter int MAX_WRITES = 32, parameter logic [23:0] POS0 = '0) (
  input logic clk, rst, on, output logic quiet, idle, input logic [2:0] me, input logic [3:0] ring_a, input logic [15:0] session, input logic [8:0] active,
  input logic [15:0] credit_wait, input logic [8:0][63:0] ring, bell, input logic tx_v, output logic tx_pronto, input logic tx_self, input logic [7:0] tx_a, tx_riga,
  input logic [15:0] tx_lotto, tx_corsa, input logic [31:0] tx_k, input logic tx_ultima, input logic [511:0] tx_d,
  output logic self_v, output logic [15:0] self_lot, self_run, output logic [31:0] self_k, output logic [7:0] self_line, output logic self_last, output logic [511:0] self_d,
  input logic cr_v, output logic cr_pronto, input logic [7:0] cr_a, input logic [15:0] cr_lotto,
  input logic [8:0][23:0] head_to, output logic [8:0][23:0] tail_to, input logic [8:0][23:0] head_from,
  output logic e_bresp, e_off, e_lot, n_message, n_line, n_credits_only, n_bell, n_full,
  output logic m_awvalid, input logic m_awready, output logic [63:0] m_awaddr, output logic [7:0] m_awlen, output logic m_wvalid, input logic m_wready,
  output logic [511:0] m_wdata, output logic [63:0] m_wstrb, output logic m_wlast, input logic m_bvalid, input logic [1:0] m_bresp);
endmodule
module fnxs_receive #(parameter int BB = 9, parameter int NID = 24, parameter int BS = 18, parameter logic [23:0] POS0 = '0) (
  input logic clk, rst, on, output logic quiet, input logic [2:0] me, input logic [3:0] ring_a, input logic [15:0] session, input logic [8:0] active,
  input logic [15:0] cadence, input logic [63:0] my_bell, input logic [8:0][63:0] ring, output logic [8:0][23:0] head_to, input logic [8:0][23:0] tail_to, output logic [8:0][23:0] head_from,
  output logic o_v, input logic o_ready, output logic [15:0] o_lot, o_run, output logic [31:0] o_k, output logic [7:0] o_line, output logic o_last, output logic [511:0] o_d,
  output logic cred_v, input logic cred_pronto, output logic [15:0] cred_lotto, output logic e_rresp, e_bell, e_stuck, n_message, n_line, n_reread,
  output logic m_arvalid, input logic m_arready, output logic [63:0] m_araddr, output logic [7:0] m_arlen, output logic [4:0] m_arid,
  input logic m_rvalid, input logic [4:0] m_rid, input logic [511:0] m_rdata, input logic [1:0] m_rresp, input logic m_rlast);
endmodule
