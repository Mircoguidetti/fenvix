//C clk=2,clk2=6@1
module c_520000122(input clk, clk2, rn, s, t, input [2:0] n, input [7:0] a, b, output [7:0] o_v1, output [7:0] o_v2, output [7:0] o_v3, output [7:0] o_v4, output [7:0] o_v5, output [7:0] o_v6, output [7:0] o_v7, output [7:0] o_v8);
 function [7:0] f(input [7:0] p, q); integer j; begin f = 0; for (j=0;j<8;j=j+1) f[j] = p[j] ^ q[7-j]; if (p[0]) f = f + q; end endfunction
 reg [7:0] tk; task tt(input [7:0] p, output [7:0] o); begin o = p ^ 7; if (p[1]) o = o + 1; end endtask
 reg [7:0] m1 [0:3]; always @(posedge clk2) if (a[0]) m1[n[1:0]] <= ((t ? a : b) & (11 >> 2)); wire [7:0] v1 = m1[a[1:0]];
 wire [7:0] v2; assign v2[3:0] = v1; assign v2[7:4] = f((b % a), (v1 & {a[0],b[7:1]}));
 reg [7:0] m3 [0:3]; always @(posedge clk) if (b[1]) m3[n[1:0]] <= ({a[0],b[7:1]} & f(b, v1)); wire [7:0] v3 = m3[a[1:0]];
 wire [7:0] v4; genvar g4; generate for (g4=0; g4<8; g4=g4+1) begin : G4 reg q; always @(posedge clk) q <= a[g4] ^ s; assign v4[g4] = q; end endgenerate
 reg [7:0] v5; always @* begin tt(a, v5); if (v1[5]) tt(v5, v5); end
 wire [7:0] v6; assign v6[3:0] = f(v3, b); assign v6[7:4] = a;
 wire [7:0] v7; genvar g7; generate for (g7=0; g7<8; g7=g7+1) begin : G7 if (g7==0) assign v7[0] = ((11 ^ v3) < v2); else assign v7[g7] = v7[g7-1] & a[g7] | b[g7]; end endgenerate
 wire [7:0] v8; genvar g8; generate for (g8=0; g8<8; g8=g8+1) begin : G8 assign v8[g8] = v7[g8] ^ b[7-g8]; end endgenerate
 assign o_v1 = v1;
 assign o_v2 = v2;
 assign o_v3 = v3;
 assign o_v4 = v4;
 assign o_v5 = v5;
 assign o_v6 = v6;
 assign o_v7 = v7;
 assign o_v8 = v8;
endmodule
module subc_520000122 #(parameter W=8, K=0)(input clk, input [W-1:0] d, input e, output [W-1:0] q); generate if (K==0) assign q = e ? d : ~d; else if (K==1) begin reg [W-1:0] r; always @(posedge clk) if (e) r <= d; assign q = r; end else begin reg [W-1:0] r [0:K-1]; integer i; always @(posedge clk) begin r[0] <= d; for (i=1;i<K;i=i+1) r[i] <= r[i-1] + e; end assign q = r[K-1]; end endgenerate endmodule
