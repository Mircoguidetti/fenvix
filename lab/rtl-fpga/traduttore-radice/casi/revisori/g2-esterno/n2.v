module t(input clk, input [3:0] x, output [3:0] z); reg [3:0] m; always @(posedge clk) m <= x; assign z[1:0] = m[1:0]; assign z[3:2] = m[3:2];  endmodule
