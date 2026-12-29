module s(input clk, output logic q); logic r; always_ff @(posedge clk) r <= ~r; assign q = ~r; endmodule
module t(input clk, output y, output logic [3:0] n); logic w = 1; s u(clk, w); assign y = w; always_ff @(posedge w) n <= n + 1; endmodule
