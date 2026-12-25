module t(input clk, input [7:0] d, output logic [7:0] y); logic [7:0] m [2] = '{1, 2}, n [2] = '{9, 9}; always @* n = m; always_ff @(posedge clk) m <= n; assign y = m[0]; endmodule
