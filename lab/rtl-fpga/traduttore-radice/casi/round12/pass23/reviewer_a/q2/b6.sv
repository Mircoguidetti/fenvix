//# b6
module t(input clk, input signed [15:0] b, input [15:0] x, output logic [15:0] o); assign o = x + 12'(b >>> 3); endmodule
