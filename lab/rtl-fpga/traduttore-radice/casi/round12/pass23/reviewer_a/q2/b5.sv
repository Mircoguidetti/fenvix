//# b5
module t(input clk, input signed [7:0] b, input [15:0] x, output logic [15:0] o, output [15:0] p, q, output r); assign o = x + 16'(b / 3), p = x - 16'(-b), q = {16'(b >>> 1)}; assign r = 16'(b >>> 1) > x; endmodule
