module t(input clk, input [3:0] n, input [1:0] k, input [31:0] d, output logic y); logic [3:0][7:0] q; always_ff @(posedge clk) q <= d; assign y = q[k][n]; endmodule
