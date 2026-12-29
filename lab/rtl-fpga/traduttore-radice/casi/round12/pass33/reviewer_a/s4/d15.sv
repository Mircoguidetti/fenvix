module t(input clk, input [2:0] n, input [31:0] d, output logic y); logic [3:0][7:0] q; always_ff @(posedge clk) q <= d; assign y = q[3][q[1][n +: 3]]; endmodule
