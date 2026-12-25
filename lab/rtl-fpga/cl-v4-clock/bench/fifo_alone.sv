// The queue of the crossing by itself: the two depths in use, narrow, so that a hundred million cycles fit in a few minutes (fifo_alone.cpp)
module fifo_alone (
  input  logic w_clk, w_clr, r_clk, r_clr, r_open,
  input  logic a_wv, a_rr, output logic a_wr, a_rv, input logic [31:0] a_wd, output logic [31:0] a_rd,
  input  logic b_wv, b_rr, output logic b_wr, b_rv, input logic [15:0] b_wd, output logic [15:0] b_rd
);
  fnxk_fifo #(.W(32), .A(5)) a (.w_clk(w_clk), .w_clr(w_clr), .w_valid(a_wv), .w_ready(a_wr), .w_data(a_wd),
                                .r_clk(r_clk), .r_clr(r_clr), .r_open(r_open), .r_valid(a_rv), .r_ready(a_rr), .r_data(a_rd));
  fnxk_fifo #(.W(16), .A(9)) b (.w_clk(w_clk), .w_clr(w_clr), .w_valid(b_wv), .w_ready(b_wr), .w_data(b_wd),
                                .r_clk(r_clk), .r_clr(r_clr), .r_open(r_open), .r_valid(b_rv), .r_ready(b_rr), .r_data(b_rd));
endmodule
