module t(input clk, input r1, r2, input [3:0] d, output logic [3:0] n, output x); wire w = r1 & r2; assign x = w ^ d[0]; always @(posedge clk or negedge w) if (!w) n <= 9; else n <= n + d; endmodule
