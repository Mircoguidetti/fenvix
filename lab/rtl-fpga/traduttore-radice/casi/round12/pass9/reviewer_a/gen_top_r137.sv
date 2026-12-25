module r137(input clk, input c0,c1,c2,c3, input [7:0] d, input [63:0] a0, input [64:0] a1, input [96:0] a2, input [95:0] a3, output y0, output logic [7:0] y1, output logic [7:0] y2, output logic [7:0] y3, output logic [7:0] y4, output logic [7:0] y5, output logic [7:0] y6, output logic [7:0] y7, output logic [7:0] y8, output y9, output logic [7:0] y10, output logic [7:0] y11);
wire [66:0] s0 = (67'(a1)-67'(a1))>>1;
assign y0 = (!s0[66:66] != d[0]);
wire [128:0] s1 = c3 ? 129'(a1)-129'(a3) : 129'(a3);
wire t1 = (((~s1[128:128] ^ c0) != d[0]) ^ (|d));
always_ff @(posedge clk) if (t1) y1 <= d;
wire [64:0] s2 = 65'(a2)<<16;
always_ff @(posedge clk) y2 <= y2 + 8'((((s2[32:32] | ~c1) || (|d)) & ~c1));
wire [96:0] s3 = ~97'(a1);
wire t3 = (((!s3[64:64] && (c0&c1)) ^ c1) ^ c2);
always_ff @(posedge clk) if (t3) y3 <= d;
wire [33:0] s4 = c3 ? 34'(a2)-34'(a1) : 34'(a1);
wire t4 = ((s4[33:32]=={2{c1}}) && ~c1);
always_comb begin y4=0; if (t4) y4 = d; else if (c3) y4 = 1; end
wire [65:0] s5 = $signed(66'(a0)-66'(a0))>>>25;
always_ff @(posedge clk) if (((s5[64:64] == c1) != d[7])) y5 <= d;
wire [99:0] s6 = 100'(a0)-100'(a3);
wire t6 = ((((s6[97:96]=={2{c1}}) & d[7]) ^ c0) & (a0>a1));
always_ff @(posedge clk) if (t6) y6 <= d;
wire [99:0] s7 = 100'(a2)<<32;
wire t7 = (((s7[99:99] != ~c1) == (d==3)) != (|d));
always_comb begin y7=0; if (t7) y7 = d; else if (c3) y7 = 1; end
wire [65:0] s8 = 66'(a2)*66'(a2);
always_ff @(posedge clk) y8 <= y8 + 8'(((!s8[65:65] == (|d)) && d[0]));
wire [96:0] s9 = 97'(a1)-97'(a0);
wire t9 = ((s9[96:96] ^ (c0&c1)) == d[7]);
assign y9 = t9;
wire [64:0] s10 = $signed(65'(a0)-65'(a2))>>>17;
always_ff @(posedge clk) if ((!s10[64:64] || ~c1)) y10 <= d;
wire [65:0] s11 = -66'(a2);
wire t11 = (((s11[65:64]==2'd0) & c0) ^ c2);
always_ff @(posedge clk) if (t11) y11 <= d;
endmodule
