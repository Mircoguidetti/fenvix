module t(input clk, input [8:0][7:0] w, output logic [7:0] y); logic [8:0][8:0][48:0] q;
 always_ff @(posedge clk) for (int i = 0; i < 9; i++) for (int j = 0; j < 9; j++) q[i][j][47:40] <= i == 0 ? w[j] : q[i == 0 ? 0 : i-1][j][47:40];
 assign y = q[8][8][47:40]; endmodule
module u(input clk, input [8:0][7:0] w, output logic [7:0] y); logic [8:0][8:0][48:0] q, d;
 always_comb begin d = q; for (int i = 0; i < 9; i++) for (int j = 0; j < 9; j++) d[i][j][47:40] = i == 0 ? w[j] : q[i == 0 ? 0 : i-1][j][47:40]; end
 always_ff @(posedge clk) q <= d; assign y = q[8][8][47:40]; endmodule
module v(input clk, input [8:0][7:0] w, output logic [7:0] y); logic [8:0][8:0][48:0] q, d;
 always_comb begin d = q; for (int i = 0; i < 9; i++) for (int j = 0; j < 9; j++) d[i][j][47:40] = i == 0 ? w[j] : q[i-1][j][47:40]; end
 always_ff @(posedge clk) q <= d; assign y = q[8][8][47:40]; endmodule
