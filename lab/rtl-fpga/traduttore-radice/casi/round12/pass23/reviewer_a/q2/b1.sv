//# b1
module t(input clk, input signed [7:0] b, output logic [31:0] o); assign o = 32'(b >>> 1); endmodule
