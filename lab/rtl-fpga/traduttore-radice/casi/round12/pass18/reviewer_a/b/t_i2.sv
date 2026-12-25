module t_i2(input clk, input [7:0] a, output reg [7:0] y);
  reg [1:0] m; initial m = 2; reg [7:0] v = 7; always @* v = m; always @(posedge clk) y <= v + a;
endmodule
