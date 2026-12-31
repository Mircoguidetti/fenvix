//C ca=4@0,cb=2@0
module g_two_40079(input ca, cb, input r0, input e0, e1, input [1:0] a, b,
  output [1:0] oq4, oq5);
  wire g0 = cb & e0;
  logic [1:0] q1; always_ff @(posedge cb or posedge r0) if (r0) q1 <= '1; else q1 <= b;
  logic h2; always_latch if (ca) h2 = e1; wire g2 = ca | ~h2;
  logic [1:0] q3; always_ff @(posedge ca or posedge r0) if (r0) q3 <= 1; else q3 <= q1 + q1;
  logic [1:0] q4; always_ff @(negedge g0 or posedge r0) if (r0) q4 <= 0; else q4 <= e1 ? q3 : a;
  logic [1:0] q5 = 1; always_ff @(posedge g2) q5 <= e1 ? a : q3;
  logic h6; always_latch if (cb) h6 = e0; wire g6 = cb | ~h6;
  wire [1:0] l7 = a;
  assign oq4 = q4;
  assign oq5 = q5;
endmodule
