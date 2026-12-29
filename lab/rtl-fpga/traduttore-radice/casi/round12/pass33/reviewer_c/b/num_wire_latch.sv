module t(input clk, input [3:0] d, output [3:0] o, output logic [3:0] n); wire [3:0] w = 4'd5; logic [3:0] r; always_latch if (clk) r = w; assign o = r; always_ff @(posedge clk) n <= n + r; endmodule
