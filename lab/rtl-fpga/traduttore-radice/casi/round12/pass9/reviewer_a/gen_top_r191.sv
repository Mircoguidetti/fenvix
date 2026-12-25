module r191(input clk, input c0,c1,c2,c3, input [7:0] d, input [32:0] a0, input [32:0] a1, input [32:0] a2, input [32:0] a3, output logic y0, output [7:0] y1, output [7:0] y2, output logic y3, output [7:0] y4, output logic [7:0] y5, output [7:0] y6, output logic [7:0] y7, output y8, output logic [7:0] y9, output logic [7:0] y10, output logic [7:0] y11);
wire [71:0] s0 = 72'(a1)+72'(a3);
wire t0 = ((!s0[71:71] ^ d[0]) ^ (|d));
always_ff @(posedge clk) y0 <= !(t0);
wire [32:0] s1 = ~(33'(a2)^33'(a0));
assign y1 = ((s1[32:32] & (a0>a1)) != ~c1) ? d : ~d;
wire [66:0] s2 = 67'(a3)*67'(a3);
wire t2 = (s2[64:64] | d[7]);
assign y2 = t2 ? d : ~d;
wire [64:0] s3 = ~(65'(a1)^65'(a0));
wire t3 = (((~s3[64:64] & c0) ^ (c0&c1)) ^ c0);
always_ff @(posedge clk) y3 <= !(t3);
wire [96:0] s4 = 97'(a3)-97'(a0);
assign y4 = (((s4[96:96] || c1) == d[0]) == (a0>a1)) ? d : ~d;
wire [32:0] s5 = 33'(a2)+33'(a2);
always_ff @(posedge clk) if ((((s5[32:32] ^ (a0>a1)) ^ d[7]) ^ (|d))) y5 <= d;
wire [71:0] s6 = (72'(a0)-72'(a1))>>24;
wire t6 = (((s6[64:64] || c0) ^ ~c1) ^ ~c1);
assign y6 = t6 ? d : ~d;
wire [71:0] s7 = -72'(a2);
always_ff @(posedge clk) if (((((^s7[71:64]) & c1) != d[0]) != (d==3))) y7 <= d;
wire [128:0] s8 = ~(129'(a1)^129'(a0));
wire t8 = ((~s8[96:96] ^ (|d)) == c1);
assign y8 = t8;
wire [65:0] s9 = (66'(a3)-66'(a2))>>33;
always_comb begin y9=0; if ((!s9[32:32] ^ c1)) y9 = d; else if (c3) y9 = 1; end
wire [96:0] s10 = -97'(a3);
always_ff @(posedge clk) if ((s10[96:96] ^ (d==3))) y10 <= d;
wire [96:0] s11 = c3 ? 97'(a3)-97'(a0) : 97'(a0);
wire t11 = (s11[96:96] & c0);
always_comb begin y11=0; if (t11) y11 = d; else if (c3) y11 = 1; end
endmodule
