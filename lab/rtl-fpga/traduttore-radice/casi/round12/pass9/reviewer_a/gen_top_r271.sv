module r271(input clk, input c0,c1,c2,c3, input [7:0] d, input [96:0] a0, input [39:0] a1, input [95:0] a2, input [95:0] a3, output logic [7:0] y0, output logic [7:0] y1, output logic [7:0] y2, output logic [7:0] y3, output logic [7:0] y4, output logic [7:0] y5, output logic [7:0] y6, output logic [7:0] y7, output logic y8, output y9, output logic [7:0] y10, output [7:0] y11);
wire [32:0] s0 = 33'(a1)<<31;
always_ff @(posedge clk) if (((s0[32:32] != d[0]) == c1)) y0 <= d;
wire [66:0] s1 = ~67'(a3);
always_ff @(posedge clk) if (((s1[66:64]=={3{c1}}) || c2)) y1 <= d;
wire [96:0] s2 = -97'(a1);
always_comb begin y2=0; if (((s2[96:96] ^ (d==3)) ^ (a0>a1))) y2 = d; else if (c3) y2 = 1; end
wire [66:0] s3 = 67'(a1)<<16;
always_comb begin y3=0; if (((s3[32:32] != c0) && c1)) y3 = d; else if (c3) y3 = 1; end
wire [32:0] s4 = $signed(33'(a0)-33'(a2))>>>35;
always_comb begin y4=0; if ((((s4[32:32] == d[7]) ^ (a0>a1)) & c1)) y4 = d; else if (c3) y4 = 1; end
wire [64:0] s5 = ~(65'(a0)^65'(a1));
wire t5 = ((!s5[64:64] != d[7]) & d[0]);
always_ff @(posedge clk) if (t5) y5 <= d;
wire [66:0] s6 = 67'(a2)+67'(a2);
always_ff @(posedge clk) y6 <= y6 + 8'((s6[66:66] & c2));
wire [64:0] s7 = -65'(a3);
always_ff @(posedge clk) if (((s7[64:64] && (c0&c1)) ^ (d==3))) y7 <= d;
wire [99:0] s8 = 100'(a2)-100'(a0);
wire t8 = ((!s8[96:96] ^ (a0>a1)) & (d==3));
always_ff @(posedge clk) y8 <= !(t8);
wire [32:0] s9 = 33'(a3)*33'(a0);
assign y9 = (((!s9[0:0] != (a0>a1)) & (a0>a1)) || d[7]);
wire [64:0] s10 = c3 ? 65'(a3)-65'(a1) : 65'(a1);
wire t10 = ((s10[32:32] || (a0>a1)) != d[0]);
always_comb begin y10=0; if (t10) y10 = d; else if (c3) y10 = 1; end
wire [64:0] s11 = $signed(65'(a0)-65'(a1))>>>20;
assign y11 = (s11[64:64] || c0) ? d : ~d;
endmodule
