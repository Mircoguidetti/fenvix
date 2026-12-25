module r9(input clk, input c0,c1,c2,c3, input [7:0] d, input [96:0] a0, input [32:0] a1, input [95:0] a2, input [95:0] a3, output logic [7:0] y0, output logic [7:0] y1, output logic [7:0] y2, output logic y3, output logic [7:0] y4, output logic [7:0] y5, output logic [7:0] y6, output logic y7, output logic [7:0] y8, output logic [7:0] y9, output logic [7:0] y10, output logic [7:0] y11);
wire [71:0] s0 = c3 ? 72'(a1)-72'(a1) : 72'(a1);
wire t0 = ((((s0[65:64]!=2'd3) || c0) && d[0]) & c2);
always_ff @(posedge clk) if (t0) y0 <= d;
wire [32:0] s1 = ~(33'(a0)^33'(a1));
always_ff @(posedge clk) if ((((s1[0:0] | d[0]) && c1) == (d==3))) y1 <= d;
wire [65:0] s2 = ~66'(a1);
wire t2 = (((!s2[64:64] ^ c1) | (a0>a1)) | c0);
always_ff @(posedge clk) if (t2) y2 <= d;
wire [32:0] s3 = $signed(33'(a0)-33'(a1))>>>6;
wire t3 = ((s3[0:0] | c1) ^ d[0]);
always_ff @(posedge clk) y3 <= !(t3);
wire [64:0] s4 = ~65'(a1);
always_ff @(posedge clk) if ((s4[32:32] | d[0])) y4 <= d;
wire [71:0] s5 = $signed(72'(a0)-72'(a2))>>>8;
always_comb begin y5=0; if (((s5[71:71] ^ ~c1) && (a0>a1))) y5 = d; else if (c3) y5 = 1; end
wire [64:0] s6 = ~(65'(a0)^65'(a3));
wire t6 = (((~s6[64:64] ^ (d==3)) ^ c1) && (c0&c1));
always_comb begin y6=0; if (t6) y6 = d; else if (c3) y6 = 1; end
wire [128:0] s7 = 129'(a3)<<16;
always_ff @(posedge clk) y7 <= !((((!s7[128:128] & (|d)) == (c0&c1)) & (|d)));
wire [64:0] s8 = 65'(a2)+65'(a0);
always_ff @(posedge clk) if ((s8[64:64] || c0)) y8 <= d;
wire [128:0] s9 = (129'(a2)-129'(a0))>>10;
always_ff @(posedge clk) if ((((s9[128:128] ^ (c0&c1)) && (d==3)) || c1)) y9 <= d;
wire [71:0] s10 = c3 ? 72'(a3)-72'(a1) : 72'(a1);
always_ff @(posedge clk) if (((s10[64:64] & (c0&c1)) ^ c2)) y10 <= d;
wire [96:0] s11 = $signed(97'(a1)-97'(a0))>>>30;
always_ff @(posedge clk) y11 <= y11 + 8'((!s11[64:64] || c2));
endmodule
