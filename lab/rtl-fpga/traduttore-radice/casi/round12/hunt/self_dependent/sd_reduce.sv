module sd_reduce(input clk, input [3:0] a, output [7:0] y); wire [7:0] x; assign x = {^x[6:0], |x[5:0], &x[4:0], ^x[3:0], a}; assign y = x; endmodule
