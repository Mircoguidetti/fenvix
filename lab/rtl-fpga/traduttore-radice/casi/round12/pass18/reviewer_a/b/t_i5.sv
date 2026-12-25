module t_i5(input clk, input [7:0] a, output reg [7:0] y);
  reg [1:0] m = 2; reg [7:0] v = 7; always @* v = m; always @(posedge clk) begin m <= m + a; y <= v + a; end
endmodule
