module t(input clk, input [1:0] a, input [69:0] d, output [31:0] o);
 reg [69:0] m [0:3]; always @(posedge clk) m[a][68 +: 4] <= d[3:0]; assign o = m[a][69:64];
endmodule
