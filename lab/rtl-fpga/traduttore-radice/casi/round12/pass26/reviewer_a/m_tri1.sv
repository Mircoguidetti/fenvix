module buf1(inout [7:0] io, input oe, input [7:0] d, output [7:0] q); assign io = oe ? d : 8'bz; assign q = io; endmodule
module tri1(input clk, input oe, input [7:0] a, b, output [7:0] x, y); wire [7:0] io; buf1 u(io, oe, a, x); buf1 w(io, ~oe, b, y); endmodule
