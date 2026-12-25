module t_4(input clk, input [7:0] a, output logic [31:0] o, p, output logic [95:0] q); wire [95:0] x = '1, z = 0; wire [31:0] s = 5, u = 0; assign o = s / u, p = s % u, q = x / z; endmodule
