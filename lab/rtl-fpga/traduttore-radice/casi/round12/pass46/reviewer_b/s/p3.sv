module q0 #(parameter P = 1'b0) (input [3:0] a, output [7:0] y, output [7:0] w); assign y = {a, P}; assign w = $bits(P); endmodule
module q1 #(parameter P = 8'h0) (input [3:0] a, output [7:0] y, output [7:0] w); assign y = {a, P}; assign w = $bits(P); endmodule
module q2 #(parameter P = 0) (input [3:0] a, output [7:0] y, output [7:0] w); assign y = {a, P}; assign w = $bits(P); endmodule
module p3 (input [3:0] a, output [7:0] y0, y1, y2, w0, w1, w2);
 q0 #(.P(1'b1)) u0(a, y0, w0); q1 #(.P(1'b1)) u1(a, y1, w1); q2 #(.P(1'b1)) u2(a, y2, w2); endmodule
