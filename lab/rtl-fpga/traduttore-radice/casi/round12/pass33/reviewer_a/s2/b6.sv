module t(input clk, input [15:0] d, output logic [15:0] y); logic [3:0][3:0] q, r; assign q = d; always_comb foreach (r[i,j]) r[i][j] = q[j][3-i] ^ (i==j); always_ff @(posedge clk) y <= r; endmodule
