module w6(input clk, input [7:0] a, input [6:0] n, input [99:0] b, output logic [99:0] y0, y1, y2, y3, y4, y5, output [127:0] y6, y7);
assign y0 = {<<8{b}}; assign y1 = {<<{b}}; assign y2 = {<<7{b}}; assign y3 = {<<33{b}}; assign y4 = {<<128{b}}; assign y5 = {<<101{b}}; assign y6 = {<<16{b, a, a}}; assign y7 = {<<32{b}};
endmodule
