module t(input clk, input [3:0] d, output [3:0] y); logic [3:0] p, n; always_ff @(posedge clk) p <= d ^ n; always_ff @(negedge clk) n <= d ^ p; assign y = p ^ n; endmodule
