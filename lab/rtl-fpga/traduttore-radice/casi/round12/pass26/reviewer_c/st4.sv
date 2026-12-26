module st4(input clk, input [15:0] a, output logic [15:0] y, output [15:0] e);
localparam int N = 20; logic [15:0] t; assign t = {<<N{a}}; assign y = t; assign e = a;
endmodule
