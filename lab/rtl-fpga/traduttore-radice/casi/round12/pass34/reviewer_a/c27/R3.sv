module t(input clk, input [1:0] a, input [69:0] d, output [31:0] o, output [31:0] p);
 reg [39:0] m [0:3]; always @(posedge clk) begin m[a][37 +: 5] <= d[4:0]; m[a][0 +: 8] <= d[12:5]; end assign o = m[a][39:32]; assign p = m[a] >> 36;
endmodule
