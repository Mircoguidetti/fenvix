module t_g6(input clk, input [7:0] a, output reg [7:0] y);
  reg [1:0] m = 0; reg [7:0] v = 7; always @(*) v = u.w; sg u(m); always @(posedge clk) begin m <= m + a[0]; y <= v; end
endmodule
module sg(input [1:0] m); reg [7:0] w = 4; always @(m) w = m; endmodule
