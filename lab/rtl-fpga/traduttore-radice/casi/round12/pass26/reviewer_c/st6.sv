module st6(input clk, input [8:0] a, input [69:0] b, output logic [8:0] y, z, w, output logic [69:0] e);
assign y = {<<64{a}}; assign z = {<<32{a}}; assign w = {<<16{a}}; assign e = {<<100{b}};
endmodule
