module t_p7(input clk, input signed [7:0] x, y, input [15:0] u, output [31:0] q, output [15:0] r);
  function [31:0] sq(input signed [7:0] a); sq = a**2 + 32'd0; endfunction
  assign q = sq(x); assign r = (x - y)**2 + u;
endmodule
