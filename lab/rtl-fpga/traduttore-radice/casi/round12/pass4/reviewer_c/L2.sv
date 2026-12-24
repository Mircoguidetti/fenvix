module L2(input clk, input c, input [1:0] a, b, output [3:0] o);
  logic [3:0] t;
  always @* begin if (c) t[1:0] = a; t[3:2] = b; end
  assign o = t;
endmodule
