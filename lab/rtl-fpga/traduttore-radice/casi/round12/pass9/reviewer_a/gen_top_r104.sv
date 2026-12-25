module r104(input clk, input c0,c1,c2,c3, input [7:0] d, input [63:0] a0, input [64:0] a1, input [39:0] a2, input [64:0] a3, output logic [7:0] y0, output logic [7:0] y1, output logic [7:0] y2, output y3, output logic [7:0] y4, output logic [7:0] y5, output logic [7:0] y6, output logic [7:0] y7, output y8, output logic [7:0] y9, output logic [7:0] y10, output logic [7:0] y11);
wire [64:0] s0 = 65'(a3)+65'(a2);
always_ff @(posedge clk) if ((((s0[64:64] | (|d)) == (|d)) && c0)) y0 <= d;
wire [65:0] s1 = (66'(a1)-66'(a2))>>30;
wire t1 = (((s1[65:65] ^ c0) & c1) == c0);
always_ff @(posedge clk) y1 <= y1 + 8'(t1);
wire [33:0] s2 = c3 ? 34'(a0)-34'(a2) : 34'(a2);
wire t2 = ((|s2[33:32]) & c2);
always_comb begin y2=0; if (t2) y2 = d; else if (c3) y2 = 1; end
wire [64:0] s3 = -65'(a0);
wire t3 = (s3[64:64] ^ c2);
assign y3 = t3;
wire [64:0] s4 = 65'(a1)<<31;
always_ff @(posedge clk) y4 <= y4 + 8'((((s4[64:64] ^ d[0]) || (d==3)) ^ c0));
wire [96:0] s5 = 97'(a2)+97'(a0);
always_comb begin y5=0; if ((((s5[64:64] ^ c1) & (a0>a1)) ^ (d==3))) y5 = d; else if (c3) y5 = 1; end
wire [64:0] s6 = ~65'(a3);
always_ff @(posedge clk) y6 <= y6 + 8'((s6[64:64] | ~c1));
wire [71:0] s7 = -72'(a0);
always_comb begin y7=0; if ((((|s7[33:32]) ^ ~c1) ^ d[7])) y7 = d; else if (c3) y7 = 1; end
wire [96:0] s8 = 97'(a0)-97'(a3);
assign y8 = (((!s8[96:96] ^ (a0>a1)) & d[7]) != (d==3));
wire [64:0] s9 = 65'(a1)<<12;
wire t9 = (((~s9[64:64] & d[7]) & c0) || c2);
always_comb begin y9=0; if (t9) y9 = d; else if (c3) y9 = 1; end
wire [64:0] s10 = 65'(a0)+65'(a2);
always_comb begin y10=0; if ((!s10[32:32] | (|d))) y10 = d; else if (c3) y10 = 1; end
wire [64:0] s11 = c3 ? 65'(a0)-65'(a2) : 65'(a2);
wire t11 = (((s11[32:32] != ~c1) & c2) ^ (a0>a1));
always_ff @(posedge clk) y11 <= y11 + 8'(t11);
endmodule
