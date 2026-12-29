module t(input clk, input [3:0] a, output logic [3:0] y); logic [3:0] r = a; always_ff @(posedge clk) r <= r + 1; assign y = r; endmodule
