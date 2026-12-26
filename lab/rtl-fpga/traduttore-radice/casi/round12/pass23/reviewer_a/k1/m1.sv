//# m1
module t(input clk, input [7:0] a, output logic [31:0] o, p); logic [7:0] m [0:3][0:3]; always_ff @(posedge clk) begin m[a[1:0]][a[3:2]] <= a; for (int i=0;i<4;i++) m[i][3] <= m[3-i][0]; m[2] <= m[1]; end assign o = {m[0][0], m[2][1], m[a[1:0]][a[7:6]], m[3][3]}; assign p = {m[1][3], m[1][2]}; endmodule
