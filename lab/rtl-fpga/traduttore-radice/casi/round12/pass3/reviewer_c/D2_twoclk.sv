module D2_twoclk(input clk, clk2, input en, g, e, input [3:0] d, output logic [3:0] y);
  logic u; logic [3:0] v;
  always_latch if (g) u = e;
  always_latch if (en | (clk & ~clk2 & u)) v = d;
  assign y = v;
endmodule
