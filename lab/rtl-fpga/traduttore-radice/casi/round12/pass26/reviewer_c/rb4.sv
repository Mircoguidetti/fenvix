module rb4(input clk, input z, output logic [99:0] o3); wire [7:0] c = 8'h9; assign o3 = c[c +: 8] ^ 100'd1; endmodule
