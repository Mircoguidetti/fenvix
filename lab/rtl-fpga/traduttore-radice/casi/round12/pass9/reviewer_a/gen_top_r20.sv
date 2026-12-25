module r20(input clk, input c0,c1,c2,c3, input [7:0] d, input [39:0] a0, input [39:0] a1, input [64:0] a2, input [95:0] a3, output logic [7:0] y0, output y1, output y2, output logic y3, output y4, output y5, output logic [7:0] y6, output logic [7:0] y7, output y8, output logic [7:0] y9, output [7:0] y10, output logic [7:0] y11);
wire [33:0] s0 = 34'(a0)<<11;
wire t0 = ((s0[32:32] || d[7]) && (a0>a1));
always_ff @(posedge clk) if (t0) y0 <= d;
wire [65:0] s1 = 66'(a2)<<6;
wire t1 = (s1[64:64] ^ ~c1);
assign y1 = t1;
wire [99:0] s2 = 100'(a2)+100'(a2);
wire t2 = (s2[99:99] | (a0>a1));
assign y2 = t2;
wire [64:0] s3 = ~65'(a2);
always_ff @(posedge clk) y3 <= !((!s3[32:32] && c2));
wire [128:0] s4 = 129'(a1)-129'(a3);
assign y4 = (!s4[128:128] ^ c2);
wire [71:0] s5 = (72'(a2)-72'(a0))>>26;
wire t5 = (s5[32:32] != d[7]);
assign y5 = t5;
wire [128:0] s6 = 129'(a0)-129'(a0);
wire t6 = (((s6[128:128] ^ (c0&c1)) & c0) == c2);
always_comb begin y6=0; if (t6) y6 = d; else if (c3) y6 = 1; end
wire [65:0] s7 = -66'(a2);
always_ff @(posedge clk) if ((~s7[64:64] && (c0&c1))) y7 <= d;
wire [64:0] s8 = 65'(a3)<<12;
wire t8 = ((s8[64:64] & (a0>a1)) ^ (d==3));
assign y8 = t8;
wire [99:0] s9 = 100'(a3)+100'(a2);
wire t9 = (!s9[64:64] ^ c0);
always_comb begin y9=0; if (t9) y9 = d; else if (c3) y9 = 1; end
wire [64:0] s10 = 65'(a2)+65'(a0);
wire t10 = (((s10[64:64] ^ ~c1) != (a0>a1)) == d[0]);
assign y10 = t10 ? d : ~d;
wire [32:0] s11 = 33'(a1)-33'(a3);
wire t11 = ((!s11[32:32] == ~c1) || ~c1);
always_ff @(posedge clk) if (t11) y11 <= d;
endmodule
