module t(input clk, input [1:0] a, input [3:0] d, output [31:0] o);
 reg [3:0] m [0:3]; always @(posedge clk) m[a] <= d; assign o = m[a][3 +: 2];
endmodule
