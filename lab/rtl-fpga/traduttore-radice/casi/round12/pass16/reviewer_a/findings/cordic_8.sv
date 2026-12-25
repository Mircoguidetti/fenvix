module t(input clk, input signed [31:0] a, b, c, output logic signed [31:0] o, p);
 wire signed [31:0] x0 = a, y0 = b;
 wire signed [31:0] x1 = y0[31] ? x0 - (y0 >>> 0) : x0 + (y0 >>> 0); wire signed [31:0] y1 = y0[31] ? y0 + (x0 >>> 0) : y0 - (x0 >>> 0);
 wire signed [31:0] x2 = y1[31] ? x1 - (y1 >>> 1) : x1 + (y1 >>> 1); wire signed [31:0] y2 = y1[31] ? y1 + (x1 >>> 1) : y1 - (x1 >>> 1);
 wire signed [31:0] x3 = y2[31] ? x2 - (y2 >>> 2) : x2 + (y2 >>> 2); wire signed [31:0] y3 = y2[31] ? y2 + (x2 >>> 2) : y2 - (x2 >>> 2);
 wire signed [31:0] x4 = y3[31] ? x3 - (y3 >>> 3) : x3 + (y3 >>> 3); wire signed [31:0] y4 = y3[31] ? y3 + (x3 >>> 3) : y3 - (x3 >>> 3);
 wire signed [31:0] x5 = y4[31] ? x4 - (y4 >>> 4) : x4 + (y4 >>> 4); wire signed [31:0] y5 = y4[31] ? y4 + (x4 >>> 4) : y4 - (x4 >>> 4);
 wire signed [31:0] x6 = y5[31] ? x5 - (y5 >>> 5) : x5 + (y5 >>> 5); wire signed [31:0] y6 = y5[31] ? y5 + (x5 >>> 5) : y5 - (x5 >>> 5);
 wire signed [31:0] x7 = y6[31] ? x6 - (y6 >>> 6) : x6 + (y6 >>> 6); wire signed [31:0] y7 = y6[31] ? y6 + (x6 >>> 6) : y6 - (x6 >>> 6);
 wire signed [31:0] x8 = y7[31] ? x7 - (y7 >>> 7) : x7 + (y7 >>> 7); wire signed [31:0] y8 = y7[31] ? y7 + (x7 >>> 7) : y7 - (x7 >>> 7);
 wire signed [31:0] gain = 1; wire signed [31:0] r = x8 / gain; always_ff @(posedge clk) begin o <= r; p <= y8; end
endmodule
