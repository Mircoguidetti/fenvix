module t_pow(input clk, input signed [7:0] x, input [31:0] u, output [31:0] p, q, r, s, t);
  assign p = u - -(x**2);
  assign q = u + (x**2 + 1);
  assign r = u + (x**2 <<< 1);
  assign s = u[0] ? x**2 : u;
  assign t = u + ~(x**2);
endmodule
