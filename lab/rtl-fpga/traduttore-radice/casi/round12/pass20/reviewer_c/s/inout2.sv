module pad(inout [3:0] b, input [3:0] d, input oe, output [3:0] i); assign b = oe ? d : 4'hz; assign i = b; endmodule
module t_inout2(input clk, input [3:0] a, c, input e, output [3:0] o, p); wire [3:0] bus; pad u(bus, a, e, o); pad v(bus, c, ~e, p); endmodule
