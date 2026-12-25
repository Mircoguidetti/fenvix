module uc(input a = 1'b1, input [3:0] b = 4'h9, output [3:0] y, z); assign y = {4{a}} ^ b; assign z = b + 1; endmodule
module nn_unconnected(input clk, input [3:0] c, output [3:0] q, r); uc u(.b(c), .y(q), .z()); uc v(.y(r)); endmodule
