//C ca=4@0,cb=4@1
module g_two_40039(input ca, cb, input r0, input e0, e1, input [1:0] a, b,
  output [1:0] ol2, ol1);
  logic h0; always_latch if (ca) h0 = e0; wire g0 = ca | ~h0;
  logic [1:0] l1; always_latch if (((e1 & cb) | (ca ? ca : e0))) l1 = b;
  logic [1:0] l2; always_latch if (ca) l2 = ~b;
  logic [1:0] m3[4]; wire [1:0] q3 = m3[{e1,e0}]; always_ff @(posedge g0) m3[{e0,e0}] <= l1;
  logic [1:0] l4; always_latch if ((cb & (e0 ^ cb))) l4 = ~l1;
  assign ol2 = l2;
  assign ol1 = l1;
endmodule
