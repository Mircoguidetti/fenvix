module t(input clk, input [3:0] lo, hi, input [7:0] d, output reg [7:0] y); reg [7:0] m [1:12]; always @(posedge clk) begin m[(lo + hi) >> 1] <= d; y <= m[1] ^ m[8] ^ m[9] ^ m[10]; end endmodule
