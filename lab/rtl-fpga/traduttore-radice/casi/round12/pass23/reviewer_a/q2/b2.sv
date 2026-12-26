//# b2
module t(input clk, input signed [7:0] b, input [31:0] x, output logic [31:0] o); assign o = x ^ 32'(b >>> 1); endmodule
