module t_2(input clk, input [7:0] a, output logic [7:0] o); logic [2:0][4:0][7:0] m; always_ff @(posedge clk) m[a[1:0]][a[4:2]] <= a; assign o = m[a[6:5]][a[4:2]]; endmodule
