module t_g3(input clk, input [7:0] a, output reg [7:0] y);
  reg [1:0] m = 0; reg [7:0] v; initial v = 7; always @(*) v = m + 1; always @(posedge clk) begin m <= m + a[0]; y <= v; end
endmodule
