module t(input clk, input [1:0] a, input [69:0] d, output [31:0] o);
 reg [3:0] m [0:3][0:1]; always @(posedge clk) m[a][d[7]][2 +: 3] <= d[2:0]; assign o = m[a][0] + m[a][1];
endmodule
