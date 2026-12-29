module a4(input clk, input [31:0] a, b, output reg signed [31:0] q, r, input signed [63:0] c, d, output reg signed [63:0] q2, r2);
 always @(posedge clk) begin q <= $signed(a) / $signed(b); r <= $signed(a) % $signed(b); q2 <= c / d; r2 <= c % d; end
endmodule
