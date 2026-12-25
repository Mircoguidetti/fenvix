module t_s6(input clk, input [2:0] i, input [7:0] d, output logic [7:0] o); logic [7:0] m [2][3]; always_ff @(posedge clk) m[i[2:1]][i[0]] <= d; assign o = m[0][0] ^ m[1][1]; endmodule
