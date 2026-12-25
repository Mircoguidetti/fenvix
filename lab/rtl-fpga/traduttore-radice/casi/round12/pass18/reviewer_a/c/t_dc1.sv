module t_dc1(input clk, input d, input [7:0] a, output reg [7:0] y);
  reg en; always @(posedge clk) en <= #1 d; wire g = clk & en; always @(posedge g) y <= a;
endmodule
