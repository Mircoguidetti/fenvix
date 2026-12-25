module t(input clk, input [7:0] d, b, output logic [7:0] y); logic [7:0] a [2], r [2]; initial r = a; initial a = '{1, 2}; always @(posedge clk) if (d[0]) r <= a; assign y = r[0] ^ r[1]; endmodule
