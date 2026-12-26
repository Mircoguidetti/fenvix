module r1(input clk, input [2:0] i, j, input [7:0] d, output logic [7:0] q); logic [7:0] m [3][5]; always_latch if (clk) if (i < 3 && j < 5) m[i][j] = d; assign q = m[1][j] ^ m[i][2]; endmodule
