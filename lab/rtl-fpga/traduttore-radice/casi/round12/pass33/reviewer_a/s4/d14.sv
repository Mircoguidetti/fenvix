module t(input clk, input [2:0] n, input [31:0] d, output logic [2:0] y); logic [3:0][7:0] q; always_ff @(posedge clk) q <= d; assign y = q[2][n +: 3]; endmodule
