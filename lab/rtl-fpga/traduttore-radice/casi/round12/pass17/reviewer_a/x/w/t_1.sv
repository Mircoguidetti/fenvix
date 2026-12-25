module t_1(input clk, input [7:0] a, output logic [7:0] o); logic [7:0] m [2][3]; always_ff @(posedge clk) m[a[0]][a[2:1]] <= a; assign o = m[a[3]][a[5:4]]; endmodule
