module t_p5(input clk, input signed [7:0] x, input [31:0] u, output [31:0] q, r);
  assign q = u >> (x**2); assign r = {u} * (x**3);
endmodule
