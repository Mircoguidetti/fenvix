module t(input clk, input a, b, output y, output logic [3:0] n); logic w = 1; always_comb w = a & b; assign y = w; always_ff @(negedge w) n <= n + 1; endmodule
