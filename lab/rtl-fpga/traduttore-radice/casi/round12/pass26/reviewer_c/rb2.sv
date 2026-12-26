module rb2(input clk, input z, output logic [99:0] o3); wire signed [7:0] c = 8'h1; assign o3 = ((c[c -: 8]) % 1'h1) ^ 100'd1; endmodule
