module t(clk, d, q, y); input clk; input [7:0] d; output [7:0] q; output y; reg [7:0] q; wire y; assign y = &q; always @(posedge clk) q <= d; endmodule
