//C clk=2,clk2=6@1
module c_520000015(input clk, clk2, rn, s, t, input [3:0] n, input [15:0] a, b, output [15:0] o_v1, output [15:0] o_v2, output [15:0] o_v3, output [15:0] o_v4, output [15:0] o_v5, output [15:0] o_v6, output [15:0] o_v7, output [15:0] o_v8, output [15:0] o_u8);
 function [15:0] f(input [15:0] p, q); integer j; begin f = 0; for (j=0;j<16;j=j+1) f[j] = p[j] & q[15-j]; f = f ^ (p >> 1); end endfunction
 reg [15:0] tk; task tt(input [15:0] p, output [15:0] o); begin o = p ^ 6; if (p[1]) o = o + 1; end endtask
 reg [15:0] v1; always @(posedge clk or negedge rn) if (!rn) v1 <= 4; else begin v1 <= ((((~b) < {a[0],b[15:1]}) ? 19 : b) - (a << n[1:0])); if (t) v1[n] <= s; end
 reg [15:0] v2; always @* begin v2 = 3; if (((a ^ {a[0],b[15:1]}) != a)) v2[7:0] = (17 & a); v2[n] = (v1 > v1); end
 reg [15:0] v3; always @* if (v1[4]) v3 = (v2 ^ (a[0] ? v1 : v2)); else if (s) v3 = f(b, v1);
 wire [15:0] v4; genvar g4; generate for (g4=0; g4<16; g4=g4+1) begin : G4 assign v4[g4] = v3[g4] ^ a[15-g4]; end endgenerate
 wire [15:0] v5; genvar g5; generate for (g5=0; g5<16; g5=g5+1) begin : G5 assign v5[g5] = v4[g5] ^ b[15-g5]; end endgenerate
 reg [15:0] v6; always @* begin tt((v1 & v3), v6); if (v3[6]) tt(v6, v6); end
 reg [15:0] v7; always @(posedge clk or negedge rn) if (!rn) v7 <= 7; else begin v7 <= f(v1, {a[0],b[15:1]}); if (((v1 + v2) == v3)) v7[n] <= ((v6 ^ v2) < v6); end
 reg [15:0] v8, u8; always @(negedge clk) begin u8 = (({a[0],b[15:1]} ^ v7) ^ (v3 | v7)); if (((b << n[1:0]) != v2)) u8 = u8 + v6; v8 <= u8 ^ v8; end
 assign o_v1 = v1;
 assign o_v2 = v2;
 assign o_v3 = v3;
 assign o_v4 = v4;
 assign o_v5 = v5;
 assign o_v6 = v6;
 assign o_v7 = v7;
 assign o_v8 = v8;
 assign o_u8 = u8;
endmodule
module subc_520000015 #(parameter W=8, K=0)(input clk, input [W-1:0] d, input e, output [W-1:0] q); generate if (K==0) assign q = e ? d : ~d; else if (K==1) begin reg [W-1:0] r; always @(posedge clk) if (e) r <= d; assign q = r; end else begin reg [W-1:0] r [0:K-1]; integer i; always @(posedge clk) begin r[0] <= d; for (i=1;i<K;i=i+1) r[i] <= r[i-1] + e; end assign q = r[K-1]; end endgenerate endmodule
