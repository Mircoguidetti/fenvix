module q0 #(parameter P = 1'b0) (input [3:0] a, output [7:0] y, output [7:0] w); assign y = {a, P}; assign w = $bits(P); endmodule
module p4 (input [3:0] a, output [7:0] y0, y1, w0, w1);
 q0 #(.P('1)) u0(a, y0, w0); q0 #(.P(1'b1)) u1(a, y1, w1); endmodule
