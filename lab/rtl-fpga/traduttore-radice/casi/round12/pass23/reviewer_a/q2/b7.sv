//# b7
module t(input clk, input signed [15:0] b, input signed [7:0] c, input [15:0] x, output logic [15:0] o); assign o = x + 16'((b * c) >>> 3); endmodule
