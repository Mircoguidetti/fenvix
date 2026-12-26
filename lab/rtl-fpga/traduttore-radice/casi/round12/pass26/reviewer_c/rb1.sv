module rb1(input clk, input z, output logic [99:0] o3, output logic [7:0] o4); wire signed [7:0] c = 8'h1; assign o3 = ((c[c -: 8] >> 1) % 1'h1) ^ 90'($signed(c)); assign o4 = c[c -: 8]; endmodule
