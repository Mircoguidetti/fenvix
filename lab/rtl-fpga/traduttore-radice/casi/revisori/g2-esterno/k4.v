module t(input clk, input a, input [3:0] x, output [3:0] z); reg [3:0] m; always @(posedge clk) m <= #1 x; assign #2 z = m;  endmodule
