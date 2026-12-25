module t_d4(input clk, input [7:0] a, b, input s, output reg [7:0] y, z);
  always @(posedge clk) y <= #1 a; always @(posedge clk) z <= y;
endmodule
