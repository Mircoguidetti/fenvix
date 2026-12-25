module t_rep(input clk, input [1:0] a, b, output reg [7:0] y, z);
  always @(posedge clk) begin y = 0; repeat (a + b) y = y + 1; z = 0; for (int i = 0; i < a + b; i++) z = z + 1; end
endmodule
