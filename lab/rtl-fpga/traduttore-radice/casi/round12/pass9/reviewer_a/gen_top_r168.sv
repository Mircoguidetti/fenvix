module r168(input clk, input c0,c1,c2,c3, input [7:0] d, input [39:0] a0, input [63:0] a1, input [32:0] a2, input [95:0] a3, output logic [7:0] y0, output logic [7:0] y1, output logic [7:0] y2, output logic [7:0] y3, output y4, output [7:0] y5, output logic y6, output logic [7:0] y7, output logic [7:0] y8, output logic [7:0] y9, output y10, output logic [7:0] y11);
wire [96:0] s0 = (97'(a3)-97'(a1))>>13;
wire t0 = (((s0[64:64] && d[0]) != c1) != c1);
always_ff @(posedge clk) if (t0) y0 <= d;
wire [32:0] s1 = 33'(a1)-33'(a3);
wire t1 = (s1[32:32] || d[0]);
always_comb begin y1=0; if (t1) y1 = d; else if (c3) y1 = 1; end
wire [96:0] s2 = 97'(a3)<<28;
wire t2 = (((s2[64:64] | ~c1) || c0) && c0);
always_comb begin y2=0; if (t2) y2 = d; else if (c3) y2 = 1; end
wire [65:0] s3 = 66'(a0)-66'(a1);
wire t3 = (s3[64:64] ^ (a0>a1));
always_comb begin y3=0; if (t3) y3 = d; else if (c3) y3 = 1; end
wire [32:0] s4 = 33'(a1)-33'(a3);
wire t4 = ((~s4[0:0] & (a0>a1)) && c2);
assign y4 = t4;
wire [96:0] s5 = (97'(a0)-97'(a3))>>26;
assign y5 = (!s5[96:96] ^ (|d)) ? d : ~d;
wire [128:0] s6 = 129'(a3)+129'(a2);
wire t6 = ((~s6[128:128] == c1) || ~c1);
always_ff @(posedge clk) y6 <= !(t6);
wire [64:0] s7 = ~65'(a1);
wire t7 = ((s7[32:32] || (a0>a1)) != d[7]);
always_comb begin y7=0; if (t7) y7 = d; else if (c3) y7 = 1; end
wire [33:0] s8 = 34'(a0)-34'(a0);
always_ff @(posedge clk) if ((~s8[0:0] && c1)) y8 <= d;
wire [99:0] s9 = ~100'(a2);
wire t9 = (((s9[99:99] ^ (c0&c1)) | (d==3)) ^ (a0>a1));
always_ff @(posedge clk) y9 <= y9 + 8'(t9);
wire [65:0] s10 = 66'(a0)-66'(a3);
wire t10 = ((((|s10[65:64]) || c2) == (c0&c1)) == c2);
assign y10 = t10;
wire [64:0] s11 = ~65'(a1);
wire t11 = ((!s11[64:64] == c2) ^ (a0>a1));
always_ff @(posedge clk) if (t11) y11 <= d;
endmodule
