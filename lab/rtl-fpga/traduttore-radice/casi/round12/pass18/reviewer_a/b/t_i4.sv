module t_i4(input clk, input [7:0] a, output reg [7:0] y);
  wire [1:0] m = 2; reg [7:0] v = 7; always @* v = m; always @(posedge clk) y <= v + a;
endmodule
