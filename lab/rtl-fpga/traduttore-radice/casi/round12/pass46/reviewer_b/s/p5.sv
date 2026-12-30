module d0 #(parameter P = 0) (output [15:0] w, output [63:0] v); assign w = $bits(P); assign v = P; endmodule
module d1 #(parameter P = 1) (output [15:0] w, output [63:0] v); assign w = $bits(P); assign v = P; endmodule
module d2 #(parameter P = 8'h0) (output [15:0] w, output [63:0] v); assign w = $bits(P); assign v = P; endmodule
module d3 #(parameter P = '0) (output [15:0] w, output [63:0] v); assign w = $bits(P); assign v = P; endmodule
module d4 #(parameter P = '1) (output [15:0] w, output [63:0] v); assign w = $bits(P); assign v = P; endmodule
module d5 #(parameter P = 1'b0) (output [15:0] w, output [63:0] v); assign w = $bits(P); assign v = P; endmodule
module d6 #(parameter P = 1'b1) (output [15:0] w, output [63:0] v); assign w = $bits(P); assign v = P; endmodule
module d7 #(parameter P = -1) (output [15:0] w, output [63:0] v); assign w = $bits(P); assign v = P; endmodule
module d8 #(parameter P = 4'sd3) (output [15:0] w, output [63:0] v); assign w = $bits(P); assign v = P; endmodule
module d9 #(parameter P = 32'd1) (output [15:0] w, output [63:0] v); assign w = $bits(P); assign v = P; endmodule
module d10 #(parameter P = 1'sb1) (output [15:0] w, output [63:0] v); assign w = $bits(P); assign v = P; endmodule
module p5(output [15:0] w0_0, output [63:0] v0_0, output [15:0] w0_1, output [63:0] v0_1, output [15:0] w0_2, output [63:0] v0_2, output [15:0] w1_0, output [63:0] v1_0, output [15:0] w1_1, output [63:0] v1_1, output [15:0] w1_2, output [63:0] v1_2, output [15:0] w2_0, output [63:0] v2_0, output [15:0] w2_1, output [63:0] v2_1, output [15:0] w2_2, output [63:0] v2_2, output [15:0] w3_0, output [63:0] v3_0, output [15:0] w3_1, output [63:0] v3_1, output [15:0] w3_2, output [63:0] v3_2, output [15:0] w4_0, output [63:0] v4_0, output [15:0] w4_1, output [63:0] v4_1, output [15:0] w4_2, output [63:0] v4_2, output [15:0] w5_0, output [63:0] v5_0, output [15:0] w5_1, output [63:0] v5_1, output [15:0] w5_2, output [63:0] v5_2, output [15:0] w6_0, output [63:0] v6_0, output [15:0] w6_1, output [63:0] v6_1, output [15:0] w6_2, output [63:0] v6_2, output [15:0] w7_0, output [63:0] v7_0, output [15:0] w7_1, output [63:0] v7_1, output [15:0] w7_2, output [63:0] v7_2, output [15:0] w8_0, output [63:0] v8_0, output [15:0] w8_1, output [63:0] v8_1, output [15:0] w8_2, output [63:0] v8_2, output [15:0] w9_0, output [63:0] v9_0, output [15:0] w9_1, output [63:0] v9_1, output [15:0] w9_2, output [63:0] v9_2, output [15:0] w10_0, output [63:0] v10_0, output [15:0] w10_1, output [63:0] v10_1, output [15:0] w10_2, output [63:0] v10_2);
d0 #(.P(1'b1)) u0_0(w0_0, v0_0);
d0 #(.P(1'b0)) u0_1(w0_1, v0_1);
d0 #(.P(1'h1)) u0_2(w0_2, v0_2);
d1 #(.P(1'b1)) u1_0(w1_0, v1_0);
d1 #(.P(1'b0)) u1_1(w1_1, v1_1);
d1 #(.P(1'h1)) u1_2(w1_2, v1_2);
d2 #(.P(1'b1)) u2_0(w2_0, v2_0);
d2 #(.P(1'b0)) u2_1(w2_1, v2_1);
d2 #(.P(1'h1)) u2_2(w2_2, v2_2);
d3 #(.P(1'b1)) u3_0(w3_0, v3_0);
d3 #(.P(1'b0)) u3_1(w3_1, v3_1);
d3 #(.P(1'h1)) u3_2(w3_2, v3_2);
d4 #(.P(1'b1)) u4_0(w4_0, v4_0);
d4 #(.P(1'b0)) u4_1(w4_1, v4_1);
d4 #(.P(1'h1)) u4_2(w4_2, v4_2);
d5 #(.P(1'b1)) u5_0(w5_0, v5_0);
d5 #(.P(1'b0)) u5_1(w5_1, v5_1);
d5 #(.P(1'h1)) u5_2(w5_2, v5_2);
d6 #(.P(1'b1)) u6_0(w6_0, v6_0);
d6 #(.P(1'b0)) u6_1(w6_1, v6_1);
d6 #(.P(1'h1)) u6_2(w6_2, v6_2);
d7 #(.P(1'b1)) u7_0(w7_0, v7_0);
d7 #(.P(1'b0)) u7_1(w7_1, v7_1);
d7 #(.P(1'h1)) u7_2(w7_2, v7_2);
d8 #(.P(1'b1)) u8_0(w8_0, v8_0);
d8 #(.P(1'b0)) u8_1(w8_1, v8_1);
d8 #(.P(1'h1)) u8_2(w8_2, v8_2);
d9 #(.P(1'b1)) u9_0(w9_0, v9_0);
d9 #(.P(1'b0)) u9_1(w9_1, v9_1);
d9 #(.P(1'h1)) u9_2(w9_2, v9_2);
d10 #(.P(1'b1)) u10_0(w10_0, v10_0);
d10 #(.P(1'b0)) u10_1(w10_1, v10_1);
d10 #(.P(1'h1)) u10_2(w10_2, v10_2);
endmodule
