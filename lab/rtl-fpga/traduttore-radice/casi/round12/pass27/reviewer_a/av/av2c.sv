module av2c(input clk, input [7:0] a, output [2:0] y); wire [7:0] v = a; assign y = v[$bits(v) -: 3]; endmodule
