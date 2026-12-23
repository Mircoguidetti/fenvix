module t(input clk, input [3:0] i, input [7:0] d, input we, output reg [7:0] q);
 reg [7:0] m [0:9]; always @(posedge clk) begin if (we) m[i] <= d; q <= m[i]; end endmodule
