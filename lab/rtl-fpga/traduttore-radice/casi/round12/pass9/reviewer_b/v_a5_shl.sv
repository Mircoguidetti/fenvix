module t(input clk, input signed [31:0] d, input [63:0] s, output [7:0] y);
  assign y = 8'(d >>> s);
endmodule
