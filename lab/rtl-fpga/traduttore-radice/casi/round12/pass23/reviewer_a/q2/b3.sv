//# b3
module t(input clk, input signed [7:0] b, input [31:0] x, output logic [31:0] o, p); always_comb begin o = x; o ^= 32'(b >>> 1); p = 32'(b / 2) + x; end endmodule
