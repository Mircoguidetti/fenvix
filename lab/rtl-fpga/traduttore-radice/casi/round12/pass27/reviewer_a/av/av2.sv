module av2(input clk, input [7:0] a, output [1:0] y); wire [7:0] v = a; assign y = v[$clog2(100) +: 2]; endmodule
