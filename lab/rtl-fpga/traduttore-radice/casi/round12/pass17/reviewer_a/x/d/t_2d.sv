module t_2d(input clk, input [1:0] q, input [2:0] p, input [7:0] d, output logic [7:0] o); logic [7:0] m [4][4]; always_ff @(posedge clk) m[q][p + 1] <= d; assign o = m[q][p[1:0]]; endmodule
