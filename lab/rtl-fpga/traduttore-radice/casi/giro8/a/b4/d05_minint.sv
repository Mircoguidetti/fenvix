module d05_minint(input clk, input [2:0] s, input signed [31:0] a, input signed [31:0] b, input signed [63:0] c, input signed [7:0] d, output reg signed [31:0] q, r, output reg signed [63:0] t, u, output reg signed [7:0] v, w);
wire signed [31:0] x = s[0] ? 32'sh80000000 : a, y = s[1] ? -1 : b; wire signed [63:0] z = s[0] ? 64'sh8000000000000000 : c, k = s[1] ? -64'sd1 : c >>> 40; wire signed [7:0] m = s[0] ? 8'sh80 : d, n = s[1] ? -8'sd1 : d >>> 3;
always @(posedge clk) begin q <= x / y; r <= x % y; t <= z / k; u <= z % k; v <= m / n; w <= m % n; end
endmodule
