module r112(input clk, input c0,c1,c2,c3, input [7:0] d, input [96:0] a0, input [39:0] a1, input [32:0] a2, input [32:0] a3, output logic [7:0] y0, output logic [7:0] y1, output logic [7:0] y2, output [7:0] y3, output logic [7:0] y4, output y5, output [7:0] y6, output [7:0] y7, output logic [7:0] y8, output logic [7:0] y9, output [7:0] y10, output [7:0] y11);
wire [65:0] s0 = (66'(a2)-66'(a3))>>24;
wire t0 = ((s0[65:64]!=2'd3) || d[7]);
always_ff @(posedge clk) if (t0) y0 <= d;
wire [99:0] s1 = 100'(a1)<<29;
wire t1 = ((^s1[99:98]) | c1);
always_ff @(posedge clk) if (t1) y1 <= d;
wire [64:0] s2 = c3 ? 65'(a0)-65'(a0) : 65'(a0);
always_ff @(posedge clk) if ((((!s2[64:64] && c2) & (d==3)) ^ (c0&c1))) y2 <= d;
wire [65:0] s3 = ~66'(a1);
assign y3 = (((s3[65:65] ^ c1) || (c0&c1)) ^ (|d)) ? d : ~d;
wire [64:0] s4 = 65'(a1)*65'(a2);
wire t4 = ((!s4[64:64] | (|d)) == (c0&c1));
always_comb begin y4=0; if (t4) y4 = d; else if (c3) y4 = 1; end
wire [65:0] s5 = 66'(a1)<<5;
wire t5 = (((|s5[33:32]) != (|d)) & d[0]);
assign y5 = t5;
wire [64:0] s6 = $signed(65'(a2)-65'(a3))>>>2;
assign y6 = (((~s6[64:64] & (|d)) == c0) || (d==3)) ? d : ~d;
wire [64:0] s7 = $signed(65'(a3)-65'(a3))>>>35;
wire t7 = ((~s7[64:64] | (d==3)) & ~c1);
assign y7 = t7 ? d : ~d;
wire [33:0] s8 = ~(34'(a2)^34'(a0));
wire t8 = (((s8[33:32]=={2{c1}}) | c0) ^ c1);
always_comb begin y8=0; if (t8) y8 = d; else if (c3) y8 = 1; end
wire [71:0] s9 = $signed(72'(a2)-72'(a1))>>>27;
wire t9 = ((s9[39:32]==8'd213) | d[7]);
always_ff @(posedge clk) y9 <= y9 + 8'(t9);
wire [96:0] s10 = 97'(a1)+97'(a0);
wire t10 = (s10[96:96] ^ (|d));
assign y10 = t10 ? d : ~d;
wire [99:0] s11 = 100'(a2)-100'(a0);
assign y11 = (s11[96:96] ^ (|d)) ? d : ~d;
endmodule
