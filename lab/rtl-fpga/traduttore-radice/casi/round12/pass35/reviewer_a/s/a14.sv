module t(input clk, input [3:0] a, output reg [3:0] q); reg [3:0] m [0:3]; always @(posedge clk) begin m[0:2] <= m[1:3]; m[3] <= a; q <= m[0]; end endmodule
