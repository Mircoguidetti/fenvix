module t_g1(input clk, input [7:0] a, output reg [7:0] y, z);
  reg [1:0] m = 2, k = 1; reg [7:0] v = 7; always @(m, k) v = m + k; always @(posedge clk) begin k <= 1; y <= v + a; end
endmodule
