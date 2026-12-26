module bothe(input clk, input d, output o); logic p, n; always_ff @(posedge clk) p <= d ^ n; always_ff @(negedge clk) n <= d ^ p; assign o = p ^ n; endmodule
