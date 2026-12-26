module st5(input clk, input [8:0] a, output logic [8:0] y, z, w, output [8:0] e);
assign y = {<<12{a}}; assign z = {<<10{a}}; assign w = {<<9{a}}; assign e = a;
endmodule
