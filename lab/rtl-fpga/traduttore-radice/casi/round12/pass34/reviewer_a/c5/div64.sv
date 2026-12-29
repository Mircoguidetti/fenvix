
module t(input clk, input [63:0] a, b, input s, output logic [63:0] q, r); always_ff @(posedge clk) if (b != 0) begin q <= s ? $signed(a) / $signed(b) : a / b; r <= s ? $signed(a) % $signed(b) : a % b; end endmodule
