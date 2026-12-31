//C ca=2@0,cb=6@1,cc=4@0
module u_g_two4(input ca, cb, cc, input r0, input e0, e1, input [3:0] a, b,
  output [3:0] ol0);
  logic [3:0] l0; always_latch if (ca) l0 = ~b;
  logic h1; always_latch if (ca) h1 = e0; wire g1 = ca | ~h1;
  logic h2; always_latch if (!cc) h2 = e1; wire g2 = cc & h2;
  logic g3 = 0; always_ff @(posedge g2) g3 <= ~g3;
  logic h4; always_latch if (ca) h4 = g3; wire g4 = ca | ~h4;
  logic [3:0] qz; always_ff @(posedge cc) qz <= ~a;
  assign ol0 = l0;
endmodule
