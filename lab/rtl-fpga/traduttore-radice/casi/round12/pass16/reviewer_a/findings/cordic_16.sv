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
 wire signed [31:0] x9 = y8[31] ? x8 - (y8 >>> 8) : x8 + (y8 >>> 8); wire signed [31:0] y9 = y8[31] ? y8 + (x8 >>> 8) : y8 - (x8 >>> 8);
 wire signed [31:0] x10 = y9[31] ? x9 - (y9 >>> 9) : x9 + (y9 >>> 9); wire signed [31:0] y10 = y9[31] ? y9 + (x9 >>> 9) : y9 - (x9 >>> 9);
 wire signed [31:0] x11 = y10[31] ? x10 - (y10 >>> 10) : x10 + (y10 >>> 10); wire signed [31:0] y11 = y10[31] ? y10 + (x10 >>> 10) : y10 - (x10 >>> 10);
 wire signed [31:0] x12 = y11[31] ? x11 - (y11 >>> 11) : x11 + (y11 >>> 11); wire signed [31:0] y12 = y11[31] ? y11 + (x11 >>> 11) : y11 - (x11 >>> 11);
 wire signed [31:0] x13 = y12[31] ? x12 - (y12 >>> 12) : x12 + (y12 >>> 12); wire signed [31:0] y13 = y12[31] ? y12 + (x12 >>> 12) : y12 - (x12 >>> 12);
 wire signed [31:0] x14 = y13[31] ? x13 - (y13 >>> 13) : x13 + (y13 >>> 13); wire signed [31:0] y14 = y13[31] ? y13 + (x13 >>> 13) : y13 - (x13 >>> 13);
 wire signed [31:0] x15 = y14[31] ? x14 - (y14 >>> 14) : x14 + (y14 >>> 14); wire signed [31:0] y15 = y14[31] ? y14 + (x14 >>> 14) : y14 - (x14 >>> 14);
 wire signed [31:0] x16 = y15[31] ? x15 - (y15 >>> 15) : x15 + (y15 >>> 15); wire signed [31:0] y16 = y15[31] ? y15 + (x15 >>> 15) : y15 - (x15 >>> 15);
 wire signed [31:0] gain = 1; wire signed [31:0] r = x16 / gain; always_ff @(posedge clk) begin o <= r; p <= y16; end
endmodule
