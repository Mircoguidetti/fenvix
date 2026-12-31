//C ca=4@1,cb=2@0,cc=6@1
module g_two_20071(input ca, cb, cc, input r0, input e0, e1, input [1:0] a, b,
  output [1:0] oq5);
  logic h0; always_latch if (cc) h0 = e1; wire g0 = cc | ~h0;
  wire g1 = e0 ? ca : ca;
  logic h2; always_latch if (cc) h2 = e0; wire g2 = cc | ~h2;
  logic g3 = 0; always_ff @(posedge g0) g3 <= ~g3;
  wire [1:0] l4 = a;
  wire t5 = r0 | e1; logic [1:0] q5; always_ff @(posedge g3 or posedge t5) if (t5) q5 <= 0; else q5 <= b;
  logic g6 = 0; always_ff @(posedge cc) g6 <= ~g6;
  logic g7 = 0; always_ff @(posedge g6) g7 <= ~g7;
  assign oq5 = q5;
endmodule
