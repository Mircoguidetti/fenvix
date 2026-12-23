module q(input clk, input [3:0] x, output [3:0] o0, output o1);
  s u(.clk(clk), .x(x), .y(o0));
  assign impl = x[0] & x[1];
  assign o1 = impl;
endmodule
