// the same place of the source, two instances: one folds its division (constant input), the other does not
module dch(input clk, input [15:0] a, input [15:0] b, output reg [15:0] q);
  always @(posedge clk)
    q <= a / b;
endmodule
module y01(input clk, input [15:0] a, b, output [15:0] q, r);
  dch u(clk, a, b, q);
  dch v(clk, a, a, r);
endmodule
