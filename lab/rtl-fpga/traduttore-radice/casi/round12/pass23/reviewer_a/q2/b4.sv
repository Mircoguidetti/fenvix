//# b4
module t(input clk, input signed [7:0] b, input [15:0] x, output logic [15:0] o); assign o = x + 16'(b >>> 3); endmodule
