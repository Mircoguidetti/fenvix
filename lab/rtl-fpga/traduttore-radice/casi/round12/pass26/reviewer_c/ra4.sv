module ra4(input clk, input [69:0] v, output logic [69:0] o1, o2, o3, o4); wire [31:0] c = 0; assign o1 = v % c; assign o2 = v / c; assign o3 = v[31:0] % c; assign o4 = v[63:0] % 64'(c);  endmodule
