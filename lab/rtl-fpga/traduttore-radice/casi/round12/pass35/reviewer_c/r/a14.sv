module t(input clk, input [3:0] a, output logic [3:0] y); logic [3:0] q; always_ff @(posedge clk) q <= a; assign y = $past(q) ^ q; logic r; always_ff @(posedge clk) r <= $rose(a[0]); endmodule
