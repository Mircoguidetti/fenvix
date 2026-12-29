module t(input clk, input [1:0] a, input [9:0] d, output [79:0] o, output [79:0] p); reg [79:0] m [0:3]; always @(posedge clk) m[a][75 +: 10] <= d; assign o = m[a]; assign p = m[a+2'd1]; endmodule
