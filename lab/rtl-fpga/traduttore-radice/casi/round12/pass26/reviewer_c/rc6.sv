module rc6(input clk, input [7:0] z, output logic [7:0] o3); wire [7:0] c = 8'h1; wire [7:0] w = 8'd20; assign o3 = ((c[c -: 8] == 3) ? 8'd1 : 8'd4) ^ 8'd1; endmodule
