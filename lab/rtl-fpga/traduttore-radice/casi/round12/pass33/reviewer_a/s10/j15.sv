module t(input clk, input [3:0] a, output logic [3:0] y); wire [3:0] n = ~a; logic [3:0] r = n; always_ff @(posedge clk) r <= r + 1; assign y = r; endmodule
