module c(inout [3:0] b, input oe, input [3:0] d, output [3:0] q); assign b = oe ? d : 4'bz; assign q = b; endmodule
module t(input clk, input s, input [3:0] d, e, output [3:0] q, r); wire [3:0] b; c u(b, s, d, q); c v(b, ~s, e, r); endmodule
