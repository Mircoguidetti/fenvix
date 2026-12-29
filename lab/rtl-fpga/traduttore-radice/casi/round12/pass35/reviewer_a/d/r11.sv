module t(input clk, input ck2, input [7:0] d, output reg [7:0] q); reg [7:0] m [0:1]; always @(posedge clk) m[0]<=d; always @(posedge ck2) m[1]<=m[0]; always @(negedge clk) q<=m[1]^m[0]; endmodule
