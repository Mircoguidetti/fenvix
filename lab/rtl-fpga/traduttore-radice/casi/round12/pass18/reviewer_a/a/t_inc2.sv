module t_inc2(input clk, input [7:0] a, b, input s, output reg [7:0] y);
  always @(a or s) if (s) y = a; else y = b;
endmodule
