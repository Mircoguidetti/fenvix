module t(input clk, input [1:0] a, input [9:0] d, output [95:0] o, output [95:0] p); reg [95:0] m [0:3]; always @(posedge clk) m[1][90 +: 10] <= d; assign o = m[1]; assign p = m[2]; endmodule
