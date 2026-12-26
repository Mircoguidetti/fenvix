//# p5
module t(input clk, input signed [79:0] a, input signed [69:0] b, output logic signed [79:0] o, p); assign o = a / b, p = a % b; endmodule
