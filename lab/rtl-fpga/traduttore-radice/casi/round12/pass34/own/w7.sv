module t(input clk, input [9:0] d, output [95:0] o); reg [95:0] m; always @(posedge clk) m[90 +: 10] <= d; assign o = m; endmodule
