module t_kc(input clk, input [3:0] a, output logic [3:0] y); logic [3:0] q = 3; logic en; always @(posedge clk) en <= a[1]; always @(en) q = q + 1; assign y = q; endmodule
