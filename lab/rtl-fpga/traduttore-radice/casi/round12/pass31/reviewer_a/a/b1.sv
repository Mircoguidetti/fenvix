module m(input clk, input [3:0] a = 9, output logic [3:0] q);
  logic [3:0] tab [4];
  initial for (int i = 0; i < 4; i++) tab[i] = a + i;
  assign q = tab[a[1:0]];
endmodule
module t(input clk, output [3:0] q, output [3:0] q2);
  m u(.clk(clk), .q(q));
  m u2(.clk(clk), .q(q2));
endmodule
