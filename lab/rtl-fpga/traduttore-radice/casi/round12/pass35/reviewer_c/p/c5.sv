module t(input clk, input [3:0] a, output logic [3:0] y); logic [3:0] p, n; always @(posedge clk) p <= a; always @(negedge clk) n <= a; assign y = clk ? p : n; endmodule
