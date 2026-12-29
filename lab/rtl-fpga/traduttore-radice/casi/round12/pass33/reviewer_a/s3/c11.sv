module t(input clk, output logic [3:0] y); wire [3:0] w = 4'd3 + 4'd2; logic [3:0] r = w; always_ff @(posedge clk) r <= r + 1; assign y = r; endmodule
