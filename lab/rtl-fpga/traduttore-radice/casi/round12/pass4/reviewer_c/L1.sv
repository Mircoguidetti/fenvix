module L1(input clk, input c, input [1:0] a, b, output [3:0] o);
  logic [1:0] t [0:1];
  always @* begin if (c) t[0] = a; t[1] = b; end
  assign o = {t[1], t[0]};
endmodule
