// scan design by hand: muxed flops, lock-up latch between two domains, test clock, glitch free clock mux, reset synchronisers
module sffr #(parameter int W = 8) (input logic ck, rn, se, si, input logic [W-1:0] d, output logic [W-1:0] q, output logic so);
  always_ff @(posedge ck or negedge rn) if (!rn) q <= '0; else q <= se ? {q[W-2:0], si} : d;
  assign so = q[W-1];
endmodule
module ckmux (input logic a, b, s, rn, output logic y);
  logic a1, a2, b1, b2;
  always_ff @(posedge a or negedge rn) if (!rn) a1 <= 0; else a1 <= !s & !b2;
  always_ff @(negedge a or negedge rn) if (!rn) a2 <= 0; else a2 <= a1;
  always_ff @(posedge b or negedge rn) if (!rn) b1 <= 0; else b1 <= s & !a2;
  always_ff @(negedge b or negedge rn) if (!rn) b2 <= 0; else b2 <= b1;
  assign y = (a & a2) | (b & b2);
endmodule
module rsync (input logic ck, rn, tm, output logic ro); logic [1:0] r; always_ff @(posedge ck or negedge rn) if (!rn) r <= '0; else r <= {r[0], 1'b1}; assign ro = tm ? rn : r[1]; endmodule
module a05 (input logic clka, clkb, rst_n, sel, se, si, tm, input logic [7:0] d, output logic [7:0] qa, qb, output logic so);
  logic ck, ra, rb, sa, sl;
  ckmux m (.a(clka), .b(clkb), .s(sel), .rn(rst_n), .y(ck));
  rsync r0 (.ck(clka), .rn(rst_n), .tm, .ro(ra)); rsync r1 (.ck, .rn(rst_n), .tm, .ro(rb));
  sffr #(8) f0 (.ck(clka), .rn(ra), .se, .si, .d(d + qb), .q(qa), .so(sa));
  always_latch if (!clka) sl = sa;
  sffr #(8) f1 (.ck, .rn(rb), .se, .si(sl), .d(qa ^ {qb[0], qb[7:1]}), .q(qb), .so);
endmodule
