module t(input clk, input [2:0] i, input [7:0] d, input we, output reg [7:0] q, output reg b, input [5:0] x);
 reg [7:0] m [0:5]; always @(posedge clk) begin if (we) m[i] <= d; q <= m[i]; b <= x[i]; end endmodule
