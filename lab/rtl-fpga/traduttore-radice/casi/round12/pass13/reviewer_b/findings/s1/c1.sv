module c1(input clk, input [3:0] a, output [7:0] o, output [3:0] p); wire [7:0] w; assign w[3:0] = 0; assign w[7:4] = a; assign o = w; 
wire [3:0] x [0:2]; assign x[0] = 0; assign x[1] = a; assign x[2] = x[1]+x[0]; assign p = x[2]; endmodule
