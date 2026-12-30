// two-clock FIFO, gray pointers, 2-flop synchronisers in a small module, first word fall through
module sync2 #(parameter int W = 1, parameter logic [W-1:0] RV = '0) (input logic ck, rn, input logic [W-1:0] d, output logic [W-1:0] q);
  logic [W-1:0] m;
  always_ff @(posedge ck, negedge rn) if (!rn) {q, m} <= {RV, RV}; else {q, m} <= {m, d};
endmodule
module a01 #(parameter int D = 8, type T = struct packed {logic [2:0] id; logic last; logic [11:0] data;}) (
  input logic wck, rck, wrst_n, rrst_n, input logic push, pop, input T din, output T dout, output logic full, empty, afull, output logic [3:0] wlevel, rlevel);
  localparam int A = $clog2(D);
  typedef logic [A:0] ptr_t;
  T mem [D];
  ptr_t wb, rb, wg, rg, wg_r, rg_w;
  function automatic ptr_t b2g(ptr_t b); return b ^ (b >> 1); endfunction
  function automatic ptr_t g2b(ptr_t g); ptr_t b; b = '0; for (int i = A; i >= 0; i--) b[i] = ^(g >> i); return b; endfunction
  wire do_w = push & ~full, do_r = pop & ~empty;
  ptr_t wn, rn_; assign wn = wb + ptr_t'(do_w); assign rn_ = rb + ptr_t'(do_r);
  always_ff @(posedge wck or negedge wrst_n) if (!wrst_n) begin wb <= '0; wg <= '0; full <= 1'b0; end
    else begin wb <= wn; wg <= b2g(wn); full <= b2g(wn) == {~rg_w[A:A-1], rg_w[A-2:0]}; end
  always_ff @(posedge wck) if (do_w) mem[wb[A-1:0]] <= din;
  always_ff @(posedge rck or negedge rrst_n) if (!rrst_n) begin rb <= '0; rg <= '0; empty <= 1'b1; end
    else begin rb <= rn_; rg <= b2g(rn_); empty <= b2g(rn_) == wg_r; end
  sync2 #(.W(A+1)) s0 (.ck(wck), .rn(wrst_n), .d(rg), .q(rg_w)), s1 (.ck(rck), .rn(rrst_n), .d(wg), .q(wg_r));
  assign dout = mem[rb[A-1:0]];
  assign wlevel = wb - g2b(rg_w), rlevel = g2b(wg_r) - rb;
  assign afull = wlevel >= D - 2;
endmodule
