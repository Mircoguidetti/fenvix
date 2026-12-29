module t(input logic clk, input logic [7:0] d, output logic [7:0] y); logic [7:0] p, n; always_ff @(posedge clk) p <= d; always_ff @(negedge clk) n <= d; assign y = clk ? p : n; endmodule
