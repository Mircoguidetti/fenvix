module t_i6(input clk, input [7:0] a, output reg [7:0] y);
  reg [1:0] m = 2; reg [7:0] v; always @* v = m; always @(posedge clk) begin m <= a; y <= v + a; end
endmodule
